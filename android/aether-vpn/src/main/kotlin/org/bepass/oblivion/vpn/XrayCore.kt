package org.bepass.oblivion.vpn

import android.content.Context
import android.util.Log
import java.io.BufferedReader
import java.io.File
import java.io.IOException
import java.io.InputStreamReader
import java.util.concurrent.atomic.AtomicBoolean
import kotlin.concurrent.thread

class XrayCore(
    private val context: Context,
    private val onLog: (String) -> Unit,
    private val onExit: (Int, String?) -> Unit,
) {
    private val running = AtomicBoolean(false)
    private var process: Process? = null
    private var readerThread: Thread? = null

    val isRunning: Boolean get() = running.get()

    private fun binary(): File =
        File(context.applicationInfo.nativeLibraryDir, BINARY_NAME)

    fun version(): String {
        val binary = binary()
        if (!binary.canExecute()) return "unavailable"
        return runCatching {
            val process = ProcessBuilder(binary.absolutePath, "version")
                .redirectErrorStream(true)
                .start()
            val output = process.inputStream.bufferedReader().readText().trim()
            process.waitFor()
            output.lineSequence().firstOrNull()?.trim().orEmpty().ifEmpty { "unknown" }
        }.getOrElse { "unavailable" }
    }

    @Synchronized
    fun start(configFile: File, environment: Map<String, String>) {
        if (running.get()) stop()

        val binary = binary()
        if (!binary.exists()) {
            onLog("[xray] [-] xray core binary is missing at ${binary.absolutePath}")
            onExit(-1, "xray core binary is missing")
            return
        }

        ProcessReaper.clearLeftovers(BINARY_NAME, emptySet(), null)
            .forEach { onLog("[xray] $it") }

        val workDir = File(context.filesDir, WORK_DIR).apply { mkdirs() }
        val builder = ProcessBuilder(
            binary.absolutePath,
            "run",
            "-c",
            configFile.absolutePath,
        ).directory(workDir).redirectErrorStream(true)

        builder.environment().apply {
            put("XRAY_LOCATION_ASSET", workDir.absolutePath)
            put(ProcessReaper.OWNER_VARIABLE, ProcessReaper.owner())
            putAll(environment)
        }

        val started = runCatching { builder.start() }.getOrElse { error ->
            onLog("[xray] [-] failed to launch xray core: ${error.message}")
            onExit(-1, error.message)
            return
        }

        process = started
        running.set(true)
        onLog("[xray] [+] xray core started")

        readerThread = thread(name = "xray-core-log", isDaemon = true) {
            drainOutput(started)
        }
    }

    private fun drainOutput(target: Process) {
        var problem: String? = null
        try {
            BufferedReader(InputStreamReader(target.inputStream)).use { reader ->
                while (true) {
                    val line = reader.readLine() ?: break
                    if (line.isBlank()) continue
                    onLog("[xray] ${line.trimEnd()}")
                    problemOf(line)?.let { problem = it }
                }
            }
        } catch (error: IOException) {
            Log.d(TAG, "xray output closed: ${error.message}")
        }

        val exitCode = runCatching { target.waitFor() }.getOrDefault(-1)
        val wasRunning = running.getAndSet(false)
        if (wasRunning) {
            onLog("[xray] [-] xray core exited with code $exitCode")
            onExit(exitCode, problem)
        }
    }

    @Synchronized
    fun stop() {
        val target = process ?: return
        running.set(false)
        process = null

        runCatching { target.destroy() }
        if (!target.waitForTimeout(GRACEFUL_SHUTDOWN_MS)) {
            runCatching { target.destroyForcibly() }
            target.waitForTimeout(GRACEFUL_SHUTDOWN_MS)
        }
        ProcessReaper.clearOrphans(BINARY_NAME, emptySet()).forEach { onLog("[xray] $it") }

        readerThread?.interrupt()
        readerThread = null
    }

    private fun Process.waitForTimeout(millis: Long): Boolean {
        val deadline = System.currentTimeMillis() + millis
        while (System.currentTimeMillis() < deadline) {
            if (!isAlive) return true
            Thread.sleep(30)
        }
        return !isAlive
    }

    companion object {
        private const val TAG = "XrayCore"
        const val BINARY_NAME = "libxray.so"
        private const val WORK_DIR = "xray"
        private const val GRACEFUL_SHUTDOWN_MS = 1500L

        fun problemOf(line: String): String? {
            val text = line.trim()
            val marker = PROBLEM_MARKERS.firstOrNull { text.contains(it, ignoreCase = true) }
                ?: return null
            return text.substringAfter(marker).trim().trimStart(':', ' ').ifEmpty { text }
        }

        private val PROBLEM_MARKERS = listOf(
            "Failed to start",
            "Failed to read",
            "Failed to parse",
            "panic:",
        )
    }
}
