package com.demizo.daily_you

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

/**
 * 3.7.0.77: the quick-entry window runs in its own process (":quick") so
 * closing it gives all its memory back. This receiver runs in the main
 * process, where the floating button and the notification's settings live,
 * and passes on what the window did.
 */
class QuickEntrySheetReceiver : BroadcastReceiver() {
    companion object {
        const val ACTION_OPEN = "com.demizo.daily_you.QUICK_SHEET_OPEN"
        const val ACTION_CLOSED = "com.demizo.daily_you.QUICK_SHEET_CLOSED"
        const val ACTION_SAVED = "com.demizo.daily_you.QUICK_SHEET_SAVED"
        private const val EXTRA_LAST_LABEL = "lastLabel"

        fun send(context: Context, action: String, lastLabel: String? = null) {
            context.sendBroadcast(
                Intent(context, QuickEntrySheetReceiver::class.java)
                    .setAction(action)
                    .putExtra(EXTRA_LAST_LABEL, lastLabel)
            )
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val app = context.applicationContext
        when (intent.action) {
            ACTION_OPEN -> {
                FloatingButtonService.sheetOpen = true
            }
            ACTION_CLOSED -> {
                FloatingButtonService.sheetOpen = false
            }
            ACTION_SAVED ->
                QuickEntryNotifier.afterSave(app, intent.getStringExtra(EXTRA_LAST_LABEL), null)
        }
    }
}
