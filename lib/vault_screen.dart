import 'dart:io';

import 'package:flutter/material.dart';

import 'package:flutter/material.dart';
import 'package:password_holder/generate_screen.dart';
import 'package:password_holder/helpers.dart';
import 'package:password_holder/styles.dart';
import 'package:path/path.dart' as p;
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:encrypt/encrypt.dart';
import 'dart:convert';
import 'package:flutter_screen_lock/flutter_screen_lock.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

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
  return decryptedList;
}

class ResultReadDataState extends ChangeNotifier{

  var _resultReadData = "";
  String get resultReadData => _resultReadData; 
  void changeResultReadData(newResult) {
    // 2. Protect against null values coming from SharedPreferences
    _resultReadData = newResult ?? ""; 
    notifyListeners();
  }
  }

class PasswordCard extends StatelessWidget {
  final String name;
  final String email;
  final String image;
  final String password;
  final int id;
  const PasswordCard({
    super.key,
    required this.name,
    required this.email,
    required this.image,
    required this.password,
    required this.id,
  });

  @override
  Widget build(BuildContext context) {
    void openEditPassword() {
      var passwordInfo = GeneratePasswordInfo(
        textFieldPasswordName: name,
        textFieldPasswordEmail: email,
        textFieldPasswordPassword: password,
        textFieldPasswordImage: image,
        passwordId: id,
      );
      Navigator.pushNamed(context, "/editPassword", arguments: passwordInfo);
    }

    getDataBase();

    bool hasValidImage = image.isNotEmpty && File(image).existsSync();
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: MainStyle.cloudBrust,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10.0),
        ),
        minimumSize: Size(double.infinity, 70),
      ),
      onPressed: openEditPassword,
      child: Row(
        children: [
          CircleAvatar(
            radius: 20,
            backgroundColor: const Color(0xff11244A),
            backgroundImage: const AssetImage(
              "assets/images/default_photo.jpg",
            ),
            foregroundImage: hasValidImage ? FileImage(File(image)) : null,
          ),
          SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: TextStyle(fontSize: 18, color: Colors.white)),
              Text(
                email,
                style: TextStyle(fontSize: 12, color: Colors.grey),
                textAlign: TextAlign.left,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  List<Map<String, dynamic>> listFullDatabase = [];
  TextEditingController firstPasswordController = TextEditingController();
  bool? localAskPassword = true;
  void openPassword() {}
  void openAddPassword() {
    Navigator.pushNamed(context, "/addPassword");
  }

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showLockScreen();
    });
  }

  void pushAndRead() {
    firstPasswordWrite();
    Navigator.pushNamed(context, "/");
  }

  void openDialog() {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(Icons.dangerous),
          iconColor: MainStyle.cloudBrust,
          title: Text("Enter Your password for the App"),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              50.0,
            ), // Adjust the radius as needed
            side: BorderSide(color: MainStyle.cloudBrust, width: 5.0),
          ),
          actions: [
            TextButton(
              onPressed: () => pushAndRead(),
              child: Icon(
                Icons.check,
                color: Colors.green,
                fontWeight: FontWeight.w700,
                size: 40,
              ),
            ),
          ],
          content: TextField(
            controller: firstPasswordController,
            keyboardType: TextInputType.number,
          ),
        );
      },
    );
  }

  Future<void> firstPasswordWrite() async {
    var password = firstPasswordController.text;
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    await prefs.setString('key', password);
    await prefs.setBool('askPassword', true);
    final String? action = prefs.getString('key');
  }

  Future<String?> firstPasswsordRead() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? action = prefs.getString('key');

    Provider.of<ResultReadDataState>(context, listen: false).changeResultReadData(action);
  }

  Future<String?> checkAskPassword() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final bool? action = prefs.getBool('askPassword');
    localAskPassword = action;
  }

  Future<void> changeAskPassword() async {
    var password = firstPasswordController.text;
    final SharedPreferences prefs = await SharedPreferences.getInstance();

    await prefs.setBool('askPassword', !localAskPassword!);
  }

  Future<void> _showLockScreen() async {
    if (localAskPassword ?? false) {
      //. check if localAskPassword is true
      await firstPasswsordRead();

      if (context.read<ResultReadDataState>().resultReadData == null || context.read<ResultReadDataState>().resultReadData == "") {
        openDialog();
        return;
      }
    }

    screenLock(
      context: context,
      correctString: Provider.of<ResultReadDataState>(context, listen: false).resultReadData,
      canCancel: true,
      config: const ScreenLockConfig(
        backgroundColor: Color(0xFF121421), 
      ),

      keyPadConfig: KeyPadConfig(
        buttonConfig: KeyPadButtonConfig(
          fontSize: 24,
          buttonStyle: OutlinedButton.styleFrom(
            shape: const CircleBorder(),
            backgroundColor: const Color(0xFF1E2237),
          ),
        ),
      ),
      cancelButton: const Icon(Icons.close, color: Colors.white54),
      deleteButton: const Icon(Icons.backspace_outlined, color: Colors.white54),

      onUnlocked: () {
        Navigator.pop(context);
        loadDatabase();
      },
      onMaxRetries: (retries) {
        print('Max retries reached: $retries');
      },
      retryDelay: const Duration(seconds: 5),
      maxRetries: 5,
    );
    changeAskPassword();
  }

  Future<void> loadDatabase() async {
    var tempList = await readDatabase();
    setState(() {
      listFullDatabase = tempList;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainStyle.whiteVulcan,
      floatingActionButton: FloatingActionButton(
        onPressed: openAddPassword,
        shape: CircleBorder(),
        backgroundColor: MainStyle.buttonBlue,
        child: Icon(Icons.add, color: Colors.white),
      ),

      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.lock),
          onPressed: () {
            screenLock(
              context: context,
              correctString: context.read<ResultReadDataState>().resultReadData,
              canCancel: true,
              config: const ScreenLockConfig(
                backgroundColor: Color(0xFF121421), // Dark Navy Background
              ),

              keyPadConfig: KeyPadConfig(
                buttonConfig: KeyPadButtonConfig(
                  fontSize: 24,
                  buttonStyle: OutlinedButton.styleFrom(
                    shape: const CircleBorder(),
                    backgroundColor: const Color(0xFF1E2237),
                  ),
                ),
              ),
              cancelButton: const Icon(Icons.close, color: Colors.white54),
              deleteButton: const Icon(
                Icons.backspace_outlined,
                color: Colors.white54,
              ),

              onUnlocked: () {
                Navigator.pop(context);
                loadDatabase();
              },
              onMaxRetries: (retries) {
                print('Max retries reached: $retries');
              },
              retryDelay: const Duration(seconds: 5),
              maxRetries: 5,
            );
          },
          color: Colors.white,
        ),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, "/settings");
            },
            icon: Icon(Icons.settings),
            color: Colors.white,
          ),
        ],

        backgroundColor: MainStyle.whiteVulcan,

        title: Text(
          "My Vault",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        alignment: AlignmentGeometry.centerLeft,
        margin: EdgeInsetsGeometry.all(30),
        child: Column(
          children: [
            TextField(
              style: TextStyle(color: Colors.white, fontSize: 18),
              decoration: InputDecoration(
                filled: true,
                fillColor: MainStyle.cloudBrust,
                icon: Icon(Icons.search, color: Colors.white),
                border: MainStyle.textFieldBorder,
                focusedBorder: MainStyle.textFieldBorder,
                hintText: "Search passwords...",
                hintStyle: TextStyle(color: Colors.grey),
              ),
            ),
            SizedBox(height: 20),
            Expanded(
              child: listFullDatabase.isEmpty
                  ? Text("You dont have any passwords")
                  : ListView.separated(
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 15),
                      itemCount: listFullDatabase.length,
                      itemBuilder: (context, index) {
                        var passwordInfo = listFullDatabase[index];
                        print(listFullDatabase);
                        return PasswordCard(
                          name: passwordInfo["name"],
                          email: passwordInfo["email"],
                          image: passwordInfo["image"],
                          password: passwordInfo["password"],
                          id: passwordInfo["id"],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
