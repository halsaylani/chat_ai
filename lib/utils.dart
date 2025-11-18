import 'package:flutter/material.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../models/ThemeProvider.dart';
import 'package:local_auth/local_auth.dart';

class Util {
  //light theme
  static const bgColor = Color(0xFFF2F2F2);
  static const textColor = Color(0xFF000000);
  static const text2Color = Color(0xFF9199A1);

  static const cardColor = Color(0xFFFFFFFF);
  static const statusColor = Color(0xFFF3F0FB);
  static const btColor = Color(0xFF166945);

  //dark theme
  static const darkBgColor = Color(0xFF000000);
  static const darkTextColor = Color(0xFFFFFFFF);
  static const darkText2Color = Color(0xB3FFFFFF);

  static const darkCardColor = Color(0xFF1C1C1E);
  static const darkBtColor = Color(0xFF166945);
  static const darkStatusColor = Color(0xFF2A2D3E);

  //get height of screen
  static double height(BuildContext c) {
    var height = MediaQuery.of(c).size.height;
    return height;
  }

  //get width of screen
  static double width(BuildContext c) {
    var width = MediaQuery.of(c).size.width;
    return width;
  }

  // Navigate back
  void pop(BuildContext context) {
    Navigator.pop(context);
  }

  // Navigate to a screen
  void goTo(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
  }

  // Hide keyboard
  void hideKeyboard(BuildContext context) {
    FocusScope.of(context).unfocus();
  }

  static final LocalAuthentication _auth = LocalAuthentication();

  static Future<bool> authenticateWithBiometrics() async {
    try {
      final isAvailable = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;

      if (!isAvailable || !canCheck) return false;

      final bool didAuthenticate = await _auth.authenticate(
        localizedReason: 'Authenticate using biometrics',
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      return didAuthenticate;
    } catch (e) {
      print("Biometric authentication error: $e");
      return false;
    }
  }

  // Convert arabic to english numbers
  String convertArabicToEnglishNumbers(String input) {
    const Map<String, String> arabicToEnglish = {
      '٠': '0',
      '١': '1',
      '٢': '2',
      '٣': '3',
      '٤': '4',
      '٥': '5',
      '٦': '6',
      '٧': '7',
      '٨': '8',
      '٩': '9',
    };

    return input.split('').map((char) => arabicToEnglish[char] ?? char).join();
  }

  // Date formatted  dd-mmm-yyyy
  static String getFormattedDate() {
    DateTime now = DateTime.now();
    return "${now.day} ${_getMonthAbbreviation(now.month)} ${now.year}";
  }

  /// Returns month name
  static String _getMonthAbbreviation(int month) {
    const List<String> months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  // Internet Check (One-time Check)
  static Future<bool> isConnected() async {
    try {
      final result = await InternetAddress.lookup('google.com');
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  // Internet Check Real-time
  static Stream<bool> connectionStream() {
    return Connectivity().onConnectivityChanged.map((
      List<ConnectivityResult> results,
    ) {
      return results.isNotEmpty && results.first != ConnectivityResult.none;
    });
  }

  static void showDialogPrompt({
    required BuildContext context,
    String? title,
    String? content,
    VoidCallback? onConfirm,
    String? confirmText,
    VoidCallback? onCancel,
    String? cancelText,
  }) {
    final isIOS = Platform.isIOS;
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext ctx) {
        if (isIOS) {
          return CupertinoTheme(
            data: CupertinoThemeData(
              brightness: themeProvider.isDarkMode
                  ? Brightness.dark
                  : Brightness.light,
              primaryColor: themeProvider.isDarkMode
                  ? Colors.blue
                  : Colors.blue,
            ),
            child: CupertinoAlertDialog(
              title: title != null ? Text(title) : null,
              content: content != null ? Text(content) : null,
              actions: [
                if (onCancel != null)
                  CupertinoDialogAction(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onCancel();
                    },
                    child: Text(cancelText ?? 'Cancel'),
                  ),
                if (onConfirm != null)
                  CupertinoDialogAction(
                    onPressed: () {
                      Navigator.of(ctx).pop();
                      onConfirm();
                    },
                    isDefaultAction: true,
                    child: Text(confirmText ?? 'OK'),
                  ),
              ],
            ),
          );
        } else {
          return AlertDialog(
            title: title != null ? Text(title) : null,
            content: content != null ? Text(content) : null,
            actions: [
              if (onCancel != null)
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onCancel();
                  },
                  child: Text(cancelText ?? 'Cancel'),
                ),
              if (onConfirm != null)
                TextButton(
                  onPressed: () {
                    Navigator.of(ctx).pop();
                    onConfirm();
                  },
                  child: Text(confirmText ?? 'OK'),
                ),
            ],
          );
        }
      },
    );
  }

  static bool isIOS() {
    return Platform.isIOS;
  }
}
