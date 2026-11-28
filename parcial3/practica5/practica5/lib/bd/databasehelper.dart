import 'dart:async';
import 'dart:io';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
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
  Future<Database> get database async {
    // If it already exists, return it directly.
    // Si ya existe, la devuelve directamente.
    if (_database != null) return _database!;
    // Otherwise, initialize it and save it.
    // En caso contrario, la inicializa y la guarda.
    _database = await _initDB();
    return _database!;
  }

  // Configures and opens the database, creating the tables the first time.
  // Configura y abre la base de datos, creando las tablas la primera vez.
  Future<Database> _initDB() async {
    // On desktop platforms, SQLite must be initialized with FFI.
    // En plataformas de escritorio, SQLite debe inicializarse con FFI.
    if (Platform.isWindows || Platform.isMacOS || Platform.isLinux) {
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
        // Runs every time the database is opened, before anything else.
        // Se ejecuta cada vez que se abre la base de datos, antes que cualquier otra cosa.
        onConfigure: (db) async {
          // Enable foreign keys (SQLite has them disabled by default); needed for ON DELETE CASCADE.
          // Activa las llaves foráneas (SQLite las tiene desactivadas por defecto); necesario para ON DELETE CASCADE.
          await db.execute('PRAGMA foreign_keys = ON');
        },
        // Runs only once, when the database is created for the first time.
        // Se ejecuta solo una vez, cuando la base de datos se crea por primera vez.
        onCreate: (db, version) async {
          // SQL statement that creates the "usuarios" table (login data).
          // Sentencia SQL que crea la tabla "usuarios" (datos de acceso).
          // id: auto-incremental primary key; the other columns are required (NOT NULL).
          // id: llave primaria autoincremental; las demás columnas son obligatorias (NOT NULL).
          await db.execute('''
            CREATE TABLE usuarios(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              correo TEXT NOT NULL,
              usuario TEXT NOT NULL,
              password TEXT NOT NULL
            )
          ''');
          // SQL statement that creates the "datos" table (personal data of each user).
          // Sentencia SQL que crea la tabla "datos" (datos personales de cada usuario).
          // id_usuario: UNIQUE, so each user can have only one row of data (one-to-one relationship).
          // id_usuario: UNIQUE, por lo que cada usuario solo puede tener una fila de datos (relación uno a uno).
          // FOREIGN KEY: links id_usuario with usuarios(id).
          // FOREIGN KEY: vincula id_usuario con usuarios(id).
          // ON DELETE CASCADE: when a user is deleted, its row in "datos" is deleted automatically.
          // ON DELETE CASCADE: cuando se elimina un usuario, su fila en "datos" se elimina automáticamente.
          await db.execute('''
            CREATE TABLE datos(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              nombre TEXT NOT NULL,
              telefono TEXT NOT NULL,
              id_usuario INTEGER UNIQUE,
              FOREIGN KEY (id_usuario)
                REFERENCES usuarios(id)
                ON DELETE CASCADE
            )
          ''');
        },
      ),
    );
  }

  // Inserts a new user and its personal data, and returns the id of the new user.
  // Inserta un nuevo usuario y sus datos personales, y devuelve el id del nuevo usuario.
  Future<int> insertarUsuario(
    String correo,
    String usuario,
    String password,
    String nombre,
    String telefono,
  ) async {
    // Get the database (opens it if needed).
    // Obtiene la base de datos (la abre si es necesario).
    final db = await database;
    // Transaction: both inserts succeed together or none is saved (if there is an error, everything is undone).
    // Transacción: ambas inserciones se guardan juntas o ninguna se guarda (si hay un error, todo se deshace).
    return await db.transaction((txn) async {
      // Insert the login data into "usuarios" and get the generated id.
      // Inserta los datos de acceso en "usuarios" y obtiene el id generado.
      final idUsuario = await txn.insert('usuarios', {
        'correo': correo,
        'usuario': usuario,
        'password': password,
      });
      // Insert the personal data into "datos", linked to the user through id_usuario.
      // Inserta los datos personales en "datos", vinculados al usuario mediante id_usuario.
      await txn.insert('datos', {
        'nombre': nombre,
        'telefono': telefono,
        'id_usuario': idUsuario,
      });
      // Print in the console the id of the inserted user (useful for debugging).
      // Imprime en la consola el id del usuario insertado (útil para depurar).
      print('INSERTADO usuario id: $idUsuario');
      // Return the id of the new user.
      // Devuelve el id del nuevo usuario.
      return idUsuario;
    });
  }

  // Deletes the user with the given id and returns the number of deleted rows.
  // Elimina el usuario con el id indicado y devuelve la cantidad de filas eliminadas.
  Future<int> eliminarUsuario(int id) async {
    final db = await database;
    // Its row in "datos" is also deleted automatically thanks to ON DELETE CASCADE.
    // Su fila en "datos" también se elimina automáticamente gracias a ON DELETE CASCADE.
    // "where" defines the condition; "?" is replaced by the value in whereArgs (prevents SQL injection).
    // "where" define la condición; "?" se reemplaza por el valor de whereArgs (evita inyección SQL).
    return await db.delete('usuarios', where: 'id = ?', whereArgs: [id]);
  }

  // Updates the login data and the personal data of the user with the given id.
  // Actualiza los datos de acceso y los datos personales del usuario con el id indicado.
  Future<void> modificarUsuario(
    int id,
    String correo,
    String usuario,
    String password,
    String nombre,
    String telefono,
  ) async {
    final db = await database;
    // Transaction: both updates are applied together or none is applied.
    // Transacción: ambas actualizaciones se aplican juntas o ninguna se aplica.
    await db.transaction((txn) async {
      // Update the login data in "usuarios".
      // Actualiza los datos de acceso en "usuarios".
      await txn.update(
        'usuarios',
        {'correo': correo, 'usuario': usuario, 'password': password},
        where: 'id = ?',
        whereArgs: [id],
      );
      // Update the personal data in "datos" and save how many rows were modified.
      // Actualiza los datos personales en "datos" y guarda cuántas filas se modificaron.
      final filas = await txn.update(
        'datos',
        {'nombre': nombre, 'telefono': telefono},
        where: 'id_usuario = ?', 
        whereArgs: [id],
      );
      // If no row was modified, the user has no personal data; print a notice in the console.
      // Si no se modificó ninguna fila, el usuario no tiene datos personales; imprime un aviso en la consola.
      if (filas == 0) {
        print('El usuario no tiene datos');
      }
    });
  }

  // Returns the list of users together with their personal data.
  // Devuelve la lista de usuarios junto con sus datos personales.
  Future<List<Map<String, Object?>>> obtenerUsuarios() async {
    final db = await database;
    // rawQuery runs a custom SQL query.
    // rawQuery ejecuta una consulta SQL personalizada.
    // INNER JOIN joins both tables, keeping only users that have a matching row in "datos".
    // INNER JOIN une ambas tablas, conservando solo los usuarios que tienen una fila correspondiente en "datos".
    // "AS id_datos" renames d.id so it doesn't collide with u.id.
    // "AS id_datos" renombra d.id para que no choque con u.id.
    // ORDER BY u.id DESC: the newest users appear first.
    // ORDER BY u.id DESC: los usuarios más recientes aparecen primero.
    return await db.rawQuery('''
      SELECT u.id,
             u.correo,
             u.usuario,
             u.password,
             d.id AS id_datos,
             d.nombre,
             d.telefono,
             d.id_usuario
      FROM usuarios u
      INNER JOIN datos d
        ON u.id = d.id_usuario
      ORDER BY u.id DESC
    ''');
  }
}