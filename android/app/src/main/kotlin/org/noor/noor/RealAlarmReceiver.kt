package org.noor.noor

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Vibrator
import android.os.VibratorManager

class RealAlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        val id = intent.getIntExtra(AlarmPlaybackService.EXTRA_ID, -1)
        if (id >= 0) RealAlarmScheduler.cancel(context, id)
        val start = Intent(context, AlarmPlaybackService::class.java).apply {
            action = AlarmPlaybackService.ACTION_START
            putExtras(intent)
            if (!intent.hasExtra(AlarmPlaybackService.EXTRA_SNOOZE_MINUTES)) {
                putExtra(
                    AlarmPlaybackService.EXTRA_SNOOZE_MINUTES,
                    RealAlarmScheduler.getSnoozeMinutes(context),
                )
            }
        }
        RealAlarmScheduler.startPlaybackService(context, start)
    }
}

class AlarmBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON" -> RealAlarmScheduler.rescheduleAfterBoot(context)
        }
    }
}

class AlarmActionReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        // 1. Immediately cancel the ongoing alarm notification directly from receiver context
        try {
            val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            notificationManager?.cancel(AlarmPlaybackService.NOTIFICATION_ID)
        } catch (_: Exception) {}

        // 2. Immediately cancel vibrator directly from receiver context
        try {
            val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                context.getSystemService(VibratorManager::class.java)?.defaultVibrator
            } else {
                @Suppress("DEPRECATION")
                context.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
            }
            vibrator?.cancel()
        } catch (_: Exception) {}

        // 3. Immediately stop playback service instance & service process
        AlarmPlaybackService.stop(context)

        val alarmId = intent.getIntExtra(AlarmPlaybackService.EXTRA_ID, -1)

        when (intent.action) {
            AlarmPlaybackService.ACTION_SNOOZE -> {
                val snoozeMinutes = intent.getIntExtra(
                    AlarmPlaybackService.EXTRA_SNOOZE_MINUTES,
                    RealAlarmScheduler.getSnoozeMinutes(context),
                ).coerceAtLeast(1)

                val snoozeAt = System.currentTimeMillis() + (snoozeMinutes * 60 * 1000L)
                val snoozeId = RealAlarmScheduler.getSnoozeId(alarmId)

                RealAlarmScheduler.schedule(
                    context = context,
                    id = snoozeId,
                    atMillis = snoozeAt,
                    title = "منبه الفجر / Fajr Alarm",
                    body = "حان وقت الاستيقاظ لصلاة الفجر.",
                    mode = "fajr",
                    soundEnabled = true,
                    vibrationEnabled = true,
                    snoozeMinutes = snoozeMinutes,
                )
            }
            AlarmPlaybackService.ACTION_STOP -> {
                if (alarmId > 0) {
                    RealAlarmScheduler.cancel(context, alarmId)
                }
            }
        }
    }
}
