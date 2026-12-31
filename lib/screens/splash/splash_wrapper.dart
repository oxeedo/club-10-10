import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/auth_provider.dart';
import '../auth/auth_screen.dart';
import '../auth/field_access_setup_screen.dart';
import '../main_navigation_screen.dart';
import 'splash_screen.dart';
import 'pending_approval_screen.dart';

class SplashWrapper extends StatefulWidget {
  const SplashWrapper({super.key});

  @override
  State<SplashWrapper> createState() => _SplashWrapperState();
}

class _SplashWrapperState extends State<SplashWrapper> {
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _initApp();
  }

  Future<void> _initApp() async {
    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    await authProvider.loadUser();

    // Add a minimum splash screen duration
    await Future.delayed(const Duration(seconds: 2));

    if (mounted) {
      setState(() {
        _initialized = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) {
      return const SplashScreen();
    }

    final authProvider = Provider.of<AuthProvider>(context);
    
    if (authProvider.isAuthenticated) {
      if (authProvider.user?.isApproved == false) {
        return const PendingApprovalScreen();
      }
      if (authProvider.showFieldAccessSetup) {
        return const FieldAccessSetupScreen();
      }
      return const MainNavigationScreen();
    }

    return const AuthScreen();
  }
}
