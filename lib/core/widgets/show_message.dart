import 'package:flutter/material.dart';

/// Shows [message] in a snackbar, replacing any visible one.
void showMessageSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}
