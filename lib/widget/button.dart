import 'package:flutter/material.dart';

class Mybutton extends StatelessWidget {
  final String txt;
  final void Function() fon;

  const Mybutton({super.key, required this.txt, required this.fon});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(fixedSize: const Size(150, 50), backgroundColor: Colors.black, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20))),
      onPressed: fon,
      child: Text(txt, style: const TextStyle(color: Colors.white)),
    );
  }
}