import 'package:flutter/material.dart';
import 'package:gym_mobile/services/auth_service.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/editText.dart';

class Inscription extends StatefulWidget {
  const Inscription({super.key});

  @override
  State<Inscription> createState() => _InscriptionState();
}

class _InscriptionState extends State<Inscription> {
  final _formKey = GlobalKey<FormState>();
  final _auth = AuthService();
  String _firstName = '';
  String _lastName = '';
  String _email = '';
  String _password = '';
  bool _saving = false;

  Future<void> _register() async {
    _formKey.currentState?.save();
    setState(() => _saving = true);
    try {
      await _auth.register(
        firstName: _firstName,
        lastName: _lastName,
        email: _email,
        password: _password,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created')));
      Navigator.pushReplacementNamed(context, '/dashboard');
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString().replaceFirst('Exception: ', ''))));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title: const Text('Inscription'),
        automaticallyImplyLeading: false,
        backgroundColor: Colors.grey[700],
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Form(
            key: _formKey,
            child: Column(children: [
              const SizedBox(height: 24),
              SizedBox(height: 170, width: 170, child: Image.asset('assets/images/logo.png', errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.red, size: 100))),
              EditText(txttype: TextInputType.text, txtLabel: 'First name', ico: Icons.person, saved: (value) => _firstName = value ?? ''),
              const SizedBox(height: 20),
              EditText(txttype: TextInputType.text, txtLabel: 'Last name', ico: Icons.person, saved: (value) => _lastName = value ?? ''),
              const SizedBox(height: 20),
              EditText(txttype: TextInputType.emailAddress, txtLabel: 'Email', ico: Icons.email, saved: (value) => _email = value ?? ''),
              const SizedBox(height: 20),
              EditText(txttype: TextInputType.visiblePassword, txtLabel: 'Password', ico: Icons.lock, pass: true, saved: (value) => _password = value ?? ''),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Mybutton(txt: _saving ? 'Creating...' : 'Inscription', fon: _saving ? () {} : _register),
                const SizedBox(width: 20),
                Mybutton(txt: 'Cancel', fon: () => Navigator.pushReplacementNamed(context, '/login')),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}