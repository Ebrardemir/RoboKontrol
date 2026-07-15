import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/router/app_router_constants.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/view/admin_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/view/login_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/view/home_view.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/models/robot_summary.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot_selector/view/robot_selector_view.dart';

/// Uygulamadaki tum sayfa gecislerini ve route olusturma kurallarini tanimlar.
class AppRouter {
  AppRouter._();

  static GoRouter createRouter({
    String initialLocation = AppRouterConstants.loginPath,
  }) {
    return GoRouter(
      initialLocation: initialLocation,
      routes: [
        GoRoute(
          name: AppRouterConstants.login,
          path: AppRouterConstants.loginPath,
          builder: (context, state) => const LoginView(),
        ),
        GoRoute(
          name: AppRouterConstants.home,
          path: AppRouterConstants.homePath,
          builder: (context, state) {
            final robot =
                state.extra is RobotSummary ? state.extra as RobotSummary : null;
            // Robot adina dayali key: farkli robota gecince HomeView (ve icindeki
            // kontrol/telemetri/kamera VM'leri) sifirdan olusur ve yeni robota
            // baglanir. Ayni robotta key sabit kalir, gereksiz yeniden kurulmaz.
            return HomeView(
              key: ValueKey('home_${robot?.name ?? 'none'}'),
              initialRobot: robot,
            );
          },
        ),
        GoRoute(
          name: AppRouterConstants.robotSelector,
          path: AppRouterConstants.robotSelectorPath,
          builder: (context, state) => const RobotSelectorView(),
        ),
        GoRoute(
          name: AppRouterConstants.admin,
          path: AppRouterConstants.adminPath,
          builder: (context, state) => const AdminView(),
        ),
      ],
      errorBuilder: (context, state) => Scaffold(
        body: Center(
          child: Text('Sayfa bulunamadi: ${state.uri.path}'),
        ),
      ),
    );
  }
}
