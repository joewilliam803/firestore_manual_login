import 'package:flutter/material.dart';
import '../services/firestore_auth_service.dart';
import 'user_dashboard.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/app_user.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _loading = false;
  String? _error;

  final _auth = FirestoreAuthService();
  bool _useHash = false; // toggle if you stored hashed passwords

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() {
      _error = null;
    });
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    try {

    // ✅ DEBUG: Check if Firestore is returning users
    final test = await FirebaseFirestore.instance.collection('users').get();
    print("Users found in Firestore: ${test.docs.length}");

    // ✅ Actual Login Logic
    final AppUser? user = await _auth.loginWithEmailPassword(
      email: _emailCtrl.text,
      password: _passwordCtrl.text,
      useHash: _useHash,
    );

      if (user == null) {
        setState(() => _error = 'Invalid email or password');
      } else {
        if (!mounted) return;
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => UserDashboard(userName: user.name)),
        );
      }
    } catch (e) {
      setState(() => _error = 'Something went wrong. ${e.toString()}');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final pad = MediaQuery.of(context).size.width > 600 ? 32.0 : 16.0;

    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Card(
            margin: EdgeInsets.all(pad),
            child: Padding(
              padding: EdgeInsets.all(pad),
              child: Form(
                key: _formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'Login',
                      style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        prefixIcon: Icon(Icons.email),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) return 'Enter email';
                        if (!v.contains('@')) return 'Enter a valid email';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: true,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        prefixIcon: Icon(Icons.lock),
                      ),
                      validator: (v) => (v == null || v.isEmpty) ? 'Enter password' : null,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Switch(
                          value: _useHash,
                          onChanged: (v) => setState(() => _useHash = v),
                        ),
                        const Text('Use hashed password'),
                        const Spacer(),
                        if (_loading) const Padding(
                          padding: EdgeInsets.only(right: 8.0),
                          child: SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2)),
                        ),
                        FilledButton(
                          onPressed: _loading ? null : _login,
                          child: const Text('Login'),
                        ),
                      ],
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 8),
                      Text(_error!, style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
