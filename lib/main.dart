import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart';
import 'package:wakelock_plus/wakelock_plus.dart';
import 'screens/kiosk_player_screen.dart';

void main() {
  runApp(const AdKioskApp());
}

class AdKioskApp extends StatelessWidget {
  const AdKioskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AdoLED',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        visualDensity: VisualDensity.adaptivePlatformDensity,
      ),
      home: const _Root(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _Root extends StatefulWidget {
  const _Root();

  @override
  State<_Root> createState() => _RootState();
}

class _RootState extends State<_Root> {
  @override
  void initState() {
    super.initState();
    _enableKioskMode();
  }

  void _enableKioskMode() {
    // Hide system UI for kiosk mode
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    
    // Set preferred orientations
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
    
    // Keep screen on
    SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.transparent,
    ));

    // Prevent device from sleeping (defer until first frame to ensure platform channel is ready)
    SchedulerBinding.instance.addPostFrameCallback((_) {
      WakelockPlus.enable();
    });
  }

  @override
  void dispose() {
    // Restore system UI when app closes
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    SystemChrome.setPreferredOrientations([]);
    WakelockPlus.disable();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async => false,
      child: const Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          left: false,
          top: false,
          right: false,
          bottom: false,
          child: VideoPlayerWidget(),
        ),
      ),
    );
  }
}