package nl.bw20.last_launcher

import android.app.Activity
import android.content.Context
import android.content.Intent
import android.content.pm.LauncherApps
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.os.Process
import android.os.UserManager
import android.os.Environment
import android.provider.Settings
import android.view.View
import android.view.WindowInsets
import android.view.WindowManager
import androidx.core.view.ViewCompat
import androidx.core.view.WindowInsetsCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity : FlutterActivity() {
    private val channel = "nl.bw20.last_launcher/apps"
    private var methodChannel: MethodChannel? = null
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
                    if (folderPath != null) {
                        try {
                            val file = File(File(folderPath), "LastLauncher/$fileName")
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
                    if (folderPath != null) {
                        try {
                            val dir = File(folderPath, "LastLauncher")
                            if (!dir.exists()) {
                                dir.mkdirs()
                            }
                            val file = File(dir, fileName)
                            file.writeText(content)
                            result.success(null)
                        } catch (e: Exception) {
                            result.error("WRITE_FAILED", e.message ?: "Failed to write file", null)
                        }
                    } else {
                        result.error("INVALID_ARGUMENT", "folderPath is required", null)
                    }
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
}
