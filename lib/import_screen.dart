import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:password_holder/choosed_file_widget_import_screen.dart';
import 'package:password_holder/styles.dart';
import 'package:password_holder/widget_import_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import "package:flutter/services.dart" as s;


class ImportScreen extends StatefulWidget {
  const ImportScreen({super.key});

  @override
  State<ImportScreen> createState() => _ImportScreenState();
}

class _ImportScreenState extends State<ImportScreen> {
  final TextEditingController oldPasswordController = TextEditingController();

  bool hideShowPass = true; // Default to obscured for security
  bool chooseTxt = false;
  bool chooseCsv = true;
  bool choosedWidgetOutput = false;

  void changeChooseWidgetOutput(){
    setState(() {
        choosedWidgetOutput = !choosedWidgetOutput;
      });
  }

  String name = "";
  int size = 0;
  String? extension = "";
  String? path = "";
  Uint8List? bytes;

  void pass() {
    print(pass);
  }

  void changeTxt() {
    setState(() {
      chooseTxt = true;
      chooseCsv = false;
    });
  }

  void changeCsv() {
    setState(() {
      chooseCsv = true;
      chooseTxt = false;
    });
  }

  Future<void> pickFile() async {
    print("correct password");
    FilePickerResult? result = await FilePicker.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['csv', 'txt'],
    );
    print(result);
    if (result != null) {
      PlatformFile file = result.files.first;
      name = file.name;
      extension = file.extension;
      size = file.size;
      path = file.path;
      bytes = file.bytes;
      print("name = $name type = $extension size = $size path = $path");
      print("+++++++++++++++");
      changeChooseWidgetOutput();
      
    } else {
      // User canceled the picker
    }
  }

  Future<void> prepareImport() async {
    print("prepare");

    if (!chooseCsv && !chooseTxt) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an export format first.')),
      );
      return;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? action = prefs.getString('key');

    if (action == oldPasswordController.text) {
      try {
        final file = File(path!);
        if (await file.exists()) {
          String csvData = await file.readAsString();
          print(csvData);
          
        } else {
          print("Error: File does not exist at path.");
        }
      } catch (e) {
        print("Error reading file: $e");
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Incorrect master password.')),
      );
    }
  }

  @override
  void dispose() {
    oldPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MainStyle.whiteVulcan,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
          color: Colors.white,
        ),
        backgroundColor: MainStyle.whiteVulcan,
        title: const Text(
          "Import Vault",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Container(
          margin: const EdgeInsets.all(15),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Restore Vault",
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
              const SizedBox(height: 15),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Restore your vault from a backup file. Or Import from different application",
                  style: TextStyle(
                    fontSize: 16,
                    color: MainStyle.textSettingsColor,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Import Format",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: MainStyle.textSettingsColor,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Plain Text Option Button
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: MainStyle.cloudBrust,
                  minimumSize: const Size(double.infinity, 80),
                  side: BorderSide(
                    width: 3,
                    color: chooseTxt
                        ? MainStyle.buttonBlue
                        : MainStyle.textSettingsColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: changeTxt,
                child: Row(
                  children: [
                    const Icon(
                      Icons.description,
                      size: 30,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "Plain Text (.txt)",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        Text(
                          "Unencrypted, readable format",
                          style: TextStyle(
                            fontSize: 14,
                            color: MainStyle.textSettingsColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),

              // CSV Option Button
              OutlinedButton(
                style: OutlinedButton.styleFrom(
                  backgroundColor: MainStyle.cloudBrust,
                  minimumSize: const Size(double.infinity, 80),
                  side: BorderSide(
                    width: 3,
                    color: chooseCsv
                        ? MainStyle.buttonBlue
                        : MainStyle.textSettingsColor,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                ),
                onPressed: changeCsv,
                child: Row(
                  children: [
                    const Icon(
                      Icons.backup_table_outlined,
                      size: 30,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 15),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          "CSV Spreadsheet (.csv)",
                          style: TextStyle(fontSize: 18, color: Colors.white),
                        ),
                        Text(
                          "Compatible with Excel and other managers",
                          style: TextStyle(
                            fontSize: 14,
                            color: MainStyle.textSettingsColor,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
              // Border widget::::
              

              choosedWidgetOutput
                  ? ChoosedFileWidget(
                      name: name,
                      size: size,
                      extension: extension,
                      function: changeChooseWidgetOutput,
                    )
                  : ChooseWidget(pickFile: pickFile),

              // Security Alert Box
              const SizedBox(height: 25),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "VERIFY PASSWORD",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: MainStyle.textSettingsColor,
                  ),
                ),
              ),
              const SizedBox(height: 15),

              // Password input field
              TextField(
                controller: oldPasswordController,
                obscureText: hideShowPass,
                style: const TextStyle(color: Colors.white),
                keyboardType: TextInputType.number,
                inputFormatters: <TextInputFormatter>[
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF1A1F2C),
                  hintText: 'Enter main password',
                  hintStyle: const TextStyle(color: Colors.white24),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: () {
                      setState(() {
                        hideShowPass = !hideShowPass;
                      });
                    },
                    icon: Icon(
                      hideShowPass ? Icons.visibility_off : Icons.visibility,
                      color: Colors.white70,
                    ),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 18,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton(
                onPressed: prepareImport,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainStyle.buttonBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  minimumSize: const Size(double.infinity, 55),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.download_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                    SizedBox(width: 8),
                    Text(
                      "Import",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
