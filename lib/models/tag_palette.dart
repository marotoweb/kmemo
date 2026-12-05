// lib/models/tag_palette.dart

import 'package:flutter/material.dart';

/// Colours a tag can use, in the order the colour index is stored.
///
/// The list is part of the data format: index 2 is always the purple, on every
/// device and every theme. Append new colours at the end, never reorder.
const List<Color> kTagPalette = [
  Color(0xFFE53935), // Red
  Color(0xFFD81B60), // Pink
  Color(0xFF8E24AA), // Purple
  Color(0xFF3949AB), // Indigo
  Color(0xFF1E88E5), // Blue
  Color(0xFF00ACC1), // Cyan
  Color(0xFF00897B), // Teal
  Color(0xFF43A047), // Green
  Color(0xFF7CB342), // Light green
  Color(0xFFFDD835), // Yellow
  Color(0xFFFB8C00), // Orange
  Color(0xFF6D4C41), // Brown
  Color(0xFF546E7A), // Blue grey
];

/// Colour for [index], or null when the tag has no colour. An index from a
/// payload this build does not know wraps into the palette.
Color? tagColorAt(int? index) =>
    index == null ? null : kTagPalette[index % kTagPalette.length];
