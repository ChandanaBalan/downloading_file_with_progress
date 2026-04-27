import 'package:flutter/material.dart';

class StatusWidget extends StatelessWidget {
  final String text;

  const StatusWidget({super.key, required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(text);
  }
}