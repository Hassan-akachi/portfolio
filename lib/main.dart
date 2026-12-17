import 'package:flutter/material.dart';

import 'content/views.dart';
import 'phone/phone_shell.dart';
import 'windows/desktop.dart';

void main() => runApp(const PortfolioApp());

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'Hassan Sorunke · Portfolio',
    debugShowCheckedModeBanner: false,
    theme: ThemeData(useMaterial3: true, fontFamily: 'Inter', colorScheme: ColorScheme.fromSeed(seedColor: accent)),
    home: const _Home(),
  );
}

/// Phones get the Android home screen; wider screens get the Windows 11 desktop.
class _Home extends StatelessWidget {
  const _Home();

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.sizeOf(context).width;
    return w < 700 ? const PhoneShell() : const WindowsDesktop();
  }
}
