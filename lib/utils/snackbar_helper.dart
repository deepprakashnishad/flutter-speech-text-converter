import 'package:flutter/material.dart';
import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';

void showAwesomeSnackBar(
    BuildContext context,
    String message, {
      String title = 'Oops!',
      ContentType contentType = ContentType.failure,
      String? actionLabel,
      VoidCallback? onAction,
    }) {
  final snackBar = SnackBar(
    elevation: 0,
    behavior: SnackBarBehavior.floating,
    backgroundColor: Colors.transparent,
    content: AwesomeSnackbarContent(
      title: title,
      message: message,
      contentType: contentType
    ),
    action: (actionLabel != null && onAction != null)
        ? SnackBarAction(
      label: actionLabel,
      onPressed: onAction,
      textColor: Colors.white,
    )
        : null,
  );

  ScaffoldMessenger.of(context).showSnackBar(snackBar);
}
