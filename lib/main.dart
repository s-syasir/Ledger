import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'features/lock/lock_gate.dart';
import 'home_shell.dart';

void main() {
  runApp(const ProviderScope(child: LedgerApp()));
}

class LedgerApp extends StatelessWidget {
  const LedgerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ledger',
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF00695C), // matches the clipboard-icon teal
        useMaterial3: true,
        // Same fix as Fork/Spine got: M3's default light surface off this
        // seed is still near-white, so give it an explicit teal-tinted
        // background and an AppBar in the icon's actual color.
        scaffoldBackgroundColor: const Color(0xFFE3EEEC),
        appBarTheme: const AppBarTheme(backgroundColor: Color(0xFF00695C), foregroundColor: Colors.white),
      ),
      // Dark mode left to Material 3's auto-derived palette from the same
      // seed - no hand-picked overrides here, unlike the light theme.
      darkTheme: ThemeData(colorSchemeSeed: const Color(0xFF00695C), useMaterial3: true, brightness: Brightness.dark),
      home: const LockGate(child: HomeShell()),
    );
  }
}
