import 'package:flutter/material.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/editText.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Inscription extends StatefulWidget {
  const Inscription({super.key});

  @override
  State<Inscription> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Inscription> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title:Text('Inscription'),
        automaticallyImplyLeading: false,
      ),
      body: Center(
        
          child:Padding(
            padding: const EdgeInsets.only(left:16,right:16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children:[
                SizedBox(
                  height: 170,
                  width: 170,
                  child:Image.network("https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQYiYIDYbZp54-fHIKUMBMfgkHcwoKXn0ONII77Ju1_pA&s=10"),
                ),
                EditText(txttype: TextInputType.text, txtLabel: "first name", ico: Icons.person,saved:(value){}),
                SizedBox(height: 20,),
                EditText(txttype: TextInputType.text, txtLabel: "last name", ico: Icons.person,saved:(value){}),
                SizedBox(height: 20,),
                EditText(txttype: TextInputType.emailAddress, txtLabel: "Email", ico: Icons.email,saved:(value){}),
                SizedBox(height: 20,),
                EditText(txttype: TextInputType.visiblePassword, txtLabel: "Mot de passe", ico: Icons.lock, pass:true,saved:(value){}),
                SizedBox(height: 20,),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children:[Mybutton(txt: "Inscription",fon:(){}),SizedBox(width: 20,),Mybutton(txt: "Anuler",fon:(){})],
                )
              ]
            ),
          ),
        ),
     
    );
  }
}