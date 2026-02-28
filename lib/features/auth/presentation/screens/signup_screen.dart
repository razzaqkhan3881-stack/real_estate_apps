import 'package:flutter/material.dart';
import 'package:real_estate_apps/core/widgets/my_elevatedbutton.dart';
import 'package:real_estate_apps/core/widgets/my_outlinedbutton.dart';
import 'package:real_estate_apps/core/widgets/my_textinputfield.dart';
import 'package:real_estate_apps/features/crm/presentation/screens/agent_dashboard.dart';
import 'package:real_estate_apps/features/properties/presentation/screens/home_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _phoneController = TextEditingController();
  final _fullnameController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  String userRole = "Buyer";
  bool _agreed = false;
  bool _loading = false;

  final supabase = Supabase.instance.client;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _phoneController.dispose();
    _fullnameController.dispose();
    super.dispose();
  }

  Future<void> signUpOnTap() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (!_agreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('You must agree to the terms')),
      );
      return;
    }

    setState(() => _loading = true);
    try {
      final authResponse = await supabase.auth.signUp(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      final user = authResponse.user;
      if (user == null) throw Exception("Signup failed");

      await supabase.from('users').insert({
        'id': user.id,
        'full_name': _fullnameController.text.trim(),
        'email': _emailController.text.trim(),
        'phone': _phoneController.text.trim(),
        'role': userRole.toLowerCase(),
      });

      if (userRole == "Agent") {
        await supabase.from('agents').insert({
          'user_id': user.id,
          'agency_name': '',
          'bio': '',
          'is_verified': false,
        });
      }

      if (!mounted) return;

      if (userRole == "Agent") {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => AgentDashboardScreen(userId: user.id)),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
              builder: (_) => UserDashBoardScreen(userId: user.id)),
        );
      }
    } on AuthException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    } catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Signup failed: $e')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 30),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Create Account",
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
              ),
              const Text(
                "Join thousands finding their dream homes",
                style: TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 30),
              MyTextInputField(
                controller: _fullnameController,
                label: "Full Name",
                hint: "John Doe",
                prefixIcon: const Icon(Icons.person_outline),
                validator: (v) => (v == null || v.trim().isEmpty)
                    ? 'Full name is required'
                    : null,
              ),
              MyTextInputField(
                controller: _emailController,
                label: "Email",
                hint: "your@email.com",
                keyboardType: TextInputType.emailAddress,
                prefixIcon: const Icon(Icons.email_outlined),
                validator: (v) => (v == null || !v.contains('@'))
                    ? 'Enter a valid email'
                    : null,
              ),
              MyTextInputField(
                controller: _phoneController,
                label: "Phone Number",
                hint: "+1 (555) 000-0000",
                keyboardType: TextInputType.phone,
                prefixIcon: const Icon(Icons.phone_outlined),
                validator: (v) => (v == null || v.length < 10)
                    ? 'Enter a valid phone number'
                    : null,
              ),
              MyTextInputField(
                controller: _passwordController,
                label: "Password",
                hint: "********",
                isPassword: true,
                prefixIcon: const Icon(Icons.lock_outline),
                validator: (v) => (v == null || v.length < 6)
                    ? 'Password must be 6+ characters'
                    : null,
              ),
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text("I am a...",
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: MyOutlinedButton(
                      text: "Buyer",
                      isSelected: userRole == "Buyer",
                      onTap: () => setState(() => userRole = "Buyer"),
                    ),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: MyOutlinedButton(
                      text: "Agent",
                      isSelected: userRole == "Agent",
                      onTap: () => setState(() => userRole = "Agent"),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Checkbox(
                    value: _agreed,
                    onChanged: (v) => setState(() => _agreed = v!),
                  ),
                  const Expanded(
                    child: Text(
                      "I agree to the Terms of Service and Privacy Policy",
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              MyElevatedButton(
                text: _loading ? "Creating..." : "Sign Up",
                backgroundColor: const Color(0xFF2563EB),
                height: 50,
                width: double.infinity,
                onTap: _loading ? null : signUpOnTap,
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
