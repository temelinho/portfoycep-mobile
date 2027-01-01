import 'package:flutter/material.dart';

import '../../core/errors/app_exception.dart';

/// Runs [action] and shows [done], or the message of the error. Returns
/// whether it was done.
Future<bool> runAction(
  BuildContext context,
  Future<void> Function() action, {
  String? done,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  String? message = done;
  var isDone = true;
  try {
    await action();
  } on AppException catch (error) {
    isDone = false;
    message = error.message;
  }
  if (message != null) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
  return isDone;
}
