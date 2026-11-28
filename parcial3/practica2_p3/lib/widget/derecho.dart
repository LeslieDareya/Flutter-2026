

import 'package:flutter/material.dart';

class Derecho extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return Parte();

  }
}
class Parte extends State<Derecho>{
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('Derecho'),
      ),
      );
 
  }
}