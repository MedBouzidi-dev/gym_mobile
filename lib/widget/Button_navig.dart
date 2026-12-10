import 'package:flutter/material.dart';

class Button_navig extends StatelessWidget {
  String txt;
  IconData icon;
  void Function() fon;
   Button_navig({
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
        child: Row(
          children: [
            Icon(icon, color: Colors.white),
            SizedBox(width: 10),
            Text(txt, style: TextStyle(color: Colors.white, fontSize: 20),),
            Spacer(),
            Icon(Icons.chevron_right, color: Colors.white),
          ],
        ),
         style: ElevatedButton.styleFrom(
          backgroundColor: Colors.grey[850],
          iconSize: 20,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),

          ),
        ),
        onPressed:fon,
      ),
    );
  }
}