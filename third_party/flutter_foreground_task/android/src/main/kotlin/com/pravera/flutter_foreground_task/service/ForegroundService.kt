package com.pravera.flutter_foreground_task.service

import android.annotation.SuppressLint
import android.app.*
import android.content.*
import android.content.pm.PackageManager
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Color
import android.graphics.Paint
import android.graphics.RectF
import android.net.wifi.WifiManager
import android.os.*
import android.text.Spannable
import android.text.SpannableString
import android.text.style.ForegroundColorSpan
import android.util.Log
import android.view.View
import android.widget.RemoteViews
import androidx.annotation.RequiresApi
import androidx.core.app.NotificationCompat
import androidx.core.content.ContextCompat
import com.pravera.flutter_foreground_task.FlutterForegroundTaskLifecycleListener
import com.pravera.flutter_foreground_task.RequestCode
import com.pravera.flutter_foreground_task.models.*
import com.pravera.flutter_foreground_task.utils.*
import com.pravera.flutter_foreground_task.PreferencesKey as PrefsKey
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.asStateFlow
import kotlinx.coroutines.flow.update

/**
 * A service class for implementing foreground service.
 *
 * @author Dev-hwang
 * @version 1.0
 */
class ForegroundService : Service() {
    companion object {
        private val TAG = ForegroundService::class.java.simpleName

        private val COLOR_TRACK = 0xFF312F2B.toInt()
        private val COLOR_PAPER = 0xFFF3F0EA.toInt()
        private val COLOR_MUTED = 0xFFA29C93.toInt()
        private val COLOR_INK = 0xFF121211.toInt()
        private val COLOR_FOCUS = 0xFFFF9E8D.toInt()
        private val COLOR_BREAK = 0xFF3BDB9A.toInt()
        private const val RING_SIZE_DP = 108f
        private const val RING_STROKE_DP = 7.5f

        private const val ACTION_NOTIFICATION_PRESSED = "onNotificationPressed"
        private const val ACTION_NOTIFICATION_DISMISSED = "onNotificationDismissed"
        private const val ACTION_NOTIFICATION_BUTTON_PRESSED = "onNotificationButtonPressed"
        private const val ACTION_RECEIVE_DATA = "onReceiveData"
        private const val INTENT_DATA_NAME = "intentData"

        private val _isRunningServiceState = MutableStateFlow(false)
        val isRunningServiceState = _isRunningServiceState.asStateFlow()

        private var task: ForegroundTask? = null
        private var taskLifecycleListeners = ForegroundTaskLifecycleListeners()

        fun addTaskLifecycleListener(listener: FlutterForegroundTaskLifecycleListener) {
            taskLifecycleListeners.addListener(listener)
        }

        fun removeTaskLifecycleListener(listener: FlutterForegroundTaskLifecycleListener) {
            taskLifecycleListeners.removeListener(listener)
        }

        fun handleNotificationContentIntent(intent: Intent?) {
            if (intent == null) return

            try {
                // Check if the given intent is a LaunchIntent.
                val isLaunchIntent = (intent.action == Intent.ACTION_MAIN) &&
                        (intent.categories?.contains(Intent.CATEGORY_LAUNCHER) == true)
                if (!isLaunchIntent) return

                val data = intent.getStringExtra(INTENT_DATA_NAME)
                if (data == ACTION_NOTIFICATION_PRESSED) {
                    task?.invokeMethod(data, null)
                }
            } catch (e: Exception) {
                Log.e(TAG, e.message, e)
            }
        }

        fun sendData(data: Any?) {
            if (isRunningServiceState.value) {
                task?.invokeMethod(ACTION_RECEIVE_DATA, data)
            }
        }
    }

    private lateinit var foregroundServiceStatus: ForegroundServiceStatus
    private lateinit var foregroundServiceTypes: ForegroundServiceTypes
    private lateinit var foregroundTaskOptions: ForegroundTaskOptions
    private lateinit var foregroundTaskData: ForegroundTaskData
    private lateinit var notificationOptions: NotificationOptions
    private lateinit var notificationContent: NotificationContent
    private var prevForegroundTaskOptions: ForegroundTaskOptions? = null
    private var prevForegroundTaskData: ForegroundTaskData? = null
    private var prevNotificationOptions: NotificationOptions? = null
    private var prevNotificationContent: NotificationContent? = null

    // Mero Focus patch: the channel labels last pushed to the system, so an
    // update only rewrites the channel when the language actually changed.
    private var appliedChannelName: String? = null
    private var appliedChannelDescription: String? = null

    private var wakeLock: PowerManager.WakeLock? = null
    private var wifiLock: WifiManager.WifiLock? = null

    private var isTimeout: Boolean = false

    // A broadcast receiver that handles intents that occur in the foreground service.
    private var broadcastReceiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context?, intent: Intent?) {
            if (intent == null) return

            try {
                // This intent has not sent from the current package.
                val iPackageName = intent.`package`
                val cPackageName = packageName
                if (iPackageName != cPackageName) {
                    Log.d(TAG, "This intent has not sent from the current package. ($iPackageName != $cPackageName)")
                    return
                }

                val action = intent.action ?: return
                val data = intent.getStringExtra(INTENT_DATA_NAME)
                task?.invokeMethod(action, data)
            } catch (e: Exception) {
                Log.e(TAG, e.message, e)
            }
        }
    }

    override fun onCreate() {
        super.onCreate()
        registerBroadcastReceiver()
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        isTimeout = false
        loadDataFromPreferences()

        val prefs = getSharedPreferences(PrefsKey.FOREGROUND_TASK_OPTIONS_PREFS, Context.MODE_PRIVATE)
        if (prefs.contains(PrefsKey.STOP_WITH_TASK) && prefs.getBoolean(PrefsKey.STOP_WITH_TASK, false)) {
            (application as? Application)?.let {
                TrackVisibilityUtils.install(it) {
                    stopForegroundService()
                }
            }
        }

        var action = foregroundServiceStatus.action
        val isSetStopWithTaskFlag = ForegroundServiceUtils.isSetStopWithTaskFlag(this)

        if (action == ForegroundServiceAction.API_STOP) {
            stopForegroundService()
            return START_NOT_STICKY
        }

        try {
            if (intent == null) {
                ForegroundServiceStatus.setData(this, ForegroundServiceAction.RESTART)
                foregroundServiceStatus = ForegroundServiceStatus.getData(this)
                action = foregroundServiceStatus.action
            }

            when (action) {
                ForegroundServiceAction.API_START,
                ForegroundServiceAction.API_RESTART -> {
                    startForegroundService()
                    createForegroundTask()
                }
                ForegroundServiceAction.API_UPDATE -> {
                    updateNotification()
                    val prevCallbackHandle = prevForegroundTaskData?.callbackHandle
                    val currCallbackHandle = foregroundTaskData.callbackHandle
                    if (prevCallbackHandle != currCallbackHandle) {
                        createForegroundTask()
                    } else {
                        val prevEventAction = prevForegroundTaskOptions?.eventAction
                        val currEventAction = foregroundTaskOptions.eventAction
                        if (prevEventAction != currEventAction) {
                            updateForegroundTask()
                        }
                    }
                }
                ForegroundServiceAction.REBOOT,
                ForegroundServiceAction.RESTART -> {
                    startForegroundService()
                    createForegroundTask()
                    Log.d(TAG, "The service has been restarted by Android OS.")
                }
            }
        } catch (e: Exception) {
            Log.e(TAG, e.message, e)
            stopForegroundService()
        }

        return if (isSetStopWithTaskFlag) {
            START_NOT_STICKY
        } else {
            START_STICKY
        }
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        super.onDestroy()
        val isTimeout = this.isTimeout
        destroyForegroundTask(isTimeout)
        stopForegroundService()
        unregisterBroadcastReceiver()

        var isCorrectlyStopped = false
        if (::foregroundServiceStatus.isInitialized) {
            isCorrectlyStopped = foregroundServiceStatus.isCorrectlyStopped()
        }

        // Safely handle auto-restart by checking if options are initialized.
        if (::foregroundTaskOptions.isInitialized) {
            val allowAutoRestart = foregroundTaskOptions.allowAutoRestart
            if (allowAutoRestart && !isCorrectlyStopped && !ForegroundServiceUtils.isSetStopWithTaskFlag(this)) {
                Log.e(TAG, "The service will be restarted after 5 seconds because it wasn't properly stopped.")
                RestartReceiver.setRestartAlarm(this, 5000)
            }
        }
    }

    override fun onTaskRemoved(rootIntent: Intent?) {
        super.onTaskRemoved(rootIntent)
        if (ForegroundServiceUtils.isSetStopWithTaskFlag(this)) {
            stopSelf()
        } else {
            RestartReceiver.setRestartAlarm(this, 1000)
        }
    }

    override fun onTimeout(startId: Int) {
        super.onTimeout(startId)
        isTimeout = true
        stopForegroundService()
        Log.e(TAG, "The service(id: $startId) timed out and was terminated by the system.")
    }

    @RequiresApi(Build.VERSION_CODES.VANILLA_ICE_CREAM)
    override fun onTimeout(startId: Int, fgsType: Int) {
        super.onTimeout(startId, fgsType)
        isTimeout = true
        stopForegroundService()
        Log.e(TAG, "The service(id: $startId) timed out and was terminated by the system.")
    }

    private fun loadDataFromPreferences() {
        foregroundServiceStatus = ForegroundServiceStatus.getData(applicationContext)
        foregroundServiceTypes = ForegroundServiceTypes.getData(applicationContext)
        if (::foregroundTaskOptions.isInitialized) { prevForegroundTaskOptions = foregroundTaskOptions }
        foregroundTaskOptions = ForegroundTaskOptions.getData(applicationContext)
        if (::foregroundTaskData.isInitialized) { prevForegroundTaskData = foregroundTaskData }
        foregroundTaskData = ForegroundTaskData.getData(applicationContext)
        if (::notificationOptions.isInitialized) { prevNotificationOptions = notificationOptions }
        notificationOptions = NotificationOptions.getData(applicationContext)
        if (::notificationContent.isInitialized) { prevNotificationContent = notificationContent }
        notificationContent = NotificationContent.getData(applicationContext)
    }

    private fun registerBroadcastReceiver() {
        val intentFilter = IntentFilter().apply {
            addAction(ACTION_NOTIFICATION_BUTTON_PRESSED)
            addAction(ACTION_NOTIFICATION_PRESSED)
            addAction(ACTION_NOTIFICATION_DISMISSED)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            registerReceiver(broadcastReceiver, intentFilter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(broadcastReceiver, intentFilter)
        }
    }

    private fun unregisterBroadcastReceiver() {
        unregisterReceiver(broadcastReceiver)
    }

    @SuppressLint("WrongConstant", "SuspiciousIndentation")
    private fun startForegroundService() {
        RestartReceiver.cancelRestartAlarm(this)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel()
        }

        val serviceId = notificationOptions.serviceId
        val notification = createNotification()
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            startForeground(serviceId, notification, foregroundServiceTypes.value)
        } else {
            startForeground(serviceId, notification)
        }

        releaseLockMode()
        acquireLockMode()

        _isRunningServiceState.update { true }
    }

    private fun stopForegroundService() {
        RestartReceiver.cancelRestartAlarm(this)

        releaseLockMode()
        stopForeground(true)
        stopSelf()

        _isRunningServiceState.update { false }
    }

    @RequiresApi(Build.VERSION_CODES.O)
    private fun createNotificationChannel() {
        val channelId = notificationOptions.channelId
        val channelName = notificationOptions.channelName
        val channelDesc = notificationOptions.channelDescription
        val channelImportance = notificationOptions.channelImportance

        val nm = getSystemService(NotificationManager::class.java)
        // Mero Focus patch: create the channel even when it exists. The system
        // keeps the user's own settings (importance, sound) but replaces the
        // name and description, which is how a language switch reaches the
        // app's notification settings without a reinstall.
        val channel = NotificationChannel(channelId, channelName, channelImportance).apply {
            if (channelDesc != null) {
                description = channelDesc
            }
            enableVibration(notificationOptions.enableVibration)
            if (!notificationOptions.playSound) {
                setSound(null, null)
            }
            setShowBadge(notificationOptions.showBadge)
        }
        nm.createNotificationChannel(channel)
        appliedChannelName = channelName
        appliedChannelDescription = channelDesc
    }

    private fun createNotification(): Notification {
        // notification icon
        val icon = notificationContent.icon
        val iconResId = getIconResId(icon)
        val iconBackgroundColor = icon?.backgroundColorRgb?.let(::getRgbColor)

        // notification intent
        val contentIntent = getContentIntent()
        val deleteIntent = getDeleteIntent()

        // notification actions
        var needsRebuildButtons = false
        val prevButtons = prevNotificationContent?.buttons
        val currButtons = notificationContent.buttons
        if (prevButtons != null) {
            if (prevButtons.size != currButtons.size) {
                needsRebuildButtons = true
            } else {
                for (i in currButtons.indices) {
                    if (prevButtons[i] != currButtons[i]) {
                        needsRebuildButtons = true
                        break
                    }
                }
            }
        } else {
            needsRebuildButtons = true
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val builder = Notification.Builder(this, notificationOptions.channelId)
            builder.setOngoing(true)
            builder.setShowWhen(notificationOptions.showWhen)
            builder.setSmallIcon(iconResId)
            builder.setContentIntent(contentIntent)
            builder.setContentTitle(notificationContent.title)
            builder.setContentText(notificationContent.text)
            builder.style = Notification.BigTextStyle()
            builder.setVisibility(notificationOptions.visibility)
            builder.setOnlyAlertOnce(notificationOptions.onlyAlertOnce)
            if (iconBackgroundColor != null) {
                builder.setColor(iconBackgroundColor)
            }
            // Mero Focus patch: when the app ships `mero_timer_notification`,
            // paint the timer as a dark card with a progress ring, the live
            // time at its centre and in-layout action pills. Falls back
            // silently to the stock content and actions for every other app.
            val customContentView = buildCustomContentView()
            if (customContentView != null) {
                builder.setCustomContentView(customContentView)
                builder.setCustomBigContentView(customContentView)
            } else {
                val actions = buildNotificationActions(currButtons, needsRebuildButtons)
                for (action in actions) {
                    builder.addAction(action)
                }
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                builder.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                builder.setDeleteIntent(deleteIntent)
            }

            return builder.build()
        } else {
            val builder = NotificationCompat.Builder(this, notificationOptions.channelId)
            builder.setOngoing(true)
            builder.setShowWhen(notificationOptions.showWhen)
            builder.setSmallIcon(iconResId)
            builder.setContentIntent(contentIntent)
            builder.setContentTitle(notificationContent.title)
            builder.setContentText(notificationContent.text)
            builder.setStyle(NotificationCompat.BigTextStyle().bigText(notificationContent.text))
            builder.setVisibility(notificationOptions.visibility)
            builder.setOnlyAlertOnce(notificationOptions.onlyAlertOnce)
            if (iconBackgroundColor != null) {
                builder.color = iconBackgroundColor
            }
            if (!notificationOptions.enableVibration) {
                builder.setVibrate(longArrayOf(0L))
            }
            if (!notificationOptions.playSound) {
                builder.setSound(null)
            }
            builder.priority = notificationOptions.priority

            val actions = buildNotificationCompatActions(currButtons, needsRebuildButtons)
            for (action in actions) {
                builder.addAction(action)
            }

            return builder.build()
        }
    }

    /**
     * Mero Focus patch: builds the branded content view when the host app
     * provides the `mero_timer_notification` layout. The live time sits at
     * the centre of a progress ring whose arc and status accent follow the
     * current phase; task name, phase, round, finish time and action pills
     * are all painted inside the same dark card.
     */
    private fun buildCustomContentView(): RemoteViews? {
        val res = resources
        val data = notificationContent.data
        val fallbackLines = notificationContent.text.split("\n", limit = 2)
        val time = data["time"]?.takeIf { it.isNotBlank() } ?: notificationContent.title
        val task = data["task"].orEmpty()
        val status = data["status"]?.takeIf { it.isNotBlank() }
            ?: fallbackLines.getOrElse(0) { "" }
        val round = data["round"].orEmpty()
        val endsAt = data["endsAt"].orEmpty()
        val progress = (data["progress"]?.toIntOrNull() ?: 0).coerceIn(0, 1000)
        val isBreak = data["accent"] == "break"
        val accent = if (isBreak) COLOR_BREAK else COLOR_FOCUS

        val buttons = notificationContent.buttons
        val copy = listOf(task, status, round, endsAt).joinToString(" ") +
            buttons.joinToString(" ") { it.text }
        val isRtl = copy.any { it in '\u0600'..'\u06FF' }

        val layoutName = if (isRtl) "mero_timer_notification_rtl" else "mero_timer_notification"
        val layoutId = res.getIdentifier(layoutName, "layout", packageName)
        val rootId = res.getIdentifier("mero_timer_root", "id", packageName)
        val rowId = res.getIdentifier("mero_timer_row", "id", packageName)
        val ringId = res.getIdentifier("mero_timer_ring", "id", packageName)
        val timeId = res.getIdentifier("mero_timer_time", "id", packageName)
        val taskId = res.getIdentifier("mero_timer_task", "id", packageName)
        val dotId = res.getIdentifier("mero_timer_dot", "id", packageName)
        val statusId = res.getIdentifier("mero_timer_status", "id", packageName)
        val roundId = res.getIdentifier("mero_timer_round", "id", packageName)
        val endsAtId = res.getIdentifier("mero_timer_ends_at", "id", packageName)
        val toggleId = res.getIdentifier("mero_timer_toggle", "id", packageName)
        val stopId = res.getIdentifier("mero_timer_stop", "id", packageName)
        val viewIds = listOf(rootId, rowId, ringId, timeId, taskId, dotId, statusId, roundId, endsAtId, toggleId, stopId)
        if (layoutId == 0 || viewIds.any { it == 0 }) {
            return null
        }

        val buttonFocusBg = res.getIdentifier("mero_timer_button_focus", "drawable", packageName)
        val buttonBreakBg = res.getIdentifier("mero_timer_button_break", "drawable", packageName)
        val buttonSecondaryBg = res.getIdentifier("mero_timer_button_secondary", "drawable", packageName)
        val dotFocus = res.getIdentifier("mero_timer_dot_focus", "drawable", packageName)
        val dotBreak = res.getIdentifier("mero_timer_dot_break", "drawable", packageName)
        if (listOf(buttonFocusBg, buttonBreakBg, buttonSecondaryBg, dotFocus, dotBreak).any { it == 0 }) {
            return null
        }

        val toggleButton = if (buttons.size >= 2) buttons[0] else null
        val stopButton = buttons.lastOrNull()
        val dotRes = if (isBreak) dotBreak else dotFocus
        val toggleBgRes = if (isBreak) buttonBreakBg else buttonFocusBg
        val density = res.displayMetrics.density
        val ringBitmap = buildRingBitmap(
            sizePx = (RING_SIZE_DP * density).toInt(),
            strokePx = RING_STROKE_DP * density,
            progress = progress,
            accent = accent,
            densityDpi = res.displayMetrics.densityDpi,
        )

        return RemoteViews(packageName, layoutId).apply {
            setImageViewBitmap(ringId, ringBitmap)
            setTextViewText(timeId, time)
            setTextViewText(taskId, task)
            setViewVisibility(taskId, if (task.isBlank()) View.GONE else View.VISIBLE)
            setTextViewText(statusId, status)
            setTextViewText(roundId, if (round.isBlank()) "" else "·  $round")
            setViewVisibility(roundId, if (round.isBlank()) View.GONE else View.VISIBLE)
            setTextViewText(endsAtId, endsAt)
            setViewVisibility(endsAtId, if (endsAt.isBlank()) View.GONE else View.VISIBLE)

            setInt(
                rowId,
                "setLayoutDirection",
                if (isRtl) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR,
            )
            // The time itself stays left-to-right in both languages.
            setInt(timeId, "setLayoutDirection", View.LAYOUT_DIRECTION_LTR)
            setTextColor(timeId, COLOR_PAPER)
            setTextColor(taskId, COLOR_PAPER)
            setTextColor(statusId, accent)
            setTextColor(roundId, COLOR_MUTED)
            setTextColor(endsAtId, COLOR_MUTED)
            setInt(dotId, "setBackgroundResource", dotRes)

            if (toggleButton != null) {
                setViewVisibility(toggleId, View.VISIBLE)
                setTextViewText(toggleId, toggleButton.text)
                setTextColor(toggleId, COLOR_INK)
                setInt(toggleId, "setBackgroundResource", toggleBgRes)
                setOnClickPendingIntent(toggleId, getActionPendingIntent(1, toggleButton.id))
            } else {
                setViewVisibility(toggleId, View.GONE)
            }

            if (stopButton != null) {
                setViewVisibility(stopId, View.VISIBLE)
                setTextViewText(stopId, stopButton.text)
                setTextColor(stopId, COLOR_PAPER)
                setInt(stopId, "setBackgroundResource", buttonSecondaryBg)
                setOnClickPendingIntent(stopId, getActionPendingIntent(2, stopButton.id))
            } else {
                setViewVisibility(stopId, View.GONE)
            }
        }
    }

    private fun buildRingBitmap(
        sizePx: Int,
        strokePx: Float,
        progress: Int,
        accent: Int,
        densityDpi: Int,
    ): Bitmap {
        val bitmap = Bitmap.createBitmap(sizePx, sizePx, Bitmap.Config.ARGB_8888)
        bitmap.density = densityDpi
        val canvas = Canvas(bitmap)
        val halfStroke = strokePx / 2f
        val bounds = RectF(halfStroke, halfStroke, sizePx - halfStroke, sizePx - halfStroke)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply {
            style = Paint.Style.STROKE
            strokeWidth = strokePx
            strokeCap = Paint.Cap.ROUND
        }

        paint.color = COLOR_TRACK
        canvas.drawArc(bounds, 0f, 360f, false, paint)
        if (progress > 0) {
            paint.color = accent
            canvas.drawArc(bounds, -90f, 360f * progress / 1000f, false, paint)
        }
        return bitmap
    }

    private fun getActionPendingIntent(requestCode: Int, id: String): PendingIntent {
        val intent = Intent(ACTION_NOTIFICATION_BUTTON_PRESSED).apply {
            setPackage(packageName)
            putExtra(INTENT_DATA_NAME, id)
        }

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }
        return PendingIntent.getBroadcast(this, requestCode, intent, flags)
    }

    private fun updateNotification() {
        // Mero Focus patch: pick up a renamed channel while the service keeps
        // running, without touching the channel on every one-second tick.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
            (notificationOptions.channelName != appliedChannelName ||
                notificationOptions.channelDescription != appliedChannelDescription)) {
            createNotificationChannel()
        }

        val serviceId = notificationOptions.serviceId
        val notification = createNotification()
        val nm = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            getSystemService(NotificationManager::class.java)
        } else {
            // crash 23+
            ContextCompat.getSystemService(this, NotificationManager::class.java)
        }
        nm?.notify(serviceId, notification)
    }

    @SuppressLint("WakelockTimeout")
    private fun acquireLockMode() {
        if (foregroundTaskOptions.allowWakeLock && (wakeLock == null || wakeLock?.isHeld == false)) {
            wakeLock =
                (applicationContext.getSystemService(Context.POWER_SERVICE) as PowerManager).run {
                    newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "ForegroundService:WakeLock").apply {
                        setReferenceCounted(false)
                        acquire()
                    }
                }
        }

        if (foregroundTaskOptions.allowWifiLock && (wifiLock == null || wifiLock?.isHeld == false)) {
            wifiLock =
                (applicationContext.getSystemService(Context.WIFI_SERVICE) as WifiManager).run {
                    createWifiLock(WifiManager.WIFI_MODE_FULL_HIGH_PERF, "ForegroundService:WifiLock").apply {
                        setReferenceCounted(false)
                        acquire()
                    }
                }
        }
    }

    private fun releaseLockMode() {
        wakeLock?.let {
            if (it.isHeld) {
                it.release()
                wakeLock = null
            }
        }

        wifiLock?.let {
            if (it.isHeld) {
                it.release()
                wifiLock = null
            }
        }
    }

    private fun createForegroundTask() {
        destroyForegroundTask()

        task = ForegroundTask(
            context = this,
            serviceStatus = foregroundServiceStatus,
            taskData = foregroundTaskData,
            taskEventAction = foregroundTaskOptions.eventAction,
            taskLifecycleListener = taskLifecycleListeners
        )
    }

    private fun updateForegroundTask() {
        task?.update(taskEventAction = foregroundTaskOptions.eventAction)
    }

    private fun destroyForegroundTask(isTimeout: Boolean = false) {
        task?.destroy(isTimeout)
        task = null
    }

    private fun getIconResId(icon: NotificationIcon?): Int {
        try {
            val packageManager = applicationContext.packageManager
            val packageName = applicationContext.packageName
            val appInfo = packageManager.getApplicationInfo(packageName, PackageManager.GET_META_DATA)

            // application icon
            if (icon == null) {
                return appInfo.icon
            }

            // custom icon
            val metaData = appInfo.metaData
            if (metaData != null) {
                return metaData.getInt(icon.metaDataName)
            }

            return 0
        } catch (e: Exception) {
            Log.e(TAG, "getIconResId($icon)", e)
            return 0
        }
    }

    private fun getContentIntent(): PendingIntent {
        val packageManager = applicationContext.packageManager
        val packageName = applicationContext.packageName
        val intent = packageManager.getLaunchIntentForPackage(packageName)?.apply {
            putExtra(INTENT_DATA_NAME, ACTION_NOTIFICATION_PRESSED)

            // set initialRoute
            val initialRoute = notificationContent.initialRoute
            if (initialRoute != null) {
                putExtra("route", initialRoute)
            }
        }

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }

        return PendingIntent.getActivity(this, RequestCode.NOTIFICATION_PRESSED, intent, flags)
    }

    private fun getDeleteIntent(): PendingIntent {
        val intent = Intent(ACTION_NOTIFICATION_DISMISSED).apply {
            setPackage(packageName)
        }

        var flags = PendingIntent.FLAG_UPDATE_CURRENT
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            flags = flags or PendingIntent.FLAG_IMMUTABLE
        }

        return PendingIntent.getBroadcast(this, RequestCode.NOTIFICATION_DISMISSED, intent, flags)
    }

    private fun getRgbColor(rgb: String): Int? {
        val rgbSet = rgb.split(",")
        return if (rgbSet.size == 3) {
            Color.rgb(rgbSet[0].toInt(), rgbSet[1].toInt(), rgbSet[2].toInt())
        } else {
            null
        }
    }

    private fun getTextSpan(text: String, color: Int?): Spannable {
        return if (color != null) {
            SpannableString(text).apply {
                setSpan(ForegroundColorSpan(color), 0, length, 0)
            }
        } else {
            SpannableString(text)
        }
    }

    private fun buildNotificationActions(
        buttons: List<NotificationButton>,
        needsRebuild: Boolean = false
    ): List<Notification.Action> {
        val actions = mutableListOf<Notification.Action>()
        for (i in buttons.indices) {
            val intent = Intent(ACTION_NOTIFICATION_BUTTON_PRESSED).apply {
                setPackage(packageName)
                putExtra(INTENT_DATA_NAME, buttons[i].id)
            }
            var flags = PendingIntent.FLAG_IMMUTABLE
            if (needsRebuild) {
                flags = flags or PendingIntent.FLAG_CANCEL_CURRENT
            }
            val textColor = buttons[i].textColorRgb?.let(::getRgbColor)
            val text = getTextSpan(buttons[i].text, textColor)
            val pendingIntent =
                PendingIntent.getBroadcast(this, i + 1, intent, flags)
            val action = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                Notification.Action.Builder(null, text, pendingIntent).build()
            } else {
                Notification.Action.Builder(0, text, pendingIntent).build()
            }
            actions.add(action)
        }

        return actions
    }

    private fun buildNotificationCompatActions(
        buttons: List<NotificationButton>,
        needsRebuild: Boolean = false
    ): List<NotificationCompat.Action> {
        val actions = mutableListOf<NotificationCompat.Action>()
        for (i in buttons.indices) {
            val intent = Intent(ACTION_NOTIFICATION_BUTTON_PRESSED).apply {
                setPackage(packageName)
                putExtra(INTENT_DATA_NAME, buttons[i].id)
            }
            var flags = PendingIntent.FLAG_IMMUTABLE
            if (needsRebuild) {
                flags = flags or PendingIntent.FLAG_CANCEL_CURRENT
            }
            val textColor = buttons[i].textColorRgb?.let(::getRgbColor)
            val text = getTextSpan(buttons[i].text, textColor)
            val pendingIntent =
                PendingIntent.getBroadcast(this, i + 1, intent, flags)
            val action = NotificationCompat.Action.Builder(0, text, pendingIntent).build()
            actions.add(action)
        }

        return actions
    }
}