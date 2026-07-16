package com.smartbuds.kidslearning

import android.os.Process
import android.view.KeyEvent
import com.unity3d.player.UnityPlayerActivity

/**
 * Hosts the Unity "Toys Land" game full-screen.
 *
 * Runs in its own :unityplayer process (see AndroidManifest.xml) because the
 * Unity runtime can only be initialised once per process: killing the process
 * when the player leaves guarantees every launch starts clean without taking
 * the Flutter app down with it.
 */
class UnityHostActivity : UnityPlayerActivity() {

    // Unity swallows key events, and the game has no quit button of its own,
    // so make the system back button the way home to the Flutter app.
    override fun onKeyDown(keyCode: Int, event: KeyEvent?): Boolean {
        if (keyCode == KeyEvent.KEYCODE_BACK) {
            finish()
            return true
        }
        return super.onKeyDown(keyCode, event)
    }

    // If the game ever unloads the player (Application.Unload), leave the
    // activity instead of moving the whole task to the back (the base default,
    // which would hide the Flutter app too).
    override fun onUnityPlayerUnloaded() {
        finish()
    }

    override fun onDestroy() {
        super.onDestroy()
        // Unity cannot be re-initialised in the same process; end the dedicated
        // process so the next visit to Toys Land boots a fresh player.
        Process.killProcess(Process.myPid())
    }
}
