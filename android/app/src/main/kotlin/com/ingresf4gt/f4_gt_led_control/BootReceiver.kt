package com.ingresf4gt.f4_gt_led_control

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * Re-launches the root LED daemon after a reboot.
 *
 * The daemon is a plain root shell script (see LedScriptBuilder in Dart)
 * living under /data/local/tmp/f4gt_led — it does not survive a reboot on
 * its own. This receiver checks for the "enabled" marker file that the app
 * touches when the user starts the daemon and, if present, relaunches the
 * same script the app would have launched, keeping the two paths in sync
 * without needing to read the app's Flutter-side settings at all.
 */
class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action != Intent.ACTION_BOOT_COMPLETED) return

        val pendingResult = goAsync()
        Thread {
            try {
                val baseDir = "/data/local/tmp/f4gt_led"
                val marker = "$baseDir/enabled"
                val script = "$baseDir/daemon.sh"
                val log = "$baseDir/daemon.log"
                val cmd = "if [ -f $marker ] && [ -f $script ]; then " +
                    "nohup sh $script > $log 2>&1 & fi"
                val process = ProcessBuilder("su", "-c", cmd)
                    .redirectErrorStream(true)
                    .start()
                process.waitFor()
            } catch (_: Exception) {
                // Best-effort: no UI exists at boot time to surface a failure.
            } finally {
                pendingResult.finish()
            }
        }.start()
    }
}
