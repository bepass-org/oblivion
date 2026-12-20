package org.bepass.oblivion.vpn

import org.json.JSONArray
import org.json.JSONObject

class TunnelConfig private constructor(
    private val settings: JSONObject,
    val coreArguments: List<String>,
) {
    val psiphon: String = text("psiphon", CARRIER_OFF)
    val tor: String = text("tor", CARRIER_OFF)
    val effectiveProtocol: String = text("effectiveProtocol", text("protocol", "masque"))
    val usesMasque: Boolean = flag("usesMasque", effectiveProtocol in MASQUE_CARRIERS)
    val modeLabel: String = text("modeLabel")
    val scanMode: String = text("scanMode", "balanced")
    val obfuscation: String = text("obfuscation", "balanced")
    val logLevel: String = text("logLevel", "info")
    val manualGateway: String = text("endpoint").trim()
    val socksPort: Int = number("socksPort", 1819)
    val aetherSocksPort: Int = number("aetherSocksPort", socksPort)
    val allowLan: Boolean = flag("allowLan", false)
    val proxyOnly: Boolean = flag("proxyOnly", false)
    val tunnelMtu: Int = number("tunnelMtu", TUN_MTU)
    val coreMtu: Int = number("coreMtu", 0)
    val mapDns: Boolean = flag("mapDns", false)
    val fastFirstConnect: Boolean = flag("fastFirstConnect", true)
    val splitTunnelMode: String = text("splitTunnelMode", "disabled")
    val bypassedApps: List<String> = list("bypassedApps")
    val psiphonServerEntries: String = text("psiphonServerEntries")
    val psiphonTactics: String = text("psiphonTactics", "auto")
    val engine: String = text("engine", "aether")
    val xrayConfig: String = text("xrayConfig")
    val dnsServers: List<String> = list("dnsServers")
        .map(String::trim)
        .filter(String::isNotEmpty)
        .distinct()
        .ifEmpty { listOf("1.1.1.1", "1.0.0.1") }

    val psiphonOnly: Boolean get() = psiphon == CARRIER_ONLY
    val usesChain: Boolean get() = psiphon == CARRIER_CHAIN
    val psiphonReverse: Boolean get() = psiphon == CARRIER_REVERSE
    val torOnly: Boolean get() = tor == CARRIER_ONLY
    val torChain: Boolean get() = tor == CARRIER_CHAIN
    val torReverse: Boolean get() = tor == CARRIER_REVERSE
    val runsPsiphon: Boolean get() = psiphon != CARRIER_OFF
    val usesTor: Boolean get() = tor != CARRIER_OFF
    val usesXray: Boolean get() = engine == "xray"
    val runsAlone: Boolean get() = psiphonOnly || torOnly
    val carriesInside: Boolean get() = usesChain || torChain
    val dialsThrough: Boolean get() = psiphonReverse || torReverse

    val bindHost: String get() = if (allowLan) "0.0.0.0" else "127.0.0.1"
    val coreBind: String get() = argumentAfter("--bind") ?: "127.0.0.1:$aetherSocksPort"
    val bypassSelected: Boolean get() = splitTunnelMode == "bypassSelected"
    val allowSelected: Boolean get() = splitTunnelMode == "onlySelected"
    val statusLabel: String get() = modeLabel.ifBlank { effectiveProtocol.uppercase() }
    val mtu: Int get() = tunnelMtu.coerceIn(TUN_MTU_MIN, TUN_MTU_MAX)
    val innerMtu: Int get() = if (coreMtu in CORE_MTU_MIN..CORE_MTU_MAX) coreMtu else 0
    val tunDnsServers: List<String> get() = if (mapDns) listOf(MAP_DNS_ADDRESS) else dnsServers

    fun withArguments(arguments: List<String>): TunnelConfig = TunnelConfig(settings, arguments)

    fun asTunnel(): TunnelConfig =
        if (!proxyOnly) this else TunnelConfig(JSONObject(settings.toString()).put("proxyOnly", false), coreArguments)

    fun toJson(): String = JSONObject()
        .put("settings", settings)
        .put("arguments", JSONArray(coreArguments))
        .toString()

    fun hevYaml(logPath: String? = null): String = buildString {
        appendLine("tunnel:")
        appendLine("  mtu: $mtu")
        appendLine("  ipv4: $TUN_IPV4")
        appendLine("  ipv6: '$TUN_IPV6'")
        appendLine("  post-up-script: ''")
        appendLine("socks5:")
        appendLine("  port: $socksPort")
        appendLine("  address: 127.0.0.1")
        appendLine("  udp: 'udp'")
        if (mapDns) {
            appendLine("mapdns:")
            appendLine("  address: $MAP_DNS_ADDRESS")
            appendLine("  port: 53")
            appendLine("  network: $MAP_DNS_NETWORK")
            appendLine("  netmask: $MAP_DNS_NETMASK")
            appendLine("  cache-size: 10000")
        }
        appendLine("misc:")
        appendLine("  task-stack-size: 20480")
        appendLine("  tcp-buffer-size: 8192")
        appendLine("  connect-timeout: 10000")
        appendLine("  read-write-timeout: 60000")
        appendLine("  log-level: '${hevLogLevel()}'")
        if (!logPath.isNullOrBlank()) appendLine("  log-file: '$logPath'")
    }

    private fun hevLogLevel(): String = when (logLevel) {
        "trace" -> "debug"
        "debug" -> "info"
        else -> "warn"
    }

    private fun argumentAfter(flag: String): String? {
        val at = coreArguments.indexOf(flag)
        return if (at >= 0 && at + 1 < coreArguments.size) coreArguments[at + 1] else null
    }

    private fun text(key: String, fallback: String = ""): String =
        settings.opt(key) as? String ?: fallback

    private fun flag(key: String, fallback: Boolean): Boolean =
        settings.opt(key) as? Boolean ?: fallback

    private fun number(key: String, fallback: Int): Int =
        (settings.opt(key) as? Number)?.toInt() ?: fallback

    private fun list(key: String): List<String> {
        val raw = settings.optJSONArray(key) ?: return emptyList()
        return List(raw.length()) { raw.optString(it) }.filter(String::isNotEmpty)
    }

    companion object {
        const val CARRIER_OFF = "off"
        const val CARRIER_CHAIN = "chain"
        const val CARRIER_REVERSE = "reverse"
        const val CARRIER_ONLY = "only"
        private val MASQUE_CARRIERS = setOf("masque", "mim", "gool")

        const val TUN_MTU = 1500
        const val TUN_MTU_MIN = 1280
        const val TUN_MTU_MAX = 9000
        const val CORE_MTU_MIN = 576
        const val CORE_MTU_MAX = 1500
        const val TUN_IPV4 = "198.18.0.1"
        const val TUN_IPV6 = "fc00::1"
        const val TUN_IPV4_PREFIX = 30
        const val TUN_IPV6_PREFIX = 126
        const val MAP_DNS_ADDRESS = "198.18.0.2"
        const val MAP_DNS_NETWORK = "198.18.128.0"
        const val MAP_DNS_NETMASK = "255.255.128.0"

        fun fromMap(settings: Map<String, Any?>, arguments: List<String>): TunnelConfig =
            TunnelConfig(JSONObject(settings), arguments)

        fun fromJson(raw: String): TunnelConfig? = runCatching {
            val stored = JSONObject(raw)
            val arguments = stored.getJSONArray("arguments")
            TunnelConfig(
                stored.getJSONObject("settings"),
                List(arguments.length()) { arguments.getString(it) },
            )
        }.getOrNull()
    }
}
