import 'package:flutter/material.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/header.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<Home> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
      backgroundColor: Colors.grey[700],
      title: Text("Home",style: TextStyle(color: Colors.white),),
      leading:Image.asset("assets/images/logo.png",width: 50,height: 50,),
      automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Button_navig(icon: Icons.settings, txt:"Settings",
            fon: (){
              Navigator.pushNamed(context, '/login');
            }
            ),
            SizedBox(height: 20,),
            Mybutton(txt:"inscrire",
            fon: (){
              Navigator.pushNamed(context, '/inscription');
            }
            
            ),
          ],
        ),
      ),
    );
  }
}