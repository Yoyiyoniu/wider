import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:wider/onboarding/providers/permission_providers.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  @override
  void initState() {
    super.initState();
  }

  Future<void> _checkAndRequestPermissions() async {
    final status = await Permission.location.request();
    ref.read(permissionStatusProvider.notifier).state = status;

    if (status.isDenied) {
      // Permission is denied
      if (mounted) {
        _showPermissionDeniedDialog();
      }
    } else if (status.isGranted) {
      // Permission is granted, navigate to debugger
      if (mounted) {
        Navigator.of(context).pushReplacementNamed('/debugger');
      }
    } else if (status.isPermanentlyDenied) {
      // Permission is denied forever
      if (mounted) {
        _showOpenSettingsDialog();
      }
    }
  }

  void _showPermissionDeniedDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Location Permission Required'),
        content: const Text(
          'Please enable location permission to detect WiFi information and captive portals. Try again?',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const OnboardingPage()),
              );
              _checkAndRequestPermissions();
            },
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  void _showOpenSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Enable Location'),
        content: const Text(
          'Please enable location permission in your app settings to continue.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              openAppSettings();
              Navigator.pop(context);
            },
            child: const Text('Open Settings'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final status = ref.watch(permissionStatusProvider);
    final colorScheme = Theme.of(context).colorScheme;
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;

    return WillPopScope(
      onWillPop: () async => false, // Prevent back navigation
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Step 2: Location Permission'),
          elevation: 0,
          centerTitle: true,
          automaticallyImplyLeading: false, // Remove back button
        ),
        body: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                isDarkMode ? colorScheme.tertiary : colorScheme.primary,
                colorScheme.secondary,
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Empty space
                  const SizedBox(height: 20),

                  // Content section with permission explanation
                  Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(
                            isDarkMode ? 0.1 : 0.2,
                          ),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.35),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 15,
                              spreadRadius: 0,
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colorScheme.primary.withOpacity(0.3),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.location_on_rounded,
                                size: 44,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              'Location Permission',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'We need location access to detect your current WiFi network and identify if a captive portal is present.\n\nThis helps us provide accurate network diagnostics.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.9),
                                height: 1.6,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                            const SizedBox(height: 20),
                            if (status != null)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: status.isGranted
                                      ? Colors.green.withOpacity(0.25)
                                      : Colors.orange.withOpacity(0.25),
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: status.isGranted
                                        ? Colors.green.withOpacity(0.6)
                                        : Colors.orange.withOpacity(0.6),
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      status.isGranted
                                          ? Icons.check_circle_rounded
                                          : Icons.info_rounded,
                                      color: status.isGranted
                                          ? Colors.green.shade200
                                          : Colors.orange.shade200,
                                      size: 22,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      status.isGranted
                                          ? 'Permission Granted'
                                          : 'Permission Pending',
                                      style: TextStyle(
                                        color: status.isGranted
                                            ? Colors.green.shade200
                                            : Colors.orange.shade200,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Button section
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: FilledButton.icon(
                      onPressed: status?.isGranted == true
                          ? () {
                              Navigator.of(
                                context,
                              ).pushReplacementNamed('/debugger');
                            }
                          : _checkAndRequestPermissions,
                      icon: status?.isGranted == true
                          ? const Icon(Icons.arrow_forward, size: 22)
                          : const Icon(Icons.lock_open, size: 22),
                      label: Text(
                        status?.isGranted == true
                            ? 'Continue to Debugger'
                            : 'Allow Location Access',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.5,
                        ),
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: colorScheme.primary,
                        foregroundColor: colorScheme.onPrimary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
