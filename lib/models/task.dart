import 'package:material_ui/material_ui.dart';

enum Priority { low, medium, high }

/// A study subject with its own colour and icon.
class Subject {
  final String name;
  final IconData icon;
  final Color color;

  // constructor
  const Subject(this.name, this.icon, this.color);
}
