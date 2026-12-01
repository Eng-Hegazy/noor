package org.noor.noor

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.os.Vibrator
import android.os.VibratorManager
import androidx.core.app.NotificationCompat

/** Plays the full Adhan or a looping Fajr alarm tone outside the Flutter process. */
class AlarmPlaybackService : Service() {
    companion object {
        const val ACTION_START = "org.noor.noor.action.PLAY_REAL_ALARM"
        const val ACTION_STOP = "org.noor.noor.action.STOP_REAL_ALARM"
        const val ACTION_SNOOZE = "org.noor.noor.action.SNOOZE_REAL_ALARM"
        const val EXTRA_ID = "alarm_id"
        const val EXTRA_MODE = "alarm_mode"
        const val EXTRA_TITLE = "alarm_title"
        const val EXTRA_BODY = "alarm_body"
        const val EXTRA_SOUND = "alarm_sound_enabled"
        const val EXTRA_VIBRATION = "alarm_vibration_enabled"
        const val EXTRA_SNOOZE_MINUTES = "alarm_snooze_minutes"
        const val EXTRA_LANGUAGE = "alarm_language"
        const val CHANNEL_ID = "noor_real_audio_playback_v2"
        const val NOTIFICATION_ID = 2997

        @Volatile
        var activeAlarmId: Int = -1
            private set

        @Volatile
        private var activeInstance: AlarmPlaybackService? = null

        /**
         * Cooperatively and immediately terminates playback, vibration, and the ongoing notification
         * across service lifecycle states and background boundaries.
         */
        fun stop(context: Context) {
            try {
                activeInstance?.stopPlayback()
            } catch (_: Exception) {}
            try {
                val notificationManager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                notificationManager?.cancel(NOTIFICATION_ID)
            } catch (_: Exception) {}
            try {
                val stopIntent = Intent(context, AlarmPlaybackService::class.java).apply {
                    action = ACTION_STOP
                }
                context.startService(stopIntent)
            } catch (_: Exception) {
                try {
                    context.stopService(Intent(context, AlarmPlaybackService::class.java))
                } catch (_: Exception) {}
            }
        }
    }

    private var player: MediaPlayer? = null
    private var wakeLock: PowerManager.WakeLock? = null
    private var activeMode = "adhan"

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        activeInstance = this
        if (intent?.action == ACTION_STOP) {
            stopPlayback()
            return START_NOT_STICKY
        }
        if (intent?.action != ACTION_START) return START_NOT_STICKY

        val alarmId = intent.getIntExtra(EXTRA_ID, -1)
        activeAlarmId = alarmId
        activeMode = intent.getStringExtra(EXTRA_MODE) ?: "adhan"
        val title = intent.getStringExtra(EXTRA_TITLE) ?: "NOOR"
        val body = intent.getStringExtra(EXTRA_BODY) ?: ""
        val sound = intent.getBooleanExtra(EXTRA_SOUND, true)
        val vibration = intent.getBooleanExtra(EXTRA_VIBRATION, true)
        val snoozeMinutes = intent.getIntExtra(
            EXTRA_SNOOZE_MINUTES,
            RealAlarmScheduler.getSnoozeMinutes(this),
        ).coerceAtLeast(1)
        val language = intent.getStringExtra(EXTRA_LANGUAGE) ?: "ar"

        createChannel()
        startForeground(
            NOTIFICATION_ID,
            buildNotification(alarmId, title, body, activeMode == "fajr", snoozeMinutes, language),
        )
        acquireWakeLock()
        stopPlayer()
        if (sound) startPlayer(activeMode, vibration)
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        stopPlayback()
        super.onDestroy()
    }

    private fun createChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NotificationManager::class.java)
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val isAr = java.util.Locale.getDefault().language.startsWith("ar")
                val channelName = if (isAr) "صوت الأذان والمنبه" else "Adhan & Alarm Audio"
                val channelDesc = if (isAr) "التحكم في تشغيل صوت الأذان ومنبه الفجر" else "Controls for Adhan playback and Fajr alarm"
                manager.createNotificationChannel(
                    NotificationChannel(
                        CHANNEL_ID,
                        channelName,
                        NotificationManager.IMPORTANCE_HIGH,
                    ).apply {
                        description = channelDesc
                        setSound(null, null)
                        enableVibration(false)
                        lockscreenVisibility = Notification.VISIBILITY_PUBLIC
                    },
                )
            }
        }
    }

    private fun buildNotification(
        alarmId: Int,
        title: String,
        body: String,
        allowSnooze: Boolean,
        snoozeMinutes: Int,
        language: String = "ar",
    ): Notification {
        val safeAlarmId = if (alarmId >= 0) alarmId else 0
        val isAr = language.startsWith("ar")

        val openAppIntent = Intent(this, MainActivity::class.java).apply {
            action = "org.noor.noor.OPEN_ALARM"
            data = Uri.parse("noor://open-alarm/$safeAlarmId")
            putExtra(EXTRA_ID, alarmId)
            flags = Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
        }
        val openApp = PendingIntent.getActivity(
            this,
            2997 + (safeAlarmId % 1000),
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopIntent = Intent(this, AlarmActionReceiver::class.java).apply {
            action = ACTION_STOP
            data = Uri.parse("noor://alarm-action/stop/$safeAlarmId")
            putExtra(EXTRA_ID, alarmId)
        }
        val stop = PendingIntent.getBroadcast(
            this,
            2998 + (safeAlarmId % 1000),
            stopIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )

        val stopLabel = if (isAr) "إيقاف" else "Stop"
        val builder = NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setCategory(NotificationCompat.CATEGORY_ALARM)
            .setPriority(NotificationCompat.PRIORITY_MAX)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .setOngoing(true)
            .setAutoCancel(false)
            .setContentIntent(openApp)
            .addAction(0, stopLabel, stop)

        if (allowSnooze) {
            val snoozeIntent = Intent(this, AlarmActionReceiver::class.java).apply {
                action = ACTION_SNOOZE
                data = Uri.parse("noor://alarm-action/snooze/$safeAlarmId")
                putExtra(EXTRA_ID, alarmId)
                putExtra(EXTRA_SNOOZE_MINUTES, snoozeMinutes)
                putExtra(EXTRA_LANGUAGE, language)
            }
            val snooze = PendingIntent.getBroadcast(
                this,
                2999 + (safeAlarmId % 1000),
                snoozeIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
            )
            val snoozeLabel = if (isAr) "غفوة ($snoozeMinutes د)" else "Snooze (${snoozeMinutes}m)"
            builder.addAction(0, snoozeLabel, snooze)
        }
        return builder.build()
    }

    private fun startPlayer(mode: String, vibration: Boolean) {
        try {
            val attributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_ALARM)
                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                .build()

            if (mode == "fajr_adhan") {
                val adhanFile = RealAlarmScheduler.getEffectiveFajrAdhanFile(this)
                if (adhanFile == null || !adhanFile.exists() || adhanFile.length() <= 0L) {
                    stopPlayback()
                    return
                }
                val media = MediaPlayer().apply {
                    setAudioAttributes(attributes)
                    setDataSource(this@AlarmPlaybackService, Uri.fromFile(adhanFile))
                    isLooping = false
                    setOnCompletionListener {
                        stopPlayback()
                    }
                    prepare()
                }
                player = media
                media.start()
                if (vibration) vibrate(false)
                return
            }

            if (mode == "adhan") {
                val adhanFile = RealAlarmScheduler.getEffectiveAdhanFile(this)
                if (adhanFile == null || !adhanFile.exists() || adhanFile.length() <= 0L) {
                    stopPlayback()
                    return
                }
                val media = MediaPlayer().apply {
                    setAudioAttributes(attributes)
                    setDataSource(this@AlarmPlaybackService, Uri.fromFile(adhanFile))
                    isLooping = false
                    setOnCompletionListener {
                        stopPlayback()
                    }
                    prepare()
                }
                player = media
                media.start()
                if (vibration) vibrate(false)
                return
            }

            if (mode != "fajr") {
                stopPlayback()
                return
            }
            val media = run {
                val saved = RealAlarmScheduler.getSoundChoice(this)["uri"]
                val uri = saved?.let(Uri::parse)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                    ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
                    ?: error("No alarm tone is available")
                MediaPlayer().apply {
                    setAudioAttributes(attributes)
                    setDataSource(this@AlarmPlaybackService, uri)
                    isLooping = true
                    prepare()
                }
            }
            player = media
            media.start()
            if (vibration) vibrate(true)
        } catch (_: Exception) {
            stopPlayback()
        }
    }

    private fun vibrate(loop: Boolean) {
        val vibrator = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            getSystemService(VibratorManager::class.java)?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        val pattern = if (loop) longArrayOf(0, 700, 500, 700, 800) else longArrayOf(0, 350, 250, 350)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            vibrator?.vibrate(android.os.VibrationEffect.createWaveform(pattern, if (loop) 0 else -1))
        } else {
            @Suppress("DEPRECATION")
            vibrator?.vibrate(pattern, if (loop) 0 else -1)
        }
    }

    private fun acquireWakeLock() {
        try {
            if (wakeLock?.isHeld == true) wakeLock?.release()
            wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
                .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "NOOR:RealPrayerAlarm")
                .apply { acquire(30 * 60 * 1000L) }
        } catch (_: Exception) {}
    }

    private fun stopPlayer() {
        try {
            if (player?.isPlaying == true) {
                player?.stop()
            }
        } catch (_: Exception) {}
        try { player?.release() } catch (_: Exception) {}
        player = null
    }

    private fun stopVibrator() {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                getSystemService(VibratorManager::class.java)?.defaultVibrator?.cancel()
            } else {
                @Suppress("DEPRECATION")
                (getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator)?.cancel()
            }
        } catch (_: Exception) {}
    }

    private fun cancelNotification() {
        try {
            val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            notificationManager?.cancel(NOTIFICATION_ID)
        } catch (_: Exception) {}
    }

    fun stopPlayback() {
        stopPlayer()
        stopVibrator()
        try {
            if (wakeLock?.isHeld == true) {
                wakeLock?.release()
            }
        } catch (_: Exception) {}
        wakeLock = null

        cancelNotification()
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
        } catch (_: Exception) {}
        cancelNotification()

        activeAlarmId = -1
        if (activeInstance === this) {
            activeInstance = null
        }
        stopSelf()
    }
}
