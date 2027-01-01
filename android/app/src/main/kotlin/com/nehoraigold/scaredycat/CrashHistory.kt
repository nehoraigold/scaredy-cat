package com.nehoraigold.scaredycat

import android.annotation.TargetApi
import android.app.ActivityManager
import android.app.ApplicationExitInfo
import android.content.Context
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/**
 * Tells Dart about the crashes that closed earlier runs of the app. It never
 * reads an exit's description or trace, which can hold personal data.
 *
 * The names and keys must match crash_channel.dart and
 * native_crash_report_builder.dart.
 */
class CrashHistory(private val context: Context) {
    fun listenOn(messenger: BinaryMessenger) {
        MethodChannel(messenger, "scaredycat/crashes").setMethodCallHandler { call, result ->
            if (call.method == "start") result.success(crashes()) else result.notImplemented()
        }
    }

    private fun crashes(): List<Map<String, Any?>> {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) return emptyList()
        val installedAt =
            context.packageManager.getPackageInfo(context.packageName, 0).lastUpdateTime
        val activityManager = context.getSystemService(ActivityManager::class.java)
        // No package, process or maximum: every exit of this app.
        return activityManager.getHistoricalProcessExitReasons(null, 0, 0)
            .filter { isCrash(it) }
            .map { valuesOf(it, installedAt) }
    }

    @TargetApi(Build.VERSION_CODES.R)
    private fun isCrash(exit: ApplicationExitInfo) =
        exit.reason == ApplicationExitInfo.REASON_CRASH || isNativeCrash(exit)

    @TargetApi(Build.VERSION_CODES.R)
    private fun isNativeCrash(exit: ApplicationExitInfo) =
        exit.reason == ApplicationExitInfo.REASON_CRASH_NATIVE

    @TargetApi(Build.VERSION_CODES.R)
    private fun valuesOf(exit: ApplicationExitInfo, installedAt: Long): Map<String, Any?> = mapOf(
        "time" to exit.timestamp,
        // Only a native crash's status is a signal.
        "signal" to if (isNativeCrash(exit)) exit.status else null,
        "isCurrentBuild" to (exit.timestamp > installedAt),
    )
}
