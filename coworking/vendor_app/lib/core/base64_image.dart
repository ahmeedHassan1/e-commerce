import 'dart:convert';

import 'package:material_ui/material_ui.dart';

class Base64Image extends StatelessWidget {
  const Base64Image(this.data, {super.key, this.height = 160});

  final String data;
  final double height;

  @override
  Widget build(BuildContext context) => Image.memory(
        base64Decode(data),
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
}
