import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
// Package to use SQLite on desktop (Windows, macOS, Linux) through FFI.
// Paquete para usar SQLite en escritorio (Windows, macOS, Linux) mediante FFI.
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
class Databasehelper {
  // The only instance of the class, created once and shared by the whole app.
  // La única instancia de la clase, creada una sola vez y compartida por toda la app.
  static final Databasehelper _instance = Databasehelper._internal();
  // Factory constructor: always returns the same instance instead of creating a new one.
  // Constructor factory: siempre devuelve la misma instancia en lugar de crear una nueva.
  factory Databasehelper() => _instance;

  // Private constructor: prevents creating instances from outside the class.
  // Constructor privado: evita crear instancias desde fuera de la clase.
  Databasehelper._internal();

  // Database reference; it is null until it is opened for the first time.
  // Referencia a la base de datos; es null hasta que se abre por primera vez.
  Database? _database;

  // Getter that returns the database, opening it only if it isn't open yet (lazy initialization).
  // Getter que devuelve la base de datos, abriéndola solo si aún no está abierta (inicialización perezosa).
  Future<Database> get database async{
    // If it already exists, return it directly.
    // Si ya existe, la devuelve directamente.
    if(_database != null) return _database!;
    // Otherwise, initialize it and save it.
    // En caso contrario, la inicializa y la guarda.
    _database = await _initDB();
    return _database!;
  }

  // Configures and opens the database, creating the table the first time.
  // Configura y abre la base de datos, creando la tabla la primera vez.
  Future<Database> _initDB() async {
    // On desktop platforms, SQLite must be initialized with FFI.
    // En plataformas de escritorio, SQLite debe inicializarse con FFI.
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux){
      // Initialize the FFI SQLite engine.
      // Inicializa el motor SQLite FFI.
      sqfliteFfiInit();
      // Use the FFI factory as the database factory.
      // Usa la fábrica FFI como fábrica de bases de datos.
      databaseFactory = databaseFactoryFfi;
    }
    // Get the default folder where databases are stored.
    // Obtiene la carpeta predeterminada donde se guardan las bases de datos.
    final dbpath = await databaseFactory.getDatabasesPath();
    // Build the full path of the database file.
    // Construye la ruta completa del archivo de la base de datos.
    final path = join(dbpath, 'usuariosDB.db');

    // Open the database (it creates the file if it doesn't exist).
    // Abre la base de datos (crea el archivo si no existe).
    return await databaseFactory.openDatabase(
      path,
      options: OpenDatabaseOptions(
        // Database version (useful for future migrations).
        // Versión de la base de datos (útil para futuras migraciones).
        version: 1,
        // Runs only once, when the database is created for the first time.
        // Se ejecuta solo una vez, cuando la base de datos se crea por primera vez.
        onCreate: (db, version) async {
          // SQL statement that creates the "usuarios" table.
          // Sentencia SQL que crea la tabla "usuarios".
          // id: auto-incremental primary key; the other columns are required (NOT NULL).
          // id: llave primaria autoincremental; las demás columnas son obligatorias (NOT NULL).
          await db.execute(
            '''
            CREATE TABLE usuarios(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            correo TEXT NOT NULL,
            usuario TEXT NOT NULL,
            password TEXT NOT NULL)
            '''
          );
        }  
      )
    );
  }
  // Inserts a new user and returns the id of the inserted row.
  // Inserta un nuevo usuario y devuelve el id de la fila insertada.
  Future<int> insertarUsuario(
    String correo,
    String usuario,
    String password,
  )async{
    // Get the database (opens it if needed).
    // Obtiene la base de datos (la abre si es necesario).
    final db = await database;
    // Insert a row into the "usuarios" table using a map of column -> value.
    // Inserta una fila en la tabla "usuarios" usando un mapa de columna -> valor.
    return await db.insert('usuarios', {
      'correo' : correo,
      'usuario' : usuario,
      'password' : password,
    } 
    );
  }

  // Deletes the user with the given id and returns the number of deleted rows.
  // Elimina el usuario con el id indicado y devuelve la cantidad de filas eliminadas.
  Future<int> eliminarUsuario(
    int id,
  )async{
    final db = await database;
    // "where" defines the condition; "?" is replaced by the value in whereArgs (prevents SQL injection).
    // "where" define la condición; "?" se reemplaza por el valor de whereArgs (evita inyección SQL).
    return await db.delete('usuarios',where: 'id = ?', whereArgs: [id]);
  }

  // Updates the data of the user with the given id and returns the number of modified rows.
  // Actualiza los datos del usuario con el id indicado y devuelve la cantidad de filas modificadas.
  Future<int> modificarUsuario(
    int id,
    String correo,
    String usuario,
    String password,
  )async{
    final db = await database;
    return await db.update('usuarios', 
    // New values for the columns.
    // Nuevos valores para las columnas.
    {
      'correo' : correo,
      'usuario' : usuario,
      'password' : password,
    // Only the row whose id matches will be updated.
    // Solo se actualizará la fila cuyo id coincida.
    },where: 'id = ?', whereArgs: [id],
    );
  }

  // Returns the list of all the users stored in the table.
  // Devuelve la lista de todos los usuarios guardados en la tabla.
  Future<List> obtenerUsuarios()async{
    final db = await database;
    // Query all rows and columns of the table (equivalent to SELECT * FROM usuarios).
    // Consulta todas las filas y columnas de la tabla (equivale a SELECT * FROM usuarios).
    return await db.query('Usuarios');
  }
}