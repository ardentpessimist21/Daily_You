// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

package com.demizo.daily_you

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterFragmentActivity() {
  // Quick entry (Update Q): the sheet's "Open full editor" and the pinned
  // notification's state
  private var quickEntryChannel: MethodChannel? = null
  private var pendingOpenId: Int? = null

  override fun onCreate(savedInstanceState: Bundle?) {
    takeOpenRequest(intent)
    super.onCreate(savedInstanceState)
  }

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    // 3.7.0.78: out of sight, the app asks Flutter for the clean-up it
    // normally only gets when the phone runs low. Photos no longer shown
    // keep their graphics memory until that runs, and a phone with plenty
    // of RAM never asks (a fast photo scroll then Home left 800 MB).
    // 3.7.0.86: Sync › Open Syncthing opens the Syncthing app itself
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "daily_you/syncthing")
      .setMethodCallHandler { call, result ->
        if (call.method == "openApp") {
          val launch = SYNCTHING_PACKAGES.firstNotNullOfOrNull {
            packageManager.getLaunchIntentForPackage(it)
          }
          if (launch != null) {
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(launch)
          }
          result.success(launch != null)
        } else {
          result.notImplemented()
        }
      }
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "daily_you/memory")
      .setMethodCallHandler { call, result ->
        if (call.method == "trim") {
          flutterEngine.dartExecutor.notifyLowMemoryWarning()
          result.success(null)
        } else {
          result.notImplemented()
        }
      }
    quickEntryChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, QuickEntry.HOST_CHANNEL)
      .also { it.setMethodCallHandler { call, result ->
        when (call.method) {
          "updateNotification" -> {
            QuickEntryNotifier.update(
              this,
              call.argument<Boolean>("enabled") ?: false,
              call.argument<String>("lastLabel")
            )
            result.success(null)
          }
          "consumeOpenRequest" -> {
            result.success(pendingOpenId)
            pendingOpenId = null
          }
          "addShortcut" -> {
            QuickEntry.addShortcut(this)
            result.success(null)
          }
          // Update F: the floating button
          "updateFloating" -> {
            (call.arguments as? Map<*, *>)?.let { FloatingButton.apply(this, it) }
            result.success(null)
          }
          "canDrawOverlays" -> result.success(FloatingButton.canDrawOverlays(this))
          "requestOverlay" -> {
            try {
              startActivity(FloatingButton.overlaySettingsIntent(this))
              result.success(true)
            } catch (_: Exception) {
              result.success(false)
            }
          }
          else -> result.notImplemented()
        }
      } }
  }

  // The floating button hides while Daily You itself is showing
  override fun onResume() {
    super.onResume()
    // 3.7.0.79: the button is in its own process, so this goes through
    // the shared settings file
    FloatingButton.setHostVisible(this, true)
  }

  override fun onPause() {
    FloatingButton.setHostVisible(this, false)
    super.onPause()
  }

  override fun onNewIntent(intent: Intent) {
    super.onNewIntent(intent)
    if (takeOpenRequest(intent)) quickEntryChannel?.invokeMethod("openRequest", null)
  }

  private fun takeOpenRequest(intent: Intent?): Boolean {
    if (intent?.action != QuickEntry.ACTION_OPEN) return false
    // Reopened from recents: Android replays the old intent
    if (intent.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0) return false
    pendingOpenId = intent.getIntExtra(QuickEntry.EXTRA_OPEN_ID, -1)
    intent.action = Intent.ACTION_MAIN
    return true
  }

  override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
    super.onActivityResult(requestCode, resultCode, data)
  }

  companion object {
    /** Syncthing-Fork first, then the original Syncthing app */
    val SYNCTHING_PACKAGES = listOf(
      "com.github.catfriend1.syncthingandroid",
      "com.github.catfriend1.syncthingfork",
      "com.nutomic.syncthingandroid",
    )
  }
}
