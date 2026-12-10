import 'package:flutter/material.dart';

class navbar extends StatelessWidget {
   final int currentIndex;
  final Function(int) onTap;

  const navbar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return  BottomNavigationBar(
      backgroundColor: Colors.grey[800],
        currentIndex: currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.white,
        unselectedItemColor: Colors.grey,
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart,color:Colors.grey),
            label: 'workout',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.fitness_center),
            label: 'exercices',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
           BottomNavigationBarItem(
              icon: Icon(Icons.restaurant),
              label: 'food',
            ),
          
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: 'Profile',
            ),
        ],
        onTap:(index){
          if(index==0){
            Navigator.pushNamed(context, "/workout");
          }else if(index==1){
            Navigator.pushNamed(context, "/exercices");
          }else if(index==2){
            Navigator.pushNamed(context, "/dashboard");
          }else if(index==3){
            Navigator.pushNamed(context, "/food");
          }else if(index==4){
            Navigator.pushNamed(context, "/profil");
          }
        }
      );
    
  }
}