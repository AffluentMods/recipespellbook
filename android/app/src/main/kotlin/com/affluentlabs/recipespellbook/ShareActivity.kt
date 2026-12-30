package com.affluentlabs.recipespellbook

import android.app.Activity
import android.content.Intent
import android.os.Bundle

/**
 * Takes what another app shares and hands it to the window of the app that is
 * already open, or opens one. Without it the share would open a second app
 * inside the task of the app that shares.
 *
 * MainActivity is not "singleTask" instead, which would do the same: Google
 * Play cancels a purchase in such an activity when the person leaves it to
 * confirm the payment in their banking app.
 */
class ShareActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Recreated: the share was already handed on.
        if (savedInstanceState == null) {
            startActivity(Intent(intent).apply {
                setClass(this@ShareActivity, MainActivity::class.java)
                // Of the sender's flags only the right to read the files stays:
                // NEW_DOCUMENT or MULTIPLE_TASK would ask for a second window.
                flags = (intent.flags and Intent.FLAG_GRANT_READ_URI_PERMISSION) or
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP
            })
        }
        finish()
    }
}
