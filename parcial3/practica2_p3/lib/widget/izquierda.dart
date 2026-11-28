

import 'package:flutter/material.dart';

class Izquierda extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return Parte();

  }
}
class Parte extends State<Izquierda>{
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('Centro'),
      ),
      );
 
  }
}