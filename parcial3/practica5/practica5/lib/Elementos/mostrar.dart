import 'package:flutter/material.dart';
import 'package:practica5/bd/databasehelper.dart';
class Mostrar extends StatefulWidget {

  const Mostrar({super.key});

  @override
  State<Mostrar> createState() => Parte();
}

class Parte extends State<Mostrar> {
  // Main color of the screen (used in texts, icons and backgrounds).
  // Color principal de la pantalla (usado en textos, iconos y fondos).
  final Color colorPrincipal = const Color.fromARGB(255, 103, 104, 235);
  // Background color (defined but not used in this code).
  // Color de fondo (definido pero no usado en este código).
  final Color colorFondo = const Color.fromARGB(255, 103, 104, 235);

  // List of users loaded from the database (each user is a map of column name -> value).
  // Lista de usuarios cargados desde la base de datos (cada usuario es un mapa de nombre de columna -> valor).
  List<Map<String, Object?>> _usuarios = [];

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
      // Print in the console how many users were found and their data (useful for debugging).
      // Imprime en la consola cuántos usuarios se encontraron y sus datos (útil para depurar).
      print('USUARIOS ENCONTRADOS: ${datos.length}');
      print(datos);
      // If the widget is no longer on screen, stop here.
      // Si el widget ya no está en pantalla, se detiene aquí.
      if (!mounted) return;
      // Update the state: save the users so the list is redrawn.
      // Actualiza el estado: guarda los usuarios para que se redibuje la lista.
      setState(() {
        _usuarios = List<Map<String, Object?>>.from(datos);
      });
    } catch (e) {
      // Print the error in the console.
      // Imprime el error en la consola.
      print('ERROR AL CARGAR: $e');
    }
  }

  // Shows a dialog with editable fields to modify an existing user.
  // Muestra un diálogo con campos editables para modificar un usuario existente.
  Future<void> _modificarUsuario(
    int id,
    String usuario,
    String correo,
    String password,
    String nombre,
    String telefono,
  ) async {
    // Controllers pre-filled with the current data of the user.
    // Controladores prellenados con los datos actuales del usuario.
    final nuevousuario = TextEditingController(text: usuario);
    final nuevocorreo = TextEditingController(text: correo);
    final nuevopassword = TextEditingController(text: password);
    final nuevonombre = TextEditingController(text: nombre);
    final nuevotelefono = TextEditingController(text: telefono);

    // Show the edit dialog and wait until it is closed.
    // Muestra el diálogo de edición y espera hasta que se cierre.
    await showDialog(
      context: context,
      // Builds the dialog (uses its own context: dialogContext).
      // Construye el diálogo (usa su propio contexto: dialogContext).
      builder: (dialogContext) => AlertDialog(
        title: Text('Usuario a Modificar \n ¿Deseas Modificar "$usuario"?'),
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
                  decoration: const InputDecoration(labelText: 'Usuario'),
                ),
                // Email field.
                // Campo de correo.
                TextField(
                  controller: nuevocorreo,
                  decoration: const InputDecoration(labelText: 'Correo'),
                ),
                // Password field (characters are hidden).
                // Campo de contraseña (los caracteres están ocultos).
                TextField(
                  controller: nuevopassword,
                  obscureText: true,
                  decoration: const InputDecoration(labelText: 'Contraseña'),
                ),
                // Full name field.
                // Campo de nombre completo.
                TextField(
                  controller: nuevonombre,
                  decoration: const InputDecoration(labelText: 'Nombre'),
                ),
                // Phone field (shows a numeric keyboard).
                // Campo de teléfono (muestra un teclado numérico).
                TextField(
                  controller: nuevotelefono,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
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
              // Update the user in the database with the new values.
              // Actualiza el usuario en la base de datos con los nuevos valores.
              await Databasehelper().modificarUsuario(
                id,
                nuevocorreo.text,
                nuevousuario.text,
                nuevopassword.text,
                nuevonombre.text,
                nuevotelefono.text,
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
                  backgroundColor: Colors.blueAccent,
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
    nuevonombre.dispose();
    nuevotelefono.dispose();
  }

  // Asks for confirmation and, if accepted, deletes the user with the given id.
  // Pide confirmación y, si se acepta, elimina el usuario con el id indicado.
  Future<void> _eliminarUsuario(int id, String usuario) async {
    // Show a confirmation dialog; it returns true/false depending on the pressed button.
    // Muestra un diálogo de confirmación; devuelve true/false según el botón presionado.
    final confirmacion = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        // Message with the name of the user to be deleted.
        // Mensaje con el nombre del usuario que se va a eliminar.
        content: Text('¿Deseas eliminar a "$usuario"?'),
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
        SnackBar(
          content: const Text(
            "Usuario Eliminado",
            style: TextStyle(color: Colors.white),
          ),
          backgroundColor: colorPrincipal,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // Shows a read-only dialog with the general data of a user.
  // Muestra un diálogo de solo lectura con los datos generales de un usuario.
  void _mostrarDatosGenerales(
    String usuario,
    String correo,
    String nombre,
    String telefono,
  ) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        // Title with the username, styled in bold with the main color.
        // Título con el nombre de usuario, con estilo en negritas y el color principal.
        title: Text(
          'Datos Generales\nNombre de usuario: $usuario',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: colorPrincipal,
          ),
        ),
        // Scrollable content so it fits on small screens.
        // Contenido desplazable para que quepa en pantallas pequeñas.
        content: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            // Column with the texts aligned to the left, taking only the needed space.
            // Columna con los textos alineados a la izquierda, ocupando solo el espacio necesario.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Email of the user.
                // Correo del usuario.
                Text(
                  'El Correo es:\n$correo',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: colorPrincipal,
                  ),
                ),
                // Vertical space of 8 pixels.
                // Espacio vertical de 8 píxeles.
                const SizedBox(height: 8),
                // Full name of the user.
                // Nombre completo del usuario.
                Text(
                  'El Nombre completo es:\n$nombre',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: colorPrincipal,
                  ),
                ),
                const SizedBox(height: 8),
                // Phone number of the user.
                // Teléfono del usuario.
                Text(
                  'El teléfono es:\n$telefono',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                    color: colorPrincipal,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          // "Close" button: closes the dialog.
          // Botón "Cerrar": cierra el diálogo.
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text("Cerrar"),
          ),
        ],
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
      // RefreshIndicator: lets the user pull down to reload the data.
      // RefreshIndicator: permite al usuario jalar hacia abajo para recargar los datos.
      body: RefreshIndicator(
        // Function executed when the user pulls down to refresh.
        // Función que se ejecuta cuando el usuario jala hacia abajo para refrescar.
        onRefresh: _cargarDatos,
        // If there are no users show a message, otherwise show the list.
        // Si no hay usuarios muestra un mensaje; en caso contrario muestra la lista.
        child: _usuarios.isEmpty
            // A ListView is used (instead of a simple widget) so the pull-to-refresh also works when empty.
            // Se usa un ListView (en lugar de un widget simple) para que el jalar-para-refrescar también funcione cuando está vacío.
            ? ListView(
                children: [
                  // Banner shown when the database is empty.
                  // Banner que se muestra cuando la base de datos está vacía.
                  Container(
                    alignment: AlignmentDirectional.center,
                    width: double.infinity,
                    height: 50,
                    color: colorPrincipal,
                    child: const Text(
                      'Base de datos vacía',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontStyle: FontStyle.italic,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              )
            // List with a separator between each item.
            // Lista con un separador entre cada elemento.
            : ListView.separated(
                // Always allows scrolling, so pull-to-refresh works even with few items.
                // Siempre permite desplazarse, así el jalar-para-refrescar funciona incluso con pocos elementos.
                physics: const AlwaysScrollableScrollPhysics(),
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
                      // Left side: colored box with a person icon.
                      // Lado izquierdo: caja de color con un icono de persona.
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorPrincipal,
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: const Icon(
                          Icons.person,
                          color: Colors.white,
                          size: 25,
                        ),
                      ),
                      // Title: username (bold) and email, one below the other.
                      // Título: nombre de usuario (negritas) y correo, uno debajo del otro.
                      title: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario['usuario'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                              color: colorPrincipal,
                            ),
                          ),
                          Text(
                            usuario['correo'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 11,
                              color: colorPrincipal,
                            ),
                          ),
                        ],
                      ),
                      // Subtitle: full name and phone, one below the other.
                      // Subtítulo: nombre completo y teléfono, uno debajo del otro.
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            usuario['nombre'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 11,
                              color: colorPrincipal,
                            ),
                          ),
                          Text(
                            usuario['telefono'].toString(),
                            style: TextStyle(
                              fontWeight: FontWeight.normal,
                              fontSize: 11,
                              color: colorPrincipal,
                            ),
                          ),
                        ],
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
                            icon: const Icon(Icons.edit_outlined),
                            color: Colors.green,
                            onPressed: () => _modificarUsuario(
                              usuario['id'] as int,
                              usuario['usuario'] as String,
                              usuario['correo'] as String,
                              usuario['password'] as String,
                              usuario['nombre'] as String,
                              usuario['telefono'] as String,
                            ),
                          ),
                          // Delete button: opens the delete confirmation dialog.
                          // Botón de eliminar: abre el diálogo de confirmación de eliminación.
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            color: Colors.red,
                            onPressed: () => _eliminarUsuario(
                              usuario['id'] as int,
                              usuario['usuario'].toString(),
                            ),
                          ),
                        ],
                      ),
                      // When tapping the row, show the general data of the user.
                      // Al tocar la fila, muestra los datos generales del usuario.
                      onTap: () {
                        _mostrarDatosGenerales(
                          usuario['usuario'].toString(),
                          usuario['correo'].toString(),
                          usuario['nombre'].toString(),
                          usuario['telefono'].toString(),
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}