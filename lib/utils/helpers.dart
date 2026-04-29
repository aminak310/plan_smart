import 'package:flutter/material.dart';

/// Returns color based on task priority
Color getPriorityColor(String priority) {
  switch (priority) {
    case "High":
      return Colors.red;
    case "Medium":
      return Colors.orange;
    case "Low":
      return Colors.green;
    default:
      return Colors.grey;
  }
}

/// Formats DateTime to dd/mm/yyyy
String formatDate(DateTime? date) {
  if (date == null) return "No Date";
  return "${date.day.toString().padLeft(2,'0')}/"
      "${date.month.toString().padLeft(2,'0')}/"
      "${date.year}";
}