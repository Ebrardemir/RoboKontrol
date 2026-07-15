<div align="center">

# 🤖 RoboKontrol — Uzaktan Kontrollü Mobil Robot Operatör Uygulaması

**Mobil robot operasyonlarını tek ekrandan yönetin.** Gerçek zamanlı kamera, telemetri ve hareket kontrolü için optimize edilmiş, tablet ve telefon uyumlu bir Flutter uygulaması.

[![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.x-0175C2?logo=dart&logoColor=white)](https://dart.dev)
[![Mimari](https://img.shields.io/badge/Mimari-MVVM-success)]()
[![Platform](https://img.shields.io/badge/Platform-Android%20%7C%20iOS%20%7C%20Web%20%7C%20Desktop-blue)]()

</div>

---

## 📖 Hakkında

RoboKontrol, ROS 2 tabanlı mobil robotların **operatör** ve **yönetici** rolleriyle uzaktan kontrol edilmesini sağlayan bir kontrol konsoludur. Operatör; robotun canlı kamerasını izler, joystick ile hareket ettirir, telemetriyi (pil, LiDAR, IMU, sıcaklık) takip eder, foto/video kaydeder ve LiDAR haritasını görür. Yönetici ise kullanıcı, robot ve atama yönetimini yapar.

Uygulama **JWT (RS256)** tabanlı kimlik doğrulama kullanır: kimlik doğrulama sunucusuna bağlanılır, seçilen robot için kısa ömürlü bir token alınır ve robota doğrudan (WebSocket + MJPEG) bu token ile bağlanılır.

---

## ✨ Öne Çıkan Özellikler

- 🔐 **JWT kimlik doğrulama** — access/refresh token, otomatik yenileme, cihazda şifreli saklama (`flutter_secure_storage`)
- 👥 **Rol bazlı akış** — Operatör paneli / Yönetici paneli (otomatik yönlendirme)
- 🎥 **Çok modlu canlı kamera** — RGB, Termal, Gece Görüşü, Derinlik (MJPEG akışı) + tam ekran
- 🕹️ **Joystick ile hareket kontrolü** — WebSocket üzerinden gerçek zamanlı komut, ayarlanabilir hız, acil STOP
- 📊 **Telemetri paneli** — pil/güç, bağlantı & performans, LiDAR, IMU, hareket, sıcaklık kartları
- 🗺️ **LiDAR haritası** — canlı occupancy grid + robot konumu
- 📸 **Medya arşivi** — robotta kaydedilen foto/videoları listele ve oynat
- 🧩 **Özelleştirilebilir dashboard** — widget gizle/göster, sürükle-bırak düzen
- 🛠️ **Yönetici paneli** — kullanıcı/robot/atama yönetimi, genel bakış
- 🌗 **Koyu/açık tema** + 🌍 **Türkçe/İngilizce** dil desteği
- 📱 **Responsive** — tablette yan panel, telefonda alt navigasyon

---

## 🖼️ Ekran Görüntüleri

### Giriş & Robot Seçimi
<p align="center">
  <img src="screenshots/login.png" width="49%" alt="Giriş ekranı"/>
  <img src="screenshots/robots.png" width="49%" alt="Robotlarım"/>
</p>

### Ana Kontrol Ekranı & Dashboard
<p align="center">
  <img src="screenshots/home_thermal.png" width="49%" alt="Ana kontrol ekranı - termal kamera + joystick"/>
  <img src="screenshots/dashboard.png" width="49%" alt="Telemetri dashboard"/>
</p>

### Çok Modlu Kamera (RGB / Gece / Derinlik / Tam Ekran)
<p align="center">
  <img src="screenshots/camera_rgb.png" width="24%" alt="RGB kamera"/>
  <img src="screenshots/camera_night.png" width="24%" alt="Gece görüşü"/>
  <img src="screenshots/camera_depth.png" width="24%" alt="Derinlik kamerası"/>
  <img src="screenshots/camera_fullscreen.png" width="24%" alt="Tam ekran kamera"/>
</p>

### LiDAR Haritası & Medya Arşivi & Panel Düzenleme
<p align="center">
  <img src="screenshots/lidar_map.png" width="32%" alt="LiDAR haritası"/>
  <img src="screenshots/media_photos.png" width="32%" alt="Medya arşivi - fotoğraflar"/>
  <img src="screenshots/edit_panel.png" width="32%" alt="Dashboard düzenleme modu"/>
</p>

---

## 🏗️ Mimari

Uygulama **MVVM** (Model–View–ViewModel) deseniyle, özellik (feature) bazlı klasör yapısında yazılmıştır. Bağımlılıklar tek noktadan (`AppLocator`) sağlanır; durum yönetimi `provider` ile yapılır.

```
Auth Server (FastAPI, RS256 imzalar)            Robot Backend (her robot, JWT dogrular)
        |  /auth/login, /auth/robot-token               |  ws://ip:port/ws?token=...
        |  /robots, /users, /assignments                |  /stream/{tip}, /snapshot, /record, /media
        v                                               v
+--------------------------- Flutter Uygulamasi (MVVM) ---------------------------+
|  AuthSession (token)  .  AuthApi (REST + auto-refresh)  .  AppConfig (adresler) |
|  Login -> Robot Secimi -> (robot-token) -> Ana Panel (WS + MJPEG canli baglanti)|
+---------------------------------------------------------------------------------+
```

**Token akışı:** Giriş → access token ➜ robot seç → o robot için `robot_id`'li token ➜ robota IP üzerinden token'lı bağlan ➜ robot, public key ile doğrular.

---

## 📂 Klasör Yapısı

```
lib/
├── core/                    # Cekirdek: config, DI, tema, router, l10n, ag, oturum
│   ├── auth/                #   AuthSession (token saklama)
│   ├── network/             #   AuthApi (kimlik dogrulama sunucusu istemcisi)
│   ├── config/              #   AppConfig (auth & robot adresleri)
│   ├── di/                  #   AppLocator (servis kayitlari)
│   ├── router/              #   go_router yapilandirmasi
│   └── theme/ localization/ layout/
├── features/                # Ozellikler (her biri model/service/viewmodel/view)
│   ├── auth/                #   Giris
│   ├── robot_selector/      #   Robot secimi
│   ├── home/                #   Ana panel, dashboard, robotlarim, harita, medya, profil
│   ├── camera/              #   MJPEG kamera akisi
│   ├── control/             #   Joystick + WebSocket hareket kontrolu
│   ├── telemetry/           #   Canli telemetri modelleri (status, sensor, pose, map)
│   ├── capture/             #   Foto/video cekme + arsiv
│   └── admin/               #   Yonetici paneli (kullanici/robot/atama)
└── l10n/                    # Turkce/Ingilizce ceviriler
```

---

## 🚀 Kurulum & Çalıştırma

### Gereksinimler
- Flutter SDK (3.x) ve Dart 3.x
- Android cihaz/emülatör (ya da iOS/Web/Desktop)

### Adımlar
```bash
# 1) Bagimliliklari yukle
flutter pub get

# 2) Ceviri dosyalarini uret (gerekirse)
flutter gen-l10n

# 3) Calistir
flutter run
```

### Yapılandırma
Bağlantı adresleri tek dosyadan yönetilir: **`lib/core/config/app_config.dart`**

```dart
// Kimlik dogrulama sunucusu (ngrok/host)
static const String defaultAuthBaseUrl = 'https://<auth-sunucu-adresin>';

// Robot backend varsayilan adresi (ayni agdaki IP - robot secilince guncellenir)
static const String defaultBaseUrl = 'http://<robot-ip>';
```

> Operatör robotlara **aynı ağ (LAN)** üzerinden bağlanır; kimlik doğrulama ise ngrok/host üzerinden yapılabilir.

---

## 🧰 Kullanılan Paketler

`provider` · `go_router` · `web_socket_channel` · `http` · `flutter_secure_storage` · `hive` / `hive_flutter` · `shared_preferences` · `video_player` · `google_fonts` · `path_provider` · `flutter_localizations` (l10n)

---

## ✅ Kalite

```bash
flutter analyze   # statik analiz
flutter test      # birim testleri
```

---

<div align="center">

Bitirme Projesi — Uzaktan Kontrollü Mobil Robot Uygulaması

</div>
