import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/water_data.dart';
import '../services/firebase_service.dart';

class HomePage extends StatelessWidget {
  HomePage({super.key});

  final FirebaseService firebaseService = FirebaseService();

  final Color primaryColor = const Color(0xFF235B4E);
  final Color backgroundColor = const Color(0xFFF5FAF7);
  final Color normalColor = const Color(0xFF2DBE7E);
  final Color dangerColor = const Color(0xFFD94C3D);
  final Color softCardColor = const Color(0xFFE7EFEA);
  final Color creamCardColor = const Color(0xFFFFF7E8);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: StreamBuilder<WaterData?>(
          stream: firebaseService.streamLatest(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _errorView(snapshot.error.toString());
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            final data = snapshot.data;

            if (data == null) {
              return _emptyView();
            }

            final Color statusColor =
            data.harusDikuras ? dangerColor : normalColor;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MONITORING MUJAER',
                    style: TextStyle(
                      color: primaryColor,
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                  const SizedBox(height: 6),

                  Text(
                    'Monitoring kondisi air kolam ikan mujaer secara real-time',
                    style: TextStyle(
                      color: primaryColor.withOpacity(0.7),
                      fontSize: 14,
                    ),
                  ),

                  const SizedBox(height: 28),

                  Center(
                    child: Container(
                      width: 210,
                      height: 210,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white,
                        border: Border.all(
                          color: statusColor,
                          width: 10,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.10),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Padding(
                          padding: const EdgeInsets.all(18),
                          child: Text(
                            data.statusText,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: statusColor,
                              fontSize: 22,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Row(
                    children: [
                      Expanded(
                        child: _parameterCard(
                          title: 'pH',
                          value: data.ph.toStringAsFixed(2),
                          subtitle: 'Derajat keasaman air',
                          icon: Icons.water_drop,
                          background: Colors.white,
                          textColor: primaryColor,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: _parameterCard(
                          title: 'Suhu',
                          value: '${data.temp.toStringAsFixed(2)}°C',
                          subtitle: 'Temperatur air kolam',
                          icon: Icons.thermostat,
                          background: softCardColor,
                          textColor: primaryColor,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  _parameterCard(
                    title: 'Kandungan Logam (TDS)',
                    value: '${data.tds.toStringAsFixed(1)} ppm',
                    subtitle: 'Total padatan terlarut',
                    icon: Icons.grain,
                    background: primaryColor,
                    textColor: Colors.white,
                    fullWidth: true,
                  ),

                  const SizedBox(height: 14),

                  _parameterCard(
                    title: 'Turbidity',
                    value: '${data.ntu.toStringAsFixed(2)} NTU',
                    subtitle: 'Tingkat kekeruhan air',
                    icon: Icons.blur_on,
                    background: creamCardColor,
                    textColor: primaryColor,
                    fullWidth: true,
                  ),

                  const SizedBox(height: 18),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: const Color(0xFFE5E7EB)),
                    ),
                    child: Text(
                      'Terakhir update: ${DateFormat('dd MMM yyyy, HH:mm:ss').format(data.dateTime)}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: primaryColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _parameterCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color background,
    required Color textColor,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.07),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: textColor,
            size: 28,
          ),

          const SizedBox(height: 14),

          Text(
            title,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),

          const SizedBox(height: 14),

          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 25,
              fontWeight: FontWeight.w900,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            subtitle,
            style: TextStyle(
              color: textColor.withOpacity(0.75),
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyView() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Data belum tersedia.\n\nPastikan path Firebase devices/esp32-01/latest berisi data ph, temp, tds, ntu, dan ts.',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: primaryColor,
            fontSize: 14,
          ),
        ),
      ),
    );
  }

  Widget _errorView(String errorMessage) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Text(
          'Error Firebase:\n$errorMessage',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Colors.red,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}