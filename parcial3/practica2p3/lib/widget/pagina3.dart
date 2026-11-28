import 'package:flutter/material.dart';

class Pagina3 extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return Clase();
  }
}

class Clase extends State<Pagina3> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Validar"),
        backgroundColor: const Color.fromARGB(255, 176, 242, 158),
      ),
      body: Padding(
        padding: EdgeInsets.all(20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Validar',
                hintText: 'Ingresa',
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 15),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                },
                child: Text('Validar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}