
import 'package:flutter/material.dart';
import 'package:password_holder/styles.dart';

class ChoosedFileWidget extends StatelessWidget {
  const ChoosedFileWidget({
    super.key,
    required this.name,
    required this.size,
    required this.extension,
    required this.function,
  });
  final String name;
  final int size;
  final String? extension;
  final Function function;

  void Change() {
    function();
    
  }

  @override
  Widget build(BuildContext context) {
    print("__________________________________");
    return Container(
      height: 70,
      decoration: BoxDecoration(
        
        border: Border.all(
          color: MainStyle.textSettingsColor,
          width: 2.0,
          style: BorderStyle.solid,
        ),
        borderRadius: BorderRadius.circular(10.0),
        color: MainStyle.cloudBrust,
        
      ),

      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
          
            children: [
              SizedBox(width: 15),
              Icon(Icons.privacy_tip, size: 30, color: MainStyle.buttonBlue),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    name,
                    style: TextStyle(fontSize: 18, color: Colors.white),
                  ),
                  Row(
                    
                    children: [
                      Text(
                        size.toString(),
                        style: TextStyle(
                          fontSize: 15,
                          color: MainStyle.textLabelGrey,
                        ),
                      ),
                      Text(
                        " • ",
                        style: TextStyle(
                          fontSize: 15,
                          color: MainStyle.textLabelGrey,
                        ),
                      ),
                      Text(
                        extension.toString(),
                        style: TextStyle(
                          fontSize: 15,
                          color: MainStyle.textLabelGrey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),

          TextButton(
            onPressed: Change,
            style: ElevatedButton.styleFrom(
              backgroundColor: MainStyle.cloudBrust,
            ),
            child: Text(
              "Change",
              style: TextStyle(fontSize: 20, color: MainStyle.buttonBlue),
            ),
          ),
          SizedBox()
        ],
      ),
    );
  }
}
