
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:password_holder/styles.dart';


class ChooseWidget extends StatelessWidget {
  const ChooseWidget({super.key, required this.pickFile});
  final VoidCallback pickFile;

  @override
  Widget build(BuildContext context) {
    print("ChooseWidget");
    print("+++++++++++++++++++++++++++++++++++++++++++++++");
    return DottedBorder(
      options: RoundedRectDottedBorderOptions(
        radius: Radius.circular(15),
        strokeWidth: 3,
        dashPattern: [12, 10],
        color: MainStyle.cloudBrust,
      ),
      child: Container(
        width: double.infinity,
        child: Center(
          child: Column(
            children: [
              SizedBox(height: 15),
              Icon(Icons.upload_file, size: 40, color: MainStyle.buttonBlue),
              SizedBox(height: 15),
              TextButton(
                onPressed: pickFile,
                style: ElevatedButton.styleFrom(
                  backgroundColor: MainStyle.cloudBrust,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                  minimumSize: Size(50, 45),
                ),
                child: Text(
                  "Choose File",
                  style: TextStyle(
                    color: MainStyle.buttonBlue,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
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
