package org.bepass.oblivion.vpn

object TunnelLines {
    private val GATEWAY_MARKERS = listOf(
        "using forced peer ",
        "using cloudflare edge ",
        "selected MASQUE gateway ",
        "selected WireGuard endpoint ",
        "the assigned endpoint ",
        "cached gateway ",
        "cached endpoint ",
    )

    private val DROPPED = Regex("""\[-].*\breconnecting\b|tunnel considered dead""")

    private val WHITESPACE = Regex("""\s+""")

    fun gateway(line: String): String? {
        if (!line.contains("[+] ")) return null
        for (marker in GATEWAY_MARKERS) {
            val at = line.indexOf(marker)
            if (at < 0) continue
            val candidate = line.substring(at + marker.length)
                .trim()
                .split(WHITESPACE)
                .firstOrNull()
                ?.trimEnd(',', ';', '.')
                ?: continue
            if (':' in candidate && candidate.any(Char::isDigit)) return candidate
        }
        return null
    }

    fun dropsTunnel(line: String): Boolean = DROPPED.containsMatchIn(line)

    fun asksForLoginCode(line: String): Boolean = line.contains("login-code-needed")
}

data class Attempt(
    val label: String,
    val noize: String,
    val scan: String,
    val budgetMs: Long,
)

object AttemptLadder {
    const val PSIPHON_BUDGET_MS = 180_000L
    const val TOR_BUDGET_MS = 300_000L
    private const val FAST_BUDGET_MS = 30_000L
    private const val POST_SCAN_HEADROOM_MS = 60_000L

    fun of(config: TunnelConfig): List<Attempt> {
        val budget = when {
            config.psiphonOnly -> PSIPHON_BUDGET_MS
            config.torOnly -> TOR_BUDGET_MS
            else -> scanBudgetMs(config.scanMode) +
                (if (config.psiphonReverse) PSIPHON_BUDGET_MS else 0L) +
                (if (config.torReverse) TOR_BUDGET_MS else 0L)
        }
        val configured = Attempt("configured", config.obfuscation, config.scanMode, budget)

        if (config.runsAlone || config.dialsThrough || !config.fastFirstConnect) {
            return listOf(configured)
        }
        if ("--team" in config.coreArguments) return listOf(configured)

        val fast = Attempt("fast", "off", "turbo", FAST_BUDGET_MS)
        if (fast.noize == configured.noize && fast.scan == configured.scan) {
            return listOf(configured)
        }
        return listOf(fast, configured)
    }

    fun carrierBudgetMs(config: TunnelConfig): Long = when {
        config.torChain -> TOR_BUDGET_MS
        config.usesChain -> PSIPHON_BUDGET_MS
        else -> 0L
    }

    fun stage(arguments: List<String>, attempt: Attempt): List<String> {
        val staged = arguments.toMutableList()
        if (attempt.noize.isNotBlank() && attempt.noize != "auto") {
            override(staged, "--noize", attempt.noize)
        } else {
            remove(staged, "--noize")
        }
        override(staged, "--scan", attempt.scan)
        return staged
    }

    private fun override(arguments: MutableList<String>, flag: String, value: String) {
        val at = arguments.indexOf(flag)
        if (at >= 0 && at + 1 < arguments.size) {
            arguments[at + 1] = value
        } else {
            arguments.add(flag)
            arguments.add(value)
        }
    }

    private fun remove(arguments: MutableList<String>, flag: String) {
        while (true) {
            val at = arguments.indexOf(flag)
            if (at < 0) return
            val end = minOf(at + 2, arguments.size)
            arguments.subList(at, end).clear()
        }
    }

    private fun scanBudgetMs(scanMode: String): Long {
        val scan = when (scanMode.trim().lowercase()) {
            "turbo", "fast" -> 45_000L
            "thorough", "deep", "pro" -> 300_000L
            "verified", "stealth", "quiet" -> 180_000L
            "ironclad", "real", "verify", "guaranteed" -> 180_000L
            else -> 120_000L
        }
        return scan + POST_SCAN_HEADROOM_MS
    }
}
