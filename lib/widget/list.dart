import 'package:flutter/material.dart';

class listItems extends StatefulWidget {
  const listItems({super.key});

  @override
  State<listItems> createState() => _MyWidgetState();
}

class _MyWidgetState extends State<listItems> {
  String? _selectedItem;
  List<String> produits = ["item 1", "item 2", "item 3"];
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DropdownButton<String>(
          value: _selectedItem,
          hint:Text("select an item"),
          style: TextStyle(fontSize: 20, color: Colors.red),
          dropdownColor: Colors.green,
          isExpanded: true,
          items:produits.map((String prod) {
            return DropdownMenuItem<String>(
              value: prod,
              child: Text(prod),
            );
          }).toList(),
          /*[
            DropdownMenuItem(value: "item 1", child: Text("item 1")),
            DropdownMenuItem(value: "item 2", child: Text("item 2")),
          ],*/
          onChanged:(value){
            setState(() {
              _selectedItem=value;
            });
          }

        )
      ]
    );
  }
}