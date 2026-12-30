class WaterData {
  final double ph;
  final double temp;
  final double tds;
  final double ntu;
  final int ts;
  final String? key;

  WaterData({
    required this.ph,
    required this.temp,
    required this.tds,
    required this.ntu,
    required this.ts,
    this.key,
  });

  factory WaterData.fromMap(Map<dynamic, dynamic> map, {String? key}) {
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is double) return value;
      if (value is int) return value.toDouble();
      return double.tryParse(value.toString()) ?? 0.0;
    }

    int toInt(dynamic value) {
      if (value == null) return 0;
      if (value is int) return value;
      return int.tryParse(value.toString()) ?? 0;
    }

    return WaterData(
      ph: toDouble(map['ph']),
      temp: toDouble(map['temp']),
      tds: toDouble(map['tds']),
      ntu: toDouble(map['ntu']),
      ts: toInt(map['ts']),
      key: key,
    );
  }

  DateTime get dateTime {
    return DateTime.fromMillisecondsSinceEpoch(ts);
  }

  bool get harusDikuras {
    final roundedPh = double.parse(ph.toStringAsFixed(2));
    final roundedTemp = double.parse(temp.toStringAsFixed(2));
    final roundedTds = double.parse(tds.toStringAsFixed(1));
    final roundedNtu = double.parse(ntu.toStringAsFixed(2));

    return roundedPh < 4 ||
        roundedPh > 11 ||
        roundedTemp < 20 ||
        roundedTemp > 27 ||
        roundedTds > 42042 ||
        roundedNtu > 4;
  }

  String get statusText {
    if (harusDikuras) {
      return 'AIR HARUS DIKURAS';
    }

    return 'KONDISI AIR NORMAL';
  }
}