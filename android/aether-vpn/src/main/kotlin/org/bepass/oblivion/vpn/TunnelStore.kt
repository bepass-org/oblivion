package org.bepass.oblivion.vpn

import android.content.Context
import java.io.File

object TunnelStore {
    private const val FILE_NAME = "last-tunnel.json"

    fun save(context: Context, config: TunnelConfig) {
        runCatching { File(context.filesDir, FILE_NAME).writeText(config.toJson()) }
    }

    fun load(context: Context): TunnelConfig? = runCatching {
        File(context.filesDir, FILE_NAME)
            .takeIf { it.isFile }
            ?.readText()
            ?.let(TunnelConfig::fromJson)
    }.getOrNull()
}
