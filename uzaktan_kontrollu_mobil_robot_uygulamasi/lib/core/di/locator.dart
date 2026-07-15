import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/auth/auth_session.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/core/network/auth_api.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/admin/services/admin_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/auth/login/services/auth_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/camera/service/camera_stream_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/repository/capture_repository.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/capture/service/media_capture_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/control/services/control_socket_service.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/home/dashboard/services/home_dashboard_layout_storage.dart';
import 'package:uzaktan_kontrollu_mobil_robot_uygulamasi/features/robot/services/robot_service.dart';

/// Uygulamanin temel servis bagimliliklarini tek noktadan saglar.
class AppLocator {
  AppLocator._();

  /// `true` yapilirsa giris/robot listesi sahte (mock) servislerle calisir;
  /// backend/ngrok olmadan UI denemek icin pratiktir. Uretimde `false`.
  static const bool useMockServices = false;

  // Oturum ve auth sunucusu istemcisi (JWT akisinin merkezi).
  static late final AuthSession authSession;
  static late final AuthApi authApi;

  static late final AuthService authService;
  static late final RobotService robotService;
  static late final AdminService adminService;
  static late final ControlSocketService controlSocketService;
  static late final CameraStreamService cameraStreamService;
  static late final HomeDashboardLayoutStorage homeDashboardLayoutStorage;
  static late final MediaCaptureService mediaCaptureService;
  static late final CaptureRepository captureRepository;

  static void setup() {
    authSession = AuthSession();
    authApi = AuthApi(authSession);

    if (useMockServices) {
      authService = MockAuthService();
      robotService = InMemoryRobotService();
    } else {
      authService = ApiAuthService(authApi);
      robotService = ApiRobotService(authApi);
    }
    adminService = ApiAdminService(authApi);

    controlSocketService = WebSocketControlSocketService();
    cameraStreamService = MjpegCameraStreamService();
    homeDashboardLayoutStorage = HomeDashboardLayoutStorage();
    mediaCaptureService = HttpMediaCaptureService();
    captureRepository = CaptureRepository(mediaCaptureService);
  }
}
