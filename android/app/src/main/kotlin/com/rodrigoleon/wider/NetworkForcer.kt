package com.example.wider

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.util.Log
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class NetworkForcer(private val context: Context) {
    private val CHANNEL = "com.rodrigoleon.wider/wifi_forcer"

    companion object {
        private const val BIND_WIFI_TIMEOUT_MS = 15000L
    }

    fun configureMethodChannel(flutterEngine: FlutterEngine) {
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "forceWifi" -> {
                    bindNetworkToWifi(result)
                }
                "releaseWifi" -> {
                    releaseNetworkBinding()
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun bindNetworkToWifi(result: MethodChannel.Result) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.M) {
            result.success(true)
            return
        }
        var completed = false
        fun completeOnce(success: Boolean, errorMessage: String? = null) {
            if (completed) return
            completed = true
            if (success) {
                result.success(true)
            } else {
                result.error("NETWORK_BIND", errorMessage ?: "WiFi no disponible", null)
            }
        }

        val handler = Handler(Looper.getMainLooper())
        val timeoutRunnable = Runnable {
            completeOnce(false, "Timeout esperando red WiFi")
        }
        handler.postDelayed(timeoutRunnable, BIND_WIFI_TIMEOUT_MS)

        val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        val builder = NetworkRequest.Builder()
            .addTransportType(NetworkCapabilities.TRANSPORT_WIFI)
            .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED)
        try {
            connectivityManager.requestNetwork(builder.build(), object : ConnectivityManager.NetworkCallback() {
                override fun onAvailable(network: Network) {
                    handler.removeCallbacks(timeoutRunnable)
                    connectivityManager.bindProcessToNetwork(network)
                    Log.d("NetworkBinding", "WiFi forzado exitosamente")
                    completeOnce(true)
                }

                override fun onUnavailable() {
                    handler.removeCallbacks(timeoutRunnable)
                    Log.d("NetworkBinding", "No hay WiFi disponible")
                    completeOnce(false, "No hay WiFi disponible")
                }
            })
        } catch (e: SecurityException) {
            handler.removeCallbacks(timeoutRunnable)
            Log.e("NetworkBinding", "Falta permiso CHANGE_NETWORK_STATE", e)
            completeOnce(false, "Permiso faltante: CHANGE_NETWORK_STATE")
        } catch (e: Exception) {
            handler.removeCallbacks(timeoutRunnable)
            Log.e("NetworkBinding", "Error solicitando red WiFi", e)
            completeOnce(false, e.message ?: "Error solicitando red WiFi")
        }
    }

    private fun releaseNetworkBinding() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val connectivityManager = context.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
            connectivityManager.bindProcessToNetwork(null)
            Log.d("NetworkBinding", "Binding de red liberado")
        }
    }
}

