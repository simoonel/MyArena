import 'package:adaptive_platform_ui/adaptive_platform_ui.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:prova_dart/model/campo.dart';
import 'package:prova_dart/widget/slot_picker.dart';

class CampoDettaglioController {
  final Campo campo;

  CampoDettaglioController({required this.campo});
  Widget buildImage() {
    if (campo.fotoUrl.isEmpty) {
      return Container(
        height: 220,
        color: Colors.grey.shade300,
        child: const Icon(Icons.image, size: 80),
      );
    }

    return Image.network(
      campo.fotoUrl,
      height: 220,
      width: double.infinity,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          // height: 220,
          // color: Colors.grey.shade300,
          // child: const Icon(Icons.broken_image, size: 80),
        );
      },
    );
  }
}
