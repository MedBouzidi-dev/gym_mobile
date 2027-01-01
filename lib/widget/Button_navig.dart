import 'package:flutter/material.dart';

class Button_navig extends StatelessWidget {
  final String txt;
  final IconData icon;
  final void Function() fon;

  const Button_navig({
    super.key,
    required this.icon,
    required this.txt,
    required this.fon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 70,
      width: 320,
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[850],
          iconSize: 20,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        onPressed: fon,
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            const SizedBox(width: 10),
            Text(
              txt,
              style: const TextStyle(color: Colors.white, fontSize: 20),
            ),
            const Spacer(),
            const Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
      ),
    );
  }
}