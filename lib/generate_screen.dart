import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:password_holder/add_password.dart';
import 'package:password_holder/styles.dart';
import 'dart:math';

class GeneratePasswordInfo {
  String textFieldPasswordName;
  String textFieldPasswordEmail;
  String textFieldPasswordPassword;
  String textFieldPasswordImage;
  int passwordId = 0;
  GeneratePasswordInfo({
    required this.passwordId,
    required this.textFieldPasswordName,
    required this.textFieldPasswordEmail,
    required this.textFieldPasswordPassword,
    required this.textFieldPasswordImage,
  });
}

class GenerateScreen extends StatefulWidget {
  const GenerateScreen({super.key});

  @override
  State<GenerateScreen> createState() => _GenerateScreenState();
}

class _GenerateScreenState extends State<GenerateScreen> {
  var securityValue = 0.0;
  var passwordSliderValue = 0.5;
  var passwordSliderNumber = 15.0;
  TextEditingController textfieldPassword = TextEditingController();
  // ignore: avoid_init_to_null
  var addPasswordNameAndEmail = AddPasswordInfo(
    textFieldPasswordName: "",
    textFieldPasswordEmail: "",
    imagePath: "",
  );

  bool includeUppercase = false;
  bool includeNumbers = false;
  bool includeSymbols = false;
  bool includeBelarusian = false;
  bool savedOrNot = false;
  var securityValuetext = "Weak"; // /Weak/Average/Strong/ Unique
  var securityValueColor = Colors.deepOrange;
  void copyPasswordButton() {
    Clipboard.setData(ClipboardData(text: textfieldPassword.text));
  }

  void changeSliderValue(a) {
    setState(() {
      passwordSliderNumber = a;
    });
    strenghtLogic();
  }

  void changeIncludeNumbers(a) {
    setState(() {
      includeNumbers = a;
    });
    strenghtLogic();
  }

  void changeIncludeSymbols(a) {
    setState(() {
      includeSymbols = a;
    });
    strenghtLogic();
  }

  void changeIncludeUppercase(a) {
    setState(() {
      includeUppercase = a;
    });
    strenghtLogic();
  }

  void changeIncludeBelarusian(a) {
    setState(() {
      includeBelarusian = a;
    });
    strenghtLogic();
  }

  void strenghtLogic() {
    var securityBallsCounter = 0;
    if (passwordSliderNumber < 8) {
      securityBallsCounter += 5;
    } else if (passwordSliderNumber < 16 && passwordSliderNumber > 8) {
      securityBallsCounter += 10;
    } else if (passwordSliderNumber < 25 && passwordSliderNumber > 16) {
      securityBallsCounter += 15;
    } else if (passwordSliderNumber > 25) {
      securityBallsCounter += 20;
    }
    if (includeUppercase == true) {
      securityBallsCounter += 15;
    }
    if (includeNumbers == true) {
      securityBallsCounter += 15;
    }
    if (includeSymbols == true) {
      securityBallsCounter += 15;
    }
    if (includeBelarusian == true) {
      securityBallsCounter += 15;
    }
    if (includeUppercase == true &&
        includeNumbers == true &&
        includeSymbols == true &&
        includeBelarusian == true) {
      securityBallsCounter += 20;
    }

    var tempValueText = "";
    var tempValueColor = Colors.deepOrange;
    // /Weak/Average/Strong/ Unique
    if (securityBallsCounter < 25) {
      tempValueText = "Weak";
      tempValueColor = Colors.deepOrange;
    } else if (securityBallsCounter < 50) {
      tempValueText = "Average";
      tempValueColor = Colors.yellow;
    } else if (securityBallsCounter < 75) {
      tempValueText = "Strong";
      tempValueColor = Colors.lightGreen;
    } else if (securityBallsCounter <= 100) {
      tempValueText = "Unique";
      tempValueColor = Colors.green;
    }
    setState(() {
      securityValuetext = tempValueText;
      securityValue = securityBallsCounter / 100;
      securityValueColor = tempValueColor;
    });
  }

  void generatePassword() {
    var englishUppercase = "ABCDEFGHIJKLMNOPQRSTUVWXYZ";
    var numbers = "0123456789";
    var belarusianUppercase = "АБВГДЕЁЖЗІЙКЛМНОПРСТУЎФХЦЧШЫЬЭЮЯ";
    var englishLowercase = "abcdefghijklmnopqrstuvwxyz";
    var symbols = "!@#%?";
    var finalPassword = "";
    var random = Random();
    while (finalPassword.length < passwordSliderNumber.toInt()) {
      var indexForLowercase = random.nextInt(englishLowercase.length);
      finalPassword += englishLowercase.substring(
        indexForLowercase,
        indexForLowercase + 1,
      );
      if (includeUppercase == true &&
          finalPassword.length < passwordSliderNumber.toInt()) {
        var indexForUppercase = random.nextInt(englishUppercase.length);
        finalPassword += englishUppercase.substring(
          indexForUppercase,
          indexForUppercase + 1,
        );
      }
      if (includeNumbers == true &&
          finalPassword.length < passwordSliderNumber.toInt()) {
        var indexForNumbers = random.nextInt(numbers.length);
        finalPassword += numbers.substring(
          indexForNumbers,
          indexForNumbers + 1,
        );
      }
      if (includeSymbols == true &&
          finalPassword.length < passwordSliderNumber.toInt()) {
        var indexForSymbols = random.nextInt(symbols.length);
        finalPassword += symbols.substring(
          indexForSymbols,
          indexForSymbols + 1,
        );
      }
      if (includeBelarusian == true &&
          finalPassword.length < passwordSliderNumber.toInt()) {
        var indexForBelarusian = random.nextInt(belarusianUppercase.length);
        finalPassword += belarusianUppercase.substring(
          indexForBelarusian,
          indexForBelarusian + 1,
        );
      }
    }
    textfieldPassword.text = finalPassword;
  }

  void addToDatabase() {
    var generatePasswordInfo = GeneratePasswordInfo(
      
      textFieldPasswordName: addPasswordNameAndEmail.textFieldPasswordName,
      textFieldPasswordEmail: addPasswordNameAndEmail.textFieldPasswordEmail,
      textFieldPasswordPassword: textfieldPassword.text,
      textFieldPasswordImage: addPasswordNameAndEmail.imagePath, passwordId: 0,
    );
    Navigator.pushNamed(
      context,
      "/addPassword",
      arguments: generatePasswordInfo,
    );
  }

  @override
  Widget build(BuildContext context) {
    addPasswordNameAndEmail =
        ModalRoute.of(context)!.settings.arguments as AddPasswordInfo;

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
          "Password Generator",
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
          alignment: AlignmentGeometry.centerLeft,
          margin: EdgeInsetsGeometry.all(30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,

            children: [
              Text(
                "Generated Password",
                style: TextStyle(color: Colors.white, fontSize: 20.0),
              ),
              SizedBox(height: 10),
              TextField(
                controller: textfieldPassword,

                style: TextStyle(color: Colors.white, fontSize: 20.0),
                maxLength: 30,
                readOnly: true,
                decoration: InputDecoration(
                  filled: true,
                  fillColor: MainStyle.cloudBrust,
                  suffixIcon: IconButton(
                    onPressed: copyPasswordButton,
                    icon: Icon(Icons.copy, color: Colors.white),
                  ),
                  border: MainStyle.textFieldBorder,
                  focusedBorder: MainStyle.textFieldBorder,
                ),
              ),
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Strengh",
                    style: TextStyle(color: Colors.white, fontSize: 20.0),
                  ),
                  Text(
                    securityValuetext,
                    style: TextStyle(color: securityValueColor, fontSize: 20),
                  ),
                ],
              ),
              SizedBox(height: 10),
              LinearProgressIndicator(
                backgroundColor: MainStyle.cloudBrust,
                color: Colors.green,
                value: securityValue,
                minHeight: 10,
                borderRadius: BorderRadiusGeometry.circular(20),
              ),
              SizedBox(height: 25),
              Text(
                "Options",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 22.5,
                  fontWeight: FontWeight.w700,
                ),
              ),
              SizedBox(height: 10),
              Container(
                alignment: AlignmentGeometry.centerLeft,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: MainStyle.cloudBrust,
                    width: 2.0,
                    style: BorderStyle.solid,
                  ),
                  borderRadius: BorderRadius.circular(10.0),
                  color: MainStyle.cloudBrust,
                ),
                child: Column(
                  children: [
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Password Lengh",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 20.0,
                            ),
                          ),
                          Text(
                            passwordSliderNumber.toInt().toString(),
                            style: TextStyle(color: Colors.white, fontSize: 18),
                          ),
                        ],
                      ),
                    ),
                    Slider(
                      value: passwordSliderNumber,
                      onChanged: changeSliderValue,
                      min: 6,
                      max: 30,
                      divisions: 24,
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Include uppercase (A-Z)",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                            ),
                          ),
                          Switch(
                            value: includeUppercase,
                            onChanged: changeIncludeUppercase,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Include numbers (0-9)",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                            ),
                          ),
                          Switch(
                            value: includeNumbers,
                            onChanged: changeIncludeNumbers,
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Include symbols (!@#%?)",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                            ),
                          ),
                          Switch(
                            value: includeSymbols,
                            onChanged: changeIncludeSymbols,
                          ),
                        ], //!@#%?
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsGeometry.symmetric(horizontal: 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Include Belarusian (АБВІЎ)",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18.0,
                            ),
                          ),
                          Switch(
                            value: includeBelarusian,
                            onChanged: changeIncludeBelarusian,
                          ),
                        ], //!@#%?
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 70),
              ElevatedButton(
                onPressed: generatePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainStyle.buttonBlue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.refresh, color: Colors.white, size: 35),
                    Text(
                      "Generate",
                      style: TextStyle(color: Colors.white, fontSize: 20.0),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 15),
              ElevatedButton(
                onPressed: addToDatabase,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainStyle.cloudBrust,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.save, color: MainStyle.denimBlue, size: 35),
                    Text(
                      "Save",
                      style: TextStyle(
                        color: MainStyle.denimBlue,
                        fontSize: 20.0,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
