import 'package:flutter/material.dart';

class Card2 extends StatelessWidget {
  final String txt1;
  final String txt2;

  const Card2({super.key, required this.txt1, required this.txt2});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(color: Colors.grey[850], borderRadius: BorderRadius.circular(10)),
      height: 78,
      width: 98,
      child: Column(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.center, children: [
        Text(txt1, style: const TextStyle(color: Colors.white, fontSize: 18)),
        const SizedBox(width: 10),
        Text(txt2, style: const TextStyle(color: Colors.grey, fontSize: 16)),
      ]),
    );
  }
}