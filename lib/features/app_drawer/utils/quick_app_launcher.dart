import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/app_drawer_controller.dart';

enum QuickAppType {
  phone,
  messages,
  camera,
  calculator,
  whatsapp,
  browser,
  gallery,
  settings,
  playStore,
  clock,
  notes,
}

class QuickAppLauncher {
  static final Map<QuickAppType, List<String>> _knownPackages = {
    QuickAppType.phone: [
      'com.google.android.dialer',
      'com.samsung.android.dialer',
      'com.android.dialer',
      'com.oneplus.dialer',
      'com.coloros.numberlocator',
      'com.heytap.dialer', // Oppo / Realme
      'com.vivo.dialer', // Vivo
      'com.miui.dialer', // Xiaomi / Poco
      'com.huawei.android.launcher', // Huawei
      'com.motorola.motosignature.app', // Motorola
      'com.asus.dialer', // Asus ROG / ZenFone
      'com.nothing.dialer', // Nothing Phone
    ],
    QuickAppType.messages: [
      'com.google.android.apps.messaging',
      'com.samsung.android.messaging',
      'com.android.mms',
      'com.sonyericsson.conversations', // Sony Xperia
      'com.huawei.message', // Huawei / Honor
      'com.miui.mms', // Xiaomi
      'com.vivo.messaging', // Vivo
      'com.heytap.message', // Oppo / Realme
      'com.motorola.messaging', // Motorola
    ],
    QuickAppType.camera: [
      'com.google.android.GoogleCamera',
      'com.android.camera',
      'com.samsung.android.camera',
      'com.oneplus.camera',
      'com.oppo.camera',
      'com.sec.android.app.camera',
      'com.miui.camera', // Xiaomi
      'com.vivo.camera', // Vivo
      'com.huawei.camera', // Huawei
      'com.motorola.camera2', // Motorola
      'com.sonymobile.camera', // Sony
      'com.asus.camera', // Asus
      'com.nothing.camera', // Nothing Phone
    ],
    QuickAppType.calculator: [
      'com.google.android.calculator',
      'com.sec.android.app.popupcalculator',
      'com.miui.calculator',
      'com.coloros.calculator',
      'com.oneplus.calculator',
      'com.android.calculator2',
      'com.huawei.calculator', // Huawei
      'com.vivo.calculator', // Vivo
      'com.asus.calculator', // Asus
      'com.sony.calculator', // Sony
      'com.motorola.calculator', // Motorola
    ],
    QuickAppType.whatsapp: [
      'com.whatsapp',
      'com.whatsapp.w4b', // WhatsApp Business
    ],
    QuickAppType.browser: [
      'com.android.chrome',
      'org.mozilla.firefox',
      'com.sec.android.app.sbrowser', // Samsung Internet
      'com.opera.browser',
      'com.brave.browser',
      'com.mi.globalbrowser', // Mi Browser
      'com.huawei.browser', // Huawei Browser
      'com.vivo.browser', // Vivo Browser
      'com.heytap.browser', // Oppo / Realme Browser
      'com.microsoft.emmx', // Edge
      'com.duckduckgo.mobile.android', // DuckDuckGo
    ],
    QuickAppType.gallery: [
      'com.google.android.apps.photos',
      'com.sec.android.gallery3d',
      'com.miui.gallery',
      'com.coloros.gallery3d',
      'com.oneplus.gallery',
      'com.huawei.photos', // Huawei Gallery
      'com.vivo.gallery', // Vivo Gallery
      'com.oppo.gallery', // Oppo Gallery
      'com.motorola.gallery', // Motorola
      'com.asus.gallery', // Asus
      'com.sony.album', // Sony
    ],
    QuickAppType.settings: [
      'com.android.settings',
    ],
    QuickAppType.playStore: [
      'com.android.vending',
    ],
    QuickAppType.clock: [
      'com.google.android.deskclock',
      'com.sec.android.app.clockpackage',
      'com.miui.clock',
      'com.coloros.alarmclock',
      'com.oneplus.deskclock',
      'com.huawei.deskclock', // Huawei
      'com.vivo.alarm', // Vivo
      'com.asus.clock', // Asus
      'com.motorola.deskclock', // Motorola
      'com.sonyericsson.clock', // Sony
    ],
    QuickAppType.notes: [
      'com.google.android.keep',
      'com.samsung.android.app.notes',
      'com.miui.notes',
      'com.coloros.note',
      'com.huawei.notepad', // Huawei
      'com.vivo.note', // Vivo
      'com.oneplus.note', // OnePlus Notes
      'com.asus.note', // Asus
      'com.coloros.notepad', // Oppo
    ],
  };

  static void launch(WidgetRef ref, QuickAppType type) {
    final drawerState = ref.read(appDrawerControllerProvider);
    final controller = ref.read(appDrawerControllerProvider.notifier);
    final allApps = drawerState.allApps;

    if (allApps.isEmpty) return;

    final targetPackages = _knownPackages[type] ?? [];

    for (final pkg in targetPackages) {
      final exists = allApps.any((app) => app.packageName == pkg);
      if (exists) {
        controller.launchApp(pkg);
        return;
      }
    }

    final typeKeywords = {
      QuickAppType.phone: ['phone', 'dialer', 'call'],
      QuickAppType.messages: ['message', 'mms', 'chat', 'messages'],
      QuickAppType.camera: ['camera'],
      QuickAppType.calculator: ['calculator', 'calc'],
      QuickAppType.whatsapp: ['whatsapp'],
      QuickAppType.browser: ['chrome', 'browser', 'internet'],
      QuickAppType.gallery: ['gallery', 'photos', 'album'],
      QuickAppType.settings: ['setting', 'settings'],
      QuickAppType.playStore: ['play store', 'store', 'market'],
      QuickAppType.clock: ['clock', 'alarm', 'timer'],
      QuickAppType.notes: ['note', 'notes', 'keep', 'notepad'],
    };

    final keywords = typeKeywords[type] ?? [];
    for (final app in allApps) {
      final nameLower = app.name.toLowerCase();
      if (keywords.any((kw) => nameLower.contains(kw))) {
        controller.launchApp(app.packageName);
        return;
      }
    }
  }
}