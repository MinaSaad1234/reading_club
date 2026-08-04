import 'dart:math' as math;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../services/firebase_service.dart';

import 'onboarding_screen.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> with TickerProviderStateMixin {
  bool isLogin = true;
  bool showPassword = false;
  bool isLoading = false;
  
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _floatController.dispose();
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final email = _emailController.text.trim();
    final pass = _passwordController.text.trim();
    final name = _nameController.text.trim();

    if (email.isEmpty || pass.isEmpty || (!isLogin && name.isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please fill out all fields.'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }

    setState(() => isLoading = true);
    try {
      if (isLogin) {
        UserCredential cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: email,
          password: pass,
        );
        if (cred.user != null) {
          FirebaseService().createUserDocument(cred.user!.uid, cred.user!.displayName ?? '');
        }
      } else {
        UserCredential cred = await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: pass,
        );
        cred.user?.updateDisplayName(name); // non-blocking
        FirebaseService().createUserDocument(cred.user!.uid, name); // non-blocking
      }
      if (mounted) Navigator.pushReplacementNamed(context, '/main');
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = e.message ?? 'Authentication failed.';
        if (e.code == 'user-not-found') msg = 'No user found for that email.';
        else if (e.code == 'wrong-password') msg = 'Wrong password provided.';
        else if (e.code == 'email-already-in-use') msg = 'An account already exists for that email.';
        else if (e.code == 'invalid-email') msg = 'Please enter a valid email address.';
        else if (e.code == 'weak-password') msg = 'Your password is too weak.';
        
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('An unexpected error occurred. Please try again.'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content: Text('Please enter your email address first.'),
        backgroundColor: Colors.red,
        behavior: SnackBarBehavior.floating,
      ));
      return;
    }
    
    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Password reset email sent! Check your inbox.'),
          backgroundColor: Color(0xFF1A6B58),
          behavior: SnackBarBehavior.floating,
        ));
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        String msg = e.message ?? 'Error sending reset email.';
        if (e.code == 'user-not-found') msg = 'No user found for that email.';
        
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(msg),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
        ));
      }
    }
  }

  Future<void> _signInWithGoogle() async {
    setState(() => isLoading = true);
    try {
      UserCredential cred;
      if (kIsWeb) {
        final googleProvider = GoogleAuthProvider();
        cred = await FirebaseAuth.instance.signInWithPopup(googleProvider);
      } else {
        await GoogleSignIn().signOut();
        final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
        if (googleUser == null) {
          if (mounted) setState(() => isLoading = false);
          return;
        }
        final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
        final AuthCredential credential = GoogleAuthProvider.credential(
          accessToken: googleAuth.accessToken,
          idToken: googleAuth.idToken,
        );
        cred = await FirebaseAuth.instance.signInWithCredential(credential);
      }
      if (cred.user != null) {
        FirebaseService().createUserDocument(cred.user!.uid, cred.user!.displayName ?? '');
      }
      if (mounted) Navigator.pushReplacementNamed(context, '/main');
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(e.toString()),
          backgroundColor: Colors.red,
        ));
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }


  final String googleSvg = '''
<svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">
  <path fill="#4285F4" d="M22.56 12.25c0-.78-.07-1.53-.2-2.25H12v4.26h5.92c-.26 1.37-1.04 2.53-2.21 3.31v2.77h3.57c2.08-1.92 3.28-4.74 3.28-8.09z"/>
  <path fill="#34A853" d="M12 23c2.97 0 5.46-.98 7.28-2.66l-3.57-2.77c-.98.66-2.23 1.06-3.71 1.06-2.86 0-5.29-1.93-6.16-4.53H2.18v2.84C3.99 20.53 7.7 23 12 23z"/>
  <path fill="#FBBC05" d="M5.84 14.09c-.22-.66-.35-1.36-.35-2.09s.13-1.43.35-2.09V7.07H2.18C1.43 8.55 1 10.22 1 12s.43 3.45 1.18 4.93l3.66-2.84z"/>
  <path fill="#EA4335" d="M12 5.38c1.62 0 3.06.56 4.21 1.64l3.15-3.15C17.45 2.09 14.97 1 12 1 7.7 1 3.99 3.47 2.18 7.07l3.66 2.84c.87-2.6 3.3-4.53 6.16-4.53z"/>
</svg>
''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A1A14),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: SizedBox(
              height: 200,
              child: Stack(
                children: [
                  // Glow
                  Container(
                    decoration: const BoxDecoration(
                      gradient: RadialGradient(
                        center: Alignment.topCenter,
                        radius: 1.2,
                        colors: [Color(0x551A6B58), Colors.transparent],
                      ),
                    ),
                  ),
                  // Grid
                  Opacity(
                    opacity: 0.1,
                    child: CustomPaint(
                      size: const Size(double.infinity, 200),
                      painter: GridPainter(),
                    ),
                  ),
                  // Floating Cards
                  _buildMiniCard('☕', left: 30, top: 32, rot: -18, delayOffset: 0.0, bg: const [Color(0xFF0B3D2E), Color(0xFF061F16)], border: const Color(0xFF2A8A72)),
                  _buildMiniCard('🧬', left: 80, top: 96, rot: 10, delayOffset: 0.5, bg: const [Color(0xFF251A3A), Color(0xFF180F28)], border: const Color(0xFF6E5FAD)),
                  _buildMiniCard('🏆', right: 30, top: 24, rot: 16, delayOffset: 0.3, bg: const [Color(0xFF2A1F00), Color(0xFF1A1200)], border: const Color(0xFFC98A0A)),
                  _buildMiniCard('🔭', right: 80, top: 100, rot: -10, delayOffset: 0.7, bg: const [Color(0xFF1A2840), Color(0xFF0F1C30)], border: const Color(0xFF5B8FD4)),
                  // Center Logo
                  Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(colors: [Color(0xFF1A6B58), Color(0xFF2A8A72)]),
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: const [BoxShadow(color: Color(0x881A6B58), blurRadius: 28)],
                          ),
                          child: const Icon(Icons.book, color: Colors.white, size: 28),
                        ),
                        const SizedBox(height: 8),
                        const Text('Head First Java', style: TextStyle(color: Color(0xFFFEFAF3), fontSize: 13, fontWeight: FontWeight.w900)),
                        const Text('READING CLUB', style: TextStyle(color: Color(0x88E6F5F1), fontSize: 10, letterSpacing: 2, fontWeight: FontWeight.w500)),
                      ],
                    ),
                  ),
                  // Bottom fade
                  Positioned(
                    bottom: 0, left: 0, right: 0, height: 48,
                    child: Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter, end: Alignment.bottomCenter,
                          colors: [Colors.transparent, Color(0xFF0A1A14)],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                // Tab switcher
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: const Color(0xFF141414),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFF2A2A2A)),
                  ),
                  child: Row(
                    children: [
                      _buildTab('Sign In', true),
                      _buildTab('Sign Up', false),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  isLogin ? 'Welcome back 👋' : 'Join the club 🚀',
                  style: const TextStyle(color: Color(0xFFFEFAF3), fontSize: 20, fontWeight: FontWeight.w900),
                ),
                const SizedBox(height: 4),
                Text(
                  isLogin ? 'Sign in to continue your reading journey.' : 'Create your account and start reading.',
                  style: const TextStyle(color: Color(0xFF666666), fontSize: 12),
                ),
                const SizedBox(height: 24),

                if (!isLogin) ...[
                  _buildInputLabel('FULL NAME'),
                  _buildInput(Icons.person_outline, 'Layla Al-Rashid', _nameController),
                  const SizedBox(height: 16),
                ],

                _buildInputLabel('EMAIL ADDRESS'),
                _buildInput(Icons.mail_outline, 'you@example.com', _emailController),
                const SizedBox(height: 16),

                _buildInputLabel('PASSWORD'),
                _buildInput(Icons.lock_outline, '••••••••', _passwordController, isPassword: true),

                if (isLogin)
                  Align(
                    alignment: Alignment.centerRight,
                    child: Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: GestureDetector(
                        onTap: _resetPassword,
                        child: const Text('Forgot password?', style: TextStyle(color: Color(0xFF1A6B58), fontSize: 11, fontWeight: FontWeight.w500)),
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                // Primary Button
                GestureDetector(
                  onTap: isLoading ? null : _submit,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [Color(0xFF1A6B58), Color(0xFF2A8A72)]),
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: const [BoxShadow(color: Color(0x551A6B58), blurRadius: 20, offset: Offset(0, 4))],
                    ),
                    child: Center(
                      child: isLoading
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : Text(
                            isLogin ? 'Sign In' : 'Create Account',
                            style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w900),
                          ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // Divider
                Row(
                  children: [
                    Expanded(child: Container(height: 1, color: const Color(0xFF2A2A2A))),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text('or continue with', style: TextStyle(color: Color(0xFF444444), fontSize: 11, fontWeight: FontWeight.w500)),
                    ),
                    Expanded(child: Container(height: 1, color: const Color(0xFF2A2A2A))),
                  ],
                ),
                const SizedBox(height: 16),

                // Google Button
                GestureDetector(
                  onTap: isLoading ? null : _signInWithGoogle,
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFF141414),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvgPicture.string(googleSvg, width: 18, height: 18),
                        const SizedBox(width: 10),
                        const Text('Continue with Google', style: TextStyle(color: Color(0xFFFEFAF3), fontSize: 13, fontWeight: FontWeight.w600)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                // Bottom switch
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(isLogin ? "Don't have an account? " : "Already a member? ", style: const TextStyle(color: Color(0xFF555555), fontSize: 12)),
                    GestureDetector(
                      onTap: () => setState(() => isLogin = !isLogin),
                      child: Text(
                        isLogin ? "Sign up free" : "Sign in",
                        style: const TextStyle(color: Color(0xFF1A6B58), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
              ]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTab(String text, bool targetLogin) {
    final active = isLogin == targetLogin;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => isLogin = targetLogin),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            gradient: active ? const LinearGradient(colors: [Color(0xFF1A6B58), Color(0xFF2A8A72)]) : null,
            borderRadius: BorderRadius.circular(12),
            boxShadow: active ? const [BoxShadow(color: Color(0x441A6B58), blurRadius: 12, offset: Offset(0, 2))] : null,
          ),
          child: Center(
            child: Text(text, style: TextStyle(color: active ? Colors.white : const Color(0xFF555555), fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ),
      ),
    );
  }

  Widget _buildInputLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(text, style: const TextStyle(color: Color(0xFF888888), fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1)),
    );
  }

  Widget _buildInput(IconData icon, String placeholder, TextEditingController controller, {bool isPassword = false}) {
    return Container(
      height: 48,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: const Color(0xFF141414),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A2A2A), width: 1.5),
      ),
      child: Row(
        children: [
          Icon(icon, color: const Color(0xFF555555), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: TextField(
              controller: controller,
              obscureText: isPassword && !showPassword,
              style: const TextStyle(color: Color(0xFFFEFAF3), fontSize: 14),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle: const TextStyle(color: Color(0xFF555555)),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (isPassword)
            GestureDetector(
              onTap: () => setState(() => showPassword = !showPassword),
              child: Icon(showPassword ? Icons.visibility_off : Icons.visibility, color: const Color(0xFF555555), size: 18),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniCard(String emoji, {double? left, double? right, double? top, required double rot, required double delayOffset, required List<Color> bg, required Color border}) {
    return AnimatedFloatingCard(
      controller: _floatController,
      left: left, right: right, top: top,
      angle: rot * math.pi / 180,
      delayOffset: delayOffset,
      child: Container(
        width: 44, height: 60,
        decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: bg),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: border.withOpacity(0.27), width: 1.0),
          boxShadow: const [BoxShadow(color: Color(0x55000000), blurRadius: 18, offset: Offset(0, 6))],
        ),
        child: Center(child: Text(emoji, style: const TextStyle(fontSize: 18))),
      ),
    );
  }
}

class GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFF1A6B58)
      ..strokeWidth = 0.5;

    for (double y = 0; y < size.height; y += 50) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
    for (double x = 0; x < size.width; x += 56) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
