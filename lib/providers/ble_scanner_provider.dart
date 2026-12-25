import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../models/ble_device_model.dart';
import 'auto_attendance.dart';
import 'courses_provider.dart';

final firebaseDevicesProvider = StreamProvider<List<FirebaseDevice>>((ref) {
  final db = FirebaseDatabase.instance.ref('devices');
  debugPrint('[Firebase] Subscribing to /devices stream');

  return db.onValue.map((event) {
    final data = event.snapshot.value as Map<dynamic, dynamic>?;
    if (data == null) {
      debugPrint('[Firebase] /devices is empty');
      return <FirebaseDevice>[];
    }

    final devices = data.entries
        .map(
          (e) => FirebaseDevice.fromMap(
            e.key as String,
            e.value as Map<dynamic, dynamic>,
          ),
        )
        .toList();

    debugPrint(
      '[Firebase] Got ${devices.length} device(s): '
      '${devices.map((d) => d.name).join(', ')}',
    );
    return devices;
  });
});

// final selectedDeviceProvider = StateProvider<FirebaseDevice?>((ref) => null);
final selectedDeviceProvider = StateProvider<FirebaseDevice?>((ref) {
  final devicesAsync = ref.watch(firebaseDevicesProvider);
  final todaySessions = ref.watch(todaySessionsProvider);

  return devicesAsync.maybeWhen(
    data: (devices) {
      final room = todaySessions.maybeWhen(
        data: (sessions) => sessions.isNotEmpty ? sessions.first.$2.room : null,
        orElse: () => null,
      );

      if (room == null) return null;
      return devices.where((d) => d.name == room).firstOrNull;
    },
    orElse: () => null,
  );
});

// ─── BLE scanning toggle ──────────────────────────────────────────────────────

final bleScanningProvider = StateNotifierProvider<BleScanNotifier, bool>((ref) {
  final ctrl = BleScanNotifier(ref);

  ref.listen(autoAttendanceProvider, (prev, next) {
    next.whenData((d) {
      if (ctrl.mounted) {
        // Only start scan if Bluetooth is ON
        if (d && FlutterBluePlus.adapterStateNow == BluetoothAdapterState.on) {
          ctrl.setScanState(true);
        } else if (!d) {
          ctrl.setScanState(false);
        }
      }
    });
  });

  // Listen to Bluetooth adapter state to resume/stop scanning
  final sub = FlutterBluePlus.adapterState.listen((state) {
    final autoOn = ref.read(autoAttendanceProvider).value ?? false;
    if (state == BluetoothAdapterState.on && autoOn) {
      ctrl.setScanState(true);
    } else if (state != BluetoothAdapterState.on) {
      ctrl.setScanState(false);
    }
  });

  ref.onDispose(() {
    sub.cancel();
  });

  return ctrl;
});

class BleScanNotifier extends StateNotifier<bool> {
  BleScanNotifier(this._ref) : super(false);

  final Ref _ref;
  StreamSubscription? _scanSub;

  void toggle() {
    state ? stopScan() : startScan();
  }

  void setScanState(bool state) {
    if (state) {
      startScan();
    } else {
      stopScan();
    }
  }

  Future<void> startScan() async {
    debugPrint('[BLE] Starting continuous scan');
    if (!mounted) {
      return;
    }

    try {
      await FlutterBluePlus.startScan(
        timeout: const Duration(days: 1),
        androidUsesFineLocation: true,
        removeIfGone: Duration(seconds: 5),
        continuousUpdates: true,
      );
      state = true;

      _scanSub = FlutterBluePlus.onScanResults.listen((results) {
        _ref.read(bleScanResultsProvider.notifier).updateResults(results);
      });
    } catch (e) {
      debugPrint('[BLE] startScan error: $e');
      state = false;
    }
  }

  Future<void> stopScan() async {
    debugPrint('[BLE] Stopping scan');
    if (!mounted) {
      return;
    }
    await FlutterBluePlus.stopScan();
    await _scanSub?.cancel();
    _scanSub = null;
    state = false;
    debugPrint('[BLE] Scan stopped');
  }

  @override
  void dispose() {
    stopScan();
    super.dispose();
  }
}

// ─── Raw BLE scan results (mac → rssi) ───────────────────────────────────────

class ScanEntry {
  final int rssi;
  final DateTime lastSeen;
  ScanEntry(this.rssi, this.lastSeen);
}

final bleScanResultsProvider =
    StateNotifierProvider<BleScanResultsNotifier, Map<String, ScanEntry>>((ref) {
      return BleScanResultsNotifier();
    });

class BleScanResultsNotifier extends StateNotifier<Map<String, ScanEntry>> {
  BleScanResultsNotifier() : super({}) {
    _timer = Timer.periodic(const Duration(seconds: 3), (_) => _cleanUp());
  }

  Timer? _timer;

  void updateResults(List<ScanResult> results) {
    final updated = Map<String, ScanEntry>.from(state);
    final now = DateTime.now();

    for (final r in results) {
      final name = r.device.platformName;
      if (name.isEmpty) continue;

      final existing = updated[name];
      if (existing == null || existing.rssi != r.rssi) {
        // New device or RSSI changed → fresh detection
        updated[name] = ScanEntry(r.rssi, now);
        debugPrint(
          '[BLE] Updated device — Name: $name  RSSI: ${r.rssi} dBm',
        );
      }
    }
    state = updated;
  }

  void _cleanUp() {
    final now = DateTime.now();
    final previousCount = state.length;
    final filtered = Map<String, ScanEntry>.from(state);
    filtered.removeWhere((key, entry) => now.difference(entry.lastSeen).inSeconds > 10);
    
    if (filtered.length != previousCount) {
      debugPrint('[BLE] Cleaned up ${previousCount - filtered.length} stale results');
      state = filtered;
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

final selectedScanResultProvider = Provider<ScannedBleResult?>((ref) {
  final selected = ref.watch(selectedDeviceProvider);
  if (selected == null) return null;

  final scanMap = ref.watch(bleScanResultsProvider);
  final name = selected.name;
  final matchingScannedName = scanMap.keys.where((k) => k.startsWith(name)).firstOrNull;


  if (matchingScannedName == null) {
    debugPrint(
      '[Provider] Selected device "$name" not found in scan results',
    );
    return null;
  }

  final entry = scanMap[matchingScannedName]!;
  debugPrint(
    '[Provider] Selected "$name" (matched as "$matchingScannedName") — RSSI: ${entry.rssi} dBm  '
    'Proximity: ${rssiToProximity(entry.rssi).label}',
  );

  return ScannedBleResult(device: selected, rssi: entry.rssi);
});

/// Returns ALL firebase devices enriched with current BLE scan data.
final allScanResultsProvider = Provider<List<(FirebaseDevice, int?)>>((ref) {
  final devices = ref.watch(firebaseDevicesProvider).asData?.value ?? [];
  final scanMap = ref.watch(bleScanResultsProvider);
  return devices.map((d) {
    final matchingScannedName = scanMap.keys.where((k) => k.startsWith(d.name)).firstOrNull;
    final entry = matchingScannedName != null ? scanMap[matchingScannedName] : null;
    return (d, entry?.rssi);
  }).toList();
});
