package org.bepass.oblivion.vpn

import android.app.PendingIntent
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService

class TunnelTileService : TileService() {

    private val main = Handler(Looper.getMainLooper())

    private val listener: (TunnelSnapshot) -> Unit = { snapshot ->
        main.post { render(snapshot.stage) }
    }

    override fun onStartListening() {
        super.onStartListening()
        TunnelBus.addStatusListener(listener)
    }

    override fun onStopListening() {
        TunnelBus.removeStatusListener(listener)
        super.onStopListening()
    }

    override fun onClick() {
        super.onClick()
        if (!TunnelBus.snapshot.stage.isIdle) {
            AetherVpnService.stop(this)
            return
        }

        if (VpnService.prepare(this) != null || TunnelStore.load(this) == null) {
            openApp()
            return
        }

        render(TunnelStage.CONNECTING)
        runCatching { AetherVpnService.startSaved(this) }.onFailure {
            render(TunnelBus.snapshot.stage)
            openApp()
        }
    }

    private fun render(stage: TunnelStage) {
        val tile = qsTile ?: return
        val off = stage.isIdle || stage == TunnelStage.DISCONNECTING
        tile.state = if (off) Tile.STATE_INACTIVE else Tile.STATE_ACTIVE
        tile.label = getString(R.string.tile_label)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            tile.subtitle = getString(
                when (stage) {
                    TunnelStage.CONNECTED -> R.string.tunnel_state_connected
                    TunnelStage.RECONNECTING -> R.string.tunnel_state_reconnecting
                    TunnelStage.DISCONNECTED,
                    TunnelStage.FAILED,
                    TunnelStage.DISCONNECTING,
                    -> R.string.tile_state_off
                    else -> R.string.tunnel_state_connecting
                },
            )
        }
        tile.updateTile()
    }

    private fun openApp() {
        val launch = packageManager.getLaunchIntentForPackage(packageName)
            ?.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            ?: return

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(
                PendingIntent.getActivity(
                    this,
                    0,
                    launch,
                    PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
                ),
            )
        } else {
            @Suppress("DEPRECATION")
            startActivityAndCollapse(launch)
        }
    }
}
