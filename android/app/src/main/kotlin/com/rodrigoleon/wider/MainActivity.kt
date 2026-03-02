package com.example.wider

import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
	private lateinit var networkForcer: NetworkForcer

	override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
		super.configureFlutterEngine(flutterEngine)
		networkForcer = NetworkForcer(applicationContext)
		networkForcer.configureMethodChannel(flutterEngine)
	}
}
