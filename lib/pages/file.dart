import 'package:flutter/material.dart';
import 'package:org_flutter/org_flutter.dart';

class FilePage extends StatelessWidget {
  final String filename;
  final String content;

  static MaterialPageRoute route(FilePage page) =>
      MaterialPageRoute(builder: (context) => page);
  const FilePage({required this.filename, required this.content});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        appBar: AppBar(),
        body: GestureDetector(
          onHorizontalDragEnd: (details) {
            if (details.velocity.pixelsPerSecond.dx > 0) {
              Navigator.of(context).pop();
            }
          },
          child: Column(children: [
            Text(filename, style: TextStyle(fontSize: 20)),
            Divider(height: 10),
            Flexible(
                child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Org(content),
            )),
          ]),
        ),
      ),
    );
  }
}
