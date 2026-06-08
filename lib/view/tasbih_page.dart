import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class TasbihPage extends StatefulWidget {
  final VoidCallback? onBack;
  const TasbihPage({super.key, this.onBack});

  @override
  State<TasbihPage> createState() => _TasbihPageState();
}

class _TasbihPageState extends State<TasbihPage> {
  int _counter = 0;
  int _target = 33;
  bool _vibrate = true;
  final List<int> _targets = [33, 99, 100, 0]; // 0 means unlimited

  void _increment() {
    setState(() {
      _counter++;
      if (_target > 0 && _counter > _target) {
        _counter = 1;
      }
    });

    if (_vibrate) {
      HapticFeedback.lightImpact();
      if (_target > 0 && _counter == _target) {
        HapticFeedback.vibrate();
      }
    }
  }

  void _reset() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF2A2218),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Reset Hitungan?', style: GoogleFonts.poppins(fontWeight: FontWeight.bold, color: Colors.white)),
        content: Text('Apakah Anda yakin ingin mengatur ulang hitungan ke nol?', style: GoogleFonts.poppins(color: Colors.white70)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Batal', style: GoogleFonts.poppins(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              setState(() => _counter = 0);
              Navigator.pop(context);
            },
            child: Text('Ya, Reset', style: GoogleFonts.poppins(color: Colors.redAccent, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF1A1208);
    const Color goldColor = Color(0xFFC9A96E);
    const Color bgColor = Color(0xFF1E1A14);
    final isTargetReached = _target > 0 && _counter == _target;

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildStickyHeader(primaryColor),

          // ── MAIN CONTENT ──
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 40),
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Target Selector
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2A2218),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: goldColor.withValues(alpha: 0.15)),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: _targets.map((t) {
                        final isSelected = _target == t;
                        return GestureDetector(
                          onTap: () => setState(() => _target = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected ? goldColor : Colors.transparent,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Text(
                              t == 0 ? '∞' : t.toString(),
                              style: GoogleFonts.poppins(
                                color: isSelected ? primaryColor : Colors.white.withValues(alpha: 0.6),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  // Main Counter Button
                  GestureDetector(
                    onTap: _increment,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        color: const Color(0xFF2A2218),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: goldColor.withValues(alpha: isTargetReached ? 0.3 : 0.05),
                            blurRadius: 40,
                            spreadRadius: 5,
                            offset: const Offset(0, 15),
                          ),
                        ],
                        border: Border.all(
                          color: isTargetReached ? goldColor : goldColor.withValues(alpha: 0.2),
                          width: 12,
                        ),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              _counter.toString(),
                              style: GoogleFonts.poppins(
                                fontSize: 90,
                                fontWeight: FontWeight.bold,
                                color: goldColor,
                              ),
                            ),
                            if (_target > 0)
                              Text(
                                '/ $_target',
                                style: GoogleFonts.poppins(
                                  fontSize: 18,
                                  color: Colors.white.withValues(alpha: 0.5),
                                  fontWeight: FontWeight.w600,
                                  letterSpacing: 1,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 60),
                  
                  // Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildControlBtn(
                        icon: _vibrate ? Icons.vibration_rounded : Icons.not_interested_rounded,
                        label: 'Getar',
                        onTap: () => setState(() => _vibrate = !_vibrate),
                        isActive: _vibrate,
                      ),
                      const SizedBox(width: 48),
                      _buildControlBtn(
                        icon: Icons.refresh_rounded,
                        label: 'Reset',
                        onTap: _reset,
                        isReset: true,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStickyHeader(Color primary) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF1A1208), Color(0xFF2C1F10), Color(0xFF161008)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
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
                            'Tasbih Digital',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Hitung Dzikir Anda',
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

  Widget _buildControlBtn({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
    bool isReset = false,
  }) {
    const Color goldColor = Color(0xFFC9A96E);
    final Color btnColor = isReset ? Colors.redAccent : (isActive ? goldColor : Colors.white38);
    
    return Column(
      children: [
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(20),
          child: Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: btnColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: btnColor.withValues(alpha: 0.2)),
            ),
            child: Icon(icon, color: btnColor, size: 28),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          label,
          style: GoogleFonts.poppins(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: btnColor,
          ),
        ),
      ],
    );
  }
}
