import 'package:flutter/material.dart';
import 'package:pattern_lock/pattern_lock.dart';

class NewPatternLock extends StatelessWidget {
  NewPatternLock({super.key});
  final List<int> correctPattern = [1, 2, 3, 5, 7, 9];
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: SingleChildScrollView(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(top: 20),
              child: Center(
                child: Icon(Icons.lock),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Définir un schéma",
                style: TextStyle(fontFamily: "Times New Roman", fontSize: 16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(
                "Connectez au moins 4 points.",
                style: TextStyle(color: Colors.grey.shade500),
              ),
            ),
            Container(
              width: MediaQuery.of(context).size.width,
              height: MediaQuery.of(context).size.height / 3,
              child: PatternLock(
                // color of selected points.
                selectedColor: Colors.black,
                // radius of points.
                pointRadius: 4,
                // whether show user's input and highlight selected points.
                showInput: true,
                // count of points horizontally and vertically.
                dimension: 3,
                // padding of points area relative to distance between points.
                relativePadding: 0.7,
                // needed distance from input to point to select point.
                selectThreshold: 25,
                // whether fill points.
                fillPoints: true,
                // callback that called when user's input complete. Called if user selected one or more points.
                onInputComplete: (List<int> input) {
                  print("pattern is $input");
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
