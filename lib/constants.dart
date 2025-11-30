import 'package:flutter/material.dart';

// set color for correct answer
const Color correct = Color(0xFF32AB58);
// set color for incorrect answer
const Color incorrect = Color(0xFFAB3232);
// set a neutral color
// not going to take pure white because it hurts eyes.
const Color neutral = Color.fromARGB(255, 216, 210, 210);

const Color background = Color(0xFF1A3464);

const BoxDecoration backgroundGradient = BoxDecoration(
  gradient: LinearGradient(
    colors: [
      Color(0xFF143068),
      Color(0xFF705793),
      Color(0xFF9064A1),
    ],
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
  ),
);

const Color pelajarHeaderFooter = Color(0xFF6A3F89); // Ungu tua
const Color pelajarContent = Color(0xFFEAD0E0);   // Ungu muda/pink

const Color bgGuru = Color.fromARGB(255, 220, 219, 219);