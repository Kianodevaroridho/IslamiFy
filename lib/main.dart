import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';

import 'repository/shalat_repository.dart';
import 'repository/doa_repository.dart';
import 'repository/quran_repository.dart';
import 'repository/husna_repository.dart';
import 'repository/ramadhan_repository.dart';
import 'viewmodel/shalat_view_model.dart';
import 'viewmodel/doa_view_model.dart';
import 'viewmodel/quran_view_model.dart';
import 'viewmodel/husna_view_model.dart';
import 'viewmodel/ramadhan_view_model.dart';
import 'view/home_page.dart';
import 'view/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ShalatRepository>(
          create: (_) => ShalatRepository(),
        ),
        Provider<DoaRepository>(
          create: (_) => DoaRepository(),
        ),
        Provider<HusnaRepository>(
          create: (_) => HusnaRepository(),
        ),
        Provider<QuranRepository>(
          create: (_) => QuranRepository(),
        ),
        ChangeNotifierProvider<ShalatViewModel>(
          create: (context) => ShalatViewModel(
            context.read<ShalatRepository>(),
          ),
        ),
        ChangeNotifierProvider<DoaViewModel>(
          create: (context) => DoaViewModel(
            context.read<DoaRepository>(),
          ),
        ),
        ChangeNotifierProvider<HusnaViewModel>(
          create: (context) => HusnaViewModel(
            context.read<HusnaRepository>(),
          ),
        ),
        ChangeNotifierProvider<QuranViewModel>(
          create: (context) => QuranViewModel(
            context.read<QuranRepository>(),
          ),
        ),
        Provider<RamadhanRepository>(
          create: (_) => RamadhanRepository(),
        ),
        ChangeNotifierProvider<RamadhanViewModel>(
          create: (context) => RamadhanViewModel(
            context.read<RamadhanRepository>(),
          ),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Muslim App',
        theme: ThemeData(
          useMaterial3: true,
          scaffoldBackgroundColor: const Color(0xFF1E1A14),
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1A1208),
            primary: const Color(0xFF1A1208),
            secondary: const Color(0xFFC9A96E),
            surface: const Color(0xFF1E1A14),
            brightness: Brightness.dark,
          ),
          textTheme: GoogleFonts.poppinsTextTheme(
            ThemeData.dark().textTheme,
          ).copyWith(
            headlineMedium: GoogleFonts.poppins(
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          appBarTheme: const AppBarTheme(
            centerTitle: true,
            backgroundColor: Color(0xFF1A1208),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          cardTheme: CardThemeData(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
              side: BorderSide(color: Colors.white.withValues(alpha: 0.05)),
            ),
            color: const Color(0xFF2A2218),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}
