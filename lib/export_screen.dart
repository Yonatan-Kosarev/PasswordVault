import 'dart:convert';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:password_holder/helpers.dart';
import 'package:password_holder/styles.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:csv/csv.dart';
import 'package:external_path/external_path.dart';

class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key});

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  bool hideShowPass = true; // Default to obscured for security
  bool chooseTxt = false;
  bool chooseCsv = true; // Default to true so an export option is pre-selected

  final TextEditingController oldPasswordController = TextEditingController();

  Future<String> pickFile() async {
    FilePickerResult? result = await FilePicker.pickFiles();

    if (result != null) {
      File file = File(result.files.single.path!);
      return result.files.single.path!;
    } else {
      // User canceled the picker
      return "";
    }
  }

  Future<void> prepareExport() async {
    print("prepare");

    // 1. Validate format selection
    if (!chooseCsv && !chooseTxt) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select an export format first.')),
      );
      return;
    }

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? action = prefs.getString('key');

    // 2. Verify Master Password
    if (action == oldPasswordController.text) {
      print("pass");

      // Fetch row data from your helper database file
      final data = await readDatabase();
      if (data.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No vault records found to export.')),
        );
        return;
      }

      try {
        String fileContent = "";
        String defaultFileName = "";
        List<String>? allowedExtensions;

        if (chooseCsv) {
          //HANDLE CSV EXPORT
          List<List<dynamic>> tempList = [];
          tempList.add(data.first.keys.toList()); // Add Headers

          for (var i in data) {
            tempList.add(i.values.toList()); // Add Values
          }

          fileContent = Csv().encode(tempList);
          defaultFileName = 'vault_export.csv';
          allowedExtensions = ['csv'];
        } else if (chooseTxt) {
          //HANDLE PLAIN TEXT EXPORT
          StringBuffer textBuffer = StringBuffer();
          textBuffer.writeln("PASSWORD HOLDER VAULT EXPORT");
          textBuffer.writeln("Export Date: ${DateTime.now().toLocal()}\n");

          for (var entry in data) {
            textBuffer.writeln("USERNAME: ${entry['name']}");
            textBuffer.writeln("Email: ${entry['email']}");
            textBuffer.writeln("Password: ${entry['password']}");
          }

          fileContent = textBuffer.toString();
          defaultFileName = 'vault_export.txt';
          allowedExtensions = ['txt'];
        }
        final Uint8List fileBytes = utf8.encode(fileContent);

        String? selectedFilePath = await FilePicker.saveFile(
          dialogTitle: 'Select where to save your export:',
          fileName: defaultFileName,
          type: FileType.custom,
          allowedExtensions: allowedExtensions,
          bytes: fileBytes, 
        );

        if (selectedFilePath == null) {
          return;
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Vault exported successfully!'),
            backgroundColor: Colors.green.shade700,
          ),
        );

        oldPasswordController.clear();
      } catch (e) {
        print("File Writing Exception Error: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to write file to storage: $e')),
        );
      }
    } else {
      print("Password Mismatch Error");
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Incorrect master password.'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // Exclusive toggle selection logic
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
          "Export Vault",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        // Prevents layout overflows when the soft keyboard pushes up
        child: Container(
          margin: const EdgeInsets.all(15),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Data Portability",
                  style: TextStyle(fontSize: 24, color: Colors.white),
                ),
              ),
              const SizedBox(height: 15),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Choose your preferred export format. Clear text files can be viewed by any software utility or data spreadsheet reader.",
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
                  "SELECT FORMAT",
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

              // Security Alert Box
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF2C0B0E),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFF601410),
                    width: 1.2,
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.warning_amber_rounded,
                      color: Color(0xFFE57373),
                      size: 28,
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Security Alert',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Exporting in cleartext exposes all your passwords. Ensure you store the resulting file in a physically secure location.',
                            style: TextStyle(
                              color: Colors.grey.shade400,
                              fontSize: 14,
                              height: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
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

              // Submission Button
              ElevatedButton(
                onPressed: prepareExport,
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
                    Icon(Icons.download, color: Colors.white, size: 24),
                    SizedBox(width: 8),
                    Text(
                      "Prepare Export",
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
