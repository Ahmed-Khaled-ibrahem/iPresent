class FirebaseDevice {
  final String mac;
  final String name;

  const FirebaseDevice({required this.mac, required this.name});

  factory FirebaseDevice.fromMap(String mac, Map<dynamic, dynamic> data) {
    return FirebaseDevice(mac: mac, name: data['name'] as String? ?? 'Unknown');
  }
}

enum BleProximity { close, exists, outOfRange }

extension BleProximityX on BleProximity {
  String get label {
    switch (this) {
      case BleProximity.close:
        return 'Close';
      case BleProximity.exists:
        return 'In Range';
      case BleProximity.outOfRange:
        return 'Out of Range';
    }
  }
}

BleProximity rssiToProximity(int rssi) {
  if (rssi >= -60) return BleProximity.close;
  if (rssi >= -85) return BleProximity.exists;
  return BleProximity.outOfRange;
}

class ScannedBleResult {
  final FirebaseDevice device;
  final int rssi;

  const ScannedBleResult({required this.device, required this.rssi});

  BleProximity get proximity => rssiToProximity(rssi);
}
