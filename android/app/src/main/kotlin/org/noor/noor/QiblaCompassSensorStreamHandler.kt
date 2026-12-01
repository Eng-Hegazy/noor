package org.noor.noor

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.display.DisplayManager
import android.os.Build
import android.view.Display
import android.view.Surface
import android.view.WindowManager
import io.flutter.plugin.common.EventChannel

/**
 * Rock-solid, continuous, tilt-compensated native Android compass stream handler.
 *
 * Solves the critical 180-degree flip bug present in third-party compass plugins:
 * - Uses hardware-fused [Sensor.TYPE_ROTATION_VECTOR] (fusing Gyroscope, Accelerometer, Magnetometer).
 * - Compensates for physical screen orientation (Portrait, Landscape 90, Landscape 270, Reverse).
 * - Retains continuous azimuth calculation across all natural phone tilts (0° flat to 85° handheld).
 * - NEVER arbitrarily swaps Y axis with -Z at 45° pitch.
 * - Streams normalized heading [0, 360), pitch [-90, 90], roll [-180, 180], and sensor accuracy.
 */
class QiblaCompassSensorStreamHandler(private val context: Context) : EventChannel.StreamHandler, SensorEventListener {

    private val sensorManager = context.getSystemService(Context.SENSOR_SERVICE) as? SensorManager
    private var rotationVectorSensor: Sensor? = null
    private var accelerometerSensor: Sensor? = null
    private var magneticSensor: Sensor? = null

    private var eventSink: EventChannel.EventSink? = null
    private var isUsingFallback = false

    private val rotationMatrix = FloatArray(9)
    private val adjustedMatrix = FloatArray(9)
    private val orientation = FloatArray(3)

    private val gravityValues = FloatArray(3)
    private val magneticValues = FloatArray(3)
    private var hasGravity = false
    private var hasMagnetic = false

    private var lastAccuracy = SensorManager.SENSOR_STATUS_UNRELIABLE
    private var lastLogTimeMs = 0L

    init {
        rotationVectorSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        if (rotationVectorSensor == null) {
            // Fallback for devices without standard rotation vector
            rotationVectorSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR)
        }
        if (rotationVectorSensor == null) {
            isUsingFallback = true
            accelerometerSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_ACCELEROMETER)
            magneticSensor = sensorManager?.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        }
    }

    override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
        eventSink = events
        if (sensorManager == null) {
            events?.error("SENSOR_UNAVAILABLE", "SensorManager is unavailable on this device", null)
            return
        }

        // Sampling at SENSOR_DELAY_UI (approx 60ms / ~16-20 Hz) ensures silky UI updates
        // without thermal drain or sensor starvation.
        val rate = SensorManager.SENSOR_DELAY_UI

        if (!isUsingFallback && rotationVectorSensor != null) {
            sensorManager.registerListener(this, rotationVectorSensor, rate)
        } else {
            hasGravity = false
            hasMagnetic = false
            accelerometerSensor?.let { sensorManager.registerListener(this, it, rate) }
            magneticSensor?.let { sensorManager.registerListener(this, it, rate) }
        }
    }

    override fun onCancel(arguments: Any?) {
        sensorManager?.unregisterListener(this)
        eventSink = null
        hasGravity = false
        hasMagnetic = false
    }

    override fun onSensorChanged(event: SensorEvent) {
        val sink = eventSink ?: return

        if (event.accuracy in 0..3) {
            lastAccuracy = event.accuracy
        }

        when (event.sensor.type) {
            Sensor.TYPE_ROTATION_VECTOR, Sensor.TYPE_GEOMAGNETIC_ROTATION_VECTOR -> {
                SensorManager.getRotationMatrixFromVector(rotationMatrix, event.values)
                computeAndEmitHeading(sink)
            }
            Sensor.TYPE_ACCELEROMETER -> {
                System.arraycopy(event.values, 0, gravityValues, 0, 3)
                hasGravity = true
                if (hasMagnetic) {
                    if (SensorManager.getRotationMatrix(rotationMatrix, null, gravityValues, magneticValues)) {
                        computeAndEmitHeading(sink)
                    }
                }
            }
            Sensor.TYPE_MAGNETIC_FIELD -> {
                System.arraycopy(event.values, 0, magneticValues, 0, 3)
                hasMagnetic = true
                if (hasGravity) {
                    if (SensorManager.getRotationMatrix(rotationMatrix, null, gravityValues, magneticValues)) {
                        computeAndEmitHeading(sink)
                    }
                }
            }
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
        lastAccuracy = accuracy
    }

    private fun getDisplayRotation(): Int {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            try {
                context.display?.rotation ?: Surface.ROTATION_0
            } catch (_: Exception) {
                Surface.ROTATION_0
            }
        } else {
            val wm = context.getSystemService(Context.WINDOW_SERVICE) as? WindowManager
            @Suppress("DEPRECATION")
            wm?.defaultDisplay?.rotation ?: Surface.ROTATION_0
        }
    }

    private fun computeAndEmitHeading(sink: EventChannel.EventSink) {
        // 1. Remap coordinate system for physical screen rotation (Portrait vs Landscape)
        val rotation = getDisplayRotation()
        val (axisX, axisY) = when (rotation) {
            Surface.ROTATION_90 -> Pair(SensorManager.AXIS_MINUS_Y, SensorManager.AXIS_X)
            Surface.ROTATION_180 -> Pair(SensorManager.AXIS_MINUS_X, SensorManager.AXIS_MINUS_Y)
            Surface.ROTATION_270 -> Pair(SensorManager.AXIS_Y, SensorManager.AXIS_MINUS_X)
            else -> Pair(SensorManager.AXIS_X, SensorManager.AXIS_Y)
        }

        SensorManager.remapCoordinateSystem(rotationMatrix, axisX, axisY, adjustedMatrix)

        // 2. Compute 3D Euler angles (Azimuth, Pitch, Roll)
        SensorManager.getOrientation(adjustedMatrix, orientation)

        // Azimuth: Rotation around -Z axis (0° = Geomagnetic North, 90° = East, 180° = South, 270° = West)
        var azimuthDeg = Math.toDegrees(orientation[0].toDouble())
        azimuthDeg = (azimuthDeg + 360.0) % 360.0

        // Pitch: Rotation around X axis (tilt forward/backward [-90°, +90°])
        val pitchDeg = Math.toDegrees(orientation[1].toDouble())

        // Roll: Rotation around Y axis (tilt sideways [-180°, +180°])
        val rollDeg = Math.toDegrees(orientation[2].toDouble())

        val payload = mapOf(
            "heading" to azimuthDeg,
            "pitch" to pitchDeg,
            "roll" to rollDeg,
            "accuracy" to lastAccuracy,
            "sensorType" to if (!isUsingFallback) "ROTATION_VECTOR" else "ACCEL_MAG"
        )

        val now = System.currentTimeMillis()
        if (now - lastLogTimeMs > 1500) {
            lastLogTimeMs = now
            android.util.Log.i(
                "NOOR_QIBLA",
                "NativeSensor: heading=%.2f, pitch=%.2f, roll=%.2f, accuracy=%d, sensor=%s".format(
                    azimuthDeg, pitchDeg, rollDeg, lastAccuracy, if (!isUsingFallback) "ROTATION_VECTOR" else "ACCEL_MAG"
                )
            )
        }

        sink.success(payload)
    }
}
