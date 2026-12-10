import 'package:flutter/material.dart';
import 'package:gym_mobile/model/User.dart';
import 'package:gym_mobile/services/auth_service.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/editText.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Login> {
    final formkey= GlobalKey<FormState>();
    final AuthService authService = AuthService();

  User user=User(email: "", password: "");
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Login"),
      ),
      body: Form(
        key: formkey,
        child: Column(
          children: [
            EditText(txttype: TextInputType.emailAddress, txtLabel: "Email", ico: Icons.email, saved: (value) {
              user.email = value ?? '';
            }),
            SizedBox(height: 20,),
            EditText(txttype: TextInputType.visiblePassword, txtLabel: "Mot de passe", ico: Icons.lock, pass:true, saved: (value) {
              user.password = value ?? '';
            }),
            SizedBox(height: 20,),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children:[Mybutton(txt: "connecter",fon:(){ connecter(); }),SizedBox(width: 20,),Mybutton(txt: "Anuler",fon:(){})],
                  )
          ],
        ),
      ),
    );
  }
Future<void> connecter() async {
    formkey.currentState!.save();

       try {
    bool success = await authService.login(user);

    if (!mounted) return;

    if (success) {
      print("Login réussi !");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Connexion réussie")),
      );
      
      Navigator.pushNamed(context, '/dashboard');

    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Identifiants incorrects")),
      );
    }
  } catch (e) {
    print("Erreur : $e");

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("Erreur de connexion : $e")),
    );
  }
}
}