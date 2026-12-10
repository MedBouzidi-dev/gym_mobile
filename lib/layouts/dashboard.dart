import 'package:flutter/material.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/button.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Dashboard extends StatelessWidget {
  const Dashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
      backgroundColor: Colors.grey[700],
      title: Text("Dashboard",style: TextStyle(color: Colors.white),),
      leading:Image.asset("assets/images/logo.png",width: 50,height: 50,),
      automaticallyImplyLeading: false,
      ),
      bottomNavigationBar:navbar(currentIndex: 2, onTap: (index) {}),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text("fonction en train de developper!",style: TextStyle(color: Colors.white,fontSize: 20),),
            SizedBox(height: 20,),
            Button_navig(
              icon: Icons.bar_chart,
              txt: "workout",
              fon: (){
                Navigator.pushNamed(context, '/workout');
              }
            ),
            SizedBox(height: 20,),
          ],
        ),
      ),
    );
  }
}