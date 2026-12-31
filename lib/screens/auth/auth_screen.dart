import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../onboarding/access_help_screen.dart';
import '../../providers/auth_provider.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _loginController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _loginController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const textColor = Color(0xFF3B211E);
    const wine = Color(0xFF8F292C);
    const border = Color(0xFFE7CDB8);
    const muted = Color(0xFF76594D);

    return Scaffold(
      backgroundColor: const Color(0xFFFFF8EE),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 18),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight > 52
                      ? constraints.maxHeight - 52
                      : 0,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'GOEP',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 10,
                          height: 1,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.3,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Sign in',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 31,
                          height: 1,
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.8,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Use your GOEP work account.',
                        style: TextStyle(
                          color: Color(0xFF76594D),
                          fontSize: 12,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        height: 74,
                        padding: const EdgeInsets.fromLTRB(10, 8, 8, 8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF4E4D3),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'GOEP FIELD OPERATIONS',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 11,
                                      height: 1,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                  SizedBox(height: 5),
                                  Text(
                                    'Your assignments and field\nsubmissions in one place.',
                                    style: TextStyle(
                                      color: muted,
                                      fontSize: 10,
                                      height: 1.15,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              width: 56,
                              height: 56,
                              padding: const EdgeInsets.all(2),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8EE),
                                shape: BoxShape.circle,
                              ),
                              child: ClipOval(
                                child: Image.asset(
                                  'assets/img/logo-icon.png',
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 13),
                      const Text(
                        'Work email *',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      _buildField(
                        controller: _loginController,
                        hintText: 'name@example.invalid',
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 9),
                      const Text(
                        'Password *',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 5),
                      _buildField(
                        controller: _passwordController,
                        hintText: '********',
                        obscureText: true,
                      ),
                      const SizedBox(height: 11),
                      const Text(
                        'Need help?',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 11,
                          height: 1,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Contact your GOEP administrator',
                        style: TextStyle(color: muted, fontSize: 10, height: 1),
                      ),
                      const Spacer(),
                      Consumer<AuthProvider>(
                        builder: (context, authProvider, _) => Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (authProvider.authError != null) ...[
                              Text(
                                authProvider.authError!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 11,
                                ),
                              ),
                              const SizedBox(height: 7),
                            ],
                            SizedBox(
                              height: 48,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: wine,
                                  foregroundColor: Colors.white,
                                  alignment: Alignment.centerLeft,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                  ),
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(9),
                                  ),
                                  textStyle: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                                onPressed: authProvider.isLoading
                                    ? null
                                    : () => context.read<AuthProvider>().login(
                                        _loginController.text,
                                        _passwordController.text,
                                      ),
                                child: authProvider.isLoading
                                    ? const SizedBox(
                                        width: 18,
                                        height: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : const Text('Sign in'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: wine,
                            side: const BorderSide(color: border, width: 1),
                            alignment: Alignment.centerLeft,
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          onPressed: _openAccessHelp,
                          child: const Text('Get sign-in help'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  void _openAccessHelp() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AccessHelpScreen()),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String hintText,
    bool obscureText = false,
    TextInputType? keyboardType,
  }) {
    const textColor = Color(0xFF3B211E);
    const muted = Color(0xFF76594D);
    const border = Color(0xFFE7CDB8);
    const wine = Color(0xFF8F292C);

    return SizedBox(
      height: 44,
      child: TextField(
        controller: controller,
        obscureText: obscureText,
        keyboardType: keyboardType,
        textInputAction: obscureText
            ? TextInputAction.done
            : TextInputAction.next,
        autocorrect: false,
        enableSuggestions: !obscureText,
        style: TextStyle(
          color: textColor,
          fontSize: 12,
          letterSpacing: obscureText ? 2 : 0,
        ),
        decoration: InputDecoration(
          hintText: hintText,
          hintStyle: TextStyle(
            color: muted,
            fontSize: obscureText ? 10 : 11,
            letterSpacing: obscureText ? 2 : 0,
          ),
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 10),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(9),
            borderSide: const BorderSide(color: wine, width: 1.2),
          ),
        ),
      ),
    );
  }
}
