import 'package:flutter/material.dart';
import 'package:practica4/basededatos/databasehelper.dart';

class Mostrardatos extends StatefulWidget {
  // Constructor; "super.key" passes the key to the parent class.
  // Constructor; "super.key" pasa la llave a la clase padre.
  const Mostrardatos({super.key});

  // Creates the State object that holds the mutable data of this widget.
  // Crea el objeto State que contiene los datos cambiantes de este widget.
  @override
  State<Mostrardatos> createState() => _MostrardatosState();
}

// Private State class: holds the logic and the UI of the "Mostrardatos" screen.
// Clase State privada: contiene la lógica y la interfaz de la pantalla "Mostrardatos".
class _MostrardatosState extends State<Mostrardatos> {
  // List of users loaded from the database (each user is a map of column name -> value).
  // Lista de usuarios cargados desde la base de datos (cada usuario es un mapa de nombre de columna -> valor).
  List<Map<String, Object?>> _usuarios = [];
  // Indicates whether the data is still loading (true) or already loaded (false).
  // Indica si los datos aún se están cargando (true) o ya se cargaron (false).
  bool _cargando = true;

  // Called once when the widget is created, before the first build.
  // Se ejecuta una sola vez cuando se crea el widget, antes del primer build.
  @override
  void initState() {
    super.initState();
    // Load the users from the database as soon as the screen opens.
    // Carga los usuarios de la base de datos en cuanto se abre la pantalla.
    _cargarDatos();
  }

  // Asynchronous method that reads the users from the database and updates the screen.
  // Método asíncrono que lee los usuarios de la base de datos y actualiza la pantalla.
  Future<void> _cargarDatos() async {
    // try/catch captures any error that happens while reading the database.
    // try/catch captura cualquier error que ocurra al leer la base de datos.
    try {
      // Get all users from the database and wait until it finishes.
      // Obtiene todos los usuarios de la base de datos y espera hasta que termine.
      final datos = await Databasehelper().obtenerUsuarios();
      // Print the data in the console (useful for debugging).
      // Imprime los datos en la consola (útil para depurar).
      print(datos);
      // If the widget is no longer on screen, stop here.
      // Si el widget ya no está en pantalla, se detiene aquí.
      if (!mounted) return;
      // Update the state: save the users and hide the loading indicator.
      // Actualiza el estado: guarda los usuarios y oculta el indicador de carga.
      setState(() {
        _usuarios = List<Map<String, Object?>>.from(datos);
        _cargando = false;
      });
    } catch (e) {
      // Print the error in the console.
      // Imprime el error en la consola.
      print('ERROR AL CARGAR: $e');
      if (!mounted) return;
      // Even if there was an error, stop showing the loading indicator.
      // Aunque haya ocurrido un error, deja de mostrar el indicador de carga.
      setState(() => _cargando = false);
    }
  }

  // Asks for confirmation and, if accepted, deletes the user with the given id.
  // Pide confirmación y, si se acepta, elimina el usuario con el id indicado.
  Future<void> _eliminarUsuario(int id, String usuario) async {
    // Show a confirmation dialog; it returns true/false depending on the pressed button.
    // Muestra un diálogo de confirmación; devuelve true/false según el botón presionado.
    final confirmacion = await showDialog<bool>(
      context: context,
      // Builds the dialog (uses its own context: dialogContext).
      // Construye el diálogo (usa su propio contexto: dialogContext).
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        // Message with the name of the user to be deleted.
        // Mensaje con el nombre del usuario que se va a eliminar.
        content: Text('¿Deseas eliminar "$usuario"?'),
        actions: [
          // "Delete" button: closes the dialog returning true (confirmed).
          // Botón "Eliminar": cierra el diálogo devolviendo true (confirmado).
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text("Eliminar"),
          ),
          // "Close" button: closes the dialog returning false (cancelled).
          // Botón "Cerrar": cierra el diálogo devolviendo false (cancelado).
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
    // Only delete if the user confirmed.
    // Solo elimina si el usuario confirmó.
    if (confirmacion == true) {
      // Delete the user from the database by its id.
      // Elimina el usuario de la base de datos por su id.
      await Databasehelper().eliminarUsuario(id);
      // Reload the list so the deleted user disappears from the screen.
      // Recarga la lista para que el usuario eliminado desaparezca de la pantalla.
      await _cargarDatos();
      if (!mounted) return;
      // Show a floating message confirming the deletion.
      // Muestra un mensaje flotante confirmando la eliminación.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Usuario Eliminado",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: Colors.blue,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Shows a dialog with editable fields to modify an existing user.
  // Muestra un diálogo con campos editables para modificar un usuario existente.
  Future<void> _modificarUsuario(
    int id,
    String usuario,
    String correo,
    String password,
  ) async {
    // Controllers pre-filled with the current data of the user.
    // Controladores prellenados con los datos actuales del usuario.
    final nuevousuario = TextEditingController(text: usuario);
    final nuevocorreo = TextEditingController(text: correo);
    final nuevopassword = TextEditingController(text: password);

    // Show the edit dialog and wait until it is closed.
    // Muestra el diálogo de edición y espera hasta que se cierre.
    await showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('Usuario a Modificar \n ¿Deseas modificar "$usuario"?'),
        // Scrollable content so it fits on small screens or with the keyboard open.
        // Contenido desplazable para que quepa en pantallas pequeñas o con el teclado abierto.
        content: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            // Column that takes only the space its children need.
            // Columna que ocupa solo el espacio que necesitan sus hijos.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Username field.
                // Campo de usuario.
                TextField(
                  controller: nuevousuario,
                  decoration: const InputDecoration(labelText: "Usuario"),
                ),
                // Email field.
                // Campo de correo.
                TextField(
                  controller: nuevocorreo,
                  decoration: const InputDecoration(labelText: "Correo"),
                ),
                // Password field (characters are hidden).
                // Campo de contraseña (los caracteres están ocultos).
                TextField(
                  controller: nuevopassword,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: "Contraseña"),
                ),
              ],
            ),
          ),
        ),
        actions: [
          // "Modify" button: saves the changes in the database.
          // Botón "Modificar": guarda los cambios en la base de datos.
          TextButton(
            onPressed: () async {
              // El helper espera: id, correo, usuario, password
              // The helper expects: id, email, username, password (original comment in Spanish).
              // El helper espera: id, correo, usuario, password (comentario original).
              // Update the user in the database with the new values.
              // Actualiza el usuario en la base de datos con los nuevos valores.
              await Databasehelper().modificarUsuario(
                id,
                nuevocorreo.text,
                nuevousuario.text,
                nuevopassword.text,
              );
              // Reload the list to show the updated data.
              // Recarga la lista para mostrar los datos actualizados.
              await _cargarDatos();
              // If the dialog is no longer active, stop here.
              // Si el diálogo ya no está activo, se detiene aquí.
              if (!dialogContext.mounted) return;
              // Close the dialog.
              // Cierra el diálogo.
              Navigator.pop(dialogContext);
              if (!mounted) return;
              // Show a floating message confirming the modification.
              // Muestra un mensaje flotante confirmando la modificación.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    "Usuario Modificado",
                    style: TextStyle(color: Colors.white),
                  ),
                  backgroundColor: Colors.blue,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text("Modificar"),
          ),
          // "Close" button: closes the dialog without saving.
          // Botón "Cerrar": cierra el diálogo sin guardar.
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );

    // Free the memory used by the controllers after the dialog is closed.
    // Libera la memoria usada por los controladores después de cerrar el diálogo.
    nuevousuario.dispose();
    nuevocorreo.dispose();
    nuevopassword.dispose();
  }

  // Builds the user interface of the screen.
  // Construye la interfaz de usuario de la pantalla.
  @override
  Widget build(BuildContext context) {
    // Main blue color reused across the screen.
    // Color azul principal reutilizado en toda la pantalla.
    const blue =  Color.fromARGB(255, 63, 165, 243);

    // Scaffold: basic structure of a Material screen.
    // Scaffold: estructura básica de una pantalla Material.
    return Scaffold(
      backgroundColor: Colors.white,
      // Chained conditions decide what to show:
      // Condiciones encadenadas que deciden qué mostrar:
      // 1) loading -> spinner, 2) empty list -> message, 3) otherwise -> list of users.
      // 1) cargando -> indicador, 2) lista vacía -> mensaje, 3) en otro caso -> lista de usuarios.
      body: _cargando
          // Loading spinner centered on the screen.
          // Indicador de carga centrado en la pantalla.
          ? const Center(child: CircularProgressIndicator())
          : _usuarios.isEmpty
              // Message shown when there are no users in the database.
              // Mensaje que se muestra cuando no hay usuarios en la base de datos.
              ? const Center(
                  child: Text(
                    'No hay usuarios registrados',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color:  blue,
                    ),
                  ),
                )
              // List with a separator between each item.
              // Lista con un separador entre cada elemento.
              : ListView.separated(
                  padding: const EdgeInsets.all(10),
                  // Number of items in the list.
                  // Cantidad de elementos de la lista.
                  itemCount: _usuarios.length,
                  // Widget placed between items (10 px of vertical space).
                  // Widget colocado entre elementos (10 px de espacio vertical).
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: 10),
                  // Builds each item of the list according to its position (index).
                  // Construye cada elemento de la lista según su posición (index).
                  itemBuilder: (context, index) {
                    // User data at the current position.
                    // Datos del usuario en la posición actual.
                    final usuario = _usuarios[index];
                    // Card that contains the information of one user.
                    // Tarjeta que contiene la información de un usuario.
                    return Card(
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(5),
                      ),
                      // ListTile: ready-made row with icon, title, subtitle and actions.
                      // ListTile: fila predefinida con icono, título, subtítulo y acciones.
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 5,
                        ),
                        // Left side: blue box with a person icon.
                        // Lado izquierdo: caja azul con un icono de persona.
                        leading: Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color:  Color.fromARGB(255, 63, 165, 243),
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Color.fromARGB(255, 244, 246, 247),
                            size: 25,
                          ),
                        ),
                        // Title: the username.
                        // Título: el nombre de usuario.
                        title: Text(
                          usuario['usuario'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color:  blue,
                          ),
                        ),
                        // Subtitle: the user's email.
                        // Subtítulo: el correo del usuario.
                        subtitle: Text(
                          usuario['correo'].toString(),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: blue,
                          ),
                        ),
                        // Right side: edit and delete buttons side by side.
                        // Lado derecho: botones de editar y eliminar uno al lado del otro.
                        trailing: Row(
                          // Takes only the space needed by the buttons.
                          // Ocupa solo el espacio que necesitan los botones.
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // Edit button: opens the modify dialog with the user's data.
                            // Botón de editar: abre el diálogo de modificar con los datos del usuario.
                            IconButton(
                              icon: const Icon(Icons.edit),
                              color: Colors.green,
                              onPressed: () => _modificarUsuario(
                                usuario['id'] as int,
                                usuario['usuario'] as String,
                                usuario['correo'] as String,
                                usuario['password'] as String,
                              ),
                            ),
                            // Delete button: opens the delete confirmation dialog.
                            // Botón de eliminar: abre el diálogo de confirmación de eliminación.
                            IconButton(
                              icon: const Icon(Icons.delete),
                              color: Colors.red,
                              onPressed: () => _eliminarUsuario(
                                usuario['id'] as int,
                                usuario['usuario'] as String,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}