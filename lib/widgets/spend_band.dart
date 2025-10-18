import 'package:flutter/material.dart';

class SpendBand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 100,
      width: double.infinity,
      color: Colors.blue[100],
      child: const Center(
        child: Text('Spend Band Widget', style: TextStyle(fontSize: 16)),
      ),
    );
  }
}