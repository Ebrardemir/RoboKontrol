import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/di/locator.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/layout/app_breakpoints.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/localization/l10n_x.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/router/app_router_constants.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_colors.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_effects.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/theme/app_spacing.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/viewmodel/login_view_model.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/widgets/login_brand_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/widgets/login_form_panel.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/widgets/login_info_panel.dart';

/// Operator kullanicisindan giris alarak uygulamanin ilk akisina yonlendiren sayfa.
class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => LoginViewModel(AppLocator.authService),
      child: Builder(
        builder: (context) {
          final scheme = Theme.of(context).colorScheme;
          final textTheme = Theme.of(context).textTheme;
          final isTablet = AppBreakpoints.isTablet(context);
          final isDark = scheme.brightness == Brightness.dark;

          return Scaffold(
            body: Stack(
              children: [
                Container(
                  decoration: BoxDecoration(
                    gradient: isDark
                        ? AppColors.loginBackgroundGradient
                        : AppColors.loginLightBackgroundGradient,
                  ),
                ),
                _BackgroundAccent(
                  top: -120,
                  left: -80,
                  size: 320,
                  opacity: isDark ? 0.18 : 0.12,
                ),
                _BackgroundAccent(
                  bottom: -120,
                  right: -60,
                  size: 280,
                  opacity: isDark ? 0.14 : 0.10,
                ),
                SafeArea(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: AppBreakpoints.pagePadding(context),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxWidth: isTablet ? 1100 : 460),
                        child: isTablet
                            ? Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  const Expanded(
                                    flex: 6,
                                    child: Padding(
                                      padding: EdgeInsets.only(right: AppSpacing.xl),
                                      child: LoginInfoPanel(),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 5,
                                    child: _LoginCard(
                                      titleStyle: textTheme.headlineSmall,
                                      scheme: scheme,
                                      tablet: true,
                                    ),
                                  ),
                                ],
                              )
                            : _LoginCard(
                                titleStyle: textTheme.headlineSmall,
                                scheme: scheme,
                                tablet: false,
                              ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _LoginCard extends StatelessWidget {
  const _LoginCard({
    required this.titleStyle,
    required this.scheme,
    required this.tablet,
  });

  final TextStyle? titleStyle;
  final ColorScheme scheme;
  final bool tablet;

  @override
  Widget build(BuildContext context) {
    final isDark = scheme.brightness == Brightness.dark;
    final cardColor = isDark ? AppColors.loginDarkCardBackground : AppColors.loginCardBackground;
    final cardBorder = isDark ? AppColors.loginDarkCardBorder : AppColors.loginCardBorder;
    final cardShadow = isDark
        ? Colors.black.withValues(alpha: 0.48)
        : AppColors.loginCardShadow;
    final viewModel = context.watch<LoginViewModel>();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: AppSpacing.brHero,
        border: Border.all(color: cardBorder),
        boxShadow: AppEffects.loginCardShadow(cardShadow),
      ),
      child: Padding(
        padding: EdgeInsets.all(tablet ? 34 : 26),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LoginBrandPanel(
              compact: !tablet,
              titleColor: scheme.onSurface,
              subtitleColor: scheme.onSurfaceVariant,
            ),
            const SizedBox(height: AppSpacing.mdd),
            Text(
              context.l10n.loginTitle,
              style: titleStyle?.copyWith(
                color: scheme.onSurface,
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xs),
            Text(
              context.l10n.loginSubtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.35,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.lg),
            LoginFormPanel(
              tablet: tablet,
              isLoading: viewModel.isLoading,
              errorText: viewModel.errorMessageKey == null
                  ? null
                  : context.localizeLoginError(viewModel.errorMessageKey!),
              onSubmit: (username, password) async {
                final success = await viewModel.login(
                  username: username,
                  password: password,
                );

                if (success && context.mounted) {
                  // Admin → yonetim paneli; operator → robot secimi.
                  final target = AppLocator.authSession.isAdmin
                      ? AppRouterConstants.adminPath
                      : AppRouterConstants.robotSelectorPath;
                  context.go(target);
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

extension _LoginErrorLocalizationX on BuildContext {
  String localizeLoginError(String key) {
    switch (key) {
      case 'invalid_credentials':
        return l10n.loginErrorInvalidCredentials;
      case 'connection_error':
        return l10n.connectionError;
      default:
        return key;
    }
  }
}

class _BackgroundAccent extends StatelessWidget {
  const _BackgroundAccent({
    this.top,
    this.left,
    this.right,
    this.bottom,
    required this.size,
    required this.opacity,
  });

  final double? top;
  final double? left;
  final double? right;
  final double? bottom;
  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: top,
      left: left,
      right: right,
      bottom: bottom,
      child: IgnorePointer(
        child: Opacity(
          opacity: opacity,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: AppColors.heroGradient,
            ),
          ),
        ),
      ),
    );
  }
}
