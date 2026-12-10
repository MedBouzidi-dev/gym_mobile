import 'package:flutter/material.dart';

class EditText extends StatelessWidget {
  TextInputType txttype;
  String txtLabel;
  IconData ico;
  bool pass;
  void Function(String?)? saved;

  
  EditText({
    super.key,
    required this.txttype,
    required this.txtLabel,
    required this.ico,
    this.pass=false,
    required this.saved,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      keyboardType: txttype,
      obscureText: pass,
      decoration:InputDecoration(
        labelText: txtLabel,
        labelStyle: TextStyle(
          color: Colors.red,
        ),

        prefixIcon:Icon(ico,color:Colors.red),
        hintText: txtLabel,
        hintStyle:TextStyle(color:Colors.grey),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),

      ),
      onSaved: saved
      
    );
  }
}