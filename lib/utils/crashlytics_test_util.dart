import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/material.dart';

/// Crashlytics Test Utility
///
/// This utility helps test Firebase Crashlytics integration.
/// Use this class during development to verify crash reporting is working.
class CrashlyticsTestUtil {
  /// Check if Crashlytics is enabled
  static Future<bool> isCrashlyticsEnabled() async {
    try {
      return await FirebaseCrashlytics.instance.isCrashlyticsCollectionEnabled;
    } catch (e) {
      debugPrint('Error checking Crashlytics status: $e');
      return false;
    }
  }

  /// Toggle Crashlytics collection (for user consent/privacy)
  static Future<void> setCrashlyticsEnabled(bool enabled) async {
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(enabled);
  }

  /// Log a test message to Crashlytics
  static void logTestMessage(String message) {
    FirebaseCrashlytics.instance.log('TEST: $message');
  }

  /// Set custom key for debugging
  static void setTestKey(String key, dynamic value) {
    if (value is String) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    } else if (value is int) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    } else if (value is double) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    } else if (value is bool) {
      FirebaseCrashlytics.instance.setCustomKey(key, value);
    }
  }

  /// Record a non-fatal test error
  static Future<void> recordTestError() async {
    try {
      throw Exception('This is a test non-fatal error');
    } catch (error, stackTrace) {
      await FirebaseCrashlytics.instance.recordError(
        error,
        stackTrace,
        reason: 'Testing Crashlytics non-fatal error reporting',
        fatal: false,
      );
      debugPrint('Test error recorded to Crashlytics');
    }
  }

  /// Force a crash (USE WITH CAUTION - This will crash the app!)
  static void forceCrash() {
    FirebaseCrashlytics.instance.crash();
  }

  /// Throw a test exception (USE WITH CAUTION - This will crash the app!)
  static void throwTestException() {
    throw Exception('Test Exception for Crashlytics');
  }

  /// Send all unsent reports immediately
  static Future<void> sendUnsentReports() async {
    await FirebaseCrashlytics.instance.sendUnsentReports();
    debugPrint('Unsent reports sent to Crashlytics');
  }

  /// Delete unsent reports
  static Future<void> deleteUnsentReports() async {
    await FirebaseCrashlytics.instance.deleteUnsentReports();
    debugPrint('Unsent reports deleted');
  }

  /// Display a test dialog with crash testing options (for debug builds only)
  static void showTestDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crashlytics Test Menu'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                '⚠️ WARNING: Some options will crash the app!',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildTestButton(
                context,
                'Log Test Message',
                () {
                  logTestMessage('Test button pressed at ${DateTime.now()}');
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Test message logged')),
                  );
                },
              ),
              _buildTestButton(
                context,
                'Record Non-Fatal Error',
                () async {
                  await recordTestError();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Non-fatal error recorded')),
                  );
                },
              ),
              _buildTestButton(
                context,
                'Send Unsent Reports',
                () async {
                  await sendUnsentReports();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Reports sent')),
                  );
                },
              ),
              _buildTestButton(
                context,
                'Check Status',
                () async {
                  final isEnabled = await isCrashlyticsEnabled();
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                          'Crashlytics: ${isEnabled ? 'Enabled' : 'Disabled'}'),
                    ),
                  );
                },
              ),
              const Divider(),
              const Text(
                '🚨 DANGER ZONE',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
              _buildDangerButton(
                context,
                'Force Crash',
                () {
                  Navigator.pop(context);
                  forceCrash();
                },
              ),
              _buildDangerButton(
                context,
                'Throw Exception',
                () {
                  Navigator.pop(context);
                  throwTestException();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  static Widget _buildTestButton(
    BuildContext context,
    String label,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          child: Text(label),
        ),
      ),
    );
  }

  static Widget _buildDangerButton(
    BuildContext context,
    String label,
    VoidCallback onPressed,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: () {
            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text('⚠️ Confirm Action'),
                content: Text('This will crash the app. Continue?'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  TextButton(
                    onPressed: () {
                      Navigator.pop(context);
                      onPressed();
                    },
                    child: const Text(
                      'Crash App',
                      style: TextStyle(color: Colors.red),
                    ),
                  ),
                ],
              ),
            );
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          child: Text(label),
        ),
      ),
    );
  }
}
