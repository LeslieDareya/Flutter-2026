import 'package:flutter/material.dart';
import 'package:practica4/widget/mostrardatos.dart';
import 'package:practica4/widget/agregar.dart';

class Principal extends StatefulWidget {
  // Creates the State object that holds the mutable data of this widget.
  // Crea el objeto State que contiene los datos cambiantes de este widget.
  @override
  State<StatefulWidget> createState() {
    return Clase();
  }
}

// State class: holds the logic and the UI of the "Principal" screen.
// Clase State: contiene la lógica y la interfaz de la pantalla "Principal".
class Clase extends State<Principal> {
  
  // Index of the page currently shown (0 = Mostrar datos, 1 = Agregar).
  // Índice de la página que se muestra actualmente (0 = Mostrar datos, 1 = Agregar).
  int _index = 0;

  // Titles shown in the app bar; their order matches the order of the pages.
  // Títulos mostrados en la barra superior; su orden coincide con el orden de las páginas.
  final List<String>_titulos = [
    "Mostrar datos",
    "Agregar",
  ];

  // List of pages (screens) that can be displayed in the body.
  // Lista de páginas (pantallas) que se pueden mostrar en el cuerpo.
  List<Widget> _paginas = [

    Mostrardatos(),
    Agregar(),

  ];

// Changes the current page: receives the index of the selected page.
// Cambia la página actual: recibe el índice de la página seleccionada.
void _HacerClick(int index)
{
  // setState rebuilds the UI with the new index.
  // setState reconstruye la interfaz con el nuevo índice.
  setState(() {
    _index = index;
  });
}


  // Builds the user interface of the screen.
  // Construye la interfaz de usuario de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Scaffold: basic structure of a Material screen (app bar, drawer, body).
    // Scaffold: estructura básica de una pantalla Material (barra superior, menú lateral, cuerpo).
    return Scaffold(
      // Top bar whose title changes depending on the current page.
      // Barra superior cuyo título cambia según la página actual.
      appBar: AppBar(
        title: Text(_titulos[_index]),
        backgroundColor: Color.fromARGB(255, 63, 165, 243),
      ),
      // Background color of the whole screen.
      // Color de fondo de toda la pantalla.
      backgroundColor: Color.fromARGB(255, 63, 165, 243),
      // Side menu that slides in from the left.
      // Menú lateral que se desliza desde la izquierda.
      drawer: Drawer(
        // ListView allows scrolling the menu items if they don't fit.
        // ListView permite desplazar los elementos del menú si no caben.
        child: ListView(
          padding: EdgeInsets.all(5),
          children: [
            // Header at the top of the menu.
            // Encabezado en la parte superior del menú.
            DrawerHeader(
              // Column places the header's elements vertically.
              // Column coloca los elementos del encabezado de forma vertical.
              child: Column(
                children: [
                  // Decorative icon.
                  // Icono decorativo.
                  Icon(Icons.ac_unit),
                  // Empty space of 20 x 20 pixels.
                  // Espacio vacío de 20 x 20 píxeles.
                  SizedBox(width: 20, height: 20),
                  // Row with two texts spaced evenly (title and subtitle).
                  // Fila con dos textos separados uniformemente (título y subtítulo).
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Text("Titulo"),
                      Text("Subtitulo"),
                    ],
                  ), // Row
                  // Small vertical space of 3 pixels.
                  // Pequeño espacio vertical de 3 píxeles.
                  SizedBox(height: 3),
                  // Text for the organization name.
                  // Texto para el nombre de la organización.
                  Text("Organizacion"),
                ],
              ), 
            ), 
            // Menu option: go to the "Mostrar datos" page.
            // Opción del menú: ir a la página "Mostrar datos".
            ListTile(
              // Icon shown at the start of the option.
              // Icono mostrado al inicio de la opción.
              leading: Icon(
                Icons.list_alt_outlined), // Icon
                // Text of the option.
                // Texto de la opción.
                title: Text("Mostrardatos"),
                
                // Action when tapped: select page 0 and close the menu.
                // Acción al tocar: selecciona la página 0 y cierra el menú.
                onTap: () {
                  _HacerClick(0);
                  Navigator.pop(context);
                  },
                  ),
            // Menu option: go to the "Agregar" page.
            // Opción del menú: ir a la página "Agregar".
            ListTile(
              leading: Icon(
                Icons.add_to_drive_sharp),
                title: Text("Agregar"),
                // Action when tapped: select page 1 and close the menu.
                // Acción al tocar: selecciona la página 1 y cierra el menú.
                onTap: () {
                  _HacerClick(1);
                  Navigator.pop(context);
                  },
                  ),
          ],
        ), 
      ), 
      // Body: shows the page that matches the current index.
      // Cuerpo: muestra la página que corresponde al índice actual.
      body: _paginas[_index],
    );

  }
}