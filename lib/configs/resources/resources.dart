import 'package:flutter/material.dart';
import 'app_colors.dart';

import 'app_strings.dart';
import 'app_text_styles.dart';

extension ResourceContext on BuildContext {
  AppColors get colors => AppColors(this);
  Strings get strings => Strings();
  AppTextStyles get textStyles => AppTextStyles(this);
}
