package nl.bw20.last_launcher

import android.Manifest
import android.app.Activity
import android.content.ContentUris
import android.content.ContentValues
import android.content.Context
import android.content.Intent
import android.content.pm.LauncherApps
import android.content.pm.PackageManager
import android.graphics.Color
import android.media.AudioManager
import android.media.RingtoneManager
import android.media.ToneGenerator
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.os.UserManager
import android.os.Environment
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import android.provider.CalendarContract
import android.provider.Settings
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.TimeZone

class MainActivity : FlutterActivity() {
    private val channel = "nl.bw20.last_launcher/apps"
    private val calendarPermissionRequestCode = 4001
    private val ringtonePickerRequestCode = 4002
    private var methodChannel: MethodChannel? = null
    private var pendingCalendarPermissionResult: MethodChannel.Result? = null
    private var pendingRingtoneResult: MethodChannel.Result? = null
    private var pendingOpenSettings = false
    private var fullscreenEnabled = false

    // ------------------------------------------------------------------
    // Lifecycle
    // ------------------------------------------------------------------

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        @Suppress("DEPRECATION")
        window.addFlags(WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.isStatusBarContrastEnforced = false
            window.isNavigationBarContrastEnforced = false
        }
        @Suppress("DEPRECATION")
        window.statusBarColor = Color.TRANSPARENT
        @Suppress("DEPRECATION")
        window.navigationBarColor = Color.TRANSPARENT
        ViewCompat.setOnApplyWindowInsetsListener(window.decorView) { v, insets ->
            if (fullscreenEnabled &&
                !isFinishing &&
                insets.isVisible(WindowInsetsCompat.Type.systemBars())
            ) {
                v.post { if (!isFinishing) applyFullscreen() }
            }
            insets
        }
    }

    override fun onResume() {
        super.onResume()
        applyFullscreen()
    }

    override fun onWindowFocusChanged(hasFocus: Boolean) {
        super.onWindowFocusChanged(hasFocus)
        if (hasFocus) applyFullscreen()
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (intent.action == Intent.ACTION_APPLICATION_PREFERENCES) {
            pendingOpenSettings = true
            methodChannel?.invokeMethod(
                "openSettings",
                null,
                object : MethodChannel.Result {
                    override fun success(result: Any?) {
                        pendingOpenSettings = false
                    }
                    override fun error(code: String, msg: String?, details: Any?) {}
                    override fun notImplemented() {}
                },
            )
        }
    }

    // ------------------------------------------------------------------
    // Flutter MethodChannel
    // ------------------------------------------------------------------

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channel)
        methodChannel?.setMethodCallHandler { call, result ->
            when (call.method) {
                "getInstalledApps" -> result.success(getInstalledApps())
                "launchApp" -> {
                    val packageName = call.argument<String>("packageName")
                    val useWorkProfile = call.argument<Boolean>("isWorkApp") ?: false
                    if (packageName != null) {
                        launchApp(packageName, useWorkProfile)
                        result.success(null)
                    } else {
                        result.error("INVALID_ARGUMENT", "packageName is required", null)
                    }
                }
                "openAppInfo" -> {
                    val packageName = call.argument<String>("packageName")
                    if (packageName != null) {
                        try {
                            openAppInfo(packageName)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error(
                                "OPEN_APP_INFO_FAILED",
                                e.message ?: "Unable to open app info",
                                null,
                            )
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "packageName is required", null)
                    }
                }
                "expandQuickSettings" -> {
                    expandQuickSettings()
                    result.success(null)
                }
                "consumePendingOpenSettings" -> {
                    val consumed = pendingOpenSettings
                    pendingOpenSettings = false
                    result.success(consumed)
                }
                "setFullscreen" -> {
                    val enabled = call.argument<Boolean>("enabled") ?: false
                    setFullscreen(enabled)
                    result.success(null)
                }
                "lockScreen" -> {
                    val locked = LockAccessibilityService.instance?.lockScreen() ?: false
                    result.success(locked)
                }
                "openAccessibilitySettings" -> {
                    if (LockAccessibilityService.instance == null) {
                        val intent = Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS)
                        startActivity(intent)
                    }
                    result.success(null)
                }
                "isAccessibilityServiceEnabled" -> {
                    result.success(LockAccessibilityService.instance != null)
                }
                "hasWorkProfile" -> {
                    val userManager = getSystemService(Context.USER_SERVICE) as UserManager?
                    val profiles = userManager?.userProfiles ?: listOf(Process.myUserHandle())
                    result.success(profiles.any { it != Process.myUserHandle() })
                }
                "isDefaultLauncher" -> result.success(isDefaultLauncher())
                "requestDefaultLauncher" -> {
                    requestDefaultLauncher()
                    result.success(null)
                }
                "isManageExternalStorageGranted" -> {
                    result.success(isManageExternalStorageGranted())
                }
                "openAllFilesAccessSettings" -> {
                    val intent = Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION).apply {
                        data = Uri.parse("package:$packageName")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    }
                    try {
                        startActivity(intent)
                    } catch (_: Exception) {}
                    result.success(null)
                }
                "readVaultFile" -> {
                    val folderPath = call.argument<String>("folderPath")
                    val fileName = call.argument<String>("fileName") ?: "Tasks.md"
                    val useRoot = call.argument<Boolean>("useRoot") ?: false
                    if (folderPath != null) {
                        try {
                            val file = if (useRoot) {
                                File(folderPath, fileName)
                            } else {
                                File(File(folderPath), "LastLauncher/$fileName")
                            }
                            if (!file.exists()) {
                                result.success("")
                                return@setMethodCallHandler
                            }
                            val content = file.bufferedReader().use { it.readText() }
                            result.success(content)
                        } catch (e: Exception) {
                            result.error("READ_FAILED", e.message ?: "Failed to read file", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "folderPath is required", null)
                    }
                }
                "writeVaultFile" -> {
                    val folderPath = call.argument<String>("folderPath")
                    val fileName = call.argument<String>("fileName") ?: "Tasks.md"
                    val content = call.argument<String>("content") ?: ""
                    val useRoot = call.argument<Boolean>("useRoot") ?: false
                    if (folderPath != null) {
                        try {
                            val file = if (useRoot) {
                                File(folderPath, fileName).also { it.parentFile?.mkdirs() }
                            } else {
                                val dir = File(folderPath, "LastLauncher")
                                if (!dir.exists()) {
                                    dir.mkdirs()
                                }
                                File(dir, fileName)
                            }
                            file.writeText(content)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("WRITE_FAILED", e.message ?: "Failed to write file", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "folderPath is required", null)
                    }
                }
                "listVaultFiles" -> {
                    val folderPath = call.argument<String>("folderPath")
                    val subPath = call.argument<String>("subPath")
                    if (folderPath != null) {
                        try {
                            val root = File(folderPath)
                            val targetDir = if (!subPath.isNullOrBlank()) {
                                File(root, subPath)
                            } else {
                                root
                            }
                            if (!targetDir.exists() || !targetDir.isDirectory) {
                                result.success(emptyList<String>())
                                return@setMethodCallHandler
                            }
                            val entries = targetDir.walkTopDown()
                                .onEnter { dir ->
                                    dir == targetDir || !dir.name.startsWith(".")
                                }
                                .filter { entry ->
                                    entry != targetDir && !entry.name.startsWith(".")
                                }
                                .map { entry ->
                                    val rel = entry.relativeTo(root).path
                                    if (entry.isDirectory) "$rel/" else rel
                                }
                                .take(500)
                                .toList()
                            result.success(entries)
                        } catch (e: Exception) {
                            result.error("LIST_FAILED", e.message ?: "Failed to list files", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "folderPath is required", null)
                    }
                }
                "playPomodoroAlert" -> {
                    val isCompletion = call.argument<Boolean>("isCompletion") ?: true
                    val soundUri = call.argument<String>("soundUri")
                    playPomodoroAlert(isCompletion, soundUri)
                    result.success(null)
                }
                "pickPomodoroSound" -> {
                    val currentUri = call.argument<String>("currentUri")
                    pendingRingtoneResult = result
                    val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
                        putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALL)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "Pomodoro Alert Sound")
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, true)
                        if (!currentUri.isNullOrBlank()) {
                            putExtra(
                                RingtoneManager.EXTRA_RINGTONE_EXISTING_URI,
                                Uri.parse(currentUri),
                            )
                        }
                    }
                    @Suppress("DEPRECATION")
                    startActivityForResult(intent, ringtonePickerRequestCode)
                }
                "hasCalendarPermission" -> {
                    result.success(hasCalendarPermission())
                }
                "requestCalendarPermission" -> {
                    if (hasCalendarPermission()) {
                        result.success(true)
                    } else {
                        pendingCalendarPermissionResult = result
                        ActivityCompat.requestPermissions(
                            this,
                            arrayOf(
                                Manifest.permission.READ_CALENDAR,
                                Manifest.permission.WRITE_CALENDAR,
                            ),
                            calendarPermissionRequestCode,
                        )
                    }
                }
                "getCalendarEvents" -> {
                    if (!hasCalendarPermission()) {
                        result.success(emptyList<Map<String, Any?>>())
                        return@setMethodCallHandler
                    }
                    val startMillis = call.argument<Number>("startMillis")?.toLong() ?: 0L
                    val endMillis = call.argument<Number>("endMillis")?.toLong() ?: 0L
                    result.success(getCalendarEvents(startMillis, endMillis))
                }
                "insertCalendarEvent" -> {
                    if (!hasCalendarPermission()) {
                        result.success(null)
                        return@setMethodCallHandler
                    }
                    val title = call.argument<String>("title") ?: ""
                    val startMillis = call.argument<Number>("startMillis")?.toLong() ?: 0L
                    val endMillis = call.argument<Number>("endMillis")?.toLong() ?: 0L
                    val allDay = call.argument<Boolean>("allDay") ?: false
                    val notes = call.argument<String>("notes")
                    val reminderMinutes = call.argument<Number>("reminderMinutes")?.toInt()
                    result.success(
                        insertCalendarEvent(
                            title = title,
                            startMillis = startMillis,
                            endMillis = endMillis,
                            allDay = allDay,
                            notes = notes,
                            reminderMinutes = reminderMinutes,
                        ),
                    )
                }
                "updateCalendarEvent" -> {
                    if (!hasCalendarPermission()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val eventId = call.argument<String>("eventId")?.toLongOrNull()
                    if (eventId == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val title = call.argument<String>("title")
                    val startMillis = call.argument<Number>("startMillis")?.toLong()
                    val endMillis = call.argument<Number>("endMillis")?.toLong()
                    val allDay = call.argument<Boolean>("allDay")
                    val notes = call.argument<String>("notes")
                    val reminderMinutes = call.argument<Number>("reminderMinutes")?.toInt()
                    result.success(
                        updateCalendarEvent(
                            eventId = eventId,
                            title = title,
                            startMillis = startMillis,
                            endMillis = endMillis,
                            allDay = allDay,
                            notes = notes,
                            reminderMinutes = reminderMinutes,
                        ),
                    )
                }
                "deleteCalendarEvent" -> {
                    if (!hasCalendarPermission()) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    val eventId = call.argument<String>("eventId")?.toLongOrNull()
                    if (eventId == null) {
                        result.success(false)
                        return@setMethodCallHandler
                    }
                    result.success(deleteCalendarEvent(eventId))
                }
                else -> result.notImplemented()
            }
        }

        if (intent?.action == Intent.ACTION_APPLICATION_PREFERENCES) {
            pendingOpenSettings = true
        }
    }

    // ------------------------------------------------------------------
    // Fullscreen
    // ------------------------------------------------------------------

    private fun setFullscreen(enabled: Boolean) {
        fullscreenEnabled = enabled
        runOnUiThread { applyFullscreen() }
    }

    private fun applyFullscreen() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            val controller = window.insetsController ?: return
            if (fullscreenEnabled) {
                controller.hide(WindowInsets.Type.systemBars())
            } else {
                controller.show(WindowInsets.Type.systemBars())
            }
        } else {
            @Suppress("DEPRECATION")
            window.decorView.systemUiVisibility = if (fullscreenEnabled) {
                View.SYSTEM_UI_FLAG_IMMERSIVE or
                    View.SYSTEM_UI_FLAG_FULLSCREEN or
                    View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
            } else {
                0
            }
        }
    }

    // ------------------------------------------------------------------
    // App listing / launching
    // ------------------------------------------------------------------

    private fun getInstalledApps(): List<Map<String, Any?>> {
        val launcherApps = getSystemService(Context.LAUNCHER_APPS_SERVICE) as LauncherApps?
        val userManager = getSystemService(Context.USER_SERVICE) as UserManager?
        val profiles = userManager?.userProfiles ?: listOf(Process.myUserHandle())
        val currentUser = Process.myUserHandle()
        val result = mutableListOf<Map<String, Any?>>()

        for (profile in profiles) {
            if (launcherApps == null) continue
            val isWork = profile != currentUser
            if (isWork && Build.VERSION.SDK_INT >= Build.VERSION_CODES.N &&
                userManager?.isQuietModeEnabled(profile) == true) continue
            val activities = launcherApps.getActivityList(null, profile)
            for (activity in activities) {
                val packageName = activity.applicationInfo.packageName
                if (packageName == this.packageName) continue
                result.add(
                    mapOf(
                        "packageName" to packageName,
                        "label" to (activity.label?.toString() ?: ""),
                        "isWorkApp" to isWork,
                    ),
                )
            }
        }
        return result
    }

    private fun launchApp(targetPackageName: String, useWorkProfile: Boolean) {
        if (useWorkProfile) {
            val launcherApps = getSystemService(Context.LAUNCHER_APPS_SERVICE) as LauncherApps?
            if (launcherApps == null) return
            val userManager = getSystemService(Context.USER_SERVICE) as UserManager?
            val profiles = userManager?.userProfiles ?: return
            for (profile in profiles) {
                if (profile == Process.myUserHandle()) continue
                val activityList = launcherApps.getActivityList(targetPackageName, profile)
                if (activityList.isNotEmpty()) {
                    launcherApps.startMainActivity(
                        activityList[0].componentName,
                        profile,
                        null,
                        null,
                    )
                    return
                }
            }
            return
        }
        val intent = packageManager.getLaunchIntentForPackage(targetPackageName)
        if (intent != null) {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            @Suppress("DEPRECATION")
            overridePendingTransition(0, 0)
            return
        }
        val launcherApps = getSystemService(Context.LAUNCHER_APPS_SERVICE) as LauncherApps?
        if (launcherApps == null) return
        val userManager = getSystemService(Context.USER_SERVICE) as UserManager?
        val profiles = userManager?.userProfiles ?: return
        for (profile in profiles) {
            if (profile == Process.myUserHandle()) continue
            val activityList = launcherApps.getActivityList(targetPackageName, profile)
            if (activityList.isNotEmpty()) {
                launcherApps.startMainActivity(
                    activityList[0].componentName,
                    profile,
                    null,
                    null,
                )
                return
            }
        }
    }

    private fun openAppInfo(targetPackageName: String) {
        val intent = Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.fromParts("package", targetPackageName, null)
            addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        }
        startActivity(intent)
    }

    // ------------------------------------------------------------------
    // Default-launcher role
    // ------------------------------------------------------------------

    private fun isDefaultLauncher(): Boolean {
        val intent = Intent(Intent.ACTION_MAIN).apply {
            addCategory(Intent.CATEGORY_HOME)
        }
        val resolved = packageManager.resolveActivity(intent, 0) ?: return false
        return resolved.activityInfo.packageName == packageName
    }

    private fun requestDefaultLauncher() {
        val intent = Intent(Settings.ACTION_HOME_SETTINGS)
            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            startActivity(intent)
        } catch (_: Exception) {}
    }

    // ------------------------------------------------------------------
    // All files access (traditional storage permission)
    // ------------------------------------------------------------------

    private fun isManageExternalStorageGranted(): Boolean {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            Environment.isExternalStorageManager()
        } else {
            true
        }
    }

    // ------------------------------------------------------------------
    // Quick settings (notification panel)
    // ------------------------------------------------------------------

    @Suppress("WrongConstant")
    private fun expandQuickSettings() {
        val statusBarService = getSystemService("statusbar") ?: return
        val clazz = statusBarService.javaClass
        try {
            clazz.getMethod("expandNotificationsPanel").invoke(statusBarService)
        } catch (_: Exception) {
        }
    }

    // ------------------------------------------------------------------
    // Pomodoro alerts (vibration + sound)
    // ------------------------------------------------------------------

    private fun playPomodoroAlert(isCompletion: Boolean, soundUri: String?) {
        try {
            val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                val manager =
                    getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as VibratorManager?
                manager?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                getSystemService(Context.VIBRATOR_SERVICE) as Vibrator?
            }
            if (vibrator != null && vibrator.hasVibrator()) {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    val effect = if (isCompletion) {
                        VibrationEffect.createWaveform(longArrayOf(0, 250, 120, 250), -1)
                    } else {
                        VibrationEffect.createOneShot(120, VibrationEffect.DEFAULT_AMPLITUDE)
                    }
                    vibrator.vibrate(effect)
                } else {
                    @Suppress("DEPRECATION")
                    vibrator.vibrate(if (isCompletion) 350L else 120L)
                }
            }
        } catch (_: Exception) {}

        try {
            if (isCompletion) {
                if (soundUri == "silent") return
                val uri = if (!soundUri.isNullOrBlank()) {
                    Uri.parse(soundUri)
                } else {
                    RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                        ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                }
                if (uri != null) {
                    RingtoneManager.getRingtone(applicationContext, uri)?.play()
                }
            } else {
                val tone = ToneGenerator(AudioManager.STREAM_NOTIFICATION, 80)
                tone.startTone(ToneGenerator.TONE_PROP_BEEP, 140)
            }
        } catch (_: Exception) {}
    }

    @Suppress("DEPRECATION")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == ringtonePickerRequestCode) {
            if (resultCode == Activity.RESULT_OK) {
                val uri: Uri? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    data?.getParcelableExtra(
                        RingtoneManager.EXTRA_RINGTONE_PICKED_URI,
                        Uri::class.java,
                    )
                } else {
                    data?.getParcelableExtra(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
                }
                pendingRingtoneResult?.success(uri?.toString() ?: "silent")
            } else {
                pendingRingtoneResult?.success(null)
            }
            pendingRingtoneResult = null
        }
    }

    // ------------------------------------------------------------------
    // System Calendar (CalendarContract)
    // ------------------------------------------------------------------

    private fun hasCalendarPermission(): Boolean {
        return ContextCompat.checkSelfPermission(this, Manifest.permission.READ_CALENDAR) ==
            PackageManager.PERMISSION_GRANTED &&
            ContextCompat.checkSelfPermission(this, Manifest.permission.WRITE_CALENDAR) ==
            PackageManager.PERMISSION_GRANTED
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == calendarPermissionRequestCode) {
            val granted = grantResults.isNotEmpty() &&
                grantResults.all { it == PackageManager.PERMISSION_GRANTED }
            pendingCalendarPermissionResult?.success(granted)
            pendingCalendarPermissionResult = null
        }
    }

    private fun findPrimaryWritableCalendarId(): Long? {
        val projection = arrayOf(
            CalendarContract.Calendars._ID,
            CalendarContract.Calendars.IS_PRIMARY,
            CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL,
        )
        // Prefer visible, synced, primary writable calendars (Samsung/Google).
        contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            projection,
            "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ? AND " +
                "${CalendarContract.Calendars.VISIBLE} = 1 AND " +
                "${CalendarContract.Calendars.SYNC_EVENTS} = 1",
            arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString()),
            "${CalendarContract.Calendars.IS_PRIMARY} DESC",
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                return cursor.getLong(0)
            }
        }
        // Fallback: any visible writable calendar.
        contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            projection,
            "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ? AND " +
                "${CalendarContract.Calendars.VISIBLE} = 1",
            arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString()),
            "${CalendarContract.Calendars.IS_PRIMARY} DESC",
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                return cursor.getLong(0)
            }
        }
        // Final fallback: any writable calendar.
        contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            projection,
            "${CalendarContract.Calendars.CALENDAR_ACCESS_LEVEL} >= ?",
            arrayOf(CalendarContract.Calendars.CAL_ACCESS_CONTRIBUTOR.toString()),
            "${CalendarContract.Calendars.IS_PRIMARY} DESC",
        )?.use { cursor ->
            if (cursor.moveToFirst()) {
                return cursor.getLong(0)
            }
        }
        return null
    }

    private fun getCalendarEvents(startMillis: Long, endMillis: Long): List<Map<String, Any?>> {
        val events = mutableListOf<Map<String, Any?>>()
        val builder = CalendarContract.Instances.CONTENT_URI.buildUpon()
        ContentUris.appendId(builder, startMillis)
        ContentUris.appendId(builder, endMillis)
        val projection = arrayOf(
            CalendarContract.Instances.EVENT_ID,
            CalendarContract.Instances.TITLE,
            CalendarContract.Instances.BEGIN,
            CalendarContract.Instances.END,
            CalendarContract.Instances.ALL_DAY,
            CalendarContract.Instances.DESCRIPTION,
        )
        try {
            contentResolver.query(
                builder.build(),
                projection,
                "${CalendarContract.Instances.VISIBLE} = 1",
                null,
                "${CalendarContract.Instances.BEGIN} ASC",
            )?.use { cursor ->
                while (cursor.moveToNext()) {
                    val eventId = cursor.getLong(0)
                    val title = cursor.getString(1) ?: ""
                    val begin = cursor.getLong(2)
                    val end = cursor.getLong(3)
                    val allDay = cursor.getInt(4) == 1
                    val description = cursor.getString(5)
                    val reminderMinutes = getFirstReminderMinutes(eventId)
                    events.add(
                        mapOf(
                            "id" to eventId.toString(),
                            "title" to title,
                            "startMillis" to begin,
                            "endMillis" to end,
                            "allDay" to allDay,
                            "notes" to description,
                            "reminderMinutes" to reminderMinutes,
                        ),
                    )
                }
            }
        } catch (_: Exception) {}
        return events
    }

    private fun getFirstReminderMinutes(eventId: Long): Int? {
        try {
            contentResolver.query(
                CalendarContract.Reminders.CONTENT_URI,
                arrayOf(CalendarContract.Reminders.MINUTES),
                "${CalendarContract.Reminders.EVENT_ID} = ?",
                arrayOf(eventId.toString()),
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    return cursor.getInt(0)
                }
            }
        } catch (_: Exception) {}
        return null
    }

    private fun insertCalendarEvent(
        title: String,
        startMillis: Long,
        endMillis: Long,
        allDay: Boolean,
        notes: String?,
        reminderMinutes: Int?,
    ): String? {
        val calendarId = findPrimaryWritableCalendarId() ?: return null
        val values = ContentValues().apply {
            put(CalendarContract.Events.CALENDAR_ID, calendarId)
            put(CalendarContract.Events.TITLE, title)
            put(CalendarContract.Events.DTSTART, startMillis)
            put(CalendarContract.Events.DTEND, endMillis)
            put(CalendarContract.Events.ALL_DAY, if (allDay) 1 else 0)
            put(
                CalendarContract.Events.EVENT_TIMEZONE,
                if (allDay) "UTC" else TimeZone.getDefault().id,
            )
            if (!notes.isNullOrBlank()) {
                put(CalendarContract.Events.DESCRIPTION, notes)
            }
            put(CalendarContract.Events.HAS_ALARM, if (reminderMinutes != null) 1 else 0)
        }
        return try {
            val uri = contentResolver.insert(CalendarContract.Events.CONTENT_URI, values)
            val eventId = uri?.lastPathSegment?.toLongOrNull() ?: return null
            if (reminderMinutes != null) {
                insertReminder(eventId, reminderMinutes)
            }
            eventId.toString()
        } catch (_: Exception) {
            null
        }
    }

    private fun insertReminder(eventId: Long, minutes: Int) {
        val values = ContentValues().apply {
            put(CalendarContract.Reminders.EVENT_ID, eventId)
            put(CalendarContract.Reminders.MINUTES, minutes)
            put(
                CalendarContract.Reminders.METHOD,
                CalendarContract.Reminders.METHOD_ALERT,
            )
        }
        try {
            contentResolver.insert(CalendarContract.Reminders.CONTENT_URI, values)
        } catch (_: Exception) {}
    }

    private fun updateCalendarEvent(
        eventId: Long,
        title: String?,
        startMillis: Long?,
        endMillis: Long?,
        allDay: Boolean?,
        notes: String?,
        reminderMinutes: Int?,
    ): Boolean {
        val values = ContentValues()
        if (!title.isNullOrBlank()) values.put(CalendarContract.Events.TITLE, title)
        if (startMillis != null) values.put(CalendarContract.Events.DTSTART, startMillis)
        if (endMillis != null) values.put(CalendarContract.Events.DTEND, endMillis)
        if (allDay != null) {
            values.put(CalendarContract.Events.ALL_DAY, if (allDay) 1 else 0)
            values.put(
                CalendarContract.Events.EVENT_TIMEZONE,
                if (allDay) "UTC" else TimeZone.getDefault().id,
            )
        }
        if (notes != null) values.put(CalendarContract.Events.DESCRIPTION, notes)
        if (reminderMinutes != null) values.put(CalendarContract.Events.HAS_ALARM, 1)

        return try {
            val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, eventId)
            val updated = if (values.size() > 0) {
                contentResolver.update(uri, values, null, null) > 0
            } else {
                true
            }
            if (reminderMinutes != null) {
                contentResolver.delete(
                    CalendarContract.Reminders.CONTENT_URI,
                    "${CalendarContract.Reminders.EVENT_ID} = ?",
                    arrayOf(eventId.toString()),
                )
                insertReminder(eventId, reminderMinutes)
            }
            updated
        } catch (_: Exception) {
            false
        }
    }

    private fun deleteCalendarEvent(eventId: Long): Boolean {
        return try {
            val uri = ContentUris.withAppendedId(CalendarContract.Events.CONTENT_URI, eventId)
            contentResolver.delete(uri, null, null) > 0
        } catch (_: Exception) {
            false
        }
    }
}
