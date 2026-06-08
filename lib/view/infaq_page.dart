import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../viewmodel/ramadhan_view_model.dart';
import '../model/ramadhan_models.dart';

class InfaqPage extends StatelessWidget {
  const InfaqPage({super.key});

  static const Color darkBrown = Color(0xFF1A1208);
  static const Color midBrown = Color(0xFF2C1F10);
  static const Color deepBrown = Color(0xFF161008);
  static const Color gold = Color(0xFFC9A96E);
  static const Color bgColor = Color(0xFF1E1A14);
  static const Color cardColor = Color(0xFF2A2218);

  static const List<String> kategoriList = [
    'Masjid',
    'Yatim',
    'Fakir Miskin',
    'Pendidikan',
    'Lainnya',
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          _buildStickyHeader(context),
          Expanded(
            child: Consumer<RamadhanViewModel>(
              builder: (context, vm, _) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ── Total Card ──
                      _buildTotalCard(vm),
                      const SizedBox(height: 24),

                      // ── List ──
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Riwayat Infaq',
                              style: GoogleFonts.poppins(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            '${vm.infaqLogs.length} transaksi',
                            style: GoogleFonts.poppins(
                              color: Colors.white.withValues(alpha: 0.5),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (vm.infaqLogs.isEmpty)
                        _buildEmptyState()
                      else
                        ...vm.infaqLogs.map((log) => Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: _buildInfaqCard(context, log, vm),
                            )),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: gold,
        icon: const Icon(Icons.add_rounded, color: darkBrown),
        label: Text(
          'Tambah',
          style: GoogleFonts.poppins(
            color: darkBrown,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildStickyHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkBrown, midBrown, deepBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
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
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Center(
                      child: Column(
                        children: [
                          Text(
                            'Catatan Infaq',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Catat infaq & sedekahmu',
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

  Widget _buildTotalCard(RamadhanViewModel vm) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [darkBrown, midBrown],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: gold.withValues(alpha: 0.15)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 15,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total Infaq',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.7),
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _formatRupiah(vm.totalInfaq),
            style: GoogleFonts.poppins(
              color: gold,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${vm.infaqLogs.length} kali berinfaq',
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(40),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: gold.withValues(alpha: 0.05),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.volunteer_activism_rounded,
                size: 56, color: gold.withValues(alpha: 0.4)),
          ),
          const SizedBox(height: 20),
          Text(
            'Belum Ada Catatan',
            style: GoogleFonts.poppins(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Tekan tombol + untuk mencatat\ninfaq atau sedekah',
            textAlign: TextAlign.center,
            style: GoogleFonts.poppins(
              color: Colors.white.withValues(alpha: 0.5),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfaqCard(
    BuildContext context,
    InfaqLog log,
    RamadhanViewModel vm,
  ) {
    String formattedDate = log.tanggal;
    try {
      final date = DateTime.parse(log.tanggal);
      formattedDate = DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (_) {}

    IconData kategoriIcon;
    switch (log.kategori) {
      case 'Masjid':
        kategoriIcon = Icons.mosque_rounded;
        break;
      case 'Yatim':
        kategoriIcon = Icons.child_care_rounded;
        break;
      case 'Fakir Miskin':
        kategoriIcon = Icons.people_rounded;
        break;
      case 'Pendidikan':
        kategoriIcon = Icons.school_rounded;
        break;
      default:
        kategoriIcon = Icons.volunteer_activism_rounded;
    }

    return Dismissible(
      key: Key(log.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: Colors.redAccent.withValues(alpha: 0.2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.delete_rounded, color: Colors.redAccent),
      ),
      onDismissed: (_) => vm.deleteInfaq(log.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: gold.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: gold.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(kategoriIcon, color: gold, size: 24),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.keterangan.isNotEmpty ? log.keterangan : log.kategori,
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontWeight: FontWeight.w600,
                      fontSize: 14,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: gold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          log.kategori,
                          style: GoogleFonts.poppins(
                            color: gold,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        formattedDate,
                        style: GoogleFonts.poppins(
                          color: Colors.white.withValues(alpha: 0.4),
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Text(
              _formatRupiah(log.jumlah),
              style: GoogleFonts.poppins(
                color: gold,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddDialog(BuildContext context) {
    final jumlahController = TextEditingController();
    final keteranganController = TextEditingController();
    String selectedKategori = 'Masjid';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          decoration: const BoxDecoration(
            color: Color(0xFF1E1A14), // bgColor
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(28),
              topRight: Radius.circular(28),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Handle bar
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: gold.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Tambah Infaq',
                  style: GoogleFonts.poppins(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 20),

                // Jumlah
                TextField(
                  controller: jumlahController,
                  keyboardType: TextInputType.number,
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Jumlah (Rp)',
                    labelStyle: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                    prefixIcon: const Icon(Icons.payments_rounded,
                        color: gold, size: 20),
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: gold.withValues(alpha: 0.1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: gold.withValues(alpha: 0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: gold, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Kategori chips
                Text(
                  'Kategori',
                  style: GoogleFonts.poppins(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: kategoriList.map((k) {
                    final isSelected = k == selectedKategori;
                    return GestureDetector(
                      onTap: () => setModalState(() => selectedKategori = k),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? gold
                              : gold.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(20),
                          border: isSelected
                              ? null
                              : Border.all(
                                  color: gold.withValues(alpha: 0.2)),
                        ),
                        child: Text(
                          k,
                          style: GoogleFonts.poppins(
                            color: isSelected ? darkBrown : gold,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Keterangan
                TextField(
                  controller: keteranganController,
                  style: GoogleFonts.poppins(fontSize: 14, color: Colors.white),
                  decoration: InputDecoration(
                    labelText: 'Keterangan (opsional)',
                    labelStyle: GoogleFonts.poppins(
                        color: Colors.white.withValues(alpha: 0.5), fontSize: 14),
                    prefixIcon: const Icon(Icons.notes_rounded,
                        color: gold, size: 20),
                    filled: true,
                    fillColor: cardColor,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: gold.withValues(alpha: 0.1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide: BorderSide(color: gold.withValues(alpha: 0.1)),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(16),
                      borderSide:
                          const BorderSide(color: gold, width: 1.5),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Save Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: () {
                      final jumlahStr = jumlahController.text.trim();
                      final jumlah = double.tryParse(jumlahStr);
                      if (jumlah == null || jumlah <= 0) {
                        ScaffoldMessenger.of(ctx).showSnackBar(
                          SnackBar(
                            content: Text('Masukkan jumlah yang valid',
                                style: GoogleFonts.poppins(color: Colors.white)),
                            backgroundColor: Colors.redAccent,
                          ),
                        );
                        return;
                      }

                      final log = InfaqLog(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        jumlah: jumlah,
                        tanggal:
                            DateFormat('yyyy-MM-dd').format(DateTime.now()),
                        keterangan: keteranganController.text.trim(),
                        kategori: selectedKategori,
                      );

                      context.read<RamadhanViewModel>().addInfaq(log);
                      Navigator.pop(ctx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: gold,
                      foregroundColor: darkBrown,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 0,
                    ),
                    child: Text(
                      'Simpan',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatRupiah(double amount) {
    if (amount == 0) return 'Rp 0';
    final formatted = amount.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
          (m) => '${m[1]}.',
        );
    return 'Rp $formatted';
  }
}
