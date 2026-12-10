import 'package:flutter/material.dart';

class Mybutton extends StatelessWidget {
  String txt;
  void Function() fon;
   Mybutton({
    super.key,
    required this.txt,
    required this.fon,
  });

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      child:Text(txt,style: TextStyle(color: Colors.white),),
      style: ElevatedButton.styleFrom(

        fixedSize: Size(150, 50),
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
      onPressed:fon,
    );
  }
}