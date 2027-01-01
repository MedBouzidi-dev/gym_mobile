import 'package:flutter/material.dart';

class EditText extends StatelessWidget {
  final TextInputType txttype;
  final String txtLabel;
  final IconData ico;
  final bool pass;
  final void Function(String?)? saved;

  const EditText({
    super.key,
    required this.txttype,
    required this.txtLabel,
    required this.ico,
    this.pass = false,
    required this.saved,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: txttype,
      obscureText: pass,
      decoration: InputDecoration(
        labelText: txtLabel,
        labelStyle: const TextStyle(color: Colors.red),
        prefixIcon: Icon(ico, color: Colors.red),
        hintText: txtLabel,
        hintStyle: const TextStyle(color: Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
      ),
      onSaved: saved,
    );
  }
}