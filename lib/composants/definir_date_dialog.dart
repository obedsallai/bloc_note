import 'package:flutter/material.dart';

class DefinirDateDialog extends StatelessWidget {
  const DefinirDateDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Card(
              color: Colors.yellow,
              child: Dialog(
                backgroundColor: Colors.blue,
                child: Column(
                  children: [Text("Happiness")],
                ),
              ),
            ),
          ) 
        ],
      ),
    );
  }
}
