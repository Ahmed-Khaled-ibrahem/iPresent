import 'dart:io';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../../../../models/notification_model.dart';
import '../../../../../providers/auto_attendance.dart';
import '../../../../../models/ble_device_model.dart';
import '../../../../../providers/ble_scanner_provider.dart';
import '../../../../../providers/notifications_provider.dart';
import '../../../../../providers/profile.dart';
import '../../../../../providers/courses_provider.dart';
import '../../../../../models/attendance_model.dart';

class BleScannerWidget extends ConsumerStatefulWidget {
  const BleScannerWidget({super.key});

  @override
  BleScannerWidgetState createState() => BleScannerWidgetState();
}

class BleScannerWidgetState extends ConsumerState<BleScannerWidget> {
  final Set<String> _processedSessions = {};

  @override
  void initState() {
    super.initState();
    _checkAndRequestPermissions();
  }

  Future<void> _checkAndRequestPermissions() async {
    if (Platform.isAndroid) {
      await [
        Permission.bluetoothScan,
        Permission.bluetoothConnect,
        Permission.location,
        Permission.locationWhenInUse,
      ].request();
    } else if (Platform.isIOS) {
      await [Permission.bluetooth, Permission.location].request();
    }
  }

  @override
  Widget build(BuildContext context) {
    final autoAttendanceAsync = ref.watch(autoAttendanceProvider);
    final isAutoAttendanceOn = autoAttendanceAsync.value ?? false;
    final isScanning = ref.watch(bleScanningProvider);
    final devicesAsync = ref.watch(firebaseDevicesProvider);
    final selected = ref.watch(selectedDeviceProvider);
    final scanResult = ref.watch(selectedScanResultProvider);

    ref.listen(selectedScanResultProvider, (prev, next) {
      if (next != null && next.proximity == BleProximity.close) {
        final profile = ref.read(profileProvider);
        if (profile == null) return;

        final activeSessionsAsync = ref.read(activeSessionsProvider);
        activeSessionsAsync.whenData((activeSessions) {
          for (final (course, session) in activeSessions) {
            final records = session.attendance.where((a) => a.userId == profile.id);
            final attendance = records.isEmpty ? null : records.first;

            final duration = session.endTime.difference(session.startTime);
            final threshold = session.startTime.add(
              Duration(milliseconds: (duration.inMilliseconds * (session.splitPercentage / 100)).round()),
            );
            final isFirstHalf = DateTime.now().isBefore(threshold);

            final needsFirstHalf = isFirstHalf && (attendance == null || !attendance.firstHalfAttended);
            final needsSecondHalf = !isFirstHalf && (attendance == null || !attendance.secondHalfAttended);

            if (needsFirstHalf || needsSecondHalf) {
              final spamKey = '${session.id}_${isFirstHalf ? '1' : '2'}';
              if (_processedSessions.contains(spamKey)) continue;
              _processedSessions.add(spamKey);

              debugPrint(
                '[AutoAttendance] Recording attendance for course: ${course.name}',
              );

              ref
                  .read(coursesRepositoryProvider)
                  .updateStudentAttendanceStatus(
                    courseId: course.id,
                    sessionId: session.id,
                    userId: profile.id,
                    status: AttendanceStatus.present,
                    isAutoScan: true,
                  );

              final willBePresent = (needsFirstHalf && attendance?.secondHalfAttended == true) || 
                                    (needsSecondHalf && attendance?.firstHalfAttended == true);
              
              final statusTitle = willBePresent ? 'Attendance recorded' : 'Partial attendance recorded';
              final statusMessage = willBePresent 
                  ? 'Attendance at ${course.name} has been fully recorded.' 
                  : (isFirstHalf 
                      ? 'First half marked for ${course.name}. Make sure to stay to mark the second half.'
                      : 'Second half marked for ${course.name}. However, the first half was missed.');

              final notifCtrl = ref.read(notificationsRepositoryProvider);
              final user = FirebaseAuth.instance.currentUser;
              notifCtrl.addNotification(
                NotificationModel(
                  id: 'd',
                  userId: user!.uid,
                  title: statusTitle,
                  message: statusMessage,
                  time: DateTime.now(),
                  isRead: false,
                ),
              );
            }
          }
        });
      }
    });

    return StreamBuilder<BluetoothAdapterState>(
      stream: FlutterBluePlus.adapterState,
      initialData: BluetoothAdapterState.unknown,
      builder: (context, snapshot) {
        final adapterState = snapshot.data;

        if (adapterState != null && adapterState != BluetoothAdapterState.on) {
          return const _EmptyState(
            message: 'Turn on the Bluetooth first to scan.',
          );
        }

        if (!isAutoAttendanceOn) {
          return const _EmptyState(message: 'Auto attendance is disabled.');
        }

        return devicesAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: Color(0xFF4C5BD4)),
          ),
          error: (e, _) => Center(
            child: Text(
              'Firebase error: $e',
              style: const TextStyle(color: Colors.redAccent),
            ),
          ),
          data: (devices) {
            if (devices.isEmpty) {
              return const _EmptyState(
                message: 'No devices registered in Firebase.',
              );
            }
            return Column(
              children: [
                if (selected != null)
                  _SelectedDeviceCard(
                    result: scanResult,
                    device: selected,
                    isScanning: isScanning,
                  ),
              ],
            );
          },
        );
      },
    );
  }
}

class _SelectedDeviceCard extends StatelessWidget {
  const _SelectedDeviceCard({
    required this.result,
    required this.device,
    required this.isScanning,
  });

  final ScannedBleResult? result;
  final FirebaseDevice device;
  final bool isScanning;

  @override
  Widget build(BuildContext context) {
    final proximity = result?.proximity;

    final (color, icon, bgColor) = switch (proximity) {
      BleProximity.close => (
        const Color(0xFF0ADD58),
        Icons.bluetooth_audio_sharp,
        const Color(0xFF052E16),
      ),
      BleProximity.exists => (
        const Color(0xFFF59E0B),
        Icons.bluetooth_audio_sharp,
        const Color(0xFF2D1B00),
      ),
      BleProximity.outOfRange => (
        const Color(0xFFEF4444),
        Icons.bluetooth_disabled_outlined,
        const Color(0xFF2D0A0A),
      ),
      null => (
        const Color(0xFF6B7280),
        Icons.bluetooth_searching_rounded,
        const Color(0xFF1A1D26),
      ),
    };

    final label =
        proximity?.label ?? (isScanning ? 'Scanning...' : 'Not Scanning');

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.2),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 26),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  device.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'attendance is auto',
                  style: const TextStyle(
                    color: Color(0xFFFFFFFF),
                    fontSize: 12,
                    fontFamily: 'monospace',
                  ),
                ),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.8),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: color.withValues(alpha: 0.5)),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Empty state ──────────────────────────────────────────────────────────────

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.2)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.bluetooth_searching_rounded,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Bluetooth Link',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
                Text(
                  message,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
