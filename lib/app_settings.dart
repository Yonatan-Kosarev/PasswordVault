import 'package:flutter/material.dart';
import 'package:password_holder/helpers.dart';
import 'package:password_holder/styles.dart';
import 'package:password_holder/vault_screen.dart';
import 'package:password_holder/widget_settings.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_android/shared_preferences_android.dart';

class AppSettings extends StatefulWidget {
  const AppSettings({super.key});

  @override
  State<AppSettings> createState() => _AppSettingsState();
}

class _AppSettingsState extends State<AppSettings> {
  TextEditingController oldPasswordController = TextEditingController();
  TextEditingController newPasswordController = TextEditingController();
  TextEditingController confirmPasswordController = TextEditingController();

  Future<void> updateMainPaassword() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? action = prefs.getString('key');

    if (action == oldPasswordController.text) {
      print("old password");
      if (newPasswordController.text == confirmPasswordController.text) {
        print("new pass");
        await prefs.setString('key', newPasswordController.text);
        Provider.of<ResultReadDataState>(
          context,
          listen: false,
        ).changeResultReadData(newPasswordController.text);
        print(
          Provider.of<ResultReadDataState>(
            context,
            listen: false,
          ).resultReadData,
        );
        Navigator.pop(context);
      }
      openDialog(
        "Please ensure that confirm new password is written correctly",
      );
    }
    openDialog("Please check if your old password is written correctly");
  }

  void openDialog(text) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(Icons.dangerous),
          iconColor: Colors.redAccent,
          title: Text(text),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              50.0,
            ), // Adjust the radius as needed
            side: BorderSide(color: Colors.red, width: 5.0),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Icon(Icons.close_sharp, color: Colors.red),
            ),
          ],
        );
      },
    );
  }

  void showVersion() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(
        0xFF0F131E,
      ), // Match your whiteVulcan / Dark background
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32.0)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24.0,
            right: 24.0,
            top: 32.0,
            bottom: MediaQuery.of(context).padding.bottom + 24.0,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // 1. Top Shield Blue Icon Circle
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: Color(0xFF112244),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Color(0xFF2F80ED),
                  size: 30,
                ),
              ),
              const SizedBox(height: 20),

              // 2. Title and Subtitle Version Header
              const Text(
                "Version Details",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 26.0,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                "v4.12.0-cobalt",
                style: TextStyle(
                  color: Color(0xFF2F80ED),
                  fontWeight: FontWeight.w600,
                  fontSize: 16.0,
                ),
              ),
              const SizedBox(height: 32),

              // 3. Build Information Field Block
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Build Information",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8E9AA8),
                    letterSpacing: 0.5,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1F2C),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Text(
                  Config.buildInfo,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // 4. "What's New" Changelog Container Section
              const Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "WHAT'S NEW",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF8E9AA8),
                    letterSpacing: 0.8,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: const Color(0xFF161B26),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1A62FF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            Config.first,
                            style: TextStyle(
                              color: Colors.grey.shade300,
                              fontSize: 16,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1A62FF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            Config.second,
                            style: TextStyle(
                              color: Colors.grey.shade300,
                              fontSize: 16,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 6.0),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: Color(0xFF1A62FF),
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Text(
                            Config.third,
                            style: TextStyle(
                              color: Colors.grey.shade300,
                              fontSize: 16,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // 5. App Close Button
              ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1A62FF),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16.0),
                  ),
                  minimumSize: const Size(double.infinity, 56),
                  elevation: 0,
                ),
                child: const Text(
                  "Close",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void changeMasterPassword() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return BottomSheet(
          backgroundColor: MainStyle.whiteVulcan,
          enableDrag: false,
          onClosing: () {},
          builder: (BuildContext context) {
            bool hideShowNewPass = true;
            bool hideShowPass = true;
            bool hideShowOldPass = true;
            return StatefulBuilder(
              builder: (BuildContext context, setState) => Padding(
                padding: EdgeInsets.only(
                  bottom: MediaQuery.of(context).viewInsets.bottom,
                ),
                child: Container(
                  decoration: BoxDecoration(
                    color: MainStyle.whiteVulcan,

                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: const BoxDecoration(
                            color: Color(0xFF13161F),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.refresh_rounded,
                            color: Color(0xFF2563EB),
                            size: 28,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "Change Master Password",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          "Ensure your vault remains protected with a strong, unique master key.",
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white54, fontSize: 13),
                        ),
                        const SizedBox(height: 24),

                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Current Password",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: oldPasswordController,
                          obscureText: hideShowOldPass,
                          style: const TextStyle(color: Colors.white),
                          keyboardType: TextInputType.number,

                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF1A1F2C),
                            hintText: 'Enter old password',
                            hintStyle: const TextStyle(color: Colors.white24),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  hideShowOldPass = !hideShowOldPass;
                                });
                              },
                              icon: Icon(
                                hideShowOldPass
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "New Password",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: newPasswordController,
                          keyboardType: TextInputType.number,

                          inputFormatters: <TextInputFormatter>[
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          obscureText: hideShowPass,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF1A1F2C),
                            hintText: 'Create new master key',
                            hintStyle: const TextStyle(color: Colors.white24),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  hideShowPass = !hideShowPass;
                                  print(hideShowPass);
                                });
                              },
                              icon: Icon(
                                hideShowPass
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                        ),

                        // --- Strength Indicator Bars ---
                        const SizedBox(height: 12),

                        const SizedBox(height: 8),
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Use 4 numbers",
                            style: TextStyle(
                              color: Colors.white38,
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // --- Confirm Password ---
                        const Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Confirm New Password",
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: confirmPasswordController,
                          obscureText: hideShowNewPass,
                          style: const TextStyle(color: Colors.white),
                          decoration: InputDecoration(
                            filled: true,
                            fillColor: const Color(0xFF1A1F2C),
                            hintText: 'Re-type new master key',
                            hintStyle: const TextStyle(color: Colors.white24),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                            suffixIcon: IconButton(
                              onPressed: () {
                                setState(() {
                                  hideShowNewPass = !hideShowNewPass;
                                  print(hideShowNewPass);
                                });
                              },
                              icon: Icon(
                                hideShowNewPass
                                    ? Icons.visibility
                                    : Icons.visibility_off,
                              ),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 18,
                            ),
                          ),
                        ),

                        const SizedBox(height: 32),

                        // --- Action Buttons ---
                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: updateMainPaassword,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFF2563EB),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 0,
                            ),
                            child: const Text(
                              "Update Password",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text(
                            "Cancel",
                            style: TextStyle(
                              color: Colors.white60,
                              fontSize: 16,
                            ),
                          ),
                        ),
                        const SizedBox(height: 10),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    void pass() {
      print(pass);
    }

    void openExport() {
      Navigator.pushNamed(context, "/export");
    }
    void openImport() {
      Navigator.pushNamed(context, "/import");
    }


    void openDeleteAll() {
      Navigator.pushNamed(context, "/deleteEverything");
    }

    return Scaffold(
      backgroundColor: MainStyle.whiteVulcan,
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () {
            Navigator.pop(context);
          },
          color: Colors.white,
        ),
        backgroundColor: MainStyle.whiteVulcan,

        title: Text(
          "Settings",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22.5,
          ),
        ),
        centerTitle: true,
      ),
      body: Container(
        margin: EdgeInsetsGeometry.all(15),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "SECURITY",
                style: TextStyle(
                  fontSize: 18,
                  color: MainStyle.textSettingsColor,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(height: 15),
            Container(
              color: MainStyle.containerSettingsColor,
              child: Column(
                children: [
                  SettingsButton(
                    function: changeMasterPassword,
                    icon: Icons.key,
                    text: "Change Master Password",
                    thirdOption: Icon(Icons.keyboard_arrow_right, size: 25),
                    mainColor: MainStyle.buttonBlue,
                  ),
                ],
              ),
            ),

            SizedBox(height: 25),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "DATA MANAGMENT",
                style: TextStyle(
                  fontSize: 18,
                  color: MainStyle.textSettingsColor,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(height: 15),
            Container(
              color: MainStyle.containerSettingsColor,
              child: Column(
                children: [
                  SettingsButton(
                    function: openExport,
                    mainColor: MainStyle.buttonBlue,
                    icon: Icons.upload,
                    text: "Export Vault",
                    thirdOption: Container(
                      width: 50,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 0.0,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(20.0),
                        color: MainStyle.containerSettingsColorText,
                      ),
                      child: Text(
                        "CSV",
                        style: TextStyle(
                          fontSize: 18,
                          color: MainStyle.buttonBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  SettingsButton(
                    mainColor: MainStyle.buttonBlue,
                    function: openImport,
                    icon: Icons.download,
                    text: "Import Vault",
                    thirdOption: Container(
                      width: 70,
                      decoration: BoxDecoration(
                        border: Border.all(
                          width: 0.0,
                          style: BorderStyle.solid,
                        ),
                        borderRadius: BorderRadius.circular(20.0),
                        color: MainStyle.containerSettingsColorText,
                      ),
                      child: Text(
                        "EXSEL",
                        style: TextStyle(
                          fontSize: 18,
                          color: MainStyle.buttonBlue,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                  SizedBox(height: 15),
                  SettingsButton(
                    mainColor: Colors.red,
                    function: openDeleteAll,
                    icon: Icons.delete_forever,
                    text: "Clear All Data",
                    thirdOption: Text(""),
                  ),
                ],
              ),
            ),
            SizedBox(height: 25),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                "ABOUT",
                style: TextStyle(
                  fontSize: 18,
                  color: MainStyle.textSettingsColor,
                ),
                textAlign: TextAlign.left,
              ),
            ),
            SizedBox(height: 15),
            Container(
              color: MainStyle.containerSettingsColor,
              child: Column(
                children: [
                  SettingsButton(
                    function: showVersion,
                    icon: Icons.info_outline,
                    text: "Version",
                    thirdOption: Text(
                      "v-0.019-cobalt",
                      style: TextStyle(
                        fontSize: 18,
                        color: MainStyle.textSettingsColor,
                      ),
                    ),
                    mainColor: MainStyle.buttonBlue,
                  ),
                  SettingsButton(
                    function: pass,
                    icon: Icons.question_answer_outlined,
                    text: "Contact Support",
                    thirdOption: Icon(
                      Icons.open_in_new,
                      size: 25,
                      color: MainStyle.buttonBlue,
                    ),
                    mainColor: MainStyle.buttonBlue,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
