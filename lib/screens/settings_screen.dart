import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import '../providers/theme_provider.dart';

/// Same curated list used in Contacts Ultra so the app feels consistent.
const _curatedFonts = [
  '', // System default (San Francisco on iOS)
  'Inter',
  'Outfit',
  'Manrope',
  'IBM Plex Sans',
  'Urbanist',
  'Nunito',
  'Sora',
  'Figtree',
  'Albert Sans',
];

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final textTertiary = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : const Color(0xFFA0A4AD);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.settings_rounded, size: 16, color: theme.colorScheme.primary),
            const SizedBox(width: 8),
            Text(
              'SETTINGS',
              style: TextStyle(
                color: textPrimary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 100),
        children: [
          const SizedBox(height: 8),

          // Appearance section
          _SectionLabel(label: 'Appearance', icon: Icons.palette_rounded),
          const SizedBox(height: 6),
          _GlassCard(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.palette_rounded,
                  iconColor: theme.colorScheme.primary,
                  title: 'Appearance',
                  subtitle: 'Theme, font, text size',
                  onTap: () => _showAppearanceSheet(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Account section
          _SectionLabel(label: 'Account', icon: Icons.person_rounded),
          const SizedBox(height: 6),
          _GlassCard(
            margin: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              children: [
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  iconColor: theme.colorScheme.primary,
                  title: 'Sign Out',
                  onTap: () => _showSignOutSheet(context),
                ),
              ],
            ),
          ),

          const SizedBox(height: 40),

          // Footer
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'SPEED BALL RUN',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: textTertiary,
                    letterSpacing: 0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'v1.0.0',
                  style: TextStyle(fontSize: 11, color: textTertiary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showAppearanceSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      // Transparent — background is painted inside the builder so it can
      // react to theme changes while the sheet is open.
      backgroundColor: Colors.transparent,
      builder: (_) => const _AppearanceSheet(),
    );
  }

  void _showSignOutSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) {
        // Resolve theme inside the builder so the sheet reflects whatever
        // mode is active *now*, not at open time.
        final theme = Theme.of(ctx);
        final isDark = theme.brightness == Brightness.dark;
        return Container(
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? Colors.white.withValues(alpha: 0.2)
                        : Colors.black.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.logout_rounded,
                        color: theme.colorScheme.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'SIGN OUT',
                      style: TextStyle(
                        color: isDark
                            ? Colors.white
                            : const Color(0xFF1C1C1E),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.0,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        context.read<AuthProvider>().signOut();
                      },
                      icon: const Icon(Icons.logout_rounded, size: 16),
                      label: const Text('SIGN OUT'),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
              ],
            ),
          ),
        );
      },
    );
  }
}

// ── Appearance Bottom Sheet ─────────────────────────────────────────────

class _AppearanceSheet extends StatelessWidget {
  const _AppearanceSheet();

  @override
  Widget build(BuildContext context) {
    // Watch ThemeProvider so the sheet's chrome (background, divider, text
    // color) refreshes when the user toggles theme while the sheet is open.
    context.watch<ThemeProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final divider = isDark
        ? Colors.white.withValues(alpha: 0.08)
        : Colors.black.withValues(alpha: 0.08);

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: SafeArea(
        child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.2)
                    : Colors.black.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.palette_rounded,
                    color: Theme.of(context).colorScheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(
                  'APPEARANCE',
                  style: TextStyle(
                    color: textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            const _ThemeModeTile(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Divider(height: 1, color: divider),
            ),

            const _FontPickerTile(),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Divider(height: 1, color: divider),
            ),

            const _TextSizeTile(),

            const SizedBox(height: 16),
          ],
        ),
      ),
      ),
    );
  }
}

// ── Theme Mode Tile ─────────────────────────────────────────────────────

/// Defer the theme-mode change to a microtask so the current gesture
/// handler returns before the heavy rebuild kicks in. This avoids the
/// "freeze on switch" caused by rebuilding BackdropFilter, gradient, and
/// MaterialApp themes inside the tap handler. Same intent as the
/// contactsultra fix (commit 24d688c) but uses a microtask which plays
/// nicely with widget tests.
void _setThemeModeDeferred(BuildContext context, ThemeMode mode) {
  final provider = context.read<ThemeProvider>();
  Future.microtask(() => provider.setThemeMode(mode));
}

class _ThemeModeTile extends StatelessWidget {
  const _ThemeModeTile();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final isEffectivelyDark = themeProvider.themeMode == ThemeMode.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              isEffectivelyDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              size: 18,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: 12),
          Text(
            'Theme',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w500,
              color: textPrimary,
            ),
          ),
          const Spacer(),
          Container(
            decoration: BoxDecoration(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.08)
                  : Colors.black.withValues(alpha: 0.05),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _ModeButton(
                  icon: Icons.light_mode_rounded,
                  isSelected: !isEffectivelyDark,
                  onTap: () => _setThemeModeDeferred(context, ThemeMode.light),
                ),
                _ModeButton(
                  icon: Icons.dark_mode_rounded,
                  isSelected: isEffectivelyDark,
                  onTap: () => _setThemeModeDeferred(context, ThemeMode.dark),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ModeButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isSelected
              ? Colors.white
              : (isDark
                  ? Colors.white.withValues(alpha: 0.5)
                  : const Color(0xFFA0A4AD)),
        ),
      ),
    );
  }
}

// ── Font Picker Tile ────────────────────────────────────────────────────

class _FontPickerTile extends StatelessWidget {
  const _FontPickerTile();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final effectiveFont = themeProvider.fontFamilyOverride ?? defaultFontFamily;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final textSecondary = isDark
        ? Colors.white.withValues(alpha: 0.6)
        : const Color(0xFF7C7F87);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.text_fields_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Font',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 28,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _curatedFonts.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final fontName = _curatedFonts[index];
                final isSystem = fontName.isEmpty;
                final displayName = isSystem ? 'SF Pro' : fontName;
                final override = themeProvider.fontFamilyOverride;
                final isSelected = isSystem
                    ? override == ''
                    : effectiveFont == fontName;
                final chipColor =
                    isSelected ? theme.colorScheme.primary : textSecondary;
                return GestureDetector(
                  onTap: () {
                    context
                        .read<ThemeProvider>()
                        .setFontFamily(isSystem ? '' : fontName);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: chipColor.withValues(alpha: isSelected ? 0.15 : 0.08),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    alignment: Alignment.center,
                    child: isSystem
                        ? Text(
                            displayName,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: chipColor.withValues(alpha: 0.95),
                            ),
                          )
                        : Text(
                            displayName,
                            style: GoogleFonts.getFont(
                              fontName,
                              textStyle: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w500,
                                color: chipColor.withValues(alpha: 0.95),
                              ),
                            ),
                          ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

// ── Text Size Tile ──────────────────────────────────────────────────────

class _TextSizeTile extends StatelessWidget {
  const _TextSizeTile();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final themeProvider = context.watch<ThemeProvider>();
    final isAuto = themeProvider.textScaleMode == 'auto';
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final textTertiary = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : const Color(0xFFA0A4AD);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.format_size_rounded,
                  size: 18,
                  color: theme.colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Text size',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w500,
                  color: textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          GestureDetector(
            onTap: () =>
                context.read<ThemeProvider>().setTextScaleMode('auto'),
            child: Row(
              children: [
                _RadioDot(selected: isAuto),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Automatic',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight:
                              isAuto ? FontWeight.w600 : FontWeight.w400,
                          color: textPrimary,
                        ),
                      ),
                      Text(
                        'Matches your system text size setting',
                        style: TextStyle(
                          fontSize: 11,
                          color: textTertiary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: () =>
                context.read<ThemeProvider>().setTextScaleMode('custom'),
            child: Row(
              children: [
                _RadioDot(selected: !isAuto),
                const SizedBox(width: 8),
                Text(
                  'Custom',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: !isAuto ? FontWeight.w600 : FontWeight.w400,
                    color: textPrimary,
                  ),
                ),
              ],
            ),
          ),
          if (!isAuto) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'A',
                  style: TextStyle(
                    fontSize: 11,
                    color: textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Expanded(
                  child: SliderTheme(
                    data: SliderThemeData(
                      activeTrackColor: theme.colorScheme.primary,
                      inactiveTrackColor:
                          theme.colorScheme.primary.withValues(alpha: 0.15),
                      thumbColor: theme.colorScheme.primary,
                      overlayColor:
                          theme.colorScheme.primary.withValues(alpha: 0.12),
                      trackHeight: 3,
                      thumbShape:
                          const RoundSliderThumbShape(enabledThumbRadius: 7),
                    ),
                    child: Slider(
                      value: themeProvider.textScale.clamp(0.9, 1.6),
                      min: 0.9,
                      max: 1.6,
                      divisions: 14,
                      onChanged: (v) =>
                          context.read<ThemeProvider>().setTextScale(v),
                    ),
                  ),
                ),
                Text(
                  'A',
                  style: TextStyle(
                    fontSize: 18,
                    color: textTertiary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _RadioDot extends StatelessWidget {
  final bool selected;
  const _RadioDot({required this.selected});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final inactiveColor = isDark
        ? Colors.white.withValues(alpha: 0.4)
        : const Color(0xFFA0A4AD);
    return Container(
      width: 18,
      height: 18,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? theme.colorScheme.primary : inactiveColor,
          width: 2,
        ),
      ),
      child: selected
          ? Center(
              child: Container(
                width: 9,
                height: 9,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primary,
                ),
              ),
            )
          : null,
    );
  }
}

// ── Helper Widgets ──────────────────────────────────────────────────────

class _SectionLabel extends StatelessWidget {
  final String label;
  final IconData? icon;
  const _SectionLabel({required this.label, this.icon});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : const Color(0xFFA0A4AD);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
          ],
          Text(
            label.toUpperCase(),
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 1.0,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _GlassCard extends StatelessWidget {
  final EdgeInsetsGeometry margin;
  final Widget child;

  const _GlassCard({this.margin = EdgeInsets.zero, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      margin: margin,
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.04)
            : Colors.white.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.05)
              : Colors.black.withValues(alpha: 0.05),
        ),
      ),
      child: child,
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    this.iconColor,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textPrimary = isDark ? Colors.white : const Color(0xFF1C1C1E);
    final textTertiary = isDark
        ? Colors.white.withValues(alpha: 0.5)
        : const Color(0xFFA0A4AD);
    final iconBg = (iconColor ?? textTertiary).withValues(alpha: 0.12);

    return ListTile(
      leading: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: iconBg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 18, color: iconColor ?? textTertiary),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: textPrimary,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle!,
              style: TextStyle(fontSize: 11, color: textTertiary),
            )
          : null,
      trailing: onTap != null
          ? Icon(Icons.chevron_right_rounded, size: 20, color: textTertiary)
          : null,
      onTap: onTap,
    );
  }
}
