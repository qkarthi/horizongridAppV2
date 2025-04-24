import 'package:flutter/material.dart';

class CustomMessage {
  static void show(BuildContext context, String message, {Function()? onOkPressed}) {
    final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

    if (context == null) {
      debugPrint("Context is null, cannot show dialog.");
      return;
    }

    showDialog(
      barrierDismissible: true,
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          insetPadding: EdgeInsets.zero,
          title: Text("Alert"),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: onOkPressed,
              child: Text("OK"),
            ),
          ],
        );
      },
    );
  }
}
