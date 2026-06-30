import 'package:flutter/material.dart';
import 'package:password_holder/helpers.dart';
import 'package:path/path.dart' as p;
import 'package:password_holder/styles.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

class deleteEverything extends StatefulWidget {
  const deleteEverything({super.key});

  @override
  State<deleteEverything> createState() => _deleteEverythingState();
}

class _deleteEverythingState extends State<deleteEverything> {

  bool _hasUnderstandRisk = false;
  bool _obscureMasterPassword = true;

  // Controllers to track text inputs
  final TextEditingController _textConfirmationController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  // Condition check to dynamically enable/disable the delete action button
  bool get _isDeleteActionEnabled {
    return _hasUnderstandRisk && _textConfirmationController.text.trim() == 'DELETE';
  }

  Future<void> deleteEverything() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? action = prefs.getString('key');


    if (!_isDeleteActionEnabled) return;
    if (_passwordController.text == action){


      var databasesPath = await getDatabasesPath();
      String path = p.join(databasesPath, Config.dataBaseName);
      await deleteDatabase(path); // DELETE <<<<------

      ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All local vault data has been securely deleted.'),
        backgroundColor: Colors.redAccent,
      ),
    );
    }
    

  }

  void dispose() {
    _textConfirmationController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _executeDestructiveDelete() {
    if (!_isDeleteActionEnabled) return;

    print("Vault completely purged.");
    
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All local vault data has been securely deleted.'),
        backgroundColor: Colors.redAccent,
      ),
    );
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
      "Wipe Everything",
      style: TextStyle(
        color: Colors.red,
        fontWeight: FontWeight.w700,
        fontSize: 22.5,
      ),
    ),
    centerTitle: true,
  ),
  body: SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Warning Icon Header Section
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning_amber_rounded, color: Colors.red, size: 100),
            ],
          ),
          const SizedBox(height: 20),

          // Data Destruction Information Box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2C0B0E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF601410), width: 1.2),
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
                        'Data Destruction',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'All encrypted passwords, security keys, two-factor settings, and personal notes will be purged from this device and our secure cloud infrastructure.',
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
          const SizedBox(height: 15),

          // Danger Zone Information Box
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF2C0B0E),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: const Color(0xFF601410), width: 1.2),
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
                        'Danger Zone',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'This action is permanent and cannot be reversed. Proceed with extreme caution.',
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
          const SizedBox(height: 20),

          // Risk Disclaimer Acknowledgment Checkbox Box
          InkWell(
            onTap: () {
              setState(() {
                _hasUnderstandRisk = !_hasUnderstandRisk;
              });
            },
            borderRadius: BorderRadius.circular(16),
            child: Ink(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF161B26),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Theme(
                    data: ThemeData(
                      unselectedWidgetColor: const Color(0xFF8E9AA8),
                    ),
                    child: Checkbox(
                      value: _hasUnderstandRisk,
                      activeColor: Colors.blueAccent,
                      checkColor: Colors.white,
                      onChanged: (bool? val) {
                        setState(() {
                          _hasUnderstandRisk = val ?? false;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Text(
                      'I understand that my data cannot be recovered',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w500,
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 30),

          // Confirmation Text Input Label
          const Text(
            "TYPE 'DELETE' TO CONFIRM",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8E9AA8),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),

          // Confirmation Text Input Box Field
          TextField(
            controller: _textConfirmationController,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 18),
            textCapitalization: TextCapitalization.characters,
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1A1F2C),
              hintText: 'DELETE',
              hintStyle: const TextStyle(
                color: Colors.white24,
                fontSize: 18,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
            ),
          ),
          const SizedBox(height: 30),

          // Master Password Validation Input Label
          const Text(
            "MASTER PASSWORD",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF8E9AA8),
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 12),

          // Master Password Validation Input Box Field
          TextField(
            controller: _passwordController,
            obscureText: _obscureMasterPassword,
            onChanged: (_) => setState(() {}),
            style: const TextStyle(color: Colors.white, fontSize: 18),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1A1F2C),
              hintText: 'Enter master password',
              hintStyle: const TextStyle(
                color: Colors.white24,
                fontSize: 16,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide.none,
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureMasterPassword
                      ? Icons.visibility
                      : Icons.visibility_off,
                  color: const Color(0xFF8E9AA8),
                ),
                onPressed: () {
                  setState(() {
                    _obscureMasterPassword = !_obscureMasterPassword;
                  });
                },
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 18,
              ),
            ),
          ),
          const SizedBox(height: 40),

          // Destructive Execution Submission Button
          ElevatedButton(
            onPressed: deleteEverything,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFD32F2F),
              disabledBackgroundColor: const Color(0xFF161B26).withOpacity(0.6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14.0),
              ),
              minimumSize: const Size(double.infinity, 60),
              elevation: 0,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.delete_forever,
                  color: _isDeleteActionEnabled ? Colors.white : Colors.white12,
                  size: 24,
                ),
                const SizedBox(width: 10),
                Text(
                  "Delete Everything",
                  style: TextStyle(
                    color: _isDeleteActionEnabled ? Colors.white : Colors.white12,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  )
    );
  }
}
