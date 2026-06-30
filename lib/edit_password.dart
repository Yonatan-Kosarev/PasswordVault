import 'package:password_holder/helpers.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';
import 'package:flutter/material.dart';
import 'package:password_holder/generate_screen.dart';
import 'package:password_holder/styles.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;

class AddPasswordInfo {
  String textFieldPasswordName;
  String textFieldPasswordEmail;
  String imagePath;

  AddPasswordInfo({
    required this.textFieldPasswordName,
    required this.textFieldPasswordEmail,
    required this.imagePath,
  });
}

class EditPassword extends StatefulWidget {
  const EditPassword({super.key});

  @override
  State<EditPassword> createState() => _EditPasswordState();
}

class _EditPasswordState extends State<EditPassword> {
  bool hideShowTrueFalse = true;
  TextEditingController textfieldPasswordName = TextEditingController();
  TextEditingController textfieldPasswordEmail = TextEditingController();
  TextEditingController textfieldPasswordPassword = TextEditingController();
  File? image;
  late final int id;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Get the arguments safely
    final args = ModalRoute.of(context)!.settings.arguments;

    // Only initialize if we haven't already filled the text fields
    if (args is GeneratePasswordInfo && textfieldPasswordName.text.isEmpty) {
      textfieldPasswordName.text = args.textFieldPasswordName;
      textfieldPasswordEmail.text = args.textFieldPasswordEmail;
      textfieldPasswordPassword.text = args.textFieldPasswordPassword;
      id = args.passwordId;

      // Only set the image if a path was actually provided
      if (args.textFieldPasswordImage.isNotEmpty) {
        image = File(args.textFieldPasswordImage);
      }
    }
  }

  void showHidePassword() {
    setState(() {
      hideShowTrueFalse = !hideShowTrueFalse;
    });
  }

  //This let us pick the image from device
  Future<void> chooseCircleAvatar() async {
    var imagePicker = ImagePicker();

    XFile? tempImage = await imagePicker.pickImage(source: ImageSource.gallery);

    if (tempImage != null) {
      final directory = await getApplicationDocumentsDirectory();
      final fileName = p.basename(tempImage.path);
      final permanentPath = p.join(directory.path, fileName);
      final savedImage = await File(tempImage.path).copy(permanentPath);
      setState(() {
        image = savedImage;
      });
    } else {
      // User canceled the picker
    }
  }

  //This function open message box>>>>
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
            side: BorderSide(color: Colors.red, width: 2.0),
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

  Future<void> fullDelete(context) async {
    Database database = await getDataBase();
    var count = await database.rawDelete('DELETE FROM Passwords WHERE id = ?', [
      id,
    ]);
    assert(count == 1);
    await database.close();
    Navigator.pushNamed(context, "/");
  }


  Future<void> preDeletePassword() async {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          icon: Icon(Icons.dangerous),
          iconColor: Colors.redAccent,
          title: Text("Are you sure you want to delete this password?"),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(
              50.0,
            ), // Adjust the radius as needed
            side: BorderSide(color: Colors.red, width: 2.0),
          ),
          actions: [
            TextButton(
              onPressed: () => fullDelete(context),
              child: Icon(Icons.delete, color: Colors.red),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Icon(Icons.close_sharp, color: Colors.green),
            ),
          ],
        );
      },
    );
    
  }

  // This function updates the new data into our database>>>
  Future<void> updatePasswordProfile() async {
    if (textfieldPasswordName.text.isEmpty) {
      openDialog("Please enter a name for your password!!!");
      return;
    } else if (textfieldPasswordEmail.text.isEmpty) {
      openDialog("Please enter your email!!!");
      return;
    } else if (!textfieldPasswordEmail.text.contains("@")) {
      openDialog("Please use real email!!!");
      return;
    } else if (textfieldPasswordPassword.text.isEmpty) {
      openDialog("You defenetly need to enter the password!!!");
      return;
    }
    print(id);
    Database database = await getDataBase();
    await database.transaction((txn) async {
      int id2 = await txn.rawInsert(
        'UPDATE Passwords SET name = ?, email = ?, password = ?, image = ? WHERE id = ?',
        [
          encryptText(textfieldPasswordName.text),
          encryptText(textfieldPasswordEmail.text),
          encryptText(textfieldPasswordPassword.text),
          image?.path ?? "",
          id,
        ],
      );
    });
    await database.close();
    Navigator.pushNamed(context, "/");
  }

  void pass() {}

  @override
  Widget build(BuildContext context) {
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
          "Edit Password",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w700,
            fontSize: 22.5,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsetsGeometry.symmetric(horizontal: 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Column(
                    children: [
                      SizedBox(height: 45),
                      CircleAvatar(
                        radius: 80,
                        backgroundColor: const Color(0xff11244A),
                        backgroundImage: const AssetImage(
                          "assets/images/default_photo.jpg",
                        ),
                        foregroundImage: image != null
                            ? FileImage(image!)
                            : null,
                      ),
                      SizedBox(height: 15),
                      TextButton(
                        onPressed: chooseCircleAvatar,
                        style: TextButton.styleFrom(
                          backgroundColor: Color(0xff11244A),
                          foregroundColor: Color(0xff1354D8),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          fixedSize: Size.fromWidth(170),
                        ),
                        child: Text(
                          "Select an Image",
                          style: TextStyle(fontSize: 18.0),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: 50),
              Text(
                "Name",
                style: TextStyle(color: Colors.white, fontSize: 20.0),
              ),
              SizedBox(height: 15),
              TextField(
                controller: textfieldPasswordName,
                style: TextStyle(color: Color(0xff505E73)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color(0xff171F2E),
                  hintText: 'Gmail, Steam, e.g',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 15),
              Text(
                "Email",
                style: TextStyle(color: Colors.white, fontSize: 20.0),
              ),
              SizedBox(height: 15),
              TextField(
                controller: textfieldPasswordEmail,
                style: TextStyle(color: Color(0xff505E73)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color(0xff171F2E),
                  hintText: 'Example@gmail.com',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              SizedBox(height: 15),
              Text(
                "Password",
                style: TextStyle(color: Colors.white, fontSize: 20.0),
              ),
              SizedBox(height: 15),
              TextField(
                controller: textfieldPasswordPassword,
                style: TextStyle(color: Color(0xff505E73)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Color(0xff171F2E),
                  hintText: 'example1234',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  suffixIcon: IconButton(
                    onPressed: showHidePassword,
                    icon: Icon(
                      hideShowTrueFalse
                          ? Icons.visibility
                          : Icons.visibility_off,
                    ),
                  ),
                ),
                obscureText: hideShowTrueFalse,
              ),
              SizedBox(height: 30),

              ElevatedButton(
                onPressed: updatePasswordProfile,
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
                    Icon(Icons.save, color: Colors.white, size: 25),
                    Text(
                      "Save",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              ElevatedButton(
                onPressed: preDeletePassword,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.0),
                  ),
                  minimumSize: Size(double.infinity, 50),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.delete, color: Colors.white, size: 25),
                    Text(
                      "Delete password",
                      style: TextStyle(color: Colors.white, fontSize: 20),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
