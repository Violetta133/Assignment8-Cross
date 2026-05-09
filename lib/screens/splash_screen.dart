import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../providers.dart';
import '../utils/app_colors.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  static const _brandName = 'Vio Coffee';
  Timer? _typingTimer;
  Timer? _navigationTimer;
  String _visibleText = '';
  int _letterIndex = 0;

  @override
  void initState() {
    super.initState();
    _typingTimer = Timer.periodic(const Duration(milliseconds: 300), (timer) {
      if (_letterIndex >= _brandName.length) {
        timer.cancel();
        _navigationTimer = Timer(const Duration(milliseconds: 650), _openApp);
        return;
      }

      setState(() {
        _letterIndex++;
        _visibleText = _brandName.substring(0, _letterIndex);
      });
    });
  }

  void _openApp() {
    if (!mounted) return;

    final isLoggedIn = ref.read(authProvider).isLoggedIn;
    context.go(isLoggedIn ? '/' : '/login');
  }

  @override
  void dispose() {
    _typingTimer?.cancel();
    _navigationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kEspresso,
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              Color(0xFF160D08),
              Color(0xFF3A2114),
              Color(0xFF6F3F24),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 94,
                height: 94,
                decoration: BoxDecoration(
                  color: kMilk,
                  borderRadius: BorderRadius.circular(28),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.18),
                      blurRadius: 24,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: const Icon(
                  Icons.local_cafe_rounded,
                  color: kEspresso,
                  size: 48,
                ),
              ),
              const SizedBox(height: 28),
              Text(
                _visibleText,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 34,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
