import 'package:flutter/material.dart';
import 'package:gym_mobile/model/User.dart';
import 'package:gym_mobile/services/auth_service.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/editText.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final _formKey = GlobalKey<FormState>();
  final _authService = AuthService();
  final _user = User(email: '', password: '');
  bool _loading = false;

  Future<void> _connect() async {
    _formKey.currentState?.save();
    setState(() => _loading = true);
    try {
      final success = await _authService.login(_user);
      if (!mounted) return;
      if (success) {
        Navigator.pushNamedAndRemoveUntil(context, '/dashboard', (_) => false);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Identifiants incorrects')));
      }
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.toString())));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(title: const Text('Login'), backgroundColor: Colors.grey[700]),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            child: Column(children: [
              SizedBox(height: 180, child: Image.asset('assets/images/logo.png', errorBuilder: (_, __, ___) => const Icon(Icons.fitness_center, color: Colors.red, size: 100))),
              EditText(txttype: TextInputType.emailAddress, txtLabel: 'Email', ico: Icons.email, saved: (value) => _user.email = value ?? ''),
              const SizedBox(height: 20),
              EditText(txttype: TextInputType.visiblePassword, txtLabel: 'Mot de passe', ico: Icons.lock, pass: true, saved: (value) => _user.password = value ?? ''),
              const SizedBox(height: 20),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Mybutton(txt: _loading ? 'Connexion...' : 'Connecter', fon: _loading ? () {} : _connect),
                const SizedBox(width: 20),
                Mybutton(txt: 'S\'inscrire', fon: () => Navigator.pushReplacementNamed(context, '/inscription')),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}