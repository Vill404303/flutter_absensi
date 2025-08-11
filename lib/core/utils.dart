import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class Utils {
  static void showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
      ),
    );
  }

  static String formatTime(DateTime dt) {
    return DateFormat.Hm().format(dt);
  }

  static String formatDate(DateTime dt) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(dt);
  }
}