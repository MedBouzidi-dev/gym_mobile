import 'package:flutter/material.dart';
import 'package:gym_mobile/layouts/Food.dart';
import 'package:gym_mobile/layouts/Profil.dart';
import 'package:gym_mobile/layouts/Workout.dart';
import 'package:gym_mobile/layouts/dashboard.dart';
import 'package:gym_mobile/layouts/exercices.dart';
import 'package:gym_mobile/layouts/home.dart';
import 'package:gym_mobile/layouts/inscription.dart';
import 'package:gym_mobile/layouts/login.dart';



void main(){
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      routes:{
        '/inscription':(context)=>Inscription(),
        '/exercices':(context)=>Exercices_layout(),
        '/home':(context)=>Home(),
        '/login':(context)=>Login(),
        '/profil':(context)=>Profil(),
        '/food':(context)=>Food(),
        '/dashboard':(context)=>Dashboard(),
        'workout':(context)=>Workout(),
        '/workout':(context)=>Workout(),
      },

      home:Login(),
    );
  }
}