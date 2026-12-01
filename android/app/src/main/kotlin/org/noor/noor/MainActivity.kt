package org.noor.noor

import android.app.Activity
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.media.RingtoneManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.android.RenderMode
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.BufferedReader
import java.io.InputStreamReader
import java.io.OutputStreamWriter

class MainActivity : FlutterActivity() {
    private val SAF_CHANNEL = "org.noor.noor/backup_saf"
    private val WIDGET_CHANNEL = "org.noor.noor/widget_sync"
    private val REAL_ALARM_CHANNEL = "org.noor.noor/real_alarms"
    private val QIBLA_COMPASS_CHANNEL = "org.noor.noor/qibla_compass"
    private val REQ_CREATE_DOCUMENT = 1001
    private val REQ_OPEN_DOCUMENT = 1002
    private val REQ_PICK_ALARM_SOUND = 1003
    private val REQ_PICK_USER_ADHAN = 1004

    private var pendingSafResult: MethodChannel.Result? = null
    private var pendingAlarmSoundResult: MethodChannel.Result? = null
    private var pendingUserAdhanResult: MethodChannel.Result? = null
    private var pendingContentToWrite: String? = null

    override fun onCreate(savedInstanceState: android.os.Bundle?) {
        super.onCreate(savedInstanceState)
        // Reconcile native alarms at launch too, so an app update or OEM-missed
        // package-replaced broadcast cannot leave stale snooze alarms behind.
        RealAlarmScheduler.rescheduleAfterBoot(this)
        // Pre-extract all bundled Adhan voices in background so they are guaranteed present immediately
        kotlin.concurrent.thread {
            for (v in listOf("makkah", "abdulbasit", "refaat", "alafasy")) {
                RealAlarmScheduler.extractAdhanVoice(this, v)
            }
            RealAlarmScheduler.extractFajrAdhan(this)
        }
    }

    override fun getRenderMode(): RenderMode {
        return if (Build.VERSION.SDK_INT <= Build.VERSION_CODES.P) {
            RenderMode.texture
        } else {
            RenderMode.surface
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, QIBLA_COMPASS_CHANNEL)
            .setStreamHandler(QiblaCompassSensorStreamHandler(this))

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SAF_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "saveBackupDocument" -> {
                    val fileName = call.argument<String>("fileName") ?: "noor_backup.json"
                    val content = call.argument<String>("content") ?: ""
                    pendingSafResult = result
                    pendingContentToWrite = content

                    val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/json"
                        putExtra(Intent.EXTRA_TITLE, fileName)
                    }
                    startActivityForResult(intent, REQ_CREATE_DOCUMENT)
                }
                "openBackupDocument" -> {
                    pendingSafResult = result
                    val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                        addCategory(Intent.CATEGORY_OPENABLE)
                        type = "application/json"
                    }
                    startActivityForResult(intent, REQ_OPEN_DOCUMENT)
                }
                else -> result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, WIDGET_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "syncPrayerWidgetData") {
                try {
                    val appWidgetManager = AppWidgetManager.getInstance(this)
                    val componentName = ComponentName(this, PrayerAppWidgetProvider::class.java)
                    val ids = appWidgetManager.getAppWidgetIds(componentName)
                    if (ids != null && ids.isNotEmpty()) {
                        val intent = Intent(this, PrayerAppWidgetProvider::class.java).apply {
                            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
                            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
                        }
                        sendBroadcast(intent)
                    }
                    result.success(true)
                } catch (e: Exception) {
                    result.error("WIDGET_ERROR", e.localizedMessage, null)
                }
            } else {
                result.notImplemented()
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, REAL_ALARM_CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "scheduleAlarm" -> {
                    try {
                        val id = call.argument<Int>("id") ?: error("Missing alarm id")
                        val atMillis = call.argument<Number>("atMillis")?.toLong() ?: error("Missing alarm time")
                        val snoozeMinutes = call.argument<Int>("snoozeMinutes")
                            ?: RealAlarmScheduler.getSnoozeMinutes(this)
                        val status = RealAlarmScheduler.schedule(
                            context = this,
                            id = id,
                            atMillis = atMillis,
                            title = call.argument<String>("title") ?: "NOOR",
                            body = call.argument<String>("body") ?: "",
                            mode = call.argument<String>("mode") ?: "adhan",
                            soundEnabled = call.argument<Boolean>("soundEnabled") ?: true,
                            vibrationEnabled = call.argument<Boolean>("vibrationEnabled") ?: true,
                            snoozeMinutes = snoozeMinutes,
                            language = call.argument<String>("language") ?: "ar",
                        )
                        result.success(status)
                    } catch (e: Exception) {
                        result.error("REAL_ALARM_SCHEDULE", e.localizedMessage, null)
                    }
                }
                "cancelAlarm" -> {
                    val id = call.argument<Int>("id") ?: -1
                    RealAlarmScheduler.cancel(this, id)
                    if (AlarmPlaybackService.activeAlarmId == id || id == -1) {
                        AlarmPlaybackService.stop(this)
                    }
                    result.success(true)
                }
                "cancelAlarmBase" -> {
                    RealAlarmScheduler.cancelBase(this, call.argument<Int>("id") ?: -1)
                    result.success(true)
                }
                "cancelAllAlarms" -> {
                    RealAlarmScheduler.cancelAll(this)
                    AlarmPlaybackService.stop(this)
                    result.success(true)
                }
                "stopAlarm" -> {
                    AlarmPlaybackService.stop(this)
                    result.success(true)
                }
                "setSnoozeMinutes" -> {
                    val minutes = call.argument<Int>("minutes") ?: 10
                    RealAlarmScheduler.setSnoozeMinutes(this, minutes)
                    result.success(true)
                }
                "getSnoozeMinutes" -> {
                    result.success(RealAlarmScheduler.getSnoozeMinutes(this))
                }
                "triggerAlarmNow" -> {
                    RealAlarmScheduler.triggerNow(
                        this,
                        call.argument<String>("mode") ?: "adhan",
                        call.argument<String>("title") ?: "NOOR",
                        call.argument<String>("body") ?: "",
                    )
                    result.success(true)
                }
                "getAlarmSoundChoice" -> result.success(RealAlarmScheduler.getSoundChoice(this))
                "setAlarmSoundChoice" -> {
                    RealAlarmScheduler.setSoundChoice(
                        this,
                        call.argument<String>("choice") ?: "system",
                        null,
                    )
                    result.success(true)
                }
                "pickSystemAlarmSound" -> {
                    pendingAlarmSoundResult = result
                    val current = RealAlarmScheduler.getSoundChoice(this)["uri"]
                        ?.takeUnless { it.startsWith("file:") }
                        ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)?.toString()
                    val intent = Intent(RingtoneManager.ACTION_RINGTONE_PICKER).apply {
                        putExtra(RingtoneManager.EXTRA_RINGTONE_TYPE, RingtoneManager.TYPE_ALARM)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_TITLE, "اختيار صوت منبه الفجر")
                        putExtra(RingtoneManager.EXTRA_RINGTONE_EXISTING_URI, current?.let(Uri::parse))
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_SILENT, false)
                        putExtra(RingtoneManager.EXTRA_RINGTONE_SHOW_DEFAULT, true)
                    }
                    startActivityForResult(intent, REQ_PICK_ALARM_SOUND)
                }
                "pickUserAdhanAudio" -> {
                    pendingUserAdhanResult = result
                    try {
                        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
                            addCategory(Intent.CATEGORY_OPENABLE)
                            type = "audio/*"
                        }
                        startActivityForResult(intent, REQ_PICK_USER_ADHAN)
                    } catch (_: Exception) {
                        try {
                            val fallbackIntent = Intent(Intent.ACTION_GET_CONTENT).apply {
                                addCategory(Intent.CATEGORY_OPENABLE)
                                type = "audio/*"
                            }
                            startActivityForResult(fallbackIntent, REQ_PICK_USER_ADHAN)
                        } catch (e: Exception) {
                            pendingUserAdhanResult = null
                            result.error("AUDIO_PICK_FAILED", e.localizedMessage, null)
                        }
                    }
                }
                "getUserAdhanAudioInfo" -> {
                    result.success(RealAlarmScheduler.getUserAdhanAudioInfo(this))
                }
                "setAdhanVoice" -> {
                    val voice = call.argument<String>("voice") ?: "makkah"
                    RealAlarmScheduler.setAdhanVoice(this, voice)
                    result.success(true)
                }
                "getAdhanVoice" -> {
                    result.success(RealAlarmScheduler.getAdhanVoice(this))
                }
                "clearUserAdhanAudio" -> {
                    RealAlarmScheduler.clearUserAdhanAudio(this)
                    result.success(true)
                }
                "testAdhanPlayback" -> {
                    RealAlarmScheduler.triggerNow(
                        this,
                        "adhan",
                        call.argument<String>("title") ?: "صوت الأذان",
                        call.argument<String>("body") ?: "رفع الأذان للصلاة",
                        call.argument<String>("language") ?: "ar",
                    )
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQ_PICK_ALARM_SOUND) {
            val toneResult = pendingAlarmSoundResult
            pendingAlarmSoundResult = null
            if (toneResult == null) return
            val uri = if (resultCode == Activity.RESULT_OK) {
                data?.getParcelableExtra<Uri>(RingtoneManager.EXTRA_RINGTONE_PICKED_URI)
            } else null
            if (uri != null) {
                try {
                    val toneFile = java.io.File(filesDir, "fajr_alarm_tone")
                    val input = contentResolver.openInputStream(uri)
                        ?: error("The selected phone tone could not be opened")
                    input.use { source ->
                        openFileOutput(toneFile.name, MODE_PRIVATE).use { output ->
                            source.copyTo(output)
                        }
                    }
                    val localUri = Uri.fromFile(toneFile)
                    RealAlarmScheduler.setSoundChoice(this, "system", localUri.toString())
                    toneResult.success(localUri.toString())
                } catch (e: Exception) {
                    toneResult.error("ALARM_TONE_COPY", e.localizedMessage, null)
                }
            } else {
                toneResult.success(null)
            }
            return
        }
        if (requestCode == REQ_PICK_USER_ADHAN) {
            val userAdhanRes = pendingUserAdhanResult
            pendingUserAdhanResult = null
            if (userAdhanRes == null) return
            val uri = if (resultCode == Activity.RESULT_OK) data?.data else null
            if (uri != null) {
                try {
                    var displayName: String? = null
                    try {
                        contentResolver.query(uri, null, null, null, null)?.use { cursor ->
                            val nameIndex = cursor.getColumnIndex(android.provider.OpenableColumns.DISPLAY_NAME)
                            if (nameIndex >= 0 && cursor.moveToFirst()) {
                                displayName = cursor.getString(nameIndex)
                            }
                        }
                    } catch (_: Exception) {}
                    val finalName = displayName ?: uri.lastPathSegment ?: "user_custom_adhan.mp3"
                    val targetFile = RealAlarmScheduler.getUserAdhanFile(this)
                    val input = contentResolver.openInputStream(uri)
                        ?: error("The selected audio file could not be opened")
                    input.use { source ->
                        openFileOutput(targetFile.name, MODE_PRIVATE).use { output ->
                            source.copyTo(output)
                        }
                    }
                    val localUri = Uri.fromFile(targetFile).toString()
                    RealAlarmScheduler.setUserAdhanAudio(this, localUri, finalName)
                    userAdhanRes.success(mapOf(
                        "exists" to true,
                        "fileName" to finalName,
                        "uri" to localUri,
                    ))
                } catch (e: Exception) {
                    userAdhanRes.error("USER_ADHAN_COPY", e.localizedMessage, null)
                }
            } else {
                userAdhanRes.success(null)
            }
            return
        }
        val result = pendingSafResult ?: return
        pendingSafResult = null

        if (resultCode != Activity.RESULT_OK || data?.data == null) {
            result.success(null)
            pendingContentToWrite = null
            return
        }

        val uri: Uri = data.data!!
        try {
            when (requestCode) {
                REQ_CREATE_DOCUMENT -> {
                    val content = pendingContentToWrite ?: ""
                    pendingContentToWrite = null
                    contentResolver.openOutputStream(uri)?.use { os ->
                        OutputStreamWriter(os).use { writer ->
                            writer.write(content)
                            writer.flush()
                        }
                    }
                    result.success(uri.toString())
                }
                REQ_OPEN_DOCUMENT -> {
                    val stringBuilder = StringBuilder()
                    contentResolver.openInputStream(uri)?.use { inputStream ->
                        BufferedReader(InputStreamReader(inputStream)).use { reader ->
                            var line = reader.readLine()
                            while (line != null) {
                                stringBuilder.append(line).append("\n")
                                line = reader.readLine()
                            }
                        }
                    }
                    result.success(stringBuilder.toString())
                }
                else -> result.success(null)
            }
        } catch (e: Exception) {
            result.error("SAF_ERROR", e.localizedMessage, null)
        }
    }
}
