import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/financeiro_provider.dart';
import '../services/pin_service.dart';
import 'main_navigation_page.dart';
import 'pin_page.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});

  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fade;

  final PinService _pinService = PinService();

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fade = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeInOut,
    );

    _controller.forward();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _iniciarApp();
    });
  }

  Future<void> _iniciarApp() async {
    await context.read<FinanceiroProvider>().carregarTudo();

    await Future.delayed(const Duration(seconds: 2));

    final existePin = await _pinService.existePin();

    if (!mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => existePin
            ? const PinPage()
            : const MainNavigationPage(),
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B3D1E),
      body: Center(
        child: FadeTransition(
          opacity: _fade,
          child: const Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.account_balance_wallet,
                size: 72,
                color: Colors.white,
              ),
              SizedBox(height: 28),
              Text(
                'RGV Sistemas',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Soluções Financeiras',
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 36),
              CircularProgressIndicator(
                color: Colors.white,
              ),
              SizedBox(height: 18),
              Text(
                'A carregar dados...',
                style: TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
