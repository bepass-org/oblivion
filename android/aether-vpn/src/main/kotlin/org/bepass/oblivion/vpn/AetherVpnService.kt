package org.bepass.oblivion.vpn

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.content.pm.ServiceInfo
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.util.Log
import androidx.core.app.NotificationCompat
import java.io.File
import java.util.concurrent.Executors
import java.util.concurrent.ScheduledExecutorService
import java.util.concurrent.TimeUnit
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger
import org.json.JSONArray
import org.json.JSONObject

class AetherVpnService : VpnService() {

    private var tunInterface: ParcelFileDescriptor? = null
    private var core: AetherCore? = null
    private var xray: XrayCore? = null

    @Volatile
    private var config: TunnelConfig? = null

    private var validator: ScheduledExecutorService? = null
    private var recovery: ScheduledExecutorService? = null
    private var statsPoller: ScheduledExecutorService? = null
    private var hevLogTail: ScheduledExecutorService? = null

    private val control = Executors.newSingleThreadExecutor()
    private val stopping = AtomicBoolean(false)
    private val latestStartId = AtomicInteger(0)
    private val session = AtomicInteger(0)
    private val pendingStarts = AtomicInteger(0)
    private val tunnelUp = AtomicBoolean(false)
    private val reconnecting = AtomicBoolean(false)

    @Volatile
    private var connectedAtMillis = 0L

    @Volatile
    private var observedGateway: String? = null

    @Volatile
    private var lastProblem: String? = null

    @Volatile
    private var codeWaitUntil = 0L

    private val stageLock = Any()

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        TunnelBus.bindService(this)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        latestStartId.set(startId)

        when (intent?.action) {
            ACTION_START -> {
                val target = intent.getStringExtra(EXTRA_CONFIG)?.let(TunnelConfig::fromJson)
                if (target == null) {
                    startForegroundNotification(TunnelStage.CONNECTING)
                    requestStop(TunnelStage.FAILED, "missing tunnel configuration")
                    return START_NOT_STICKY
                }
                TunnelStore.save(this, target)
                begin(target)
            }
            ACTION_START_SAVED -> startSaved(fromSystem = false)
            SERVICE_INTERFACE -> startSaved(fromSystem = true)
            ACTION_STOP -> requestStop(TunnelStage.DISCONNECTED, null)
            else -> {
                stopForegroundCompat()
                stopSelf()
            }
        }
        return START_NOT_STICKY
    }

    override fun onRevoke() {
        TunnelBus.log(CORE_TUNNEL, "[-] vpn permission revoked by the system")
        requestStop(TunnelStage.DISCONNECTED, "revoked")
        super.onRevoke()
    }

    override fun onDestroy() {
        runCatching {
            control.execute {
                teardown()
                if (!TunnelBus.snapshot.stage.isIdle) publish(TunnelStage.DISCONNECTED, null)
            }
        }
        control.shutdown()
        TunnelBus.unbindService(this)
        super.onDestroy()
    }

    private fun startSaved(fromSystem: Boolean) {
        val running = config
        val current = TunnelBus.snapshot.stage
        if (running != null && !current.isIdle) {
            startForegroundNotification(current, running)
            return
        }

        val saved = TunnelStore.load(this)?.let { if (fromSystem) it.asTunnel() else it }
        startForegroundNotification(TunnelStage.CONNECTING, saved)
        if (saved == null || prepare(this) != null) {
            TunnelBus.log(CORE_TUNNEL, "[-] no tunnel has been set up in the app yet, so none was started")
            stopForegroundCompat()
            stopSelf(latestStartId.get())
            return
        }
        begin(saved)
    }

    private fun begin(target: TunnelConfig) {
        publish(TunnelStage.CONNECTING, null)
        startForegroundNotification(TunnelStage.CONNECTING, target)
        pendingStarts.incrementAndGet()
        runCatching { control.execute { startTunnel(target) } }
            .onFailure { pendingStarts.decrementAndGet() }
    }

    private fun startTunnel(target: TunnelConfig) {
        pendingStarts.decrementAndGet()
        teardown()
        stopping.set(false)
        config = target
        observedGateway = target.manualGateway.ifBlank { null }
        if (target.usesXray) {
            runXray(target)
        } else {
            runAttempt(target, AttemptLadder.of(target), 0)
        }
    }

    private fun runXray(target: TunnelConfig) {
        val generation = session.incrementAndGet()
        tunnelUp.set(false)
        reconnecting.set(false)
        lastProblem = null
        codeWaitUntil = 0L

        if (target.xrayConfig.isBlank()) {
            requestStop(TunnelStage.FAILED, "no xray configuration was given", generation)
            return
        }

        val workDir = File(filesDir, XRAY_WORK_DIR).apply { mkdirs() }
        val configFile = File(workDir, XRAY_CONFIG_NAME)
        val written = runCatching { configFile.writeText(target.xrayConfig) }.isSuccess
        if (!written) {
            requestStop(TunnelStage.FAILED, "the xray configuration could not be written", generation)
            return
        }

        val runner = XrayCore(
            context = applicationContext,
            onLog = { line -> onCoreLine(line, generation) },
            onExit = { code, problem -> onCoreExit(code, problem, generation) },
        )
        xray = runner
        runner.start(configFile, emptyMap())
        if (!runner.isRunning) {
            requestStop(TunnelStage.FAILED, lastProblem ?: "xray could not be started", generation)
            return
        }

        validateXray(target, generation)
    }

    private fun validateXray(target: TunnelConfig, generation: Int) {
        val scheduler = Executors.newSingleThreadScheduledExecutor()
        validator = scheduler
        val deadline = System.currentTimeMillis() + XRAY_VALIDATION_MS
        var announced = false

        fun tick() {
            if (!activeCoreIsRunning()) {
                failSession(generation, lastProblem ?: "xray stopped before the tunnel came up")
                return
            }
            if (!announced) {
                announced = true
                publish(TunnelStage.VALIDATING, null)
            }
            if (!SocksProbe.reachable(target.socksPort)) {
                if (System.currentTimeMillis() > deadline) {
                    scheduler.shutdown()
                    failSession(generation, "xray did not open a working proxy in time")
                }
                return
            }
            TunnelBus.log(CORE_TUNNEL, "[+] socks5 proxy answered a real request")
            scheduler.shutdown()
            runCatching { control.execute { finishValidation(target, generation) } }
        }

        scheduler.scheduleWithFixedDelay({
            if (session.get() != generation) return@scheduleWithFixedDelay
            try {
                tick()
            } catch (error: Exception) {
                scheduler.shutdown()
                failSession(generation, "xray validation failed: ${error.message}")
            }
        }, 500L, 500L, TimeUnit.MILLISECONDS)
    }

    private fun runAttempt(target: TunnelConfig, ladder: List<Attempt>, index: Int) {
        val attempt = ladder[index]
        val generation = session.incrementAndGet()
        tunnelUp.set(false)
        reconnecting.set(false)
        lastProblem = null
        codeWaitUntil = 0L

        val arguments = if (ladder.size > 1) {
            TunnelBus.log(
                CORE_AETHER,
                "[*] attempt ${index + 1} of ${ladder.size}: ${attempt.label} strategy, " +
                    "obfuscation ${attempt.noize}, scan ${attempt.scan}",
            )
            AttemptLadder.stage(target.coreArguments, attempt)
        } else {
            target.coreArguments
        }

        val runner = AetherCore(
            context = applicationContext,
            onLog = { line -> onCoreLine(line, generation) },
            onExit = { code, problem -> onCoreExit(code, problem, generation) },
        )
        core = runner
        TunnelBus.bindCodeSink(runner::submitLine)
        runner.start(arguments, coreEnvironment(target))
        if (!runner.isRunning) {
            requestStop(TunnelStage.FAILED, lastProblem ?: "the core could not be started", generation)
            return
        }

        scheduleValidation(target, ladder, index, generation)
    }

    private fun onCoreLine(line: String, generation: Int) {
        TunnelBus.log(line)
        if (session.get() != generation) return

        TunnelLines.gateway(line)?.let { observedGateway = it }

        if (TunnelLines.asksForLoginCode(line)) {
            codeWaitUntil = System.currentTimeMillis() + LOGIN_CODE_WAIT_MS
        }

        if (!tunnelUp.get() || !TunnelLines.dropsTunnel(line)) return
        val dropped = synchronized(stageLock) {
            if (session.get() != generation || stopping.get()) return
            if (!reconnecting.compareAndSet(false, true)) return
            publish(TunnelStage.RECONNECTING, null)
            true
        }
        if (dropped) {
            TunnelBus.log(CORE_TUNNEL, "[*] the tunnel dropped, waiting for the core to bring it back")
            startForegroundNotification(TunnelStage.RECONNECTING)
            scheduleRecovery(generation)
        }
    }

    private fun onCoreExit(code: Int, problem: String?, generation: Int) {
        if (session.get() != generation) return
        lastProblem = problem ?: lastProblem
        if (tunnelUp.get()) {
            failSession(generation, problem ?: "the core stopped with code $code")
        }
    }

    private fun failSession(generation: Int, message: String) {
        runCatching {
            control.execute {
                if (session.get() == generation && !stopping.get()) {
                    requestStop(TunnelStage.FAILED, message, generation)
                }
            }
        }
    }

    private fun coreEnvironment(target: TunnelConfig): Map<String, String> {
        val environment = mutableMapOf(
            "AETHER_SOCKS" to target.coreBind,
            "AETHER_NATIVE_LIB_DIR" to applicationInfo.nativeLibraryDir,
            "AETHER_PSIPHON_DIR" to File(filesDir, PSIPHON_DATA_DIR).absolutePath,
        )
        PsiphonBinary.path(applicationContext)?.let { environment["AETHER_PSIPHON_BIN"] = it }
        psiphonOverlay(target)?.let { environment["AETHER_PSIPHON_CONFIG"] = it }
        val entries = target.psiphonServerEntries
        if (entries.isNotBlank() && File(entries).isFile) {
            environment["AETHER_PSIPHON_SERVER_ENTRIES"] = entries
        }
        TransportBinary.environment(applicationContext)?.let { environment["AETHER_TOR_PT"] = it }
        if (target.usesMasque && target.innerMtu > 0) {
            environment["AETHER_MASQUE_MTU"] = target.innerMtu.toString()
        }
        return environment
    }

    private fun psiphonOverlay(target: TunnelConfig): String? = runCatching {
        val overlay = JSONObject()
            .put("DNSResolverAlternateServers", JSONArray(target.dnsServers))
        when (target.psiphonTactics) {
            "off" -> overlay.put("DisableTactics", true)
            "on" -> overlay.put("DisableTactics", false)
        }
        val directory = File(filesDir, PSIPHON_DATA_DIR).apply { mkdirs() }
        File(directory, PSIPHON_OVERLAY_NAME).apply { writeText(overlay.toString()) }.absolutePath
    }.getOrElse { error ->
        Log.w(TAG, "psiphon overlay not written", error)
        null
    }

    private fun activeCoreIsRunning(): Boolean =
        core?.isRunning == true || xray?.isRunning == true

    private fun carrierName(target: TunnelConfig): String = if (target.torChain) CORE_TOR else CORE_PSIPHON

    private fun scheduleValidation(
        target: TunnelConfig,
        ladder: List<Attempt>,
        index: Int,
        generation: Int,
    ) {
        val attempt = ladder[index]
        val scheduler = Executors.newSingleThreadScheduledExecutor()
        validator = scheduler

        val coreDeadline = System.currentTimeMillis() + attempt.budgetMs
        val budgetSeconds = attempt.budgetMs / 1000
        var coreUp = false
        var carrierDeadline = 0L
        var announcedValidating = false

        TunnelBus.log(
            CORE_AETHER,
            if (target.runsAlone) {
                "[*] waiting up to ${budgetSeconds}s for the tunnel"
            } else {
                "[*] waiting up to ${budgetSeconds}s for the tunnel on scan mode ${attempt.scan}"
            },
        )

        fun tick() {
            if (!activeCoreIsRunning()) {
                escalateOrFail(
                    target,
                    ladder,
                    index,
                    generation,
                    lastProblem ?: "the core stopped before the tunnel came up",
                )
                return
            }

            val now = System.currentTimeMillis()

            if (!coreUp) {
                if (now > coreDeadline && now > codeWaitUntil) {
                    escalateOrFail(
                        target,
                        ladder,
                        index,
                        generation,
                        if (target.runsAlone) {
                            "no working tunnel after ${budgetSeconds}s"
                        } else {
                            "no working tunnel after ${budgetSeconds}s on scan mode ${attempt.scan}"
                        },
                    )
                    return
                }

                if (!announcedValidating) {
                    announcedValidating = true
                    publish(TunnelStage.VALIDATING, null)
                }

                if (!SocksProbe.reachable(target.aetherSocksPort)) return

                coreUp = true
                TunnelBus.log(CORE_TUNNEL, "[+] socks5 proxy answered a real request")
                if (target.carriesInside) {
                    val carrierBudget = AttemptLadder.carrierBudgetMs(target)
                    carrierDeadline = now + carrierBudget
                    TunnelBus.log(
                        carrierName(target),
                        "[*] aether is up on ${target.aetherSocksPort}, waiting up to " +
                            "${carrierBudget / 1000}s for ${carrierName(target)} through it",
                    )
                }
            }

            if (target.carriesInside) {
                if (!SocksProbe.reachable(target.socksPort)) {
                    if (now > carrierDeadline) {
                        scheduler.shutdown()
                        failSession(
                            generation,
                            "${carrierName(target)} did not come up through aether within " +
                                "${AttemptLadder.carrierBudgetMs(target) / 1000}s",
                        )
                    }
                    return
                }
                TunnelBus.log(
                    carrierName(target),
                    "[+] the chain is up: traffic goes through aether, then ${carrierName(target)}",
                )
            }

            scheduler.shutdown()
            runCatching { control.execute { finishValidation(target, generation) } }
        }

        scheduler.scheduleWithFixedDelay({
            if (session.get() != generation) return@scheduleWithFixedDelay
            try {
                tick()
            } catch (error: Exception) {
                scheduler.shutdown()
                failSession(generation, "the tunnel could not be checked: ${error.message}")
            }
        }, 0, VALIDATION_INTERVAL_MS, TimeUnit.MILLISECONDS)
    }

    private fun finishValidation(target: TunnelConfig, generation: Int) {
        if (session.get() != generation || stopping.get()) return
        try {
            if (!activeCoreIsRunning()) {
                requestStop(
                    TunnelStage.FAILED,
                    lastProblem ?: "the core stopped before the tunnel came up",
                    generation,
                )
                return
            }
            if (target.proxyOnly || establishTun(target, generation)) {
                onTunnelReady(target, generation)
            } else if (!stopping.get()) {
                requestStop(TunnelStage.FAILED, "failed to establish the tun interface", generation)
            }
        } catch (error: Exception) {
            requestStop(TunnelStage.FAILED, "the tunnel could not be set up: ${error.message}", generation)
        }
    }

    private fun escalateOrFail(
        target: TunnelConfig,
        ladder: List<Attempt>,
        index: Int,
        generation: Int,
        reason: String,
    ) {
        validator?.shutdown()

        if (index + 1 >= ladder.size || stopping.get()) {
            failSession(generation, reason)
            return
        }

        TunnelBus.log(CORE_AETHER, "[-] $reason")
        TunnelBus.log(CORE_AETHER, "[*] that strategy did not land, moving on to the next one")
        runCatching {
            control.execute {
                if (session.get() != generation || stopping.get()) return@execute
                teardown()
                runAttempt(target, ladder, index + 1)
            }
        }
    }

    private fun onTunnelReady(target: TunnelConfig, generation: Int) {
        validator = null
        connectedAtMillis = System.currentTimeMillis()
        tunnelUp.set(true)
        if (!activeCoreIsRunning()) {
            requestStop(TunnelStage.FAILED, lastProblem ?: "the core stopped as the tunnel came up", generation)
            return
        }
        publish(TunnelStage.CONNECTED, null)
        startForegroundNotification(TunnelStage.CONNECTED)

        if (!target.proxyOnly) startStatsPolling(generation)
    }

    private fun scheduleRecovery(generation: Int) {
        val target = config ?: return
        recovery?.shutdownNow()
        val scheduler = Executors.newSingleThreadScheduledExecutor()
        recovery = scheduler

        scheduler.scheduleWithFixedDelay(tick@{
            if (session.get() != generation || !reconnecting.get()) {
                scheduler.shutdown()
                return@tick
            }
            if (!SocksProbe.reachable(target.aetherSocksPort)) return@tick
            if (target.carriesInside && !SocksProbe.reachable(target.socksPort)) return@tick

            scheduler.shutdown()
            val recovered = synchronized(stageLock) {
                if (session.get() != generation || stopping.get()) return@tick
                if (!reconnecting.compareAndSet(true, false)) return@tick
                publish(TunnelStage.CONNECTED, null)
                true
            }
            if (recovered) {
                TunnelBus.log(CORE_TUNNEL, "[+] the tunnel is back")
                startForegroundNotification(TunnelStage.CONNECTED)
            }
        }, RECOVERY_INTERVAL_MS, RECOVERY_INTERVAL_MS, TimeUnit.MILLISECONDS)
    }

    private fun establishTun(target: TunnelConfig, generation: Int): Boolean {
        val builder = Builder()
            .setSession(SESSION_NAME)
            .setMtu(target.mtu)
            .addAddress(TunnelConfig.TUN_IPV4, TunnelConfig.TUN_IPV4_PREFIX)
            .addAddress(TunnelConfig.TUN_IPV6, TunnelConfig.TUN_IPV6_PREFIX)
            .addRoute("0.0.0.0", 0)
            .addRoute("::", 0)

        for (resolver in target.tunDnsServers) {
            runCatching { builder.addDnsServer(resolver) }
        }

        if (target.allowSelected) {
            if (!applyAllowList(builder, target, generation)) return false
        } else {
            runCatching { builder.addDisallowedApplication(packageName) }
            if (target.bypassSelected) applyBypassList(builder, target)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            builder.setMetered(false)
        }

        val descriptor = runCatching { builder.establish() }.getOrNull()
        if (descriptor == null) {
            TunnelBus.log(CORE_TUNNEL, "[-] the system refused to create the tun interface")
            return false
        }
        tunInterface = descriptor

        val hevLog = File(cacheDir, HEV_LOG_NAME)
        runCatching { hevLog.writeText("") }

        val configFile = File(cacheDir, HEV_CONFIG_NAME).apply {
            writeText(target.hevYaml(hevLog.absolutePath))
        }

        val started = runCatching {
            TProxyService.start(configFile.absolutePath, descriptor.fd)
        }.getOrElse { error ->
            TunnelBus.log(CORE_TUNNEL, "[-] hev tunnel failed to start: ${error.message}")
            false
        }

        if (!started) {
            runCatching { descriptor.close() }
            tunInterface = null
            return false
        }

        startHevLogTail(hevLog)
        if (target.mapDns) {
            TunnelBus.log(
                CORE_AETHER,
                "[+] names are resolved on the device, since ${carrierName(target)} carries no udp",
            )
        }
        TunnelBus.log(CORE_TUNNEL, "[+] tun interface up, routing through 127.0.0.1:${target.socksPort}")
        return true
    }

    private fun applyBypassList(builder: Builder, target: TunnelConfig): Boolean {
        var kept = 0
        for (bypassed in target.bypassedApps) {
            if (bypassed == packageName) continue
            try {
                builder.addDisallowedApplication(bypassed)
                kept++
            } catch (_: PackageManager.NameNotFoundException) {
                TunnelBus.log(CORE_TUNNEL, "[-] split tunnel skipped missing package $bypassed")
            }
        }
        TunnelBus.log(CORE_TUNNEL, "[+] split tunnel: $kept apps stay off the tunnel")
        return true
    }

    private fun applyAllowList(builder: Builder, target: TunnelConfig, generation: Int): Boolean {
        var kept = 0
        for (allowed in target.bypassedApps) {
            if (allowed == packageName) continue
            try {
                builder.addAllowedApplication(allowed)
                kept++
            } catch (_: PackageManager.NameNotFoundException) {
                TunnelBus.log(CORE_TUNNEL, "[-] split tunnel skipped missing package $allowed")
            }
        }

        if (kept == 0) {
            requestStop(
                TunnelStage.FAILED,
                "split tunnel is set to carry only the apps you pick, but none of them are installed",
                generation,
            )
            return false
        }

        TunnelBus.log(CORE_TUNNEL, "[+] split tunnel: only $kept apps go through the tunnel")
        return true
    }

    private fun startHevLogTail(target: File) {
        val scheduler = Executors.newSingleThreadScheduledExecutor()
        hevLogTail = scheduler
        var offset = 0L

        scheduler.scheduleWithFixedDelay({
            runCatching {
                if (!target.exists()) return@runCatching
                val length = target.length()
                if (length < offset) offset = 0L
                if (length <= offset) return@runCatching

                target.inputStream().use { stream ->
                    stream.skip(offset)
                    val chunk = stream.readBytes()
                    offset += chunk.size

                    val lines = chunk.decodeToString()
                        .lineSequence()
                        .filter { it.isNotBlank() }
                        .toList()

                    if (lines.size > HEV_LOG_BURST) {
                        TunnelBus.log(
                            CORE_HEV,
                            "[!] skipped ${lines.size - HEV_LOG_BURST} noisy lines",
                        )
                    }
                    for (line in lines.takeLast(HEV_LOG_BURST)) {
                        TunnelBus.log(CORE_HEV, line)
                    }
                }
            }
        }, HEV_LOG_INTERVAL_MS, HEV_LOG_INTERVAL_MS, TimeUnit.MILLISECONDS)
    }

    private fun startStatsPolling(generation: Int) {
        val scheduler = Executors.newSingleThreadScheduledExecutor()
        statsPoller = scheduler
        scheduler.scheduleWithFixedDelay({
            synchronized(stageLock) {
                if (session.get() != generation || stopping.get() || reconnecting.get()) {
                    return@synchronized
                }
                if (TProxyService.isRunning()) publish(TunnelStage.CONNECTED, null)
            }
        }, STATS_INTERVAL_MS, STATS_INTERVAL_MS, TimeUnit.MILLISECONDS)
    }

    private fun requestStop(
        stage: TunnelStage,
        message: String?,
        generation: Int = session.get(),
    ) {
        if (!stopping.compareAndSet(false, true)) {
            TunnelBus.publish(TunnelBus.snapshot)
            return
        }

        val startId = latestStartId.get()
        publish(TunnelStage.DISCONNECTING, message)
        runCatching { control.execute { stopTunnel(stage, message, generation, startId) } }
            .onFailure {
                stopping.set(false)
                publish(stage, message)
            }
    }

    private fun stopTunnel(stage: TunnelStage, message: String?, generation: Int, startId: Int) {
        if (session.get() != generation) return
        stopping.set(true)
        if (stage == TunnelStage.FAILED && message != null) {
            TunnelBus.log(CORE_AETHER, "[-] $message")
        }
        teardown()
        if (pendingStarts.get() > 0) return
        publish(stage, message)
        if (stopSelfResult(startId)) stopForegroundCompat()
    }

    private fun teardown() {
        session.incrementAndGet()
        tunnelUp.set(false)
        reconnecting.set(false)
        validator?.shutdownNow()
        validator = null
        recovery?.shutdownNow()
        recovery = null
        statsPoller?.shutdownNow()
        statsPoller = null
        hevLogTail?.shutdownNow()
        hevLogTail = null

        runCatching { TProxyService.stop() }
        TunnelBus.bindCodeSink(null)
        core?.stop()
        core = null
        xray?.stop()
        xray = null

        tunInterface?.let { descriptor ->
            runCatching { descriptor.close() }
        }
        tunInterface = null

        connectedAtMillis = 0L
    }

    private fun publish(stage: TunnelStage, message: String?) {
        val stats = if (stage == TunnelStage.CONNECTED) {
            TProxyService.stats()
        } else {
            TunnelStats.EMPTY
        }
        val live = stage == TunnelStage.CONNECTED || stage == TunnelStage.RECONNECTING

        TunnelBus.publish(
            TunnelSnapshot(
                stage = stage,
                stats = stats,
                gateway = observedGateway ?: config?.manualGateway?.takeIf { it.isNotBlank() },
                connectedAtMillis = if (live) connectedAtMillis else 0L,
                message = message,
            ),
        )
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(NotificationManager::class.java) ?: return
        val channel = NotificationChannel(
            CHANNEL_ID,
            getString(R.string.tunnel_channel_name),
            NotificationManager.IMPORTANCE_LOW,
        ).apply {
            description = getString(R.string.tunnel_channel_description)
            setShowBadge(false)
            enableVibration(false)
            setSound(null, null)
            lockscreenVisibility = Notification.VISIBILITY_PRIVATE
        }
        manager.createNotificationChannel(channel)
    }

    private fun appLabel(): String =
        runCatching { applicationInfo.loadLabel(packageManager).toString() }
            .getOrDefault("VPN")

    private fun startForegroundNotification(stage: TunnelStage, active: TunnelConfig? = config) {
        val launch = packageManager.getLaunchIntentForPackage(packageName)
        val contentIntent = launch?.let {
            PendingIntent.getActivity(
                this,
                0,
                it,
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
        }
        val stopIntent = PendingIntent.getService(
            this,
            1,
            Intent(this, AetherVpnService::class.java).setAction(ACTION_STOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )

        val connected = stage == TunnelStage.CONNECTED
        val title = when (stage) {
            TunnelStage.CONNECTED -> getString(R.string.tunnel_state_connected)
            TunnelStage.RECONNECTING -> getString(R.string.tunnel_state_reconnecting)
            else -> getString(R.string.tunnel_state_connecting)
        }

        val body = active?.let { running ->
            when (connected) {
                true -> getString(
                    R.string.tunnel_proxy_at,
                    "${running.bindHost}:${running.socksPort}",
                )
                false -> running.statusLabel
            }
        }

        val notification = NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle(title)
            .setSubText(appLabel())
            .setSmallIcon(R.drawable.ic_tunnel_notification)
            .setColor(BRAND_COLOR)
            .setColorized(connected)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(connected)
            .setUsesChronometer(connected)
            .setWhen(if (connected && connectedAtMillis > 0L) connectedAtMillis else 0L)
            .setCategory(NotificationCompat.CATEGORY_SERVICE)
            .setVisibility(NotificationCompat.VISIBILITY_PRIVATE)
            .setPriority(NotificationCompat.PRIORITY_LOW)
            .apply {
                if (body != null) setContentText(body)
                if (contentIntent != null) setContentIntent(contentIntent)
            }
            .addAction(
                R.drawable.ic_tunnel_notification,
                getString(R.string.tunnel_action_disconnect),
                stopIntent,
            )
            .build()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startForeground(
                NOTIFICATION_ID,
                notification,
                ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE,
            )
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
    }

    private fun stopForegroundCompat() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } else {
            @Suppress("DEPRECATION")
            stopForeground(true)
        }
    }

    companion object {
        private const val TAG = "OblivionVpn"

        const val ACTION_START = "org.bepass.oblivion.vpn.START"
        const val ACTION_START_SAVED = "org.bepass.oblivion.vpn.START_SAVED"
        const val ACTION_STOP = "org.bepass.oblivion.vpn.STOP"
        const val EXTRA_CONFIG = "config"

        private const val CHANNEL_ID = "oblivion_tunnel"
        private const val NOTIFICATION_ID = 1
        private const val BRAND_COLOR = 0xFFFFA200.toInt()
        private const val SESSION_NAME = "Oblivion"
        private const val HEV_CONFIG_NAME = "hev-tunnel.yml"
        private const val HEV_LOG_NAME = "hev-tunnel.log"
        private const val CORE_AETHER = "aether"
        private const val CORE_TUNNEL = "tunnel"
        private const val CORE_PSIPHON = "psiphon"
        private const val CORE_TOR = "tor"
        private const val CORE_HEV = "hevtun"
        private const val PSIPHON_DATA_DIR = "psiphon"
        private const val PSIPHON_OVERLAY_NAME = "oblivion-psiphon.json"
        private const val XRAY_WORK_DIR = "xray"
        private const val XRAY_CONFIG_NAME = "config.json"
        private const val XRAY_VALIDATION_MS = 20_000L

        private const val LOGIN_CODE_WAIT_MS = 300_000L
        private const val VALIDATION_INTERVAL_MS = 1_000L
        private const val RECOVERY_INTERVAL_MS = 2_000L
        private const val STATS_INTERVAL_MS = 1_000L
        private const val HEV_LOG_INTERVAL_MS = 500L
        private const val HEV_LOG_BURST = 40

        fun start(context: Context, config: TunnelConfig) {
            val intent = Intent(context, AetherVpnService::class.java)
                .setAction(ACTION_START)
                .putExtra(EXTRA_CONFIG, config.toJson())
            context.startForegroundService(intent)
        }

        fun startSaved(context: Context) {
            val intent = Intent(context, AetherVpnService::class.java)
                .setAction(ACTION_START_SAVED)
            context.startForegroundService(intent)
        }

        fun stop(context: Context) {
            val intent = Intent(context, AetherVpnService::class.java)
                .setAction(ACTION_STOP)
            runCatching { context.startService(intent) }
                .onFailure { Log.d(TAG, "stop request ignored: ${it.message}") }
        }
    }
}
