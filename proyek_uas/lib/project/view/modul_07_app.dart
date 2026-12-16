import 'package:flutter/material.dart';

import '../model&data/repository_tugas_memori.dart';
import '../model&data/sumber_tugas_memori.dart';
import '../model&data/repository_tugas.dart';
import '../view model/view_model_daftar_tugas.dart';
import 'daftar_tugas_screen.dart';

class Modul07App extends StatefulWidget {
  const Modul07App({super.key});

  @override
  State<Modul07App> createState() => _Modul07AppState();
}

class _Modul07AppState extends State<Modul07App> {
  late final SumberTugasMemori _sumber = SumberTugasMemori();
  late final RepositoriTugasMemori _repositoriKonkret = RepositoriTugasMemori(_sumber);
  late final RepositoriTugas _repositori = _repositoriKonkret;
  late final ViewModelDaftarTugas _viewModel = ViewModelDaftarTugas(_repositori);

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const warnaUtama = Color(0xFF2563EB);
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'TaskFlow - Manajemen Tugas',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: warnaUtama, brightness: Brightness.light),
        scaffoldBackgroundColor: const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF172B4D),
          elevation: 0,
          surfaceTintColor: Colors.transparent,
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFFF8FAFC),
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 15),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: warnaUtama, width: 1.6)),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(11))),
        ),
      ),
      home: DaftarTugasScreen(viewModel: _viewModel),
    );
  }
}
