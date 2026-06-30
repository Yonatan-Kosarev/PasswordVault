import 'package:flutter/material.dart';
import 'package:password_holder/add_password.dart';
import 'package:password_holder/app_settings.dart';
import 'package:password_holder/delete_all_screen.dart';
import 'package:password_holder/edit_password.dart';
import 'package:password_holder/export_screen.dart';
import 'package:password_holder/generate_screen.dart';
import 'package:password_holder/import_screen.dart';
import 'package:password_holder/vault_screen.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  runApp(
    ChangeNotifierProvider(
      create: (_) => ResultReadDataState(),
      child: const MyApp(), // Ensure MyApp is passed as the child
    ),
  );
}

class MyApp extends StatelessWidget {

  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: "/",
      routes: {
        "/": (context) => VaultScreen(),
        "/generatePassword": (context) => GenerateScreen(),
        "/addPassword" : (context) => AddPassword(),
        "/editPassword" : (context) => EditPassword(),
        "/settings" : (context) => AppSettings(),
        "/export" : (context) => ExportScreen(),
        "/deleteEverything" : (context) => deleteEverything(),
        "/import" : (context) => ImportScreen(),
      },
      debugShowCheckedModeBanner: false,
    );
  }
}
