
import 'package:flutter/material.dart';
import 'package:practica4/basededatos/databasehelper.dart';

class Agregar extends StatefulWidget {
  // Constructor; "super.key" passes the key to the parent class.
  // Constructor; "super.key" pasa la llave a la clase padre.
  const Agregar({super.key});

  // Creates the State object that holds the mutable data of this widget.
  // Crea el objeto State que contiene los datos cambiantes de este widget.
  @override
  State<Agregar> createState() => _AgregarState();
}

// Private State class: holds the logic and the UI of the "Agregar" screen.
// Clase State privada: contiene la lógica y la interfaz de la pantalla "Agregar".
class _AgregarState extends State<Agregar> {
  // Controllers to read and clear the text typed in each field.
  // Controladores para leer y limpiar el texto escrito en cada campo.
  final TextEditingController _nombre = TextEditingController();
  final TextEditingController _correo = TextEditingController();
  final TextEditingController _password = TextEditingController();

  // Key that identifies the form and allows validating all its fields at once.
  // Llave que identifica el formulario y permite validar todos sus campos a la vez.
  final _keyForm = GlobalKey<FormState>();
  // Controls whether the password is hidden (true) or visible (false).
  // Controla si la contraseña está oculta (true) o visible (false).
  bool _ocultar = true;

  // Called when the widget is removed from the tree.
  // Se ejecuta cuando el widget se elimina del árbol de widgets.
  @override
  void dispose() {
    // Free the memory used by the controllers to avoid memory leaks.
    // Libera la memoria usada por los controladores para evitar fugas de memoria.
    _nombre.dispose();
    _correo.dispose();
    _password.dispose();
    super.dispose();
  }

  // Asynchronous method that validates the form and saves the user in the database.
  // Método asíncrono que valida el formulario y guarda el usuario en la base de datos.
  Future<void> _guardarRegistro() async {
    // Run every field's validator; continue only if all of them pass.
    // Ejecuta el validador de cada campo; continúa solo si todos son correctos.
    if (_keyForm.currentState!.validate()) {
      // Get the text typed by the user in each field.
      // Obtiene el texto escrito por el usuario en cada campo.
      final nombre = _nombre.text;
      final correo = _correo.text;
      final password = _password.text;

      // Insert the new user into the database and wait until it finishes.
      // Inserta el nuevo usuario en la base de datos y espera hasta que termine.
      await Databasehelper().insertarUsuario(correo, nombre, password);
      // If the widget is no longer on screen, stop here (avoids using an invalid context).
      // Si el widget ya no está en pantalla, se detiene aquí (evita usar un contexto inválido).
      if (!mounted) return;
      // Show a floating message at the bottom confirming the registration.
      // Muestra un mensaje flotante en la parte inferior confirmando el registro.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Usuario Registrado"),
          backgroundColor: Color.fromARGB(255, 63, 165, 243),
          behavior: SnackBarBehavior.floating,
        ),
      );
      // Clear all the fields so the user can register another one.
      // Limpia todos los campos para que el usuario pueda registrar otro.
      _nombre.clear();
      _correo.clear();
      _password.clear();
    }
  }

  // Reusable method that builds the visual style (decoration) of the text fields.
  // Método reutilizable que construye el estilo visual (decoración) de los campos de texto.
  InputDecoration _decoracion(String label, IconData icono, {Widget? sufijo}) {
    return InputDecoration(
      // Floating label text of the field.
      // Texto de la etiqueta flotante del campo.
      labelText: label,
      // Icon shown at the start (left) of the field.
      // Icono mostrado al inicio (izquierda) del campo.
      prefixIcon: Icon(icono),
      // Optional widget shown at the end (right) of the field.
      // Widget opcional mostrado al final (derecha) del campo.
      suffixIcon: sufijo,
      // Fill the field's background with a color.
      // Rellena el fondo del campo con un color.
      filled: true,
      fillColor: Colors.white,
      // Rounded border without visible line.
      // Borde redondeado sin línea visible.
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
        borderSide: BorderSide.none,
      ),
    );
  }

  // Builds the user interface of the screen.
  // Construye la interfaz de usuario de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Scaffold: basic structure of a Material screen.
    // Scaffold: estructura básica de una pantalla Material.
    return Scaffold(
      // Allows scrolling when the content doesn't fit on the screen (e.g. with the keyboard open).
      // Permite desplazarse cuando el contenido no cabe en la pantalla (p. ej. con el teclado abierto).
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(15),
        // Form groups the fields so they can be validated together.
        // Form agrupa los campos para poder validarlos en conjunto.
        child: Form(
          key: _keyForm,
          // Column places its children vertically.
          // Column coloca a sus hijos de forma vertical.
          child: Column(
            // Make the children take the full available width.
            // Hace que los hijos ocupen todo el ancho disponible.
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Empty vertical space of 15 pixels.
              // Espacio vertical vacío de 15 píxeles.
              const SizedBox(height: 15),
              // Header card with the title of the screen.
              // Tarjeta de encabezado con el título de la pantalla.
              Card(
                elevation: 8,
                color: Color.fromARGB(255, 63, 165, 243),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(6),
                ),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  // Row places an icon and the texts side by side.
                  // Row coloca un icono y los textos uno al lado del otro.
                  child: Row(
                    children: [
                      // Add-user icon.
                      // Icono de agregar usuario.
                      Icon(
                        Icons.person_add_alt_1_outlined,
                        size: 20,
                        color: Colors.white,
                      ),
                      // Small horizontal space between icon and text.
                      // Pequeño espacio horizontal entre el icono y el texto.
                      SizedBox(width: 5),
                      // Expanded makes the texts use the remaining space in the row.
                      // Expanded hace que los textos usen el espacio restante de la fila.
                      Expanded(
                        // Column with the two lines of text, aligned to the left.
                        // Columna con las dos líneas de texto, alineadas a la izquierda.
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Card title.
                            // Título de la tarjeta.
                            Text(
                              "Crear Registro en la BD",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            // Card subtitle / instruction.
                            // Subtítulo / instrucción de la tarjeta.
                            Text(
                              "Ingresa los datos correctos",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // EMAIL FIELD / CAMPO DE CORREO
              TextFormField(
                // Shows a keyboard optimized for email addresses (with @).
                // Muestra un teclado optimizado para correos electrónicos (con @).
                keyboardType: TextInputType.emailAddress,
                // Links the field to its controller.
                // Vincula el campo con su controlador.
                controller: _correo,
                // Validation rules run when validate() is called.
                // Reglas de validación que se ejecutan al llamar a validate().
                validator: (valor) {
                  // Regular expression: text + @ + domain + dot + at least 2 letters.
                  // Expresión regular: texto + @ + dominio + punto + al menos 2 letras.
                  final expresion = RegExp(r'^[\w.-]+@[\w.-]+\.[a-zA-Z]{2,}$');
                  // Error if the field is empty.
                  // Error si el campo está vacío.
                  if (valor == null || valor.isEmpty) {
                    return 'No dejes el correo vacío';
                  // Error if the text doesn't match the email format.
                  // Error si el texto no coincide con el formato de correo.
                  } else if (!expresion.hasMatch(valor)) {
                    return 'Correo inválido. Verifica el @ y el punto (.)';
                  }
                  // Returning null means the value is valid.
                  // Devolver null significa que el valor es válido.
                  return null;
                },
                // Applies the shared style with label and icon.
                // Aplica el estilo compartido con etiqueta e icono.
                decoration: _decoracion("Escribe un correo", Icons.email),
              ),
              const SizedBox(height: 5),

              // USERNAME FIELD / CAMPO DE USUARIO
              TextFormField(
                keyboardType: TextInputType.text,
                controller: _nombre,
                validator: (valor) {
                  // Regular expression: only letters (including accents, ñ, ü) and spaces.
                  // Expresión regular: solo letras (incluyendo acentos, ñ, ü) y espacios.
                  final letras = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s]+$');
                  // Error if the field is empty.
                  // Error si el campo está vacío.
                  if (valor == null || valor.isEmpty) {
                    return 'No dejes el usuario vacío';
                  // Error if it contains anything other than letters.
                  // Error si contiene algo diferente a letras.
                  } else if (!letras.hasMatch(valor)) {
                    return 'El usuario solo acepta letras';
                  }
                  return null;
                },
                decoration: _decoracion("Escribe un usuario", Icons.person),
              ),
              const SizedBox(height: 5),

              // PASSWORD FIELD / CAMPO DE CONTRASEÑA
              TextFormField(
                // Hides the typed characters while _ocultar is true.
                // Oculta los caracteres escritos mientras _ocultar sea true.
                obscureText: _ocultar,
                keyboardType: TextInputType.text,
                controller: _password,
                validator: (valor) {
                  // Regular expression: only letters and numbers (no symbols).
                  // Expresión regular: solo letras y números (sin símbolos).
                  final simbolono = RegExp(r'^[a-zA-ZáéíóúÁÉÍÓÚñÑ0-9]+$');
                  // Error if the field is empty.
                  // Error si el campo está vacío.
                  if (valor == null || valor.isEmpty) {
                    return 'No dejes la contraseña vacía';
                  // Error if it contains symbols or special characters.
                  // Error si contiene símbolos o caracteres especiales.
                  } else if (!simbolono.hasMatch(valor)) {
                    return 'No se aceptan símbolos';
                  }
                  return null;
                },
                decoration: _decoracion(
                  "Escribe un password",
                  Icons.lock_clock_outlined,
                  // Eye button at the end of the field to show/hide the password.
                  // Botón de ojo al final del campo para mostrar/ocultar la contraseña.
                  sufijo: IconButton(
                    onPressed: () {
                      // setState rebuilds the UI after toggling the visibility value.
                      // setState reconstruye la interfaz después de alternar el valor de visibilidad.
                      setState(() {
                        _ocultar = !_ocultar;
                      });
                    },
                    // The icon changes depending on whether the password is hidden or not.
                    // El icono cambia según si la contraseña está oculta o no.
                    icon: Icon(
                      _ocultar ? Icons.visibility_off : Icons.visibility,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // BUTTON / BOTÓN
              // Button with icon and text that triggers validation and saving.
              // Botón con icono y texto que dispara la validación y el guardado.
              ElevatedButton.icon(
                // Calls the method that validates and saves the record.
                // Llama al método que valida y guarda el registro.
                onPressed: _guardarRegistro,
                icon: const Icon(Icons.verified_outlined),
                label: const Text('Validar'),
                // Visual style of the button: colors, size, shadow and rounded corners.
                // Estilo visual del botón: colores, tamaño, sombra y esquinas redondeadas.
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 7, 6, 75),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 52),
                  elevation: 6,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}