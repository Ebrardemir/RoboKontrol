import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/locale_provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_dimensions.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/theme_provider.dart';

/// Operator profili: kullanici basligi + gorunum (koyu mod + dil) ayarlari.
/// (Robot yonetimi/pasife alma bolumu kaldirildi.)
class ProfilePanel extends StatelessWidget {
  const ProfilePanel({
    super.key,
    required this.activeRobotName,
    this.onLogout,
  });

  final String activeRobotName;

  /// Mobilde sidebar olmadigi icin profilden cikis yapilabilsin diye eklenir.
  /// Tablet/masaustunde cikis sidebar'da oldugundan null gecilir (gizlenir).
  final VoidCallback? onLogout;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final theme = context.watch<ThemeProvider>();
    final localeProvider = context.watch<LocaleProvider>();

    return Container(
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLowest,
        borderRadius: AppSpacing.brPanel,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.profileTitle,
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
            const SizedBox(height: AppSpacing.md),
            _ProfileHeader(activeRobotName: activeRobotName),
            const SizedBox(height: AppSpacing.md),
            _Card(
              title: context.l10n.profileSectionAppearance,
              child: Column(
                children: [
                  _SettingRow(
                    icon: Icons.dark_mode_rounded,
                    title: context.l10n.profileDarkMode,
                    subtitle: theme.isDark
                        ? context.l10n.profileDarkModeOn
                        : context.l10n.profileLightModeOn,
                    trailing: Switch.adaptive(
                      value: theme.isDark,
                      onChanged: (value) => theme.setDark(value),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _SettingRow(
                    icon: Icons.language_rounded,
                    title: context.l10n.profileLanguageSelection,
                    subtitle: context.l10n.profileInterfaceLanguage,
                    trailing: DropdownButton<String>(
                      value: (localeProvider.locale?.languageCode ?? 'tr'),
                      items: [
                        DropdownMenuItem(
                          value: 'tr',
                          child: Text(context.l10n.languageTurkish),
                        ),
                        DropdownMenuItem(
                          value: 'en',
                          child: Text(context.l10n.languageEnglish),
                        ),
                      ],
                      onChanged: (value) async {
                        if (value == null) return;
                        if (value == 'en') {
                          await localeProvider.setEnglish();
                          return;
                        }
                        await localeProvider.setTurkish();
                      },
                    ),
                  ),
                ],
              ),
            ),
            if (onLogout != null) ...[
              const SizedBox(height: AppSpacing.md),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: onLogout,
                  icon: const Icon(Icons.logout_rounded),
                  label: Text(context.l10n.sidebarLogout),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.error,
                    side: BorderSide(
                      color: AppColors.error.withValues(alpha: 0.6),
                    ),
                    minimumSize: const Size.fromHeight(48),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.activeRobotName});

  final String activeRobotName;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        gradient: AppColors.profileHeaderGradient,
        borderRadius: AppSpacing.brLg,
        border: Border.all(color: AppColors.panelDarkBorderStrong),
      ),
      child: Row(
        children: [
          Container(
            width: AppDimensions.profileAvatarSize,
            height: AppDimensions.profileAvatarSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withValues(alpha: 0.14),
            ),
            child: const Icon(Icons.person_rounded, color: Colors.white, size: 32),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  context.l10n.profileOperatorUser,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: AppSpacing.xxxs),
                Text(
                  context.l10n.profileActiveRobotLabel(activeRobotName),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.white70,
                      ),
                ),
              ],
            ),
          ),
          Icon(Icons.verified_rounded, color: scheme.secondary),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: AppSpacing.brLg,
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: AppSpacing.sm),
          child,
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.trailing,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget trailing;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        Container(
          width: AppDimensions.settingsIconBox,
          height: AppDimensions.settingsIconBox,
          decoration: BoxDecoration(
            color: scheme.primary.withValues(alpha: 0.12),
            borderRadius: AppSpacing.brXs,
          ),
          child: Icon(icon, color: scheme.primary),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
              ),
            ],
          ),
        ),
        trailing,
      ],
    );
  }
}
