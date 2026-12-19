import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:marionette_flutter/marionette_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'data/auth_service.dart';
import 'data/identity_store.dart';
import 'data/push_service.dart';
import 'data/remote_api.dart';
import 'l10n/app_localizations.dart';
import 'screens/create_screen.dart';
import 'screens/home_screen.dart';
import 'screens/village_screen.dart';
import 'state/coach.dart';
import 'state/providers.dart';
import 'ui/common.dart';

Future<void> main() async {
  if (kDebugMode) {
    MarionetteBinding.ensureInitialized(
      const MarionetteConfiguration(maxScreenshotSize: Size(1200, 1200)),
    );
  } else {
    WidgetsFlutterBinding.ensureInitialized();
  }
  final prefs = await SharedPreferences.getInstance();
  await CoachNotifier.settleForExistingUser(
    prefs,
    IdentityStore(prefs).load().villages.isNotEmpty,
  );
  final auth = await _initAuth();
  await PushService.init();
  // A tapped "friend moved in" notification opens that village.
  PushService.opened.stream.listen((id) => _router.go('/v/$id'));
  runApp(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        if (auth != null) authServiceProvider.overrideWithValue(auth),
      ],
      child: const SnowVillageApp(),
    ),
  );
}

/// Supabase Auth only (sessions, PKCE deep link); data calls stay on [RemoteApi].
Future<AuthService?> _initAuth() async {
  final config = RemoteConfig.fromEnvironment();
  if (config == null) return null;
  try {
    await Supabase.initialize(
      url: config.url,
      publishableKey: config.anonKey,
      authOptions: const FlutterAuthClientOptions(
        authFlowType: AuthFlowType.pkce,
      ),
    );
  } catch (_) {
    return null;
  }
  final auth = Supabase.instance.client.auth;
  // Debug builds only: start signed in with a test account's refresh token (no real Google/Apple).
  const debugRefresh = String.fromEnvironment('SV_DEBUG_REFRESH_TOKEN');
  if (kDebugMode && debugRefresh.isNotEmpty && auth.currentSession == null) {
    try {
      await auth.setSession(debugRefresh);
    } catch (_) {}
  }
  return AuthService(auth);
}

final _router = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (_, _) => const HomeScreen()),
    GoRoute(path: '/create', builder: (_, _) => const CreateScreen()),
    GoRoute(
      path: '/v/:id',
      builder: (_, s) => VillageScreen(
        villageId: s.pathParameters['id']!,
        isNew: s.uri.queryParameters['new'] == '1',
        seatCode: s.uri.queryParameters['seat'],
      ),
    ),
  ],
);

/// How often the wallet is re-read while the app is open and a pass is awaited.
const pendingPollGap = Duration(seconds: 30);

class SnowVillageApp extends ConsumerStatefulWidget {
  const SnowVillageApp({super.key, this.locale});

  /// Forces a language (store screenshots); null follows the device.
  final Locale? locale;

  @override
  ConsumerState<SnowVillageApp> createState() => _SnowVillageAppState();
}

class _SnowVillageAppState extends ConsumerState<SnowVillageApp>
    with WidgetsBindingObserver {
  String get _installId => ref.read(identityProvider).installId;
  final _messenger = GlobalKey<ScaffoldMessengerState>();
  Timer? _poll;
  bool _foreground = true;

  /// Billing sync, then: if a payment that was awaiting approval has put its pass in the wallet,
  /// say so (the wallet is otherwise only visible in the upgrade sheet).
  Future<void> _syncPurchases(
    Future<void> Function(String) sync, {
    bool resumed = false,
  }) async {
    final installId = _installId;
    await sync(installId);
    // The webhook credits the pass some seconds after this sync posts the approved payment
    // (22 s measured on a phone): keep asking for about a minute.
    await _settle(attempts: 20, always: resumed);
  }

  /// Reads the wallet while a pass is awaited and announces the ones that arrived.
  Future<void> _settle({required int attempts, bool always = false}) async {
    final installId = _installId;
    final api = ref.read(remoteApiProvider);
    if (api == null) return;
    final arrived = await ref
        .read(purchaseServiceProvider)
        .settlePending(
          installId,
          () => api.wallet(installId),
          attempts: attempts,
          always: always,
        );
    final context = _messenger.currentContext;
    if (arrived.isEmpty || context == null || !context.mounted) return;
    _messenger.currentState?.showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).purchasePassArrived),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Billing at app start, not only in the upgrade sheet: purchases approved while the app was
    // closed get acknowledged and credited (Play refunds unacknowledged ones after 3 days).
    _syncPurchases(ref.read(purchaseServiceProvider).start);
    // A payment approved while the app stays open, later than that first minute: keep checking
    // for as long as a pass is awaited (settlePending does nothing otherwise).
    _poll = Timer.periodic(pendingPollGap, (_) {
      if (_foreground) _settle(attempts: 1);
    });
  }

  @override
  void dispose() {
    _poll?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _foreground = state == AppLifecycleState.resumed;
    if (state == AppLifecycleState.resumed) {
      // Always, with or without a pending mark: an approval can come hours later.
      _syncPurchases(ref.read(purchaseServiceProvider).refresh, resumed: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: _messenger,
      locale: widget.locale,
      onGenerateTitle: (c) => AppLocalizations.of(c).appTitle,
      theme: buildTheme(),
      routerConfig: _router,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}
