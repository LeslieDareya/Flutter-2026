

import 'package:flutter/material.dart';

class Centro extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return Parte();

  }
}
class Parte extends State<Centro>{
  @override
  Widget build(BuildContext context){
    return Scaffold(
      appBar: AppBar(
        title: Text('Centro'),
      ),
      );
 
  }
}