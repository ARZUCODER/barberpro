import 'package:barberpro/core/services/locale_service.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

class LanguagePickerWidget extends StatelessWidget {
  const LanguagePickerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<Locale>(
      onSelected: (Locale locale) {
        LocaleService.change(context, locale);
      },
      itemBuilder: (BuildContext context) {
        return context.supportedLocales.map((Locale locale) {
          String langName;
          switch (locale.languageCode) {
            case 'uz':
              langName = "O'zbekcha";
              break;
            case 'en':
              langName = "English";
              break;
            case 'ru':
              langName = "Русский";
              break;
            default:
              langName = locale.languageCode;
          }
          return PopupMenuItem<Locale>(
            value: locale,
            child: Text(langName),
          );
        }).toList();
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.language, size: 20),
            const SizedBox(width: 8),
            Text(
              context.locale.languageCode.toUpperCase(),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}