import 'package:flutter/material.dart';
import 'package:password_holder/styles.dart';

class SettingsButton
 extends StatelessWidget {
  const SettingsButton
  ({super.key, required this.function, required this.icon, required this.text, required this.thirdOption, required this.mainColor});

  final VoidCallback function;
  final IconData icon;
  final String text;
  final Widget thirdOption;
  final Color mainColor;
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: MainStyle.containerSettingsColor,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      minimumSize: Size(double.infinity, 50),
                    ),
                    onPressed: function,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              icon,
                              color: mainColor,
                              size: 25,
                            ),
                            SizedBox(width: 10),
                            Text(
                              text,
                              style: TextStyle(
                                fontSize: 18,
                                color: mainColor,
                              ),
                            ),
                          ],
                        ),

                        thirdOption
                      ],
                    ),
                  );
  }
}