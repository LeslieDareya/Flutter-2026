import 'package:flutter/material.dart';
import 'package:practica5/elementos/mostrar.dart';
import 'package:practica5/elementos/registro.dart';

class Inicio extends StatefulWidget {
  @override
  State<Inicio> createState() => Clase();
}

// State class: holds the logic and the UI of the "Inicio" screen.
// Clase State: contiene la lógica y la interfaz de la pantalla "Inicio".
class Clase extends State<Inicio> {
  // Main color of the app (used in the app bar and the selected menu item).
  // Color principal de la app (usado en la barra superior y en el elemento de menú seleccionado).
  final Color colorPrincipal = const Color.fromARGB(255, 103, 104, 235);
  // Background color (defined but not used in this code).
  // Color de fondo (definido pero no usado en este código).
  final Color colorFondo = const Color.fromARGB(255, 196, 133, 238);

  // Index of the page currently shown (0 = Registro, 1 = Mostrar).
  // Índice de la página que se muestra actualmente (0 = Registro, 1 = Mostrar).
  int _index = 0;

  // Titles shown in the app bar; their order matches the order of the pages.
  // Títulos mostrados en la barra superior; su orden coincide con el orden de las páginas.
  final List<String> _titulos = [
    "Registro de Personas",
    "Mostrar Personas",
  ];

  // Builds the user interface of the screen.
  // Construye la interfaz de usuario de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Scaffold: basic structure of a Material screen (app bar, body, bottom bar).
    // Scaffold: estructura básica de una pantalla Material (barra superior, cuerpo, barra inferior).
    return Scaffold(
      // Top bar of the screen.
      // Barra superior de la pantalla.
      appBar: AppBar(
        // Shadow under the bar.
        // Sombra debajo de la barra.
        elevation: 8,
        // The title is aligned to the left (not centered).
        // El título está alineado a la izquierda (no centrado).
        centerTitle: false,
        // Title made of two lines of text, aligned to the left.
        // Título formado por dos líneas de texto, alineadas a la izquierda.
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // First line: title that changes depending on the current page.
            // Primera línea: título que cambia según la página actual.
            Text(
              _titulos[_index],
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            // Second line: fixed subtitle.
            // Segunda línea: subtítulo fijo.
            Text(
              "Sistema Movil con BD",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        // Widget shown at the left of the title: a database icon with padding.
        // Widget mostrado a la izquierda del título: un icono de base de datos con espaciado.
        leading: Padding(
          padding: EdgeInsets.all(20),
          child: Icon(Icons.storage_rounded, size: 20),
        ),
        // Background color of the bar.
        // Color de fondo de la barra.
        backgroundColor: colorPrincipal,
        // Color of the texts and icons of the bar.
        // Color de los textos e iconos de la barra.
        foregroundColor: Colors.white,
      ),
      // Body: shows "Registro" if the index is 0, otherwise shows "Mostrar".
      // Cuerpo: muestra "Registro" si el índice es 0; en caso contrario muestra "Mostrar".
      body: _index == 0 ? Registro() : Mostrar(),
      // Navigation bar at the bottom of the screen.
      // Barra de navegación en la parte inferior de la pantalla.
      bottomNavigationBar: BottomNavigationBar(
        // Options (tabs) of the bar.
        // Opciones (pestañas) de la barra.
        items: [
          // Option 1: register people.
          // Opción 1: registrar personas.
          BottomNavigationBarItem(
            icon: Icon(Icons.app_registration),
            label: "Registro",
          ),
          // Option 2: show people.
          // Opción 2: mostrar personas.
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: "Mostrar",
          ),
        ],
        // Option currently selected (highlighted).
        // Opción seleccionada actualmente (resaltada).
        currentIndex: _index,
        // Color of the selected option.
        // Color de la opción seleccionada.
        selectedItemColor: colorPrincipal,
        // Runs when the user taps an option; receives the index of the tapped option.
        // Se ejecuta cuando el usuario toca una opción; recibe el índice de la opción tocada.
        onTap: (index) {
          // setState rebuilds the UI with the new index, changing the page shown.
          // setState reconstruye la interfaz con el nuevo índice, cambiando la página mostrada.
          setState(() {
            _index = index;
          });
        },
      ),
    );
  }
}