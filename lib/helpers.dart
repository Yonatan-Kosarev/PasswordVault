import 'package:encrypt/encrypt.dart';
import 'dart:convert';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

class Config{
  static String buildInfo = "Build 2025.08.15";
  static String first = "Improved encryption performance for large vault exports";
  static String second = "Critical biometric login fixes for modern devices";
  static String third = "UI polish including updated Midnight Cobalt tokens";

  static String dataBaseName = "passly1.db";
}


String encryptText(String enterText) {
  final key = Key.fromUtf8('אeE8%ЫyP2?ЎrB3@ДoZ6#ЦbV7?ОiN8ש@В');

  final b64key = Key.fromUtf8(base64Url.encode(key.bytes).substring(0, 32));
  final fernet = Fernet(b64key);
  final encrypter = Encrypter(fernet);

  final encrypted = encrypter.encrypt(enterText);

  return encrypted.base64;
}

String decryptText(Encrypted enterText) {
  final key = Key.fromUtf8('אeE8%ЫyP2?ЎrB3@ДoZ6#ЦbV7?ОiN8ש@В');
  final b64key = Key.fromUtf8(base64Url.encode(key.bytes).substring(0, 32));
  final fernet = Fernet(b64key);
  final encrypter = Encrypter(fernet);
  final decrypted = encrypter.decrypt(enterText);

  return decrypted;
}

Future<Database> getDataBase() async {
  var databasesPath = await getDatabasesPath();
  String path = p.join(databasesPath, Config.dataBaseName);
  Database database = await openDatabase(
    path,
    version: 1,
    onCreate: (Database db, int version) async {
      await db.execute(
        'CREATE TABLE Passwords (id INTEGER PRIMARY KEY, name TEXT, email TEXT, password TEXT, image TEXT)',
      );
      
    },
  );
  return database;
}




Future<List<Map<String, dynamic>>> readDatabase() async {
  var databasesPath = await getDatabasesPath();
  Database database = await getDataBase();

  List<Map<String, dynamic>> queryResult = await database.rawQuery(
    'SELECT id, name, email, password, image FROM Passwords',
  );
  List<Map<String, dynamic>> decryptedList = queryResult.map((row) {
    Map<String, dynamic> mutableRow = Map<String, dynamic>.from(row);

    mutableRow["name"] = decryptText(Encrypted.fromBase64(mutableRow["name"]));
    mutableRow["password"] = decryptText(
      Encrypted.fromBase64(mutableRow["password"]),
    );
    mutableRow["email"] = decryptText(
      Encrypted.fromBase64(mutableRow["email"]),
    );

    return mutableRow;
  }).toList();

  for (var item in decryptedList) {
    print('${item["email"]} ${item["name"]} ${item["image"]}');
  }
  print(decryptedList);
  return decryptedList;
}


