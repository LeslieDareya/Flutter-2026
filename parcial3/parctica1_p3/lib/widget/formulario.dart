import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
class Formulario extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return Disenio();
  }
}

// State class: holds the logic and the UI of the "Formulario" screen.
// Clase State: contiene la lógica y la interfaz de la pantalla "Formulario".
class Disenio extends State<Formulario>{
// Key that identifies the form and allows validating all its fields at once.
// Llave que identifica el formulario y permite validar todos sus campos a la vez.
final _keyForm = GlobalKey<FormState>();

// Validation function for the name field: returns an error message or null if the value is valid.
// Función de validación del campo nombre: devuelve un mensaje de error o null si el valor es válido.
String? _validarNombre(String? valor){
  // Error if the field is empty.
  // Error si el campo está vacío.
  if(valor == null || valor.isEmpty){
    return 'Ingresa el Nombre';
  }
  // Regular expression: only letters from A to Z (uppercase or lowercase), no spaces or accents.
  // Expresión regular: solo letras de la A a la Z (mayúsculas o minúsculas), sin espacios ni acentos.
  final expresion = RegExp(r'^[a-zA-Z]+$');
                  
  // Error if the text contains anything other than letters.
  // Error si el texto contiene algo diferente a letras.
  if(!expresion.hasMatch(valor)) {
    return 'Ingresa solamente letras';
  }
  // Returning null means the value is valid.
  // Devolver null significa que el valor es válido.
  return null;
}

  // Builds the user interface of the screen.
  // Construye la interfaz de usuario de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Scaffold: basic structure of a Material screen (app bar and body).
    // Scaffold: estructura básica de una pantalla Material (barra superior y cuerpo).
    return Scaffold(
      // Top bar with the title and a background color.
      // Barra superior con el título y un color de fondo.
      appBar: AppBar(
        title: Text("Validaciones"),
        backgroundColor: const Color.fromARGB(255, 238, 118, 118),
      ),
      // Body with spacing around its content.
      // Cuerpo con espaciado alrededor de su contenido.
      body: Padding(
        padding: EdgeInsets.all(15),
        // Form groups the fields so they can be validated together.
        // Form agrupa los campos para poder validarlos en conjunto.
        child: Form(
          key: _keyForm,
          // Column places its children vertically.
          // Column coloca a sus hijos de forma vertical.
          child: Column(
            // Centers the children vertically on the screen.
            // Centra los hijos verticalmente en la pantalla.
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // NAME FIELD / CAMPO DE NOMBRE
              TextFormField(
                // Uses the validation method defined above.
                // Usa el método de validación definido arriba.
                validator: _validarNombre,
                // Visual style of the field: label, hint and border.
                // Estilo visual del campo: etiqueta, texto de ayuda y borde.
                decoration: InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ingresa un Nombre',
                  border: OutlineInputBorder(),
                ),
              ),
              // Vertical space of 8 pixels.
              // Espacio vertical de 8 píxeles.
              SizedBox(height: 8),

              // AGE FIELD / CAMPO DE EDAD
              TextFormField(
                // Validation rules written directly inside the field (anonymous function).
                // Reglas de validación escritas directamente dentro del campo (función anónima).
                validator: (valor){
                  // Error if the field is empty.
                  // Error si el campo está vacío.
                  if(valor == null || valor.isEmpty){
                    return 'Ingresa la Edad';
                  }
                  // Regular expression: only digits from 0 to 9.
                  // Expresión regular: solo dígitos del 0 al 9.
                  final expresion = RegExp(r'^[0-9]+$');
                  
                  // Error if the text contains anything other than numbers.
                  // Error si el texto contiene algo diferente a números.
                  if(!expresion.hasMatch(valor)) {
                    return 'Ingresa un dato numerico';  
                  }
                  return null;
                },
                decoration: InputDecoration(
                  labelText: 'Edad',
                  hintText: 'Ingresa la Edad',
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 8),

              // Box that makes the button take the full available width.
              // Caja que hace que el botón ocupe todo el ancho disponible.
              SizedBox(
                width: double.infinity,
                // Button that triggers the form validation.
                // Botón que dispara la validación del formulario.
                child: ElevatedButton(
                  // Runs when the button is pressed.
                  // Se ejecuta cuando se presiona el botón.
                  onPressed: (){
                    // Validate all fields; if the form state is null, it counts as false.
                    // Valida todos los campos; si el estado del formulario es null, cuenta como false.
                    if (_keyForm.currentState?.validate()?? false){
                
                    // If all fields are valid, nothing happens (empty block).
                    // Si todos los campos son válidos, no ocurre nada (bloque vacío).
                    }else{
                      // If there are errors, show a message at the bottom of the screen.
                      // Si hay errores, muestra un mensaje en la parte inferior de la pantalla.
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Ingresa los datos correctos')
                      )
                      );
                    }
                  }, 
                  // Text shown on the button.
                  // Texto mostrado en el botón.
                  child: Text('Aceptar'),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}