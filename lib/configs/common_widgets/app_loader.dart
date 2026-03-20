import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../routes/app_routes.dart';

class AppLoader {
  static final AppLoader _instance = AppLoader._internal();

  AppLoader._internal();

  factory AppLoader() => _instance;

  void showLoader() {
    showDialog(
      context: navigatorKey.currentContext!,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.transparent,
          elevation: 0,
          content: Center(
            child: SizedBox(
              height: 5.h,
              width: 5.h,
              child: const CircularProgressIndicator(),
            ),
          ),
        );
      },
    );
  }

  void hideLoader() {
    Navigator.of(getContext(), rootNavigator: true).pop();
  }
}
