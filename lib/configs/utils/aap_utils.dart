import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:room_flex/configs/resources/sizing.dart';

import '../../routes/app_routes.dart';
import '../resources/resources.dart';

class Utils {
  static void showCustomModalBottomSheet({
    required BuildContext context,
    required Widget widget,
  }) {
    showModalBottomSheet<void>(
      context: context,
      scrollControlDisabledMaxHeightRatio: double.infinity,
      useSafeArea: false,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.0.w)),
      ),
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Container(
              height: 16.h,
              margin: EdgeInsets.symmetric(horizontal: 16.w),
              decoration: BoxDecoration(
                color: context.colors.white10,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(20.w),
                  topRight: Radius.circular(20.w),
                ),
              ),
            ),
            widget,
          ],
        );
      },
    );
  }

  static String formatDate(String isoDate) {
    // Parse the ISO 8601 date string to a DateTime object
    DateTime parsedDate = DateTime.parse(isoDate);

    // Format the date in the desired format
    String formattedDate = DateFormat('dd.MM.yyyy').format(parsedDate);

    return formattedDate;
  }

  static void showToast(BuildContext context, String message) {
    // Create the overlay entry to show the toast
    OverlayEntry overlayEntry = OverlayEntry(
      builder: (context) => Positioned(
        bottom: 10.0,
        right: 10,
        left: 10,
        // You can adjust the horizontal positioning
        child: Material(
          color: Colors.transparent,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 16.0),
            decoration: BoxDecoration(
              color: context.colors.primaryColor,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Text(
              message,
              style: context.textStyles.fs14_500OF.copyWith(
                color: context.colors.white,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ),
      ),
    );

    // Insert the overlay entry
    Overlay.of(context).insert(overlayEntry);

    // Remove the overlay after 2 seconds
    Future.delayed(Duration(seconds: 2), () {
      overlayEntry.remove();
    });
  }

  static void showSnackBar({
    required String message,
    BuildContext? buildContext,
    Color? bgColor,
  }) {
    final context = buildContext ?? navigatorKey.currentContext!;
    final messenger = ScaffoldMessenger.of(context);

    // Remove any existing SnackBar
    messenger.removeCurrentSnackBar();

    // Show the new SnackBar]
    messenger.showSnackBar(getSnackBar(context, message, bgColor: bgColor));
  }

  static SnackBar getSnackBar(
    BuildContext context,
    String message, {
    Color? bgColor,
  }) {
    return SnackBar(
      backgroundColor: bgColor ?? context.colors.primaryColor,
      elevation: 2.0,
      showCloseIcon: true,
      closeIconColor: context.colors.white,
      content: Center(
        child: Text(
          message,
          style: context.textStyles.fs14_500OF.copyWith(
            color: context.colors.white,
          ),
        ),
      ),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
    );
  }
}
