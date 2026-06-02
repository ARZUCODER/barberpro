import 'package:barberpro/core/config/app_theme.dart';
import 'package:barberpro/core/providers/theme_provider.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeSelectionScreen extends ConsumerWidget {
  const ThemeSelectionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final themeNotifier = ref.read(themeProvider.notifier);
    final currentTheme = ref.watch(themeProvider);

    final presets = [
      _ThemePreset(
        name: 'theme_preset_night',
        isDark: true,
        primary: const Color(0xFFD4A843),
        emoji: '🌙',
      ),
      _ThemePreset(
        name: 'theme_preset_classic',
        isDark: false,
        primary: const Color(0xFFD4A843),
        emoji: '☀️',
      ),
      _ThemePreset(
        name: 'theme_preset_arctic',
        isDark: false,
        primary: const Color(0xFF3B82F6),
        emoji: '❄️',
      ),
      _ThemePreset(
        name: 'theme_preset_forest',
        isDark: true,
        primary: const Color(0xFF34D399),
        emoji: '🌿',
      ),
      _ThemePreset(
        name: 'theme_preset_ruby',
        isDark: true,
        primary: const Color(0xFFFF6B6B),
        emoji: '💎',
      ),
      _ThemePreset(
        name: 'theme_preset_royal',
        isDark: true,
        primary: const Color(0xFF8B5CF6),
        emoji: '👑',
      ),
    ];

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.lightBackground,
      appBar: AppBar(
        backgroundColor:
            isDark ? AppColors.darkBackground : AppColors.lightBackground,
        title: Text(
          'theme_title'.tr(),
          style: const TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            'theme_presets'.tr().toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
            ),
          ),
          const SizedBox(height: 14),

          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.72,
            ),
            itemCount: presets.length,
            itemBuilder: (_, i) {
              final preset = presets[i];
              final isSelected = currentTheme.themeMode ==
                      (preset.isDark ? ThemeMode.dark : ThemeMode.light) &&
                  currentTheme.primaryColor.toARGB32() == preset.primary.toARGB32();
              return GestureDetector(
                onTap: () => themeNotifier.setTheme(
                  themeMode:
                      preset.isDark ? ThemeMode.dark : ThemeMode.light,
                  primaryColor: preset.primary,
                ),
                child: _ThemeCard(
                  preset: preset,
                  isSelected: isSelected,
                  isDark: isDark,
                ),
              );
            },
          ),

          const SizedBox(height: 32),

          Text(
            'theme_custom_title'.tr().toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              color: isDark
                  ? AppColors.darkTextTertiary
                  : AppColors.lightTextTertiary,
            ),
          ),
          const SizedBox(height: 14),

          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: isDark ? AppColors.darkBorder : AppColors.lightBorder,
                width: 0.5,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'theme_pick_color'.tr(),
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                const SizedBox(height: 16),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    const Color(0xFFD4A843),
                    const Color(0xFF3B82F6),
                    const Color(0xFF34D399),
                    const Color(0xFFFF6B6B),
                    const Color(0xFF8B5CF6),
                    const Color(0xFFF97316),
                    const Color(0xFF06B6D4),
                    const Color(0xFFEC4899),
                  ].map((color) {
                    final isSelected =
                        currentTheme.primaryColor.toARGB32() == color.toARGB32();
                    return GestureDetector(
                      onTap: () =>
                          themeNotifier.setTheme(primaryColor: color),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        width: isSelected ? 46 : 42,
                        height: isSelected ? 46 : 42,
                        decoration: BoxDecoration(
                          color: color,
                          shape: BoxShape.circle,
                          border: isSelected
                              ? Border.all(
                                  color: isDark
                                      ? Colors.white
                                      : Colors.black.withOpacity(0.6),
                                  width: 2.5,
                                )
                              : null,
                          boxShadow: isSelected
                              ? [
                                  BoxShadow(
                                    color: color.withOpacity(0.4),
                                    blurRadius: 10,
                                    offset: const Offset(0, 3),
                                  ),
                                ]
                              : [],
                        ),
                        child: isSelected
                            ? const Icon(Icons.check_rounded,
                                color: Colors.white, size: 20)
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: GestureDetector(
                  onTap: () => themeNotifier.setTheme(
                      themeMode: ThemeMode.light),
                  child: _ModeCard(
                    label: 'theme_custom_day'.tr(),
                    isLight: true,
                    primary: currentTheme.primaryColor,
                    isSelected:
                        currentTheme.themeMode == ThemeMode.light,
                    isDark: isDark,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: GestureDetector(
                  onTap: () => themeNotifier.setTheme(
                      themeMode: ThemeMode.dark),
                  child: _ModeCard(
                    label: 'theme_custom_night'.tr(),
                    isLight: false,
                    primary: currentTheme.primaryColor,
                    isSelected:
                        currentTheme.themeMode == ThemeMode.dark,
                    isDark: isDark,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ThemePreset {
  final String name;
  final bool isDark;
  final Color primary;
  final String emoji;
  const _ThemePreset({
    required this.name,
    required this.isDark,
    required this.primary,
    required this.emoji,
  });
}

class _ThemeCard extends StatelessWidget {
  final _ThemePreset preset;
  final bool isSelected;
  final bool isDark;

  const _ThemeCard({
    required this.preset,
    required this.isSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = preset.isDark ? const Color(0xFF000000) : const Color(0xFFF2F2F7);
    final cardBg = preset.isDark ? const Color(0xFF1C1C1E) : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? preset.primary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isSelected ? 2 : 0.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: preset.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ]
            : [],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(15),
        child: Column(
          children: [
            Expanded(
              child: Container(
                color: bg,
                child: Column(
                  children: [
                    Container(
                      height: 18,
                      color: preset.primary,
                      child: Row(
                        children: [
                          const SizedBox(width: 6),
                          Container(
                            width: 4,
                            height: 4,
                            decoration: const BoxDecoration(
                              color: Colors.white54,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 3),
                          Expanded(
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.6),
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                          ),
                          const SizedBox(width: 6),
                        ],
                      ),
                    ),
                    const SizedBox(height: 5),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      child: Column(
                        children: [
                          _MiniCard(color: cardBg, accent: preset.primary),
                          const SizedBox(height: 4),
                          _MiniCard(color: cardBg, accent: preset.primary),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Container(
                      height: 16,
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: cardBg.withOpacity(0.8),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(8),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          Icon(Icons.home_rounded,
                              size: 8,
                              color: preset.primary),
                          Icon(Icons.calendar_today_rounded,
                              size: 8,
                              color: preset.isDark
                                  ? Colors.white38
                                  : Colors.black26),
                          Icon(Icons.person_rounded,
                              size: 8,
                              color: preset.isDark
                                  ? Colors.white38
                                  : Colors.black26),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Container(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              padding: const EdgeInsets.fromLTRB(6, 5, 6, 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(preset.emoji, style: const TextStyle(fontSize: 11)),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      preset.name.tr(),
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: isSelected
                            ? FontWeight.w700
                            : FontWeight.w500,
                        color: isSelected
                            ? preset.primary
                            : (isDark
                                ? AppColors.darkText
                                : AppColors.lightText),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniCard extends StatelessWidget {
  final Color color;
  final Color accent;
  const _MiniCard({required this.color, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 18,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        children: [
          const SizedBox(width: 5),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: accent.withOpacity(0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  height: 2.5,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
                const SizedBox(height: 2),
                Container(
                  height: 2,
                  width: 20,
                  decoration: BoxDecoration(
                    color: accent.withOpacity(0.25),
                    borderRadius: BorderRadius.circular(1),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 5),
        ],
      ),
    );
  }
}

class _ModeCard extends StatelessWidget {
  final String label;
  final bool isLight;
  final Color primary;
  final bool isSelected;
  final bool isDark;

  const _ModeCard({
    required this.label,
    required this.isLight,
    required this.primary,
    required this.isSelected,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkCard : AppColors.lightCard,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isSelected
              ? primary
              : (isDark ? AppColors.darkBorder : AppColors.lightBorder),
          width: isSelected ? 1.5 : 0.5,
        ),
        boxShadow: isSelected
            ? [
                BoxShadow(
                  color: primary.withOpacity(0.2),
                  blurRadius: 8,
                ),
              ]
            : [],
      ),
      child: Row(
        children: [
          Icon(
            isLight ? Icons.wb_sunny_rounded : Icons.nightlight_round,
            color: isSelected
                ? primary
                : (isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary),
            size: 20,
          ),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected
                  ? primary
                  : (isDark ? AppColors.darkText : AppColors.lightText),
              fontSize: 13,
            ),
          ),
          if (isSelected) ...[
            const Spacer(),
            Icon(Icons.check_circle_rounded, color: primary, size: 18),
          ],
        ],
      ),
    );
  }
}
