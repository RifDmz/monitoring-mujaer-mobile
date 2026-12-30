import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import '../models/water_data.dart';

class FirebaseService {
  final FirebaseDatabase database = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL:
    'https://monitoringmujaer-default-rtdb.asia-southeast1.firebasedatabase.app',
  );

  DatabaseReference get latestRef {
    return database.ref('devices/esp32-01/latest');
  }

  DatabaseReference get logsRef {
    return database.ref('devices/esp32-01/logs');
  }

  Stream<WaterData?> streamLatest() {
    return latestRef.onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null) {
        return null;
      }

      if (value is! Map) {
        return null;
      }

      return WaterData.fromMap(
        Map<dynamic, dynamic>.from(value),
      );
    });
  }

  Stream<List<WaterData>> streamLogs() {
    return logsRef.onValue.map((event) {
      final value = event.snapshot.value;

      if (value == null || value is! Map) {
        return <WaterData>[];
      }

      final rawMap = Map<dynamic, dynamic>.from(value);

      final data = rawMap.entries.map((entry) {
        return WaterData.fromMap(
          Map<dynamic, dynamic>.from(entry.value),
          key: entry.key.toString(),
        );
      }).toList();

      data.sort((a, b) => b.ts.compareTo(a.ts));

      return data;
    });
  }
}