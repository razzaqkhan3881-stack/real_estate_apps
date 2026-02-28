import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/my_elevatedbutton.dart';
import 'package:real_estate_apps/core/widgets/my_textbutton.dart';
import 'package:real_estate_apps/core/widgets/my_textinputfield.dart';
import 'package:real_estate_apps/features/auth/presentation/screens/signup_screen.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/agent_dashboard.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _rememberMe = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loginUser() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final AuthResponse response =
          await Supabase.instance.client.auth.signInWithPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      );

      final supabaseUser = response.user;
      if (supabaseUser == null) {
        _showSnack('Login failed. Check your credentials.');
        return;
      }

      final data = await Supabase.instance.client
          .from('users')
          .select('role')
          .eq('id', supabaseUser.id)
          .maybeSingle();

      if (data == null) {
        _showSnack('User role not found in database');
        return;
      }

      final role = (data)['role'] as String?;

      if (!mounted) return;

      if (role == 'buyer') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => UserDashBoardScreen(userId: supabaseUser.id),
          ),
        );
      } else if (role == 'agent') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => AgentDashboardScreen(userId: supabaseUser.id),
          ),
        );
      } else {
        _showSnack('Unknown user role');
      }
    } catch (e) {
      _showSnack('Error: $e');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _showSnack(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.black),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                const Text(
                  "Welcome Back",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E293B),
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  "Sign in to continue your property search",
                  style: TextStyle(color: Color(0xFF64748B), fontSize: 16),
                ),
                const SizedBox(height: 40),
                MyTextInputField(
                  label: "Email",
                  hint: "your@email.com",
                  controller: _emailController,
                  prefixIcon: const Icon(Icons.email_outlined),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Enter a valid email'
                      : null,
                ),
                const SizedBox(height: 20),
                MyTextInputField(
                  label: "Password",
                  hint: "Enter your password",
                  isPassword: true,
                  controller: _passwordController,
                  prefixIcon: const Icon(Icons.lock_outline),
                  validator: (v) => (v == null || v.length < 6)
                      ? 'Password must be 6+ characters'
                      : null,
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    SizedBox(
                      height: 24,
                      width: 24,
                      child: Checkbox(
                        value: _rememberMe,
                        activeColor: const Color(0xFF2D68FF),
                        onChanged: (v) => setState(() => _rememberMe = v!),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text("Remember Me"),
                    const Spacer(),
                    MyTextButton(text: "Forgot?", onTap: () {}),
                  ],
                ),
                const SizedBox(height: 30),
                MyElevatedButton(
                  text: _isLoading ? "Signing In..." : "Sign In",
                  onTap: _isLoading ? null : _loginUser,
                  backgroundColor: const Color(0xFF2D68FF),
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 56,
                  borderRadius: 12,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      offset: const Offset(0, 2),
                      blurRadius: 6,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      "Don't have an account?",
                      style: TextStyle(fontSize: 16),
                    ),
                    MyTextButton(
                      text: "Sign Up",
                      fontWeight: FontWeight.bold,
                      textColor: const Color(0xFF2D68FF),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 4),
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const SignUpScreen()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                const Row(
                  children: [
                    Expanded(child: Divider(thickness: 1)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text("or"),
                    ),
                    Expanded(child: Divider(thickness: 1)),
                  ],
                ),
                const SizedBox(height: 20),
                OutlinedButton.icon(
                  onPressed: () {},
                  icon: const Icon(Icons.g_mobiledata_rounded, size: 30),
                  label: const Text(
                    "Continue with Google",
                    style: TextStyle(color: Colors.black, fontSize: 16),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 56),
                    side: const BorderSide(color: Color(0xFFE2E8F0)),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
