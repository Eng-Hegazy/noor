package org.noor.noor

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import org.json.JSONObject

/** Schedules durable, user-facing prayer audio alarms independently of the Flutter process. */
object RealAlarmScheduler {
    private const val PREFS = "noor_real_alarms"
    private const val KEY_ALARMS = "scheduled_alarms"
    private const val KEY_SOUND_CHOICE = "fajr_sound_choice"
    private const val KEY_SOUND_URI = "fajr_sound_uri"
    private const val KEY_SNOOZE_MINUTES = "fajr_snooze_minutes"
    private const val KEY_ADHAN_VOICE = "selected_adhan_voice"
    private const val KEY_USER_ADHAN_URI = "user_adhan_uri"
    private const val KEY_USER_ADHAN_NAME = "user_adhan_name"
    const val USER_ADHAN_FILE_NAME = "user_custom_adhan.mp3"
    const val BUNDLED_ADHAN_FILE_NAME = "bundled_adhan.mp3"
    const val BUNDLED_ADHAN_ASSET_PATH = "flutter_assets/assets/audio/adhan.mp3"

    const val SNOOZE_BASE_ID = 950000

    fun getSnoozeId(originalId: Int): Int {
        return if (originalId > 0) SNOOZE_BASE_ID + (originalId % 10000) else SNOOZE_BASE_ID
    }

    fun setSnoozeMinutes(context: Context, minutes: Int) {
        val clean = minutes.coerceAtLeast(1)
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putInt(KEY_SNOOZE_MINUTES, clean)
            .apply()
    }

    fun getSnoozeMinutes(context: Context): Int {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        if (prefs.contains(KEY_SNOOZE_MINUTES)) {
            return prefs.getInt(KEY_SNOOZE_MINUTES, 10).coerceAtLeast(1)
        }
        try {
            val flutterPrefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
            val flutterVal = flutterPrefs.all["flutter.fajr_alarm_snooze"]
            if (flutterVal is Number) {
                return flutterVal.toInt().coerceAtLeast(1)
            }
        } catch (_: Exception) {}
        return 10
    }

    fun schedule(
        context: Context,
        id: Int,
        atMillis: Long,
        title: String,
        body: String,
        mode: String,
        soundEnabled: Boolean,
        vibrationEnabled: Boolean,
        snoozeMinutes: Int = getSnoozeMinutes(context),
        language: String = "ar",
    ): String {
        val app = context.applicationContext
        val record = JSONObject().apply {
            put("id", id)
            put("at", atMillis)
            put("title", title)
            put("body", body)
            put("mode", if (mode == "fajr") "fajr" else if (mode == "fajr_adhan") "fajr_adhan" else "adhan")
            put("sound", soundEnabled)
            put("vibration", vibrationEnabled)
            put("snoozeMinutes", snoozeMinutes)
            put("language", language)
        }
        val records = readRecords(app)
        records.put(id.toString(), record)
        saveRecords(app, records)
        return arm(app, record)
    }

    fun cancel(context: Context, id: Int) {
        val app = context.applicationContext
        cancelBase(app, id)
        if (id < SNOOZE_BASE_ID && id > 0) {
            cancelInternal(app, getSnoozeId(id))
        }
    }

    /** Cancels only the original alarm, preserving an active snooze for that alarm. */
    fun cancelBase(context: Context, id: Int) {
        cancelInternal(context.applicationContext, id)
    }

    private fun cancelInternal(app: Context, id: Int) {
        val manager = app.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = alarmIntent(app, id)
        val pending = PendingIntent.getBroadcast(
            app, id, intent, PendingIntent.FLAG_NO_CREATE or PendingIntent.FLAG_IMMUTABLE,
        )
        if (pending != null) {
            manager.cancel(pending)
            pending.cancel()
        }
        val records = readRecords(app)
        records.remove(id.toString())
        saveRecords(app, records)
    }

    fun cancelAll(context: Context) {
        val records = readRecords(context)
        val ids = records.keys().asSequence().toList().mapNotNull { it.toIntOrNull() }
        ids.forEach { cancel(context, it) }
    }

    fun rescheduleAfterBoot(context: Context) {
        val records = readRecords(context)
        val now = System.currentTimeMillis()
        val stale = mutableListOf<String>()
        val keys = records.keys()
        while (keys.hasNext()) {
            val key = keys.next()
            val record = records.optJSONObject(key) ?: continue
            val id = key.toIntOrNull()
            // Older releases generated random snooze IDs across 900000..999999.
            // Current snoozes use the reserved deterministic range 950000..959999.
            // Drop legacy random alarms during package update so stale snoozes cannot
            // unexpectedly ring after the new Stop/Snooze handling is installed.
            if (id != null && id in 900000..999999 && id !in SNOOZE_BASE_ID..(SNOOZE_BASE_ID + 9999)) {
                stale.add(key)
                continue
            }
            if (record.optLong("at") <= now) {
                stale.add(key)
            } else {
                arm(context.applicationContext, record)
            }
        }
        stale.forEach { key ->
            key.toIntOrNull()?.let { cancelInternal(context.applicationContext, it) }
            records.remove(key)
        }
        saveRecords(context, records)
    }

    fun setSoundChoice(context: Context, choice: String, uri: String?) {
        val editor = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_SOUND_CHOICE, if (choice == "adhan") "adhan" else "system")
        if (uri != null) editor.putString(KEY_SOUND_URI, uri)
        editor.apply()
    }

    fun getSoundChoice(context: Context): Map<String, String?> {
        val prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        return mapOf(
            "choice" to (prefs.getString(KEY_SOUND_CHOICE, "system") ?: "system"),
            "uri" to prefs.getString(KEY_SOUND_URI, null),
        )
    }

    fun getUserAdhanFile(context: Context): java.io.File {
        return java.io.File(context.filesDir, USER_ADHAN_FILE_NAME)
    }

    fun setAdhanVoice(context: Context, voiceKey: String) {
        val clean = when (voiceKey.lowercase()) {
            "makkah", "abdulbasit", "refaat", "alafasy" -> voiceKey.lowercase()
            else -> "makkah"
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_ADHAN_VOICE, clean)
            .apply()
        extractAdhanVoice(context, clean)
    }

    fun getAdhanVoice(context: Context): String {
        return context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
            .getString(KEY_ADHAN_VOICE, "makkah") ?: "makkah"
    }

    fun extractAdhanVoice(context: Context, voiceKey: String): java.io.File? {
        val fileName = "bundled_adhan_v4_${voiceKey}.mp3"
        val targetFile = java.io.File(context.filesDir, fileName)
        if (!targetFile.exists() || targetFile.length() <= 0L) {
            val assetCandidates = listOf(
                "flutter_assets/assets/audio/adhan_${voiceKey}.mp3",
                "assets/audio/adhan_${voiceKey}.mp3",
                BUNDLED_ADHAN_ASSET_PATH,
                "assets/audio/adhan.mp3",
            )
            for (path in assetCandidates) {
                try {
                    context.assets.open(path).use { input ->
                        context.openFileOutput(fileName, Context.MODE_PRIVATE).use { output ->
                            input.copyTo(output)
                        }
                    }
                    android.util.Log.i("RealAlarmScheduler", "Extracted Adhan voice $voiceKey from $path")
                    break
                } catch (_: Exception) {}
            }
        }
        return if (targetFile.exists() && targetFile.length() > 0L) targetFile else null
    }

    fun extractFajrAdhan(context: Context): java.io.File? {
        val fileName = "bundled_adhan_fajr_v4.mp3"
        val targetFile = java.io.File(context.filesDir, fileName)
        if (!targetFile.exists() || targetFile.length() <= 0L) {
            val assetCandidates = listOf(
                "flutter_assets/assets/audio/adhan_fajr.mp3",
                "assets/audio/adhan_fajr.mp3",
            )
            for (path in assetCandidates) {
                try {
                    context.assets.open(path).use { input ->
                        context.openFileOutput(fileName, Context.MODE_PRIVATE).use { output ->
                            input.copyTo(output)
                        }
                    }
                    android.util.Log.i("RealAlarmScheduler", "Extracted Fajr Adhan from $path")
                    break
                } catch (_: Exception) {}
            }
        }
        return if (targetFile.exists() && targetFile.length() > 0L) targetFile else null
    }

    fun getEffectiveFajrAdhanFile(context: Context): java.io.File? {
        val fajrFile = extractFajrAdhan(context)
        if (fajrFile != null && fajrFile.exists() && fajrFile.length() > 0L) {
            return fajrFile
        }
        return getEffectiveAdhanFile(context)
    }

    fun getEffectiveAdhanFile(context: Context): java.io.File? {
        val voiceKey = getAdhanVoice(context)
        val voiceFile = extractAdhanVoice(context, voiceKey)
        if (voiceFile != null && voiceFile.exists() && voiceFile.length() > 0L) {
            return voiceFile
        }
        val defaultVoice = extractAdhanVoice(context, "makkah")
        return if (defaultVoice != null && defaultVoice.exists() && defaultVoice.length() > 0L) defaultVoice else voiceFile
    }

    fun setUserAdhanAudio(context: Context, uri: String, fileName: String) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_USER_ADHAN_URI, uri)
            .putString(KEY_USER_ADHAN_NAME, fileName)
            .apply()
    }

    fun getUserAdhanAudioInfo(context: Context): Map<String, Any?> {
        val effectiveFile = getEffectiveAdhanFile(context)
        val exists = effectiveFile != null && effectiveFile.exists() && effectiveFile.length() > 0L
        val voiceKey = getAdhanVoice(context)
        val voiceTitle = when (voiceKey) {
            "makkah" -> "أذان المسجد الحرام بمكة المكرمة (الشيخ علي ملا)"
            "abdulbasit" -> "أذان الشيخ عبد الباسط عبد الصمد"
            "refaat" -> "أذان الشيخ محمد رفعت (صوت القاهرة)"
            "alafasy" -> "أذان الشيخ مشاري راشد العفاسي"
            else -> "أذان المسجد الحرام (مكة المكرمة)"
        }
        return mapOf(
            "exists" to exists,
            "hasCustomAudio" to false,
            "isBuiltIn" to true,
            "voiceKey" to voiceKey,
            "fileName" to voiceTitle,
            "uri" to effectiveFile?.let { Uri.fromFile(it).toString() },
        )
    }

    fun clearUserAdhanAudio(context: Context) {
        val file = getUserAdhanFile(context)
        if (file.exists()) {
            try { file.delete() } catch (_: Exception) {}
        }
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .remove(KEY_USER_ADHAN_URI)
            .remove(KEY_USER_ADHAN_NAME)
            .apply()
    }

    fun triggerNow(context: Context, mode: String, title: String, body: String, language: String = "ar") {
        val intent = Intent(context, AlarmPlaybackService::class.java).apply {
            action = AlarmPlaybackService.ACTION_START
            putExtra(AlarmPlaybackService.EXTRA_ID, -1)
            putExtra(AlarmPlaybackService.EXTRA_MODE, if (mode == "fajr") "fajr" else "adhan")
            putExtra(AlarmPlaybackService.EXTRA_TITLE, title)
            putExtra(AlarmPlaybackService.EXTRA_BODY, body)
            putExtra(AlarmPlaybackService.EXTRA_SOUND, true)
            putExtra(AlarmPlaybackService.EXTRA_VIBRATION, true)
            putExtra(AlarmPlaybackService.EXTRA_SNOOZE_MINUTES, getSnoozeMinutes(context))
            putExtra(AlarmPlaybackService.EXTRA_LANGUAGE, language)
        }
        startPlaybackService(context, intent)
    }

    internal fun startPlaybackService(context: Context, intent: Intent) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            context.startForegroundService(intent)
        } else {
            context.startService(intent)
        }
    }

    private fun arm(context: Context, record: JSONObject): String {
        val id = record.getInt("id")
        val at = record.getLong("at")
        if (at <= System.currentTimeMillis()) return "expired"
        val manager = context.getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val pending = PendingIntent.getBroadcast(
            context,
            id,
            alarmIntent(context, id).putExtras(record.toBundle()),
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
        val exactAllowed = Build.VERSION.SDK_INT < Build.VERSION_CODES.S || manager.canScheduleExactAlarms()
        if (exactAllowed) {
            try {
                val showIntent = PendingIntent.getActivity(
                    context, id, Intent(context, MainActivity::class.java),
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                manager.setAlarmClock(AlarmManager.AlarmClockInfo(at, showIntent), pending)
                return "exact"
            } catch (_: SecurityException) {
                // Fall through to the best available inexact alarm.
            }
        }
        manager.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, pending)
        return "inexact"
    }

    private fun alarmIntent(context: Context, id: Int) = Intent(context, RealAlarmReceiver::class.java).apply {
        action = "org.noor.noor.REAL_ALARM.$id"
        data = Uri.parse("noor://real-alarm/$id")
    }

    private fun readRecords(context: Context): JSONObject {
        val raw = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).getString(KEY_ALARMS, "{}")
        return try { JSONObject(raw ?: "{}") } catch (_: Exception) { JSONObject() }
    }

    private fun saveRecords(context: Context, records: JSONObject) {
        context.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit()
            .putString(KEY_ALARMS, records.toString()).apply()
    }

    private fun JSONObject.toBundle(): android.os.Bundle = android.os.Bundle().apply {
        putInt(AlarmPlaybackService.EXTRA_ID, optInt("id"))
        putString(AlarmPlaybackService.EXTRA_MODE, optString("mode", "adhan"))
        putString(AlarmPlaybackService.EXTRA_TITLE, optString("title"))
        putString(AlarmPlaybackService.EXTRA_BODY, optString("body"))
        putBoolean(AlarmPlaybackService.EXTRA_SOUND, optBoolean("sound", true))
        putBoolean(AlarmPlaybackService.EXTRA_VIBRATION, optBoolean("vibration", true))
        putInt(AlarmPlaybackService.EXTRA_SNOOZE_MINUTES, optInt("snoozeMinutes", 10))
        putString(AlarmPlaybackService.EXTRA_LANGUAGE, optString("language", "ar"))
    }
}
