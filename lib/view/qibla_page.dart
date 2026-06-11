import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_qiblah/flutter_qiblah.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'dart:math' as math;

class QiblaPage extends StatefulWidget {
  final VoidCallback? onBack;
  const QiblaPage({super.key, this.onBack});

  @override
  State<QiblaPage> createState() => _QiblaPageState();
}

class _QiblaPageState extends State<QiblaPage> {
  final _locationStreamController = StreamController<LocationStatus>.broadcast();

  @override
  void initState() {
    super.initState();
    _checkLocationStatus();
  }

  @override
  void dispose() {
    _locationStreamController.close();
    FlutterQiblah().dispose();
    super.dispose();
  }

  Future<void> _checkLocationStatus() async {
    try {
      // First check if location services (GPS) are enabled
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        _locationStreamController.sink.add(
          LocationStatus(false, LocationPermission.denied),
        );
        return;
      }

      // Check current permission status
      var permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        // Request permission
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.deniedForever) {
        // Open app settings so user can manually enable
        _locationStreamController.sink.add(
          LocationStatus(true, LocationPermission.deniedForever),
        );
        return;
      }

      _locationStreamController.sink.add(
        LocationStatus(serviceEnabled, permission),
      );
    } catch (e) {
      _locationStreamController.sink.add(
        LocationStatus(false, LocationPermission.denied),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color darkBrown = Color(0xFF1A1208);
    const Color midBrown = Color(0xFF2C1F10);
    const Color deepBrown = Color(0xFF161008);
    const Color goldColor = Color(0xFFC9A96E);
    const Color bgColor = Color(0xFF1E1A14);

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildStickyHeader(darkBrown, midBrown, deepBrown),

          // ── MAIN CONTENT ──
          Expanded(
            child: StreamBuilder<LocationStatus>(
              stream: _locationStreamController.stream,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator(color: Color(0xFFC9A96E)));
                }
                if (snapshot.data?.enabled == true) {
                  switch (snapshot.data!.status) {
                    case LocationPermission.always:
                    case LocationPermission.whileInUse:
                      return QiblahCompass(primary: darkBrown, gold: goldColor);
                    case LocationPermission.denied:
                      return _buildPermissionError(
                        "Akses lokasi ditolak",
                        "Aplikasi memerlukan izin lokasi untuk menentukan arah kiblat.",
                        onRetry: _checkLocationStatus,
                      );
                    case LocationPermission.deniedForever:
                      return _buildPermissionError(
                        "Akses lokasi ditolak permanen",
                        "Silakan aktifkan izin lokasi di pengaturan aplikasi.",
                        onRetry: () async {
                          await Geolocator.openAppSettings();
                          // Re-check after returning from settings
                          await Future.delayed(const Duration(seconds: 1));
                          _checkLocationStatus();
                        },
                        buttonText: "Buka Pengaturan",
                      );
                    default:
                      return const Center(child: Text("Status lokasi tidak diketahui", style: TextStyle(color: Colors.white70)));
                  }
                } else {
                  return _buildPermissionError(
                    "Layanan Lokasi Mati",
                    "Pastikan GPS Anda aktif untuk menggunakan fitur ini.",
                    onRetry: () async {
                      await Geolocator.openLocationSettings();
                      // Re-check after returning from settings
                      await Future.delayed(const Duration(seconds: 1));
                      _checkLocationStatus();
                    },
                    buttonText: "Aktifkan GPS",
                  );
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(Color dark, Color mid, Color deep) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [dark, mid, deep],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Opacity(
              opacity: 0.05,
              child: Image.network(
                'https://www.transparenttextures.com/patterns/islamic-art.png',
                repeat: ImageRepeat.repeat,
                color: Colors.white,
              ),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                    onPressed: widget.onBack,
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Arah Kiblat',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Temukan arah Ka\'bah',
                            style: GoogleFonts.poppins(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPermissionError(String title, String desc, {Function()? onRetry, String buttonText = "Coba Lagi"}) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 40),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: const Color(0xFF2C1F10),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.location_off_rounded, size: 64, color: Color(0xFFC9A96E)),
            ),
            const SizedBox(height: 32),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              desc,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white60,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 40),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: onRetry ?? _checkLocationStatus,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFC9A96E),
                  foregroundColor: const Color(0xFF1A1208),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  elevation: 0,
                ),
                child: Text(
                  buttonText,
                  style: GoogleFonts.poppins(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class QiblahCompass extends StatelessWidget {
  final Color primary;
  final Color gold;
  const QiblahCompass({super.key, required this.primary, required this.gold});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder(
      stream: FlutterQiblah.qiblahStream,
      builder: (context, AsyncSnapshot<QiblahDirection> snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFFC9A96E)));
        }

        if (snapshot.hasError) {
          return Center(child: Text("Error: ${snapshot.error}"));
        }

        if (!snapshot.hasData || snapshot.data == null) {
          return const Center(child: Text("Menunggu data kompas..."));
        }

        final qiblahDirection = snapshot.data!;

        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                // Outer Ring
                Container(
                  width: 320,
                  height: 320,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: primary.withValues(alpha: 0.1), width: 2),
                  ),
                ),
                
                // Compass Scale
                Transform.rotate(
                  angle: (qiblahDirection.direction * (math.pi / 180) * -1),
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.05),
                          blurRadius: 30,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Stack(
                      children: [
                        const Center(
                          child: Icon(Icons.compass_calibration_outlined, size: 240, color: Color(0xFFF0F4F3)),
                        ),
                        // Cardinal points
                        for (int i = 0; i < 4; i++)
                          Positioned.fill(
                            child: Transform.rotate(
                              angle: (i * 90) * (math.pi / 180),
                              child: Align(
                                alignment: Alignment.topCenter,
                                child: Padding(
                                  padding: const EdgeInsets.all(16.0),
                                  child: Text(
                                    ['N', 'E', 'S', 'W'][i],
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w900,
                                      color: i == 0 ? Colors.red : primary,
                                      fontSize: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),

                // Qibla Indicator (Mosque)
                Transform.rotate(
                  angle: (qiblahDirection.qiblah * (math.pi / 180) * -1),
                  child: SizedBox(
                    width: 220,
                    height: 220,
                    child: Stack(
                      children: [
                        Align(
                          alignment: Alignment.topCenter,
                          child: Column(
                            children: [
                              Icon(Icons.mosque_rounded, size: 40, color: gold),
                              const SizedBox(height: 4),
                              Container(
                                width: 4,
                                height: 80,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    begin: Alignment.topCenter,
                                    end: Alignment.bottomCenter,
                                    colors: [gold, Colors.transparent],
                                  ),
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Center Point
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 50),
            
            // Angle Card
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 24),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.03),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '${qiblahDirection.offset.toStringAsFixed(1)}°',
                    style: GoogleFonts.poppins(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: primary,
                      letterSpacing: -1,
                    ),
                  ),
                  Text(
                    'SUDUT KIBLAT',
                    style: GoogleFonts.poppins(
                      color: Colors.grey[400],
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}
