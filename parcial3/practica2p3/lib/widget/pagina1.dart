import 'package:flutter/material.dart';
import 'package:practica2p3/widget/inicio.dart';
import 'package:practica2p3/widget/pagina2.dart';
import 'package:practica2p3/widget/pagina3.dart';

class Pagina1 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return Clase();
  }
}

class Clase extends State {
  int _index = 0;
  List<Widget> _paginas=[
      Inicio(),
      Pagina2(),
      Pagina3(),

  ];
  void _HacerClick(int index) 
  {
  setState(() {
    _index = index;
  });
}
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Navigator Drawer"),
        backgroundColor: const Color.fromRGBO(139, 195, 74, 1),
        ),
        backgroundColor: const Color.fromARGB(255, 176, 242, 158),
      drawer:Drawer(
        child: ListView(
          padding: EdgeInsets.all(5),
          children: [
           DrawerHeader(
             decoration: BoxDecoration(
               color: const Color.fromARGB(255, 176, 242, 158)
             ),
             child: Column(
               children: [
                 Image.asset(
                   'logo.png',
                   width: 50,
                   height: 50,
                 ),
                 SizedBox(width: 20,height: 20,),
                 Row(
                   mainAxisAlignment: MainAxisAlignment.spaceAround,
                   children: [
                     Text("EcoApp"),
                     Text("Parcial 3")
                   ],
                 
                 ),
                 SizedBox(height: 3,),
                 Text("Universidad Tecnologica")
               ],
             ),
           ),
            ListTile(
              leading: Icon(
                Icons.add_to_drive_sharp
              ),
              title: Text("Inicio"),
              onTap: () {
                _HacerClick(0);
                Navigator.pop(context);
              },
            ),
             ListTile(
              leading: Icon(
                Icons.zoom_in_sharp),
              title: Text("Pagina 2"),
              onTap: () {
                _HacerClick(1);
                Navigator.pop(context);
              },
            ),
              ListTile(
              leading: Icon(
                Icons.outlined_flag_sharp),
              title: Text("Pagina 3"),
              onTap: () {
                _HacerClick(2);
                Navigator.pop(context);
              },
            ),
          ],
      ),
        ),
        body: _paginas[_index],
    );
  }
}