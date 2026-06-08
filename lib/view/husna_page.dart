import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../viewmodel/husna_view_model.dart';
import '../model/husna_response.dart';

class HusnaPage extends StatefulWidget {
  final VoidCallback? onBack;
  const HusnaPage({super.key, this.onBack});

  @override
  State<HusnaPage> createState() => _HusnaPageState();
}

class _HusnaPageState extends State<HusnaPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<HusnaViewModel>().fetchAllHusna();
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

    final vm = context.watch<HusnaViewModel>();
    
    final filteredList = vm.husnaList.where((h) =>
        h.latin.toLowerCase().contains(_searchQuery.toLowerCase()) ||
        h.indo.toLowerCase().contains(_searchQuery.toLowerCase())).toList();

    return Scaffold(
      backgroundColor: bgColor,
      body: Column(
        children: [
          // ── STICKY HEADER (STAYS AT TOP) ──
          _buildStickyHeader(primaryColor),

          // ── SCROLLABLE GRID ──
          Expanded(
            child: vm.isLoading && vm.husnaList.isEmpty
                ? const Center(child: CircularProgressIndicator(color: primaryColor))
                : _buildGridContent(filteredList, primaryColor, goldColor),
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
          // Islamic Pattern Overlay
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
                  // Top Title Bar
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white, size: 20),
                        onPressed: widget.onBack,
                      ),
                      Expanded(
                        child: Center(
                          child: Text(
                            'Asma\'ul Husna',
                            style: GoogleFonts.poppins(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 48), // Spacer to balance back button
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  // Search Bar inside Header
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
                        hintText: 'Cari Nama Allah...',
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

  Widget _buildGridContent(List<HusnaItem> list, Color primary, Color gold) {
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 30),
      physics: const BouncingScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.95,
      ),
      itemCount: list.length,
      itemBuilder: (context, index) {
        final item = list[index];
        return _buildHusnaGridCard(item, primary, gold);
      },
    );
  }

  Widget _buildHusnaGridCard(HusnaItem item, Color primary, Color gold) {
    return GestureDetector(
      onTap: () {
        if (context.read<HusnaViewModel>().isSelectionMode) {
          context.read<HusnaViewModel>().setCurrentIndex(int.parse(item.id) - 1);
          if (widget.onBack != null) {
            widget.onBack!();
          }
        } else {
          _showHusnaDetail(item, primary, gold);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: const Color(0xFF2A2218),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
          border: Border.all(color: gold.withValues(alpha: 0.15)),
        ),
        child: Stack(
          children: [

            // Content
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 10),
                  Text(
                    item.arab,
                    style: GoogleFonts.amiri(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: gold,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    item.latin.toUpperCase(),
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: gold,
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(
                      item.indo,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.poppins(
                        fontSize: 10,
                        color: Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showHusnaDetail(HusnaItem item, Color primary, Color gold) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (context) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.45,
          decoration: const BoxDecoration(
            color: Color(0xFF1E1A14),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(32),
              topRight: Radius.circular(32),
            ),
          ),
          child: Column(
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: gold.withValues(alpha: 0.3),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    children: [
                      Text(
                        item.id,
                        style: GoogleFonts.poppins(
                          color: gold,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.arab,
                        style: GoogleFonts.amiri(
                          fontSize: 56,
                          fontWeight: FontWeight.bold,
                          color: gold,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.latin.toUpperCase(),
                        style: GoogleFonts.poppins(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: gold,
                        ),
                      ),
                      const Divider(height: 40, color: Color(0xFF3A3020)),
                      Text(
                        item.indo,
                        textAlign: TextAlign.center,
                        style: GoogleFonts.poppins(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                          color: Colors.white.withValues(alpha: 0.8),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
