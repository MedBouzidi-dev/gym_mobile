import 'package:flutter/material.dart';

class cardex extends StatelessWidget {
  final String url;
  final String name;
  final String equipement;

  const cardex({super.key, required this.url, required this.name, required this.equipement});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(border: Border.all(color: Colors.red), borderRadius: BorderRadius.circular(20)),
      child: Row(spacing: 8, children: [
        const SizedBox(width: 15),
        SizedBox(width: 100, height: 100, child: Image.network(url)),
        Column(children: [Text('name $name'), Text('equipement $equipement')]),
      ]),
    );
  }
}