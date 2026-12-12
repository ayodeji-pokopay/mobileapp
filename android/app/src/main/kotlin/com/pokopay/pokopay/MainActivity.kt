package com.pokopay.pokopay

import android.Manifest
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    // print_bluetooth_thermal never requests the Android 12+ "Nearby devices"
    // permission and silently drops calls without it, so we ask here.
    private val btPermissions = arrayOf(
        Manifest.permission.BLUETOOTH_CONNECT,
        Manifest.permission.BLUETOOTH_SCAN,
    )
    private val btRequestCode = 4201
    private var pendingBt: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pokopay/bluetooth")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "ensurePermission" -> ensureBluetooth(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun btGranted(): Boolean = btPermissions.all {
        ContextCompat.checkSelfPermission(this, it) == PackageManager.PERMISSION_GRANTED
    }

    private fun ensureBluetooth(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S || btGranted()) {
            result.success(true)
            return
        }
        pendingBt?.success(false)
        pendingBt = result
        ActivityCompat.requestPermissions(this, btPermissions, btRequestCode)
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray,
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == btRequestCode) {
            pendingBt?.success(btGranted())
            pendingBt = null
        }
    }
}
