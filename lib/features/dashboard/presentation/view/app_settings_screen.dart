import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:room_flex/configs/resources/resources.dart';
import 'package:room_flex/configs/resources/sizing.dart';
import 'package:room_flex/configs/theme/theme_provider.dart';
import 'package:room_flex/configs/utils/settings_provider.dart';
import 'package:room_flex/l10n/app_localizations.dart';

class AppSettingsScreen extends StatelessWidget {
  static String route = "/AppSettingsScreen";
  const AppSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.colors.scaffoldBackground,
      appBar: AppBar(
        title: Text(
          AppLocalizations.of(context)?.settings ?? "Settings",
          style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
        ),
        backgroundColor: context.colors.primaryColor,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader(
              context,
              AppLocalizations.of(context)!.appearance,
              Icons.palette_outlined,
            ),
            SizedBox(height: 12.h),
            _buildThemeSwitcher(context),

            SizedBox(height: 32.h),

            _buildSectionHeader(
              context,
              AppLocalizations.of(context)!.regionalSettings,
              Icons.language_outlined,
            ),
            SizedBox(height: 12.h),
            _buildCurrencySelector(context),
            SizedBox(height: 12.h),
            _buildLocaleSelector(context),

            SizedBox(height: 32.h),

            _buildSectionHeader(
              context,
              AppLocalizations.of(context)!.about,
              Icons.info_outline,
            ),
            SizedBox(height: 12.h),
            _buildAboutCard(context),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    IconData icon,
  ) {
    return Row(
      children: [
        Icon(icon, color: context.colors.primaryColor, size: 24.sp),
        SizedBox(width: 12.w),
        Text(
          title,
          style: TextStyle(
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
            color: context.colors.textPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildThemeSwitcher(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return Container(
          decoration: BoxDecoration(
            color: context.colors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: SwitchListTile(
            value: themeProvider.isDarkMode,
            onChanged: (value) => themeProvider.toggleTheme(),
            title: Text(
              AppLocalizations.of(context)!.darkMode,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
                color: context.colors.textPrimary,
              ),
            ),
            subtitle: Text(
              themeProvider.isDarkMode
                  ? AppLocalizations.of(context)!.darkModeEnabled
                  : AppLocalizations.of(context)!.lightModeEnabled,
              style: TextStyle(
                fontSize: 13.sp,
                color: context.colors.textSecondary,
              ),
            ),
            secondary: Container(
              padding: EdgeInsets.all(10.w),
              decoration: BoxDecoration(
                color: themeProvider.isDarkMode
                    ? Colors.indigo.withValues(alpha: 0.1)
                    : Colors.amber.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                themeProvider.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: themeProvider.isDarkMode ? Colors.indigo : Colors.amber,
                size: 24.sp,
              ),
            ),
            activeThumbColor: context.colors.primaryColor,
          ),
        );
      },
    );
  }

  Widget _buildCurrencySelector(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: context.colors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.green.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.attach_money_rounded,
                      color: Colors.green,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.currency,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textPrimary,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.selectCurrency,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              Wrap(
                spacing: 8.w,
                runSpacing: 8.h,
                children: SupportedCurrency.values.map((currency) {
                  final isSelected = settingsProvider.currency == currency;
                  return GestureDetector(
                    onTap: () => settingsProvider.setCurrency(currency),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 10.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.colors.primaryColor
                            : context.colors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? context.colors.primaryColor
                              : context.colors.divider,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _getCurrencySymbol(currency),
                            style: TextStyle(
                              fontSize: 16.sp,
                              fontWeight: FontWeight.bold,
                              color: isSelected
                                  ? Colors.white
                                  : context.colors.textPrimary,
                            ),
                          ),
                          SizedBox(width: 6.w),
                          Text(
                            _getCurrencyName(currency),
                            style: TextStyle(
                              fontSize: 14.sp,
                              fontWeight: FontWeight.w600,
                              color: isSelected
                                  ? Colors.white
                                  : context.colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLocaleSelector(BuildContext context) {
    return Consumer<SettingsProvider>(
      builder: (context, settingsProvider, _) {
        return Container(
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: context.colors.cardBackground,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 10,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.translate_rounded,
                      color: Colors.blue,
                      size: 24.sp,
                    ),
                  ),
                  SizedBox(width: 14.w),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          AppLocalizations.of(context)!.language,
                          style: TextStyle(
                            fontSize: 16.sp,
                            fontWeight: FontWeight.w600,
                            color: context.colors.textPrimary,
                          ),
                        ),
                        Text(
                          AppLocalizations.of(context)!.chooseLanguage,
                          style: TextStyle(
                            fontSize: 13.sp,
                            color: context.colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: 16.h),
              ...SettingsProvider.availableLocales.map((localeOption) {
                final isSelected =
                    settingsProvider.locale.languageCode ==
                    localeOption.locale.languageCode;
                return Padding(
                  padding: EdgeInsets.only(bottom: 8.h),
                  child: InkWell(
                    onTap: () =>
                        settingsProvider.setLocale(localeOption.locale),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 16.w,
                        vertical: 12.h,
                      ),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? context.colors.primaryColor.withValues(alpha: 0.1)
                            : context.colors.scaffoldBackground,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isSelected
                              ? context.colors.primaryColor
                              : context.colors.divider,
                          width: isSelected ? 2 : 1,
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            _getLanguageFlag(localeOption.locale.languageCode),
                            style: TextStyle(fontSize: 24.sp),
                          ),
                          SizedBox(width: 12.w),
                          Expanded(
                            child: Text(
                              localeOption.name,
                              style: TextStyle(
                                fontSize: 15.sp,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                                color: isSelected
                                    ? context.colors.primaryColor
                                    : context.colors.textPrimary,
                              ),
                            ),
                          ),
                          if (isSelected)
                            Icon(
                              Icons.check_circle,
                              color: context.colors.primaryColor,
                              size: 20.sp,
                            ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAboutCard(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: context.colors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(
            Icons.home_work_rounded,
            size: 48.sp,
            color: context.colors.primaryColor,
          ),
          SizedBox(height: 12.h),
          Text(
            "RoomFlex",
            style: TextStyle(
              fontSize: 20.sp,
              fontWeight: FontWeight.bold,
              color: context.colors.textPrimary,
            ),
          ),
          SizedBox(height: 4.h),
          Text(
            "${AppLocalizations.of(context)!.version} 2.0.0",
            style: TextStyle(
              fontSize: 13.sp,
              color: context.colors.textSecondary,
            ),
          ),
          SizedBox(height: 8.h),
          Text(
            AppLocalizations.of(context)!.appDescription,
            style: TextStyle(
              fontSize: 13.sp,
              color: context.colors.textSecondary,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  String _getCurrencySymbol(SupportedCurrency currency) {
    switch (currency) {
      case SupportedCurrency.pkr:
        return '₨';
      case SupportedCurrency.inr:
        return '₹';
      case SupportedCurrency.usd:
        return '\$';
      case SupportedCurrency.aed:
        return 'د.إ';
    }
  }

  String _getCurrencyName(SupportedCurrency currency) {
    switch (currency) {
      case SupportedCurrency.pkr:
        return 'PKR';
      case SupportedCurrency.inr:
        return 'INR';
      case SupportedCurrency.usd:
        return 'USD';
      case SupportedCurrency.aed:
        return 'AED';
    }
  }

  String _getLanguageFlag(String code) {
    switch (code) {
      case 'en':
        return '🇬🇧';
      case 'ur':
        return '🇵🇰';
      case 'hi':
        return '🇮🇳';
      default:
        return '🌐';
    }
  }
}
