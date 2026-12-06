package com.demizo.daily_you

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * 3.7.0.77: the quick-entry window runs in its own process (":quick") so
 * closing it gives all its memory back.
 *
 * 3.7.0.79: the button's and notification's settings are now shared between
 * processes, so the window records what it did itself ([send] runs right
 * there) instead of waking another process. The receiver stays for any
 * broadcast already on its way during an update.
 */
class QuickEntrySheetReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_OPEN = "com.demizo.daily_you.QUICK_SHEET_OPEN"
        const val ACTION_CLOSED = "com.demizo.daily_you.QUICK_SHEET_CLOSED"
        const val ACTION_SAVED = "com.demizo.daily_you.QUICK_SHEET_SAVED"
        private const val EXTRA_LAST_LABEL = "lastLabel"

        fun send(context: Context, action: String, lastLabel: String? = null) {
            val app = context.applicationContext
            when (action) {
                ACTION_OPEN -> FloatingButton.setSheetOpen(app, true)
                ACTION_CLOSED -> FloatingButton.setSheetOpen(app, false)
                ACTION_SAVED -> QuickEntryNotifier.afterSave(app, lastLabel, null)
            }
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val action = intent.action ?: return
        // Old-style broadcast: the sender's process is gone or unknown, so
        // only "closed" and "saved" are safe to act on here
        when (action) {
            ACTION_SAVED -> send(context, action, intent.getStringExtra(EXTRA_LAST_LABEL))
            ACTION_CLOSED -> FloatingButton.notifyRefresh(context.applicationContext)
        }
    }
}
