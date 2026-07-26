// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Remote Controller contributors

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:remote_controller/data/repositories/core_repository.dart';
import 'package:remote_controller/data/services/window_chrome_service.dart';
import 'package:remote_controller/ui/features/home/view_models/home_view_model.dart';
import 'package:remote_controller/ui/features/home/views/home_view.dart';

class RemoteControllerApp extends StatefulWidget {
  const RemoteControllerApp({
    super.key,
    required this.coreRepository,
    this.windowChromeService = const WindowChromeService(),
  });

  final CoreRepository coreRepository;
  final WindowChromeService windowChromeService;

  @override
  State<RemoteControllerApp> createState() => _RemoteControllerAppState();
}

class _RemoteControllerAppState extends State<RemoteControllerApp> {
  late final HomeViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = HomeViewModel(widget.coreRepository)..initialize();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Remote Controller',
      // Keep the banner in debug/profile-like development runs so CPU and
      // memory measurements are not mistaken for release behavior.
      debugShowCheckedModeBanner: kDebugMode,
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        fontFamily: 'MiSans',
        colorScheme: const ColorScheme.dark(
          primary: Color(0xffe5aaa3),
          onPrimary: Color(0xff2a1715),
          secondary: Color(0xffb6e43a),
          surface: Color(0xff242019),
          onSurface: Color(0xfffff1e6),
          error: Color(0xffff8f86),
        ),
        scaffoldBackgroundColor: const Color(0xff191713),
        cardTheme: const CardThemeData(
          color: Color(0xff242019),
          margin: EdgeInsets.zero,
        ),
        dividerColor: const Color(0xff43382e),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xff1e1b16),
          labelStyle: const TextStyle(color: Color(0xff9d8f82)),
          hintStyle: const TextStyle(color: Color(0xff75695e)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xff43382e)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xff43382e)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xffe5aaa3)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xffe5aaa3),
            foregroundColor: const Color(0xff2a1715),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: const Color(0xffe5aaa3),
            side: const BorderSide(color: Color(0xff4f4036)),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
          ),
        ),
        useMaterial3: true,
      ),
      home: HomeView(
        viewModel: _viewModel,
        windowChromeService: widget.windowChromeService,
      ),
    );
  }
}
