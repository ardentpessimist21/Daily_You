// Copyright (C) 2026 Demizo and contributors
// SPDX-License-Identifier: GPL-3.0-only
// Additional terms under GPLv3 section 7 apply; see ADDITIONAL_TERMS.md.

package com.demizo.daily_you

import android.animation.ValueAnimator
import android.annotation.SuppressLint
import android.app.NotificationManager
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.ServiceInfo
import android.content.res.Configuration
import android.graphics.Color
import android.graphics.Outline
import android.graphics.PixelFormat
import android.graphics.Rect
import android.graphics.drawable.GradientDrawable
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewConfiguration
import android.view.ViewOutlineProvider
import android.view.ViewTreeObserver
import android.view.WindowManager
import android.view.animation.DecelerateInterpolator
import android.widget.FrameLayout
import android.widget.ImageView
import android.widget.TextView
import androidx.core.app.ServiceCompat
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import kotlin.math.abs
import kotlin.math.hypot

/**
 * Update F: the floating button. The Daily You app icon, tucked half
 * off-screen at the left or right edge, over other apps. Tap it for the
 * quick-entry sheet; drag it anywhere and it tucks into the nearest edge;
 * drop it on ✕ to hide it until the "Bring back after" choice.
 *
 * It hides inside Daily You, while the sheet is open, and (by default)
 * during Do Not Disturb. A red dot appears at the badge's random times, with a
 * small wiggle (Nudge); tapping the button clears it.
 *
 * Android only keeps it alive with a notification, so it runs as a foreground
 * service showing the pinned quick-entry notification.
 *
 * 3.7.0.79: it runs in its own small process (":float"). Before, it kept the
 * whole app (journal, pictures) in memory for as long as the button was on;
 * now Android can free the app as usual and only this stays. Whether Daily
 * You or the quick-entry window is showing comes from [FloatingButton]'s
 * shared settings, and the other processes send [FloatingButton.ACTION_REFRESH].
 */
class FloatingButtonService : Service() {

    companion object {
        @SuppressLint("StaticFieldLeak")
        @Volatile
        var instance: FloatingButtonService? = null
            private set

        private const val BUTTON_DP = 52
    }

    private val handler = Handler(Looper.getMainLooper())
    private lateinit var windowManager: WindowManager

    private var root: FrameLayout? = null
    private var icon: ImageView? = null
    private var dot: View? = null
    private var params: WindowManager.LayoutParams? = null
    private var attached = false

    private var target: FrameLayout? = null
    private var targetAttached = false

    private var dndOn = false

    /** The pie while the button is held (Update 68). */
    private var pie: FloatingPie? = null
    private var snapAnimator: ValueAnimator? = null

    // 3.7.0.85: the invisible grab room reaching in past the half that shows
    // (Settings › Quick entry › Touch area), and where the icon sits in it
    private var extra = 0
    private var imageLeft = 0
    private var touching = false

    // 3.7.0.85: Move above keyboard. A thin invisible window that learns the
    // keyboard's height; the button slides up out of its way
    private var keyboardWatcher: View? = null
    private var keyboardHeight = 0
    private var liftAnimator: ValueAnimator? = null

    private val nudgeCheck = Runnable { checkNudges() }
    private val hideTimer = Runnable {
        if (FloatingButton.endTimedHideIfDue(this)) refresh() else scheduleHideTimer()
    }

    private val events = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_USER_PRESENT -> {
                    FloatingButton.onUnlocked(this@FloatingButtonService)
                    FloatingButton.endTimedHideIfDue(this@FloatingButtonService)
                    checkNudges()
                    refresh()
                }
                Intent.ACTION_SCREEN_ON -> {
                    FloatingButton.endTimedHideIfDue(this@FloatingButtonService)
                    checkNudges()
                }
                NotificationManager.ACTION_INTERRUPTION_FILTER_CHANGED -> {
                    readDnd()
                    refresh()
                }
            }
        }
    }

    /** From the app and the quick-entry window, in their own processes. */
    private val pokes = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            if (intent.action == FloatingButton.ACTION_REFRESH) refresh()
        }
    }

    // Lifecycle

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        instance = this
        windowManager = getSystemService(WindowManager::class.java)
        goForeground()
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_USER_PRESENT)
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(NotificationManager.ACTION_INTERRUPTION_FILTER_CHANGED)
        }
        ContextCompat.registerReceiver(this, events, filter, ContextCompat.RECEIVER_EXPORTED)
        ContextCompat.registerReceiver(
            this, pokes, IntentFilter(FloatingButton.ACTION_REFRESH),
            ContextCompat.RECEIVER_NOT_EXPORTED
        )
        readDnd()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        goForeground()
        if (!FloatingButton.isEnabled(this) || !FloatingButton.canDrawOverlays(this)) {
            stopSelf()
            return START_NOT_STICKY
        }
        checkNudges()
        refresh()
        return START_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        try {
            unregisterReceiver(events)
        } catch (_: Exception) {
        }
        try {
            unregisterReceiver(pokes)
        } catch (_: Exception) {
        }
        removeTarget()
        removeButton()
        if (instance === this) instance = null
        // The notification stays only if it's switched on by itself
        ServiceCompat.stopForeground(
            this,
            if (QuickEntryNotifier.isEnabled(this)) ServiceCompat.STOP_FOREGROUND_DETACH
            else ServiceCompat.STOP_FOREGROUND_REMOVE
        )
        super.onDestroy()
    }

    override fun onConfigurationChanged(newConfig: Configuration) {
        super.onConfigurationChanged(newConfig)
        // Rotated: tuck back into the same edge at the same height
        handler.post { placeAtSavedPosition() }
    }

    private fun goForeground() {
        val notification = QuickEntryNotifier.build(this)
        val type = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE
        } else {
            0
        }
        try {
            ServiceCompat.startForeground(this, QuickEntryNotifier.NOTIFICATION_ID, notification, type)
        } catch (_: Exception) {
            stopSelf()
        }
    }

    // Showing and hiding

    private fun readDnd() {
        val manager = getSystemService(NotificationManager::class.java)
        dndOn = manager != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
            manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_ALL &&
            manager.currentInterruptionFilter != NotificationManager.INTERRUPTION_FILTER_UNKNOWN
    }

    private fun shouldShow(): Boolean {
        if (!FloatingButton.isEnabled(this)) return false
        if (FloatingButton.isUserHidden(this)) return false
        if (dndOn && FloatingButton.hideDuringDnd(this)) return false
        if (FloatingButton.hostVisible(this) || FloatingButton.sheetOpen(this)) return false
        return true
    }

    /** Puts the button up or takes it down, and updates its look. */
    fun refresh() {
        if (!FloatingButton.canDrawOverlays(this)) {
            removeButton()
            return
        }
        if (shouldShow()) {
            val fresh = !attached
            addButton()
            // Settings may have changed the touch area
            if (!fresh && !touching && snapAnimator?.isRunning != true) placeAtSavedPosition()
            root?.alpha = FloatingButton.opacity(this)
            updateDot()
            updateKeyboardWatcher()
        } else {
            removeButton()
        }
        scheduleHideTimer()
        scheduleNudgeCheck()
    }

    private fun dp(value: Int): Int = TypedValue.applyDimension(
        TypedValue.COMPLEX_UNIT_DIP, value.toFloat(), resources.displayMetrics
    ).toInt()

    private fun overlayType(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }

    private fun screenWidth(): Int = resources.displayMetrics.widthPixels
    private fun screenHeight(): Int = resources.displayMetrics.heightPixels

    /** The whole display's height, keyboard maths are from its bottom edge. */
    private fun displayHeight(): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            windowManager.currentWindowMetrics.bounds.height()
        } else {
            screenHeight()
        }

    @SuppressLint("ClickableViewAccessibility")
    private fun addButton() {
        if (attached) return
        val size = dp(BUTTON_DP)
        val frame = FrameLayout(this)
        val image = ImageView(this).apply {
            setImageDrawable(packageManager.getApplicationIcon(packageName))
            scaleType = ImageView.ScaleType.CENTER_CROP
            outlineProvider = object : ViewOutlineProvider() {
                override fun getOutline(view: View, outline: Outline) {
                    outline.setOval(0, 0, view.width, view.height)
                }
            }
            clipToOutline = true
            elevation = dp(6).toFloat()
            contentDescription = "Quick entry"
        }
        frame.addView(image, FrameLayout.LayoutParams(size, size))
        val badge = View(this).apply {
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.parseColor("#FF5449"))
                setStroke(dp(2), Color.WHITE)
            }
            elevation = dp(8).toFloat()
            visibility = View.GONE
        }
        frame.addView(badge, FrameLayout.LayoutParams(dp(14), dp(14)))

        val layout = WindowManager.LayoutParams(
            size, size, overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.TOP or Gravity.START }

        frame.setOnTouchListener(DragListener())
        // Swipes that start on the button move it, not Back (3.7.0.85)
        frame.addOnLayoutChangeListener { _, _, _, _, _, _, _, _, _ -> updateExclusion() }

        try {
            windowManager.addView(frame, layout)
        } catch (_: Exception) {
            // Permission taken away
            return
        }
        root = frame
        icon = image
        dot = badge
        params = layout
        attached = true
        placeAtSavedPosition()
    }

    private fun removeButton() {
        snapAnimator?.cancel()
        liftAnimator?.cancel()
        removeKeyboardWatcher()
        removePie()
        if (attached) {
            try {
                windowManager.removeView(root)
            } catch (_: Exception) {
            }
        }
        attached = false
        root = null
        icon = null
        dot = null
        params = null
    }

    /** Half off-screen at the saved edge and height. */
    private fun placeAtSavedPosition() {
        val layout = params ?: return
        val right = FloatingButton.sideRight(this)
        applyTouchArea(right, tucked = true)
        layout.x = tuckedX(right)
        layout.y = liftedY(savedY())
        updateLayout()
    }

    private fun savedY(): Int {
        val usable = (screenHeight() - dp(BUTTON_DP)).coerceAtLeast(1)
        return (FloatingButton.yFraction(this) * usable).toInt()
    }

    /** Window x when tucked: the icon half off-screen, the grab room inside. */
    private fun tuckedX(right: Boolean): Int {
        val size = dp(BUTTON_DP)
        val room = dp(FloatingButton.touchExtraDp(this))
        return if (right) screenWidth() - size / 2 - room else -size / 2
    }

    /**
     * Tucked: the window is wider than the icon by the touch area's extra
     * room, on the screen side, so it can be grabbed from further in.
     * Dragging: the window hugs the icon.
     */
    private fun applyTouchArea(right: Boolean, tucked: Boolean) {
        val layout = params ?: return
        val image = icon ?: return
        val size = dp(BUTTON_DP)
        extra = if (tucked) dp(FloatingButton.touchExtraDp(this)) else 0
        layout.width = size + extra
        layout.height = size
        val lp = image.layoutParams as FrameLayout.LayoutParams
        lp.gravity = Gravity.TOP or Gravity.START
        lp.leftMargin = if (right) extra else 0
        image.layoutParams = lp
        imageLeft = lp.leftMargin
        positionDot(right)
    }

    /** Asks Android to leave swipes on the button to the button (API 29+). */
    private fun updateExclusion() {
        val frame = root ?: return
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            frame.systemGestureExclusionRects = listOf(Rect(0, 0, frame.width, frame.height))
        }
    }

    private fun updateLayout() {
        val frame = root ?: return
        val layout = params ?: return
        try {
            windowManager.updateViewLayout(frame, layout)
        } catch (_: Exception) {
        }
    }

    /** The dot sits on the half that shows. */
    private fun positionDot(right: Boolean) {
        val badge = dot ?: return
        val lp = badge.layoutParams as FrameLayout.LayoutParams
        lp.gravity = Gravity.TOP or (if (right) Gravity.START else Gravity.END)
        lp.leftMargin = if (right) imageLeft + dp(3) else 0
        lp.rightMargin = if (right) 0 else extra + dp(3)
        lp.topMargin = dp(3)
        badge.layoutParams = lp
    }

    private fun updateDot() {
        dot?.visibility = if (FloatingButton.hasDot(this)) View.VISIBLE else View.GONE
    }

    private fun wiggle() {
        val view = icon ?: return
        view.animate().cancel()
        val angles = floatArrayOf(-14f, 14f, -10f, 10f, -5f, 0f)
        var delay = 0L
        for (angle in angles) {
            handler.postDelayed({ view.animate().rotation(angle).setDuration(70).start() }, delay)
            delay += 75
        }
    }

    // Timed hide and nudges

    private fun scheduleHideTimer() {
        handler.removeCallbacks(hideTimer)
        val until = FloatingButton.hiddenUntil(this) ?: return
        val wait = (until - System.currentTimeMillis()).coerceAtLeast(1_000L)
        handler.postDelayed(hideTimer, wait)
    }

    private fun scheduleNudgeCheck() {
        handler.removeCallbacks(nudgeCheck)
        val wait = FloatingButton.millisToNextNudge(this) ?: run {
            // Nothing left today: look again just after midnight
            val cal = java.util.Calendar.getInstance()
            val minutesLeft = 24 * 60 - (cal.get(java.util.Calendar.HOUR_OF_DAY) * 60 +
                cal.get(java.util.Calendar.MINUTE))
            minutesLeft * 60_000L + 5_000L
        }
        handler.postDelayed(nudgeCheck, wait.coerceAtLeast(1_000L))
    }

    private fun checkNudges() {
        val fresh = FloatingButton.takeDueNudges(this)
        if (fresh > 0 && attached) {
            updateDot()
            if (FloatingButton.nudge(this)) wiggle()
        } else {
            updateDot()
        }
        scheduleNudgeCheck()
    }

    // Touch: tap to open, drag to move, drop on ✕ to hide

    private inner class DragListener : View.OnTouchListener {
        private val slop = ViewConfiguration.get(this@FloatingButtonService).scaledTouchSlop
        private var downRawX = 0f
        private var downRawY = 0f
        private var startX = 0
        private var startY = 0
        private var dragging = false
        private val openPie = Runnable { showPie() }

        @SuppressLint("ClickableViewAccessibility")
        override fun onTouch(view: View, event: MotionEvent): Boolean {
            val layout = params ?: return false
            when (event.actionMasked) {
                MotionEvent.ACTION_DOWN -> {
                    snapAnimator?.cancel()
                    liftAnimator?.cancel()
                    touching = true
                    downRawX = event.rawX
                    downRawY = event.rawY
                    startX = layout.x
                    startY = layout.y
                    dragging = false
                    root?.alpha = 1f
                    // Held still: the pie (Update 68)
                    handler.postDelayed(openPie, ViewConfiguration.getLongPressTimeout().toLong())
                    return true
                }
                MotionEvent.ACTION_MOVE -> {
                    pie?.let {
                        it.pointAt(event.rawX, event.rawY)
                        return true
                    }
                    val dx = event.rawX - downRawX
                    val dy = event.rawY - downRawY
                    if (!dragging && hypot(dx, dy) > slop) {
                        handler.removeCallbacks(openPie)
                        dragging = true
                        // While dragging the window hugs the icon
                        applyTouchArea(FloatingButton.sideRight(this@FloatingButtonService), tucked = false)
                        showTarget()
                    }
                    if (dragging) {
                        val size = dp(BUTTON_DP)
                        layout.x = (event.rawX - size / 2f).toInt()
                        layout.y = (event.rawY - size / 2f).toInt()
                            .coerceIn(0, (screenHeight() - size).coerceAtLeast(0))
                        updateLayout()
                        highlightTarget(overTarget(event.rawX, event.rawY))
                    }
                    return true
                }
                MotionEvent.ACTION_UP -> {
                    touching = false
                    handler.removeCallbacks(openPie)
                    pie?.let {
                        val picked = it.selected
                        removePie()
                        root?.alpha = FloatingButton.opacity(this@FloatingButtonService)
                        picked?.let { slice -> onPieSlice(slice) }
                        return true
                    }
                    if (!dragging) {
                        root?.alpha = FloatingButton.opacity(this@FloatingButtonService)
                        onTap()
                        return true
                    }
                    val drop = overTarget(event.rawX, event.rawY)
                    removeTarget()
                    if (drop) {
                        FloatingButton.hideByUser(this@FloatingButtonService)
                        refresh()
                    } else {
                        snapToEdge()
                    }
                    return true
                }
                MotionEvent.ACTION_CANCEL -> {
                    touching = false
                    handler.removeCallbacks(openPie)
                    removePie()
                    removeTarget()
                    if (dragging) snapToEdge() else placeAtSavedPosition()
                    root?.alpha = FloatingButton.opacity(this@FloatingButtonService)
                    return true
                }
            }
            return false
        }
    }

    private fun showPie() {
        if (pie != null || !attached) return
        val layout = params ?: return
        val size = dp(BUTTON_DP)
        val centerX = layout.x + imageLeft + size / 2f
        val centerY = layout.y + size / 2f
        val view = FloatingPie(this, centerX, centerY, centerX > screenWidth() / 2)
        val pieLayout = WindowManager.LayoutParams(
            WindowManager.LayoutParams.MATCH_PARENT,
            WindowManager.LayoutParams.MATCH_PARENT,
            overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.P) {
                layoutInDisplayCutoutMode =
                    WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
            }
        }
        try {
            windowManager.addView(view, pieLayout)
        } catch (_: Exception) {
            return
        }
        pie = view
        view.performHapticFeedback(android.view.HapticFeedbackConstants.LONG_PRESS)
    }

    private fun removePie() {
        val view = pie ?: return
        pie = null
        try {
            windowManager.removeView(view)
        } catch (_: Exception) {
        }
    }

    private fun onPieSlice(slice: FloatingPie.Slice) {
        FloatingButton.setDot(this, false)
        updateDot()
        try {
            when (slice) {
                FloatingPie.Slice.PHOTO -> startActivity(QuickEntry.sheetIntent(this, "photo"))
                FloatingPie.Slice.VIDEO -> startActivity(QuickEntry.sheetIntent(this, "video"))
                FloatingPie.Slice.AUDIO -> startActivity(QuickEntry.sheetIntent(this, "audio"))
                FloatingPie.Slice.APP -> startActivity(
                    Intent(this, MainActivity::class.java)
                        .setAction(Intent.ACTION_MAIN)
                        .addCategory(Intent.CATEGORY_LAUNCHER)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_RESET_TASK_IF_NEEDED)
                )
            }
        } catch (_: Exception) {
        }
    }

    private fun onTap() {
        FloatingButton.setDot(this, false)
        updateDot()
        try {
            startActivity(QuickEntry.sheetIntent(this))
        } catch (_: Exception) {
        }
    }

    private fun snapToEdge() {
        val layout = params ?: return
        val size = dp(BUTTON_DP)
        val right = layout.x + size / 2 > screenWidth() / 2
        val usable = (screenHeight() - size).coerceAtLeast(1)
        FloatingButton.savePosition(this, right, layout.y.toFloat() / usable)
        // Back to the wide grab room; the icon stays put while it widens
        applyTouchArea(right, tucked = true)
        layout.x -= imageLeft
        updateLayout()
        val from = layout.x
        val to = tuckedX(right)
        snapAnimator?.cancel()
        snapAnimator = ValueAnimator.ofInt(from, to).apply {
            duration = 220
            interpolator = DecelerateInterpolator()
            addUpdateListener {
                params?.x = it.animatedValue as Int
                updateLayout()
            }
            start()
        }
        root?.alpha = FloatingButton.opacity(this)
    }

    // Move above keyboard (3.7.0.85)

    private fun updateKeyboardWatcher() {
        if (attached && FloatingButton.aboveKeyboard(this)) {
            addKeyboardWatcher()
        } else {
            removeKeyboardWatcher()
            onKeyboard(0)
        }
    }

    private fun addKeyboardWatcher() {
        if (keyboardWatcher != null) return
        val view = View(this)
        val layout = WindowManager.LayoutParams(
            1, WindowManager.LayoutParams.MATCH_PARENT, overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE,
            PixelFormat.TRANSPARENT
        ).apply {
            gravity = Gravity.TOP or Gravity.START
            softInputMode = WindowManager.LayoutParams.SOFT_INPUT_ADJUST_RESIZE
        }
        // Android 11+: the keyboard's own insets
        ViewCompat.setOnApplyWindowInsetsListener(view) { _, insets ->
            val ime = WindowInsetsCompat.Type.ime()
            val height = if (insets.isVisible(ime)) insets.getInsets(ime).bottom else 0
            handler.post { onKeyboard(height) }
            insets
        }
        // Older phones and fallback: the window shrinks when the keyboard opens
        view.viewTreeObserver.addOnGlobalLayoutListener(ViewTreeObserver.OnGlobalLayoutListener {
            val frame = Rect()
            view.getWindowVisibleDisplayFrame(frame)
            val covered = displayHeight() - frame.bottom
            if (covered > dp(120)) onKeyboard(covered)
            else if (keyboardHeight > 0 && covered < dp(100)) onKeyboard(0)
        })
        try {
            windowManager.addView(view, layout)
            keyboardWatcher = view
        } catch (_: Exception) {
        }
    }

    private fun removeKeyboardWatcher() {
        val view = keyboardWatcher ?: return
        keyboardWatcher = null
        try {
            windowManager.removeView(view)
        } catch (_: Exception) {
        }
    }

    /** The saved height, or just above an open keyboard if that's lower. */
    private fun liftedY(y: Int): Int {
        if (keyboardHeight <= 0) return y
        val size = dp(BUTTON_DP)
        val highest = displayHeight() - keyboardHeight - size - dp(12)
        return y.coerceAtMost(highest).coerceAtLeast(0)
    }

    private fun onKeyboard(height: Int) {
        if (height == keyboardHeight) return
        keyboardHeight = height
        val layout = params ?: return
        if (touching || pie != null) return
        val to = liftedY(savedY())
        if (to == layout.y) return
        liftAnimator?.cancel()
        liftAnimator = ValueAnimator.ofInt(layout.y, to).apply {
            duration = 220
            interpolator = DecelerateInterpolator()
            addUpdateListener {
                params?.y = it.animatedValue as Int
                updateLayout()
            }
            start()
        }
    }

    // The ✕ drop target at the bottom

    private fun showTarget() {
        if (targetAttached) return
        val size = dp(64)
        val frame = FrameLayout(this)
        val circle = TextView(this).apply {
            text = "✕"
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 24f)
            gravity = Gravity.CENTER
            background = GradientDrawable().apply {
                shape = GradientDrawable.OVAL
                setColor(Color.argb(150, 0, 0, 0))
                setStroke(dp(2), Color.WHITE)
            }
        }
        frame.addView(circle, FrameLayout.LayoutParams(size, size, Gravity.CENTER_HORIZONTAL or Gravity.TOP))
        val label = TextView(this).apply {
            text = "Drop here to hide"
            setTextColor(Color.WHITE)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 13f)
            setShadowLayer(6f, 0f, 1f, Color.BLACK)
            gravity = Gravity.CENTER
        }
        frame.addView(
            label,
            FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.WRAP_CONTENT, FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.CENTER_HORIZONTAL or Gravity.BOTTOM
            )
        )
        val layout = WindowManager.LayoutParams(
            dp(180), dp(100), overlayType(),
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_NOT_TOUCHABLE or
                WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.BOTTOM or Gravity.CENTER_HORIZONTAL
            y = dp(56)
        }
        try {
            windowManager.addView(frame, layout)
            target = frame
            targetAttached = true
        } catch (_: Exception) {
        }
    }

    private fun removeTarget() {
        if (targetAttached) {
            try {
                windowManager.removeView(target)
            } catch (_: Exception) {
            }
        }
        target = null
        targetAttached = false
    }

    /** The ✕'s centre on screen. */
    private fun targetCentre(): Pair<Float, Float> {
        val x = screenWidth() / 2f
        val y = screenHeight() - dp(56) - dp(100) + dp(32).toFloat()
        return x to y
    }

    private fun overTarget(rawX: Float, rawY: Float): Boolean {
        val (cx, cy) = targetCentre()
        return hypot(rawX - cx, rawY - cy) < dp(72)
    }

    private fun highlightTarget(on: Boolean) {
        val frame = target ?: return
        val scale = if (on) 1.15f else 1f
        val circle = frame.getChildAt(0) ?: return
        if (abs(circle.scaleX - scale) > 0.01f) {
            circle.animate().scaleX(scale).scaleY(scale).setDuration(120).start()
        }
    }
}
