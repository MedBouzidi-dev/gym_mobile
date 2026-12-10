
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gym_mobile/model/UserConnected.dart';
import 'package:gym_mobile/widget/Button_navig.dart';
import 'package:gym_mobile/widget/card2.dart';
import 'package:gym_mobile/widget/navBar.dart';

class Profil extends StatefulWidget {
  const Profil({super.key});

  @override
  State<Profil> createState() => _ProfilState();
}

class _ProfilState extends State<Profil> {

  final storage = const FlutterSecureStorage();

  UserConnected? user;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    getUserConnected();
  }

  Future<void> getUserConnected() async {
    final userJson = await storage.read(key: 'connected_user');

    if (userJson != null) {
      final data = jsonDecode(userJson);

      setState(() {
        user = UserConnected.fromJson(data);
      });
    }

    setState(() {
      isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        title:  Padding(
          padding: const EdgeInsets.only(top: 10.0, left: 10.0),
          child: Text('Profile',style: TextStyle(fontSize: 32, color: Colors.white,fontWeight: FontWeight.bold),),
        ),
        backgroundColor: Colors.black,
        automaticallyImplyLeading: false,
      ),
      bottomNavigationBar: navbar(
        currentIndex: 4,
        onTap: (index) {},
      ),
      body: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Center(
          child: /*isLoading
              ? const CircularProgressIndicator()
              : user == null
                  ? const Text('No connected user')
                  : */ListView(
                      padding: EdgeInsets.all(16),
        
                      children: [
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                        SizedBox(height: 40),
                        CircleAvatar(
                          radius: 55,
                          child: Icon(Icons.person, size: 96),
                        ),
                        const SizedBox(height: 20),
                        Text(
                          'Mohamed Bouzidi'/*${user!.firstName}!*/,
                          style: TextStyle(fontSize: 22, color: Colors.white),
                        ),
                        SizedBox(height: 10),
                        Text('med@gmail.com'/*${user!.email}*/,style: TextStyle(fontSize: 18, color: Colors.white)),
                    ]
                ),
                  
                        SizedBox(height: 20),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children:[
                            
                            Card2(txt1:"28",txt2:"Age"),
                            SizedBox(width: 15),
                            Card2(txt1:"75 Kg",txt2:"Weight"),
                            SizedBox(width: 15),
                            Card2(txt1:"185 cm",txt2:"Height"),
                            
                          ],
                        ),
                        SizedBox(height: 20),
                          Container(
                            padding:EdgeInsets.only(left:15),
                          decoration:BoxDecoration(
                            color:Colors.grey[850],
                            borderRadius: BorderRadius.circular(10),
                            
                          ),
                          height: 98,
                          width: 320,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children:[
                              Text("FITNESS GOAL ",style: TextStyle(color: Colors.grey,fontSize: 16),),
                              SizedBox(width: 15,),
                              Text("Build muscle & get stronger",style: TextStyle(color: Colors.red,fontSize: 20),)
                            ]
                          )
                        ),
                        SizedBox(height:10),
                        Button_navig(
                          icon: Icons.edit,
                          txt: "Edit Profile",
                          fon: () {},
                        ),
                        SizedBox(height:10),
                        Button_navig(
                          icon: Icons.settings,
                          txt: "Settings",
                          fon: () {},
                        ),
                        SizedBox(height:10),
                        Button_navig(
                          icon: Icons.notifications,
                          txt: "Notifications",
                          fon: () {},
                        ),
                        SizedBox(height:20),
                        Button_navig(
                          icon: Icons.logout,
                          txt: "Logout",
                          fon: () {},
                        ),
                        
                      ],
                    ),
        ),
      ),
    );
  }
}
