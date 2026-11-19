import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../firebase_options.dart';
import 'remote_api.dart';

/// "A friend moved into your village" notifications for village owners.
/// Android: FCM token. iOS: the APNs device token (the server talks to APNs directly).
/// Permission is asked once, when the owner first opens the invite sheet; later visits only refresh the token.
class PushService {
  PushService(this._prefs);
  final SharedPreferences _prefs;
  static const _askedKey = 'snowvill.push.asked.v1';
  static bool _ready = false;
  StreamSubscription<String>? _refresh;

  /// Opened notification → village id (tap while the app was in the background or closed).
  static final opened = StreamController<String>.broadcast();

  static Future<void> init() async {
    if (kIsWeb ||
        !(defaultTargetPlatform == TargetPlatform.iOS ||
            defaultTargetPlatform == TargetPlatform.android)) {
      return;
    }
    try {
      await Firebase.initializeApp(options: firebaseOptions);
      _ready = true;
      final m = FirebaseMessaging.instance;
      await m.setForegroundNotificationPresentationOptions(
        alert: true,
        sound: true,
      );
      void open(RemoteMessage msg) {
        final id = msg.data['village_id'];
        if (id is String && RegExp(r'^[a-km-z2-9]{10}$').hasMatch(id)) {
          opened.add(id);
        }
      }

      FirebaseMessaging.onMessageOpenedApp.listen(open);
      final first = await m.getInitialMessage();
      if (first != null) scheduleMicrotask(() => open(first));
    } catch (e) {
      debugPrint('push init failed: $e');
    }
  }

  /// Registers this device with the server. [ask]: show the system permission prompt if never asked.
  Future<void> register({
    required RemoteApi api,
    required String installId,
    required String lang,
    required bool ask,
  }) async {
    if (!_ready) return;
    try {
      final m = FirebaseMessaging.instance;
      var status = (await m.getNotificationSettings()).authorizationStatus;
      if (status == AuthorizationStatus.notDetermined &&
          ask &&
          _prefs.getBool(_askedKey) != true) {
        await _prefs.setBool(_askedKey, true);
        status = (await m.requestPermission(
          alert: true,
          sound: true,
          badge: false,
        )).authorizationStatus;
      }
      if (status != AuthorizationStatus.authorized &&
          status != AuthorizationStatus.provisional) {
        return;
      }
      final ios = defaultTargetPlatform == TargetPlatform.iOS;
      String? token;
      for (var i = 0; i < 12 && token == null; i++) {
        // iOS: if notifications were allowed later (e.g. in Settings), APNs registration may not have
        // been requested in this process; requesting permission again shows no prompt and re-registers.
        if (ios && i == 4) {
          await m.requestPermission(alert: true, sound: true, badge: false);
        }
        // FCM registration token: what the server's FCM v1 `message.token` expects.
        // ignore: deprecated_member_use
        token = ios ? await m.getAPNSToken() : await m.getToken();
        if (token == null) {
          await Future<void>.delayed(const Duration(seconds: 1));
        }
      }
      if (token == null) return;
      await api.setPushToken(installId, ios ? 'ios' : 'android', token, lang);
      if (!ios) {
        // ignore: deprecated_member_use
        _refresh ??= m.onTokenRefresh.listen(
          (t) => api
              .setPushToken(installId, 'android', t, lang)
              .catchError((_) {}),
        );
      }
    } catch (e) {
      debugPrint('push register failed: $e');
    }
  }
}
