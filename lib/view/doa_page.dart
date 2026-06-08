import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodel/doa_view_model.dart';
import '../model/doa_response.dart';

class DoaPage extends StatefulWidget {
  final VoidCallback? onBack;
  const DoaPage({super.key, this.onBack});

  @override
  State<DoaPage> createState() => _DoaPageState();
}

class _DoaPageState extends State<DoaPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  int? _expandedIndex;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DoaViewModel>().fetchAllDoa();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryColor = Color(0xFF1A1208);
    const Color goldColor = Color(0xFFC9A96E);
    const Color bgColor = Color(0xFF1E1A14);

    final vm = context.watch<DoaViewModel>();
    final filteredList = vm.doaList.where((d) =>
        d.judul.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER ──
          _buildStickyHeader(primaryColor),

          // ── CONTENT AREA ──
          Expanded(
            child: Builder(
              builder: (context) {
                if (vm.isLoading && vm.doaList.isEmpty) {
                  return const Center(child: CircularProgressIndicator(color: primaryColor));
                }

                if (vm.error != null && vm.doaList.isEmpty) {
                  return _buildErrorState(vm.error!, primaryColor);
                }

                if (filteredList.isEmpty) {
                  return _buildEmptyState();
                }

                return _buildDoaList(filteredList, primaryColor, goldColor);
              },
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
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              child: Column(
                children: [
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: widget.onBack,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Kumpulan Doa',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const Icon(Icons.auto_awesome_rounded, color: Colors.white, size: 20),
                      const SizedBox(width: 10),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 50,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) => setState(() => _searchQuery = value),
                      decoration: InputDecoration(
                        hintText: 'Cari Doa (Contoh: Doa Makan)...',
                        hintStyle: GoogleFonts.poppins(color: Colors.grey[400], fontSize: 13),
                        prefixIcon: const Icon(Icons.search, color: Color(0xFF1A1208), size: 20),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDoaList(List<DoaItem> list, Color primary, Color gold) {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      physics: const BouncingScrollPhysics(),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        final isExpanded = _expandedIndex == index;
        return _buildPremiumDoaCard(item, index, isExpanded, primary, gold);
      },
    );
  }

  Widget _buildPremiumDoaCard(DoaItem item, int index, bool isExpanded, Color primary, Color gold) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF2A2218),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: isExpanded ? gold.withValues(alpha: 0.2) : Colors.white.withValues(alpha: 0.05),
          width: 1.2,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: isExpanded ? 20 : 10,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header Part
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            onTap: () => setState(() => _expandedIndex = isExpanded ? null : index),
            leading: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [primary, Color(0xFF2C1F10)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(
                child: Text(
                  (index + 1).toString(),
                  style: GoogleFonts.poppins(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ),
            title: Text(
              item.judul,
              style: GoogleFonts.poppins(
                fontWeight: isExpanded ? FontWeight.bold : FontWeight.w600,
                fontSize: 14,
                color: Colors.white,
              ),
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.bookmark_border_rounded, color: Colors.white38, size: 20),
                const SizedBox(width: 8),
                AnimatedRotation(
                  turns: isExpanded ? 0.25 : 0,
                  duration: const Duration(milliseconds: 300),
                  child: Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: isExpanded ? gold : Colors.white38,
                    size: 16,
                  ),
                ),
              ],
            ),
          ),

          // Expanded Content
          AnimatedCrossFade(
            firstChild: const SizedBox(width: double.infinity),
            secondChild: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Divider(height: 1, color: Colors.white.withValues(alpha: 0.05)),
                  const SizedBox(height: 24),
                  // Arabic Section
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(24),
                      image: const DecorationImage(
                        image: NetworkImage('https://www.transparenttextures.com/patterns/islamic-art.png'),
                        opacity: 0.03,
                        repeat: ImageRepeat.repeat,
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          item.doa,
                          textAlign: TextAlign.right,
                          style: GoogleFonts.amiri(
                            fontSize: 28,
                            height: 1.8,
                            fontWeight: FontWeight.bold,
                            color: gold,
                          ),
                        ),
                        if (item.latin.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          Text(
                            item.latin,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.poppins(
                              fontStyle: FontStyle.italic,
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: 13,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  
                  // Terjemahan Section
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.03),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TERJEMAHAN',
                          style: GoogleFonts.poppins(
                            fontSize: 10,
                            fontWeight: FontWeight.w900,
                            color: gold.withValues(alpha: 0.4),
                            letterSpacing: 1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.artinya,
                          style: GoogleFonts.poppins(
                            color: Colors.white,
                            fontSize: 13,
                            height: 1.6,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            crossFadeState: isExpanded ? CrossFadeState.showSecond : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 300),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState(String error, Color primary) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_off_rounded, size: 64, color: Colors.redAccent),
          const SizedBox(height: 16),
          Text(error, textAlign: TextAlign.center, style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13)),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () => context.read<DoaViewModel>().fetchAllDoa(),
            style: ElevatedButton.styleFrom(backgroundColor: primary),
            child: const Text('Coba Lagi', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.search_off_rounded, size: 64, color: Colors.grey.withValues(alpha: 0.3)),
          const SizedBox(height: 16),
          Text(
            _searchQuery.isEmpty ? 'Data doa kosong' : 'Doa tidak ditemukan',
            style: GoogleFonts.poppins(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}
