import 'package:flutter/material.dart';

class Header extends StatelessWidget {
  final String txt;

  const Header({super.key, required this.txt});

  @override
  Widget build(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.grey[700],
      title: Text(txt, style: const TextStyle(color: Colors.white)),
      leading: Image.asset('/images/logo.png', width: 50, height: 50),
      automaticallyImplyLeading: false,
    );
  }
}