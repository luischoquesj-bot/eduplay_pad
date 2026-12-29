import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Configuracion centralizada de anuncios Google AdMob de produccion para EduPlay Pad.
class AdHelper {
  static const bool useTestAds = false;

  // IDs de prueba oficiales de Google AdMob (Android)
  static const String _testBannerAdUnitId =
      'ca-app-pub-3940256099942544/6300978111';
  static const String _testAppOpenAdUnitId =
      'ca-app-pub-3940256099942544/9257395921';

  // IDs reales creados en AdMob para EduPlay Pad
  static const String _prodBannerAdUnitId =
      'ca-app-pub-5757952954927539/1047108181';
  static const String _prodAppOpenAdUnitId =
      'ca-app-pub-5757952954927539/4483790314';

  static String get bannerAdUnitId =>
      useTestAds ? _testBannerAdUnitId : _prodBannerAdUnitId;

  static String get appOpenAdUnitId =>
      useTestAds ? _testAppOpenAdUnitId : _prodAppOpenAdUnitId;
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.landscapeLeft,
    DeviceOrientation.landscapeRight,
  ]);
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    try {
      await MobileAds.instance.initialize();
    } catch (_) {}
  }
  runApp(const GamePadX7App());
}

class GamePadX7App extends StatelessWidget {
  const GamePadX7App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EduPlay Pad',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF161619),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF4FC3F7),
          secondary: Color(0xFF00E676),
          surface: Color(0xFF26262B),
        ),
      ),
      home: const GamePadScreen(),
    );
  }
}

enum LeftControlMode { dpad, joystick }

enum PadAction {
  up,
  down,
  left,
  right,
  a,
  b,
  x,
  y,
  lb,
  rb,
  lt,
  rt,
  coin,
  select,
  start,
  extraZ,
}

class PlayerKeyMap {
  final int playerNumber;
  final Color accentColor;
  final Map<PadAction, int> codes;
  final Map<PadAction, String> keyLabels;

  const PlayerKeyMap({
    required this.playerNumber,
    required this.accentColor,
    required this.codes,
    required this.keyLabels,
  });

  int codeFor(PadAction action) => codes[action]!;
  String labelFor(PadAction action) => keyLabels[action] ?? '';
}

/// Mapeo Multimando P1 a P6 (sin colisiones entre jugadores, con codigos HID unicos por jugador)
const Map<int, PlayerKeyMap> kPlayerMappings = {
  1: PlayerKeyMap(
    playerNumber: 1,
    accentColor: Color(0xFF38BDF8),
    codes: {
      PadAction.up: 0x1A, // W
      PadAction.left: 0x04, // A
      PadAction.down: 0x16, // S
      PadAction.right: 0x07, // D
      PadAction.a: 0x0D, // J
      PadAction.b: 0x0E, // K
      PadAction.x: 0x0F, // L
      PadAction.y: 0x18, // U
      PadAction.lb: 0x14, // Q
      PadAction.rb: 0x08, // E
      PadAction.lt: 0x1E, // 1
      PadAction.rt: 0x1F, // 2
      PadAction.coin: 0x2A, // Backspace (Codigo propio independiente COIN P1)
      PadAction.select: 0x22, // 5 (Select P1)
      PadAction.start: 0x28, // Enter (Start P1)
      PadAction.extraZ: 0x2E, // = (Boton extra GP_X7 P1)
    },
    keyLabels: {
      PadAction.up: 'W',
      PadAction.left: 'A',
      PadAction.down: 'S',
      PadAction.right: 'D',
      PadAction.a: 'J',
      PadAction.b: 'K',
      PadAction.x: 'L',
      PadAction.y: 'U',
      PadAction.lb: 'Q',
      PadAction.rb: 'E',
      PadAction.lt: '1',
      PadAction.rt: '2',
      PadAction.coin: 'BKSP',
      PadAction.select: '5',
      PadAction.start: 'ENT',
      PadAction.extraZ: 'GP_X7',
    },
  ),
  2: PlayerKeyMap(
    playerNumber: 2,
    accentColor: Color(0xFF4ADE80),
    codes: {
      PadAction.up: 0x52, // Flecha Arriba
      PadAction.left: 0x50, // Flecha Izq
      PadAction.down: 0x51, // Flecha Abajo
      PadAction.right: 0x4F, // Flecha Der
      PadAction.a: 0x1D, // Z
      PadAction.b: 0x1B, // X
      PadAction.x: 0x06, // C
      PadAction.y: 0x19, // V
      PadAction.lb: 0x05, // B
      PadAction.rb: 0x11, // N
      PadAction.lt: 0x20, // 3
      PadAction.rt: 0x21, // 4
      PadAction.coin: 0x2B, // Tab (Codigo propio independiente COIN P2)
      PadAction.select: 0x23, // 6 (Select P2)
      PadAction.start: 0x2C, // Espacio (Start P2)
      PadAction.extraZ: 0x2F, // [ (Boton extra GP_X7 P2)
    },
    keyLabels: {
      PadAction.up: '↑',
      PadAction.left: '←',
      PadAction.down: '↓',
      PadAction.right: '→',
      PadAction.a: 'Z',
      PadAction.b: 'X',
      PadAction.x: 'C',
      PadAction.y: 'V',
      PadAction.lb: 'B',
      PadAction.rb: 'N',
      PadAction.lt: '3',
      PadAction.rt: '4',
      PadAction.coin: 'TAB',
      PadAction.select: '6',
      PadAction.start: 'SPC',
      PadAction.extraZ: 'GP_X7',
    },
  ),
  3: PlayerKeyMap(
    playerNumber: 3,
    accentColor: Color(0xFFFBBF24),
    codes: {
      PadAction.up: 0x17, // T
      PadAction.left: 0x09, // F
      PadAction.down: 0x0A, // G
      PadAction.right: 0x0B, // H
      PadAction.a: 0x15, // R
      PadAction.b: 0x1C, // Y
      PadAction.x: 0x0C, // I
      PadAction.y: 0x12, // O
      PadAction.lb: 0x13, // P
      PadAction.rb: 0x10, // M
      PadAction.lt: 0x24, // 7
      PadAction.rt: 0x25, // 8
      PadAction.coin: 0x2D, // - (Codigo propio independiente COIN P3)
      PadAction.select: 0x26, // 9 (Select P3)
      PadAction.start: 0x27, // 0 (Start P3)
      PadAction.extraZ: 0x30, // ] (Boton extra GP_X7 P3)
    },
    keyLabels: {
      PadAction.up: 'T',
      PadAction.left: 'F',
      PadAction.down: 'G',
      PadAction.right: 'H',
      PadAction.a: 'R',
      PadAction.b: 'Y',
      PadAction.x: 'I',
      PadAction.y: 'O',
      PadAction.lb: 'P',
      PadAction.rb: 'M',
      PadAction.lt: '7',
      PadAction.rt: '8',
      PadAction.coin: '-',
      PadAction.select: '9',
      PadAction.start: '0',
      PadAction.extraZ: 'GP_X7',
    },
  ),
  4: PlayerKeyMap(
    playerNumber: 4,
    accentColor: Color(0xFFF472B6),
    codes: {
      PadAction.up: 0x60, // Numpad 8
      PadAction.left: 0x5C, // Numpad 4
      PadAction.down: 0x5D, // Numpad 5
      PadAction.right: 0x5E, // Numpad 6
      PadAction.a: 0x59, // Numpad 1
      PadAction.b: 0x5A, // Numpad 2
      PadAction.x: 0x5B, // Numpad 3
      PadAction.y: 0x62, // Numpad 0
      PadAction.lb: 0x5F, // Numpad 7
      PadAction.rb: 0x61, // Numpad 9
      PadAction.lt: 0x55, // Numpad *
      PadAction.rt: 0x57, // Numpad +
      PadAction.coin: 0x54, // Numpad / (Codigo propio independiente COIN P4)
      PadAction.select: 0x56, // Numpad - (Select P4)
      PadAction.start: 0x58, // Numpad Enter (Start P4)
      PadAction.extraZ: 0x63, // Numpad . (Boton extra GP_X7 P4)
    },
    keyLabels: {
      PadAction.up: 'NP8',
      PadAction.left: 'NP4',
      PadAction.down: 'NP5',
      PadAction.right: 'NP6',
      PadAction.a: 'NP1',
      PadAction.b: 'NP2',
      PadAction.x: 'NP3',
      PadAction.y: 'NP0',
      PadAction.lb: 'NP7',
      PadAction.rb: 'NP9',
      PadAction.lt: 'NP*',
      PadAction.rt: 'NP+',
      PadAction.coin: 'NP/',
      PadAction.select: 'NP-',
      PadAction.start: 'NPE',
      PadAction.extraZ: 'GP_X7',
    },
  ),
  5: PlayerKeyMap(
    playerNumber: 5,
    accentColor: Color(0xFFA78BFA),
    codes: {
      PadAction.up: 0x2F, // [ (Corchete izquierdo)
      PadAction.down: 0x34, // ' (Apostrofe / Comilla simple)
      PadAction.left: 0x33, // ; (Punto y coma)
      PadAction.right: 0x31, // \ (Barra invertida)
      PadAction.a: 0x36, // , (Coma)
      PadAction.b: 0x37, // . (Punto)
      PadAction.x: 0x38, // / (Barra inclinada)
      PadAction.y: 0x30, // ] (Corchete derecho)
      PadAction.lb: 0x2D, // - (Guion medio)
      PadAction.rb: 0x2E, // = (Signo igual)
      PadAction.lt: 0x35, // ` (Acento grave / Tilde izquierda)
      PadAction.rt: 0x39, // Caps Lock (Bloq Mayus)
      PadAction.select: 0x4C, // Delete (Suprimir)
      PadAction.coin: 0x4A, // Home (Inicio)
      PadAction.start: 0x4D, // End (Fin)
      PadAction.extraZ: 0x49, // Insert (Boton extra P5)
    },
    keyLabels: {
      PadAction.up: '[',
      PadAction.down: "'",
      PadAction.left: ';',
      PadAction.right: r'\',
      PadAction.a: ',',
      PadAction.b: '.',
      PadAction.x: '/',
      PadAction.y: ']',
      PadAction.lb: '-',
      PadAction.rb: '=',
      PadAction.lt: '`',
      PadAction.rt: 'CAPS',
      PadAction.select: 'DEL',
      PadAction.coin: 'HOME',
      PadAction.start: 'END',
      PadAction.extraZ: 'GP_X7',
    },
  ),
  6: PlayerKeyMap(
    playerNumber: 6,
    accentColor: Color(0xFFFB923C),
    codes: {
      PadAction.up: 0x3A, // F1
      PadAction.down: 0x3B, // F2
      PadAction.left: 0x3C, // F3
      PadAction.right: 0x3D, // F4
      PadAction.a: 0x3E, // F5
      PadAction.b: 0x3F, // F6
      PadAction.x: 0x40, // F7
      PadAction.y: 0x41, // F8
      PadAction.lb: 0x42, // F9
      PadAction.rb: 0x43, // F10
      PadAction.lt: 0x44, // F11
      PadAction.rt: 0x45, // F12
      PadAction.select: 0x4B, // Page Up (Re Pag)
      PadAction.coin: 0x4E, // Page Down (Av Pag)
      PadAction.start: 0x48, // Pause / Break
      PadAction.extraZ: 0x47, // Scroll Lock (Boton extra P6)
    },
    keyLabels: {
      PadAction.up: 'F1',
      PadAction.down: 'F2',
      PadAction.left: 'F3',
      PadAction.right: 'F4',
      PadAction.a: 'F5',
      PadAction.b: 'F6',
      PadAction.x: 'F7',
      PadAction.y: 'F8',
      PadAction.lb: 'F9',
      PadAction.rb: 'F10',
      PadAction.lt: 'F11',
      PadAction.rt: 'F12',
      PadAction.select: 'PGUP',
      PadAction.coin: 'PGDN',
      PadAction.start: 'BRK',
      PadAction.extraZ: 'GP_X7',
    },
  ),
};

class GamePadScreen extends StatefulWidget {
  const GamePadScreen({super.key});

  @override
  State<GamePadScreen> createState() => _GamePadScreenState();
}

class _GamePadScreenState extends State<GamePadScreen>
    with WidgetsBindingObserver, TickerProviderStateMixin {
  static const MethodChannel _hidChannel = MethodChannel('com.eduplay.pad/hid');

  int _selectedPlayer = 1;
  LeftControlMode _leftMode = LeftControlMode.dpad;

  String? _connectedDeviceName;
  bool _isHidRegistered = false;
  bool _userManuallyDisconnected = false;
  String _hidStatusCode = 'NOT_REGISTERED';
  List<Map<String, String>> _pairedDevices = [];
  Timer? _statusTimer;

  // --- Google AdMob: Banner inferior y App Open Ad (cada 8 aperturas/regresos) ---
  static const String _prefAppOpenCount = 'eduplay_ad_open_count';
  static const String _prefRatingOpenCount = 'eduplay_rating_open_count';
  static const String _prefHasRatedApp = 'eduplay_has_rated_app';

  /// Estado de Pausa con efecto de parpadeo en rojo para el boton central PAUSE
  bool _isPaused = false;
  bool _pauseBlinkOn = false;
  Timer? _pauseBlinkTimer;

  /// Animaciones interactivas de P1..P6, MODO, Privacidad, Compartir y pulso BT
  late final AnimationController _playerBurstController;
  late final AnimationController _btPulseController;
  Color _playerBurstColor = const Color(0xFF38BDF8);
  int _playerBurstNumber = 1;
  bool _modePulse = false;
  double _modeIconTurns = 0.0;
  bool _shieldPressed = false;
  bool _mappingPressed = false;
  bool _sharePressed = false;
  Timer? _modePulseTimer;
  Timer? _shieldPulseTimer;
  Timer? _mappingPulseTimer;
  Timer? _sharePulseTimer;

  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  bool _isLoadingBanner = false;
  Timer? _bannerRetryTimer;

  AppOpenAd? _appOpenAd;
  DateTime? _appOpenLoadTime;
  bool _isLoadingAppOpenAd = false;
  bool _isShowingAppOpenAd = false;
  bool _pendingShowAppOpenAd = false;
  bool _wasInBackground = false;
  bool _pendingShowRatingDialog = false;

  /// Multitouch real: asocia cada pointerId activo con las teclas HID que presiona
  final Map<int, Set<int>> _pointerActiveKeys = {};

  /// Rastrea que punteros estan presionando cada boton fisico individual en pantalla
  /// para que los botones de arriba y los del centro sean 100% independientes visualmente
  final Map<String, Set<int>> _buttonActivePointers = {};

  /// Conjunto consolidado de codigos HID activos en este instante
  Set<int> _activeKeys = <int>{};

  /// Estado visual del joystick izquierdo (offset normalizado -1..1)
  Offset _joystickNormalizedOffset = Offset.zero;
  int? _leftZonePointerId;

  /// Punteros activos en el rombo de botones derecho (Y, X, B, A)
  final Map<int, Set<PadAction>> _diamondPointerActions = {};

  PlayerKeyMap get _currentMap => kPlayerMappings[_selectedPlayer]!;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _playerBurstController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );
    _btPulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _hidChannel.setMethodCallHandler(_handleNativeCallback);
    _initializeBluetoothHid();
    _initAdsAndEngagement();
    _statusTimer = Timer.periodic(const Duration(seconds: 3), (_) {
      _refreshConnectedDevice();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _statusTimer?.cancel();
    _pauseBlinkTimer?.cancel();
    _modePulseTimer?.cancel();
    _shieldPulseTimer?.cancel();
    _mappingPulseTimer?.cancel();
    _sharePulseTimer?.cancel();
    _bannerRetryTimer?.cancel();
    _playerBurstController.dispose();
    _btPulseController.dispose();
    _bannerAd?.dispose();
    _appOpenAd?.dispose();
    super.dispose();
  }

  void _togglePauseIndicator() {
    setState(() {
      _isPaused = !_isPaused;
      if (_isPaused) {
        _pauseBlinkOn = true;
        _pauseBlinkTimer?.cancel();
        _pauseBlinkTimer = Timer.periodic(const Duration(milliseconds: 450), (
          _,
        ) {
          if (!mounted || !_isPaused) return;
          setState(() {
            _pauseBlinkOn = !_pauseBlinkOn;
          });
        });
      } else {
        _pauseBlinkOn = false;
        _pauseBlinkTimer?.cancel();
        _pauseBlinkTimer = null;
      }
    });
  }

  bool get _isAndroidMobile =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _initAdsAndEngagement() async {
    if (_isAndroidMobile) {
      _loadBannerAd();
      _loadAppOpenAd();
    }
    await _handleAppLaunchCounters();
  }

  void _scheduleBannerRetry() {
    if (!_isAndroidMobile || !mounted) return;
    _bannerRetryTimer?.cancel();
    _bannerRetryTimer = Timer(const Duration(seconds: 10), () {
      if (!mounted || _isBannerLoaded) return;
      _loadBannerAd();
    });
  }

  void _loadBannerAd() {
    if (!_isAndroidMobile || _isLoadingBanner) return;
    _isLoadingBanner = true;
    _bannerRetryTimer?.cancel();
    try {
      final banner = BannerAd(
        adUnitId: AdHelper.bannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            _isLoadingBanner = false;
            _bannerRetryTimer?.cancel();
            if (!mounted) {
              ad.dispose();
              return;
            }
            final previous = _bannerAd;
            setState(() {
              _bannerAd = ad as BannerAd;
              _isBannerLoaded = true;
            });
            if (previous != null && previous != ad) {
              previous.dispose();
            }
          },
          onAdFailedToLoad: (ad, error) {
            _isLoadingBanner = false;
            ad.dispose();
            if (mounted) {
              setState(() {
                _bannerAd = null;
                _isBannerLoaded = false;
              });
              _scheduleBannerRetry();
            }
          },
        ),
      );
      banner.load();
    } catch (_) {
      _isLoadingBanner = false;
      _scheduleBannerRetry();
    }
  }

  void _loadAppOpenAd() {
    if (!_isAndroidMobile || _isLoadingAppOpenAd) return;
    _isLoadingAppOpenAd = true;
    try {
      AppOpenAd.load(
        adUnitId: AdHelper.appOpenAdUnitId,
        request: const AdRequest(),
        adLoadCallback: AppOpenAdLoadCallback(
          onAdLoaded: (ad) {
            _isLoadingAppOpenAd = false;
            _appOpenAd = ad;
            _appOpenLoadTime = DateTime.now();
            if (_pendingShowAppOpenAd && mounted) {
              _pendingShowAppOpenAd = false;
              _showAppOpenAdIfAvailable();
            }
          },
          onAdFailedToLoad: (error) {
            _isLoadingAppOpenAd = false;
            _pendingShowAppOpenAd = false;
          },
        ),
      );
    } catch (_) {
      _isLoadingAppOpenAd = false;
      _pendingShowAppOpenAd = false;
    }
  }

  bool get _isAppOpenAdValid {
    if (_appOpenAd == null || _appOpenLoadTime == null) return false;
    return DateTime.now().difference(_appOpenLoadTime!) <
        const Duration(hours: 4);
  }

  void _showAppOpenAdIfAvailable() {
    if (!_isAndroidMobile || _isShowingAppOpenAd) return;
    if (!_isAppOpenAdValid) {
      _appOpenAd?.dispose();
      _appOpenAd = null;
      _pendingShowAppOpenAd = true;
      _loadAppOpenAd();
      return;
    }
    final ad = _appOpenAd!;
    _appOpenAd = null;
    _isShowingAppOpenAd = true;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _loadAppOpenAd();
        if (_pendingShowRatingDialog && mounted) {
          _pendingShowRatingDialog = false;
          _showRateAppDialog();
        }
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        _isShowingAppOpenAd = false;
        ad.dispose();
        _loadAppOpenAd();
        if (_pendingShowRatingDialog && mounted) {
          _pendingShowRatingDialog = false;
          _showRateAppDialog();
        }
      },
    );
    try {
      ad.show();
    } catch (_) {
      _isShowingAppOpenAd = false;
      ad.dispose();
      _loadAppOpenAd();
    }
  }

  Future<void> _handleAppLaunchCounters() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // 1) Contador de App Open Ad: se muestra cada 10 aperturas o regresos a la app
      final openCount = (prefs.getInt(_prefAppOpenCount) ?? 0) + 1;
      await prefs.setInt(_prefAppOpenCount, openCount);
      if (openCount % 10 == 0) {
        _showAppOpenAdIfAvailable();
      }

      // 2) Contador de Calificacion: cada 4 aperturas hasta que el usuario califique
      final hasRated = prefs.getBool(_prefHasRatedApp) ?? false;
      if (!hasRated) {
        final ratingCount = (prefs.getInt(_prefRatingOpenCount) ?? 0) + 1;
        await prefs.setInt(_prefRatingOpenCount, ratingCount);
        if (ratingCount % 4 == 0) {
          Future.delayed(const Duration(milliseconds: 1200), () {
            if (!mounted) return;
            if (_isShowingAppOpenAd) {
              _pendingShowRatingDialog = true;
            } else {
              _showRateAppDialog();
            }
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _handleAppReturnFromBackground() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final openCount = (prefs.getInt(_prefAppOpenCount) ?? 0) + 1;
      await prefs.setInt(_prefAppOpenCount, openCount);
      if (openCount % 10 == 0) {
        _showAppOpenAdIfAvailable();
      }
    } catch (_) {}
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
      _refreshConnectedDevice();
      if (_isAndroidMobile && !_isBannerLoaded && !_isLoadingBanner) {
        _loadBannerAd();
      }
      if (_wasInBackground && !_isShowingAppOpenAd) {
        _wasInBackground = false;
        _handleAppReturnFromBackground();
      }
    } else if (state == AppLifecycleState.paused) {
      if (!_isShowingAppOpenAd) {
        _wasInBackground = true;
      }
      if (_pointerActiveKeys.isNotEmpty || _buttonActivePointers.isNotEmpty) {
        _clearAllInputs();
      }
    } else if (state == AppLifecycleState.inactive) {
      // No se envia ningun comando de desconexion ni cierre Bluetooth al minimizar o pausar la app;
      // unicamente se liberan los punteros tactiles locales si quedaba algun boton presionado.
      if (_pointerActiveKeys.isNotEmpty || _buttonActivePointers.isNotEmpty) {
        _clearAllInputs();
      }
    }
  }

  Future<dynamic> _handleNativeCallback(MethodCall call) async {
    if (call.method == 'onConnectionChanged') {
      final args = call.arguments as Map?;
      if (!mounted) return;
      setState(() {
        _connectedDeviceName = args?['connectedDevice'] as String?;
        _isHidRegistered = (args?['isRegistered'] as bool?) ?? false;
        final code = (args?['statusCode'] ?? args?['state']) as String?;
        if (code != null && code.isNotEmpty) {
          _hidStatusCode = code;
        } else {
          _hidStatusCode = _connectedDeviceName != null
              ? 'HID_OK'
              : (_isHidRegistered ? 'NO_HOST' : 'NOT_REGISTERED');
        }
      });
    }
  }

  Future<void> _initializeBluetoothHid({bool makeDiscoverable = false}) async {
    _userManuallyDisconnected = false;
    try {
      final granted =
          await _hidChannel.invokeMethod<bool>('requestPermissions') ?? false;
      if (!granted) {
        if (mounted) {
          setState(() {
            _hidStatusCode = 'NO_PERMISSION';
          });
        }
        return;
      }
      final res = await _hidChannel.invokeMapMethod<String, dynamic>(
        'initHid',
        {'discoverable': makeDiscoverable},
      );
      if (!mounted || res == null) return;
      final pairedRaw = res['pairedDevices'] as List?;
      final statusCode = (res['statusCode'] ?? res['state'])?.toString();
      setState(() {
        _connectedDeviceName = res['connectedDevice'] as String?;
        _isHidRegistered = (res['isRegistered'] as bool?) ?? false;
        if (statusCode != null && statusCode.isNotEmpty) {
          _hidStatusCode = statusCode;
        }
        if (pairedRaw != null) {
          _pairedDevices = pairedRaw
              .whereType<Map>()
              .map(
                (m) => {
                  'name': (m['name'] ?? 'Dispositivo').toString(),
                  'address': (m['address'] ?? '').toString(),
                },
              )
              .toList();
        }
      });
    } catch (_) {
      // Ignorar en entornos de prueba sin Bluetooth nativo
    }
  }

  Future<void> _disconnectBluetoothHid() async {
    HapticFeedback.mediumImpact();
    _userManuallyDisconnected = true;
    _clearAllInputs();
    try {
      await _hidChannel.invokeMethod('disconnectHid');
    } catch (_) {}
    if (!mounted) return;
    setState(() {
      _connectedDeviceName = null;
      _isHidRegistered = false;
      _hidStatusCode = 'NOT_REGISTERED';
    });
  }

  Future<void> _refreshConnectedDevice() async {
    try {
      final res = await _hidChannel.invokeMapMethod<String, dynamic>(
        'getHidStatus',
        {'autoInit': !_userManuallyDisconnected},
      );
      if (!mounted) return;
      if (res != null) {
        final name = res['connectedDevice'] as String?;
        final isReg = (res['isRegistered'] as bool?) ?? _isHidRegistered;
        final code = (res['statusCode'] ?? res['state'])?.toString();
        setState(() {
          _connectedDeviceName = name;
          _isHidRegistered = isReg;
          if (code != null && code.isNotEmpty) {
            if (_hidStatusCode != 'SEND_FAILED' || name == null) {
              _hidStatusCode = code;
            }
          }
        });
        return;
      }
      final name = await _hidChannel.invokeMethod<String>('getConnectedDevice');
      if (!mounted) return;
      setState(() {
        _connectedDeviceName = name;
        if (name != null) {
          if (_hidStatusCode != 'SEND_FAILED') {
            _hidStatusCode = 'HID_OK';
          }
        } else if (_hidStatusCode == 'HID_OK') {
          _hidStatusCode = _isHidRegistered ? 'NO_HOST' : 'NOT_REGISTERED';
        }
      });
    } catch (_) {}
  }

  void _updatePointerKeys(
    int pointerId,
    Set<int> newKeys, {
    bool haptic = true,
  }) {
    final previousForPointer = _pointerActiveKeys[pointerId] ?? const <int>{};
    if (setEquals(previousForPointer, newKeys)) {
      return;
    }

    // Vibracion haptica instantanea cuando se activa al menos una tecla nueva
    if (haptic && newKeys.difference(previousForPointer).isNotEmpty) {
      HapticFeedback.lightImpact();
    }

    if (newKeys.isEmpty) {
      _pointerActiveKeys.remove(pointerId);
    } else {
      _pointerActiveKeys[pointerId] = newKeys;
    }

    _syncActiveKeysAndSend();
  }

  void _removePointer(int pointerId) {
    for (final pointerSet in _buttonActivePointers.values) {
      pointerSet.remove(pointerId);
    }
    if (_pointerActiveKeys.remove(pointerId) != null) {
      _syncActiveKeysAndSend();
    } else {
      setState(() {});
    }
  }

  void _clearAllInputs() {
    _pointerActiveKeys.clear();
    _buttonActivePointers.clear();
    _diamondPointerActions.clear();
    _leftZonePointerId = null;
    _joystickNormalizedOffset = Offset.zero;
    _syncActiveKeysAndSend();
  }

  void _syncActiveKeysAndSend() {
    final consolidated = <int>{};
    for (final keySet in _pointerActiveKeys.values) {
      consolidated.addAll(keySet);
    }

    if (!setEquals(_activeKeys, consolidated)) {
      setState(() {
        _activeKeys = consolidated;
      });
      // Envio inmediato de latencia cero (hasta 6 teclas simultaneas) con diagnostico real
      final payload = consolidated.take(6).toList(growable: false);
      _hidChannel
          .invokeMethod<dynamic>('sendKeys', {'keys': payload})
          .then((res) {
            if (!mounted || res == null) return;
            final code = res.toString();
            if (code.isNotEmpty && code != _hidStatusCode) {
              setState(() {
                _hidStatusCode = code;
              });
            }
          })
          .catchError((_) {});
    } else {
      setState(() {});
    }
  }

  bool _isActionActive(PadAction action) {
    return _activeKeys.contains(_currentMap.codeFor(action));
  }

  void _switchPlayer(int newPlayer) {
    final isSame = _selectedPlayer == newPlayer;
    HapticFeedback.mediumImpact();
    if (!isSame) {
      _clearAllInputs();
    }
    setState(() {
      _selectedPlayer = newPlayer;
      _playerBurstColor = kPlayerMappings[newPlayer]!.accentColor;
      _playerBurstNumber = newPlayer;
    });
    _playerBurstController.forward(from: 0.0);
  }

  void _toggleLeftMode(LeftControlMode mode) {
    if (_leftMode == mode) return;
    HapticFeedback.mediumImpact();
    if (_leftZonePointerId != null) {
      _removePointer(_leftZonePointerId!);
      _leftZonePointerId = null;
    }
    _modePulseTimer?.cancel();
    setState(() {
      _joystickNormalizedOffset = Offset.zero;
      _leftMode = mode;
      _modePulse = true;
      _modeIconTurns += 0.5;
    });
    _modePulseTimer = Timer(const Duration(milliseconds: 260), () {
      if (!mounted) return;
      setState(() {
        _modePulse = false;
      });
    });
  }

  Future<void> _showBluetoothDialog() async {
    HapticFeedback.lightImpact();
    try {
      final raw = await _hidChannel.invokeListMethod('getPairedDevices');
      if (raw != null && mounted) {
        setState(() {
          _pairedDevices = raw
              .whereType<Map>()
              .map(
                (m) => {
                  'name': (m['name'] ?? 'Dispositivo').toString(),
                  'address': (m['address'] ?? '').toString(),
                },
              )
              .toList();
        });
      }
    } catch (_) {}

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: const Color(0xFFE5E7EB),
          surfaceTintColor: const Color(0xFFE5E7EB),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFF94A3B8), width: 1.3),
          ),
          title: Row(
            children: [
              Icon(
                _connectedDeviceName != null
                    ? Icons.bluetooth_connected
                    : Icons.bluetooth_searching,
                color: _connectedDeviceName != null
                    ? const Color(0xFF16A34A)
                    : const Color(0xFF2563EB),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Bluetooth 5.0 HID - EduPlay Pad',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF111827),
                  ),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 420,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFCBD5E1)),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: _connectedDeviceName != null
                                ? const Color(0xFF16A34A)
                                : const Color(0xFFD97706),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            _connectedDeviceName != null
                                ? 'Conectado a: $_connectedDeviceName'
                                : (_isHidRegistered
                                      ? 'HID activo (esperando conexión del dispositivo)'
                                      : 'Servicio HID desconectado'),
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF1F2937),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Dispositivos vinculados (toca para conectar):',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF374151),
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_pairedDevices.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Text(
                        'No se encontraron dispositivos vinculados. Activa la visibilidad y vincula "EduPlay Pad" desde el Bluetooth de tu dispositivo (proyector, PC, TV Box o consola).',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF4B5563),
                        ),
                      ),
                    )
                  else
                    ..._pairedDevices.map(
                      (dev) => ListTile(
                        dense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: const Icon(
                          Icons.tv,
                          color: Color(0xFF334155),
                          size: 20,
                        ),
                        title: Text(
                          dev['name'] ?? 'Dispositivo',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF111827),
                          ),
                        ),
                        subtitle: Text(
                          dev['address'] ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                        trailing: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF1D4ED8),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                          ),
                          onPressed: () async {
                            Navigator.of(ctx).pop();
                            _userManuallyDisconnected = false;
                            await _hidChannel.invokeMethod('connectDevice', {
                              'address': dev['address'],
                            });
                            await Future.delayed(
                              const Duration(milliseconds: 600),
                            );
                            _refreshConnectedDevice();
                          },
                          child: const Text('Conectar'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFFDC2626),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                _disconnectBluetoothHid();
              },
              icon: const Icon(Icons.bluetooth_disabled, size: 18),
              label: const Text(
                'Desconectar BT',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF1D4ED8),
              ),
              onPressed: () {
                Navigator.of(ctx).pop();
                _initializeBluetoothHid(makeDiscoverable: true);
              },
              icon: const Icon(Icons.wifi_tethering, size: 18),
              label: const Text(
                'Hacer Visible (300s)',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
            TextButton(
              style: TextButton.styleFrom(
                foregroundColor: const Color(0xFF374151),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Cerrar',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  // ===========================================================================
  // LOGICA DE DIRECCIONES (8 VIAS PARA D-PAD Y JOYSTICK)
  // ===========================================================================
  void _handleDirectionalPointer(
    Offset localPosition,
    double diameter,
    int pointerId, {
    required bool isJoystick,
  }) {
    final radius = diameter / 2.0;
    final center = Offset(radius, radius);
    final delta = localPosition - center;
    final distance = delta.distance;

    // Zona muerta porcentual (16% del radio)
    final deadZone = radius * 0.16;

    if (distance < deadZone) {
      if (isJoystick) {
        setState(() {
          _joystickNormalizedOffset = Offset.zero;
        });
      }
      _updatePointerKeys(pointerId, const <int>{});
      return;
    }

    if (isJoystick) {
      final maxKnobTravel = radius * 0.56;
      final clampedDist = math.min(distance, maxKnobTravel);
      final unit = delta / distance;
      final knobOffset = (unit * clampedDist) / maxKnobTravel;
      setState(() {
        _joystickNormalizedOffset = knobOffset;
      });
    }

    // Angulo en grados (-180 a 180): 0 = Derecha, -90 = Arriba, 90 = Abajo, +-180 = Izquierda
    final angleDeg = math.atan2(delta.dy, delta.dx) * 180.0 / math.pi;
    final keys = <int>{};

    // Sectores de 45 grados para 8 direcciones (incluyendo diagonales reales de 2 teclas)
    if (angleDeg >= -22.5 && angleDeg < 22.5) {
      keys.add(_currentMap.codeFor(PadAction.right));
    } else if (angleDeg >= 22.5 && angleDeg < 67.5) {
      keys.add(_currentMap.codeFor(PadAction.right));
      keys.add(_currentMap.codeFor(PadAction.down));
    } else if (angleDeg >= 67.5 && angleDeg < 112.5) {
      keys.add(_currentMap.codeFor(PadAction.down));
    } else if (angleDeg >= 112.5 && angleDeg < 157.5) {
      keys.add(_currentMap.codeFor(PadAction.down));
      keys.add(_currentMap.codeFor(PadAction.left));
    } else if (angleDeg >= 157.5 || angleDeg < -157.5) {
      keys.add(_currentMap.codeFor(PadAction.left));
    } else if (angleDeg >= -157.5 && angleDeg < -112.5) {
      keys.add(_currentMap.codeFor(PadAction.left));
      keys.add(_currentMap.codeFor(PadAction.up));
    } else if (angleDeg >= -112.5 && angleDeg < -67.5) {
      keys.add(_currentMap.codeFor(PadAction.up));
    } else if (angleDeg >= -67.5 && angleDeg < -22.5) {
      keys.add(_currentMap.codeFor(PadAction.up));
      keys.add(_currentMap.codeFor(PadAction.right));
    }

    _updatePointerKeys(pointerId, keys);
  }

  // ===========================================================================
  // LOGICA DEL ROMBO DE ACCION DERECHO (Y, X, B, A) CON SOPORTE MULTIBOTON
  // ===========================================================================
  void _handleDiamondPointer(
    Offset localPosition,
    double containerSize,
    int pointerId,
  ) {
    final center = Offset(containerSize / 2.0, containerSize / 2.0);
    final delta = localPosition - center;
    final dist = delta.distance;
    final maxRadius = containerSize * 0.52;

    if (dist > maxRadius || dist < containerSize * 0.06) {
      _diamondPointerActions.remove(pointerId);
      _updatePointerKeys(pointerId, const <int>{});
      return;
    }

    // Centros relativos de los 4 botones del rombo:
    // Y (arriba), X (izquierda), B (derecha), A (abajo)
    final offsetFromCenter = containerSize * 0.27;
    final buttonCenters = <PadAction, Offset>{
      PadAction.y: Offset(center.dx, center.dy - offsetFromCenter),
      PadAction.x: Offset(center.dx - offsetFromCenter, center.dy),
      PadAction.b: Offset(center.dx + offsetFromCenter, center.dy),
      PadAction.a: Offset(center.dx, center.dy + offsetFromCenter),
    };

    // Radio de activacion generoso para permitir presionar 1 boton o 2 adyacentes con el pulgar
    final hitRadius = containerSize * 0.235;
    final activeActions = <PadAction>{};
    final activeCodes = <int>{};

    buttonCenters.forEach((action, btnCenter) {
      if ((localPosition - btnCenter).distance <= hitRadius) {
        activeActions.add(action);
        activeCodes.add(_currentMap.codeFor(action));
      }
    });

    // Si el toque esta dentro del rombo pero entre bordes, elegir el mas cercano
    if (activeActions.isEmpty) {
      PadAction? closest;
      double minDistance = double.infinity;
      buttonCenters.forEach((action, btnCenter) {
        final d = (localPosition - btnCenter).distance;
        if (d < minDistance) {
          minDistance = d;
          closest = action;
        }
      });
      if (closest != null) {
        activeActions.add(closest!);
        activeCodes.add(_currentMap.codeFor(closest!));
      }
    }

    _diamondPointerActions[pointerId] = activeActions;
    _updatePointerKeys(pointerId, activeCodes);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        left: false,
        right: false,
        top: false,
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Calculos 100% basados en porcentajes de las dimensiones de la pantalla movil
            final screenW = constraints.maxWidth;
            final screenH = constraints.maxHeight;

            // Barra superior: ~14% de la altura de la pantalla
            final topBarHeight = (screenH * 0.145).clamp(46.0, 68.0);
            final bodyHeight = screenH - topBarHeight;

            // Margenes laterales y verticales en porcentajes
            final horizontalPad = screenW * 0.025;
            final shoulderRowHeight = (bodyHeight * 0.20).clamp(52.0, 88.0);

            // Tamaño grande adaptable en porcentaje para el D-Pad / Joystick izquierdo
            // y para el rombo derecho de botones (Y, X, B, A), cumpliendo y superando
            // la escala logica de 230x230 y 80x80 por boton.
            final mainControlDiameter = math
                .min(bodyHeight * 0.74, screenW * 0.34)
                .clamp(210.0, 340.0);

            final actionDiamondSize = math
                .min(bodyHeight * 0.75, screenW * 0.35)
                .clamp(215.0, 345.0);

            // Ancho de columnas laterales y columna central en porcentajes
            final sideColumnWidth = screenW * 0.38;
            final centerColumnWidth =
                screenW - (sideColumnWidth * 2) - (horizontalPad * 2);

            // Desplazamiento simetrico minimo (14-16 dp arriba y hacia afuera)
            // para garantizar despeje >= 12-15 dp alrededor del BannerAd (320x50),
            // >= 10 dp bajo los gatillos y >= 8 dp respecto a los bordes laterales.
            final shoulderBtnHeight = (shoulderRowHeight * 0.88).clamp(
              44.0,
              74.0,
            );
            final shoulderBottomPad =
                (shoulderRowHeight - shoulderBtnHeight) / 2.0;
            final availableBelowShoulder = math.max(
              0.0,
              bodyHeight - shoulderRowHeight,
            );
            final minTopInExpanded = math.max(0.0, 10.0 - shoulderBottomPad);
            final baseUpShift = (bodyHeight * 0.045).clamp(14.0, 16.0);
            final baseOutwardShift = (screenW * 0.018).clamp(14.0, 16.0);
            final minEdgeInCol = 8.0 - horizontalPad;

            // Posicion bloque izquierdo (D-Pad / Joystick) centrado bajo LT y LB
            final shoulderOuterAlignOffset = horizontalPad - (screenW * 0.02);
            final shoulderBtnWidth = (sideColumnWidth * 0.45).clamp(
              80.0,
              175.0,
            );
            final shoulderInnerGap = (sideColumnWidth * 0.04).clamp(8.0, 18.0);
            final shoulderGroupWidth =
                (shoulderBtnWidth * 2.0) + shoulderInnerGap;
            final leftShoulderCenterInCol =
                -shoulderOuterAlignOffset + (shoulderGroupWidth / 2.0);

            final leftCenteredTop = math.max(
              0.0,
              (availableBelowShoulder - mainControlDiameter) / 2.0,
            );
            final leftTopInExpanded = math.max(
              minTopInExpanded,
              leftCenteredTop - baseUpShift,
            );
            double leftInCol = math.max(
              minEdgeInCol,
              leftShoulderCenterInCol - (mainControlDiameter / 2.0),
            );

            // Desplazamiento ligero del BannerAd (320x50) hacia la derecha para
            // equilibrar el espacio y acercar el D-Pad al centro de LT y LB
            const double bannerW = 320.0;
            const double bannerH = 50.0;
            const double minBannerClearance = 14.0;
            final bannerShiftRight = (screenW * 0.018).clamp(12.0, 18.0);
            final bannerLeftX = ((screenW - bannerW) / 2.0) + bannerShiftRight;
            final bannerTopY = screenH - bannerH;
            final leftRadius = mainControlDiameter / 2.0;
            final leftCenterY =
                topBarHeight +
                shoulderRowHeight +
                leftTopInExpanded +
                leftRadius;
            final leftDy = math.max(0.0, bannerTopY - leftCenterY);
            final requiredLeftDist = leftRadius + minBannerClearance;
            if (leftDy < requiredLeftDist) {
              final requiredDx = math.sqrt(
                requiredLeftDist * requiredLeftDist - leftDy * leftDy,
              );
              final maxAllowedLeftInCol =
                  (bannerLeftX - requiredDx) - horizontalPad - leftRadius;
              if (leftInCol > maxAllowedLeftInCol) {
                leftInCol = math.max(minEdgeInCol, maxAllowedLeftInCol);
              }
            }

            // Posicion bloque derecho (Rombo Y/X/B/A) simetrico
            final rightCenteredTop = math.max(
              0.0,
              (availableBelowShoulder - actionDiamondSize) / 2.0,
            );
            final rightTopInExpanded = math.max(
              minTopInExpanded,
              rightCenteredTop - baseUpShift,
            );
            final rightCenteredX = (sideColumnWidth - actionDiamondSize) / 2.0;
            final rightInCol = math.max(
              minEdgeInCol,
              rightCenteredX - baseOutwardShift,
            );

            return Container(
              width: screenW,
              height: screenH,
              decoration: const BoxDecoration(
                gradient: RadialGradient(
                  center: Alignment.center,
                  radius: 1.15,
                  colors: [
                    Color(0xFF232328),
                    Color(0xFF17171A),
                    Color(0xFF111114),
                  ],
                ),
              ),
              child: Stack(
                children: [
                  Column(
                    children: [
                      // =======================================================
                      // BARRA SUPERIOR RESPONSIVA
                      // =======================================================
                      SizedBox(
                        width: screenW,
                        height: topBarHeight,
                        child: _buildTopBar(screenW, topBarHeight),
                      ),

                      // =======================================================
                      // CUERPO PRINCIPAL DEL MANDO (IZQUIERDA | CENTRO | DERECHA)
                      // =======================================================
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: horizontalPad,
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // -----------------------------------------------
                              // LADO IZQUIERDO: LT + LB ARRIBA, D-PAD O JOYSTICK DEBAJO
                              // -----------------------------------------------
                              SizedBox(
                                width: sideColumnWidth,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      height: shoulderRowHeight,
                                      child: _buildShoulderRow(
                                        leftSide: true,
                                        width: sideColumnWidth,
                                        height: shoulderRowHeight,
                                        outerAlignOffset:
                                            horizontalPad - (screenW * 0.02),
                                      ),
                                    ),
                                    Expanded(
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            left: leftInCol,
                                            top: leftTopInExpanded,
                                            child:
                                                _leftMode ==
                                                    LeftControlMode.dpad
                                                ? _buildLargeCircularDPad(
                                                    mainControlDiameter,
                                                  )
                                                : _buildLargeAnalogJoystick(
                                                    mainControlDiameter,
                                                  ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              // -----------------------------------------------
                              // PANEL CENTRAL (ESTILO CONSOLA + ACCESO RAPIDO)
                              // -----------------------------------------------
                              SizedBox(
                                width: math.max(centerColumnWidth, 90.0),
                                child: _buildCenterConsoleHub(
                                  math.max(centerColumnWidth, 90.0),
                                  bodyHeight,
                                ),
                              ),

                              // -----------------------------------------------
                              // LADO DERECHO: RT + RB ARRIBA, ROMBO GRANDE Y/X/B/A DEBAJO
                              // (SIN JOYSTICK DERECHO)
                              // -----------------------------------------------
                              SizedBox(
                                width: sideColumnWidth,
                                child: Column(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    SizedBox(
                                      height: shoulderRowHeight,
                                      child: _buildShoulderRow(
                                        leftSide: false,
                                        width: sideColumnWidth,
                                        height: shoulderRowHeight,
                                        outerAlignOffset:
                                            horizontalPad - (screenW * 0.02),
                                      ),
                                    ),
                                    Expanded(
                                      child: Stack(
                                        clipBehavior: Clip.none,
                                        children: [
                                          Positioned(
                                            right: rightInCol,
                                            top: rightTopInExpanded,
                                            child: _buildLargeActionDiamond(
                                              actionDiamondSize,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),

                  // ===========================================================
                  // EFECTO VISUAL DE ONDA / REPINTADO DE COLOR AL CAMBIAR P1..P6
                  // ===========================================================
                  AnimatedBuilder(
                    animation: _playerBurstController,
                    builder: (context, _) {
                      final t = _playerBurstController.value;
                      if (t <= 0.0 || t >= 1.0) {
                        return const SizedBox.shrink();
                      }
                      final washOpacity =
                          math.sin(t * math.pi) * 0.24 * (1.0 - t * 0.35);
                      return IgnorePointer(
                        child: Stack(
                          children: [
                            Positioned.fill(
                              child: Container(
                                color: _playerBurstColor.withValues(
                                  alpha: washOpacity,
                                ),
                              ),
                            ),
                            Positioned.fill(
                              child: CustomPaint(
                                painter: _PlayerShockwavePainter(
                                  progress: t,
                                  color: _playerBurstColor,
                                ),
                              ),
                            ),
                            Positioned(
                              top: topBarHeight + (bodyHeight * 0.19),
                              left: 0,
                              right: 0,
                              child: Center(
                                child: Opacity(
                                  opacity: (1.0 - t).clamp(0.0, 1.0),
                                  child: Transform.scale(
                                    scale:
                                        0.85 + (0.28 * math.sin(t * math.pi)),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 18,
                                        vertical: 7,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _playerBurstColor.withValues(
                                          alpha: 0.80,
                                        ),
                                        borderRadius: BorderRadius.circular(22),
                                        border: Border.all(
                                          color: _playerBurstColor,
                                          width: 1.8,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: _playerBurstColor.withValues(
                                              alpha: 0.65,
                                            ),
                                            blurRadius: 18,
                                            spreadRadius: 1.5,
                                          ),
                                        ],
                                      ),
                                      child: Text(
                                        'JUGADOR $_playerBurstNumber',
                                        style: const TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                          letterSpacing: 1.4,
                                        ),
                                      ),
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

                  // ===========================================================
                  // BANNER PUBLICITARIO AL RAZ INFERIOR CENTRADO (SIN MOVER CONTROLES)
                  // Solo se muestra si esta cargado; si no hay internet, no ocupa espacio ni muestra placeholder
                  // ===========================================================
                  if (_isBannerLoaded && _bannerAd != null)
                    Positioned(
                      left: bannerLeftX,
                      bottom: screenH * 0.0,
                      child: _buildBottomAdBanner(screenW, screenH),
                    ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // BARRA SUPERIOR: P1..P6 | TOGGLE D-PAD/JOYSTICK | SELECT & START | BLUETOOTH
  // ===========================================================================
  Widget _buildTopBar(double screenW, double barH) {
    final accent = _currentMap.accentColor;
    final compact = screenW < 720;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: screenW * 0.02,
        vertical: barH * 0.08,
      ),
      padding: EdgeInsets.symmetric(horizontal: screenW * 0.015),
      decoration: BoxDecoration(
        color: const Color(0xFF1F1F24),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
        boxShadow: const [
          BoxShadow(color: Colors.black54, blurRadius: 8, offset: Offset(0, 3)),
        ],
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        alignment: Alignment.center,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: screenW * 0.93),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // 1. Selector segmentado P1 | P2 | P3 | P4 | P5 | P6
              Row(
                mainAxisSize: MainAxisSize.min,
                children: List.generate(6, (index) {
                  final p = index + 1;
                  final isSelected = _selectedPlayer == p;
                  final pColor = kPlayerMappings[p]!.accentColor;
                  return Listener(
                    onPointerDown: (_) => _switchPlayer(p),
                    child: AnimatedBuilder(
                      animation: _playerBurstController,
                      builder: (context, child) {
                        final t = _playerBurstController.value;
                        final isAnimatingThis =
                            _playerBurstNumber == p && t > 0.0 && t < 1.0;
                        final pulse = isAnimatingThis
                            ? math.sin(t * math.pi)
                            : 0.0;
                        return Transform.scale(
                          scale: 1.0 + (0.14 * pulse),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 120),
                            margin: const EdgeInsets.symmetric(horizontal: 2.5),
                            padding: EdgeInsets.symmetric(
                              horizontal: compact ? 9 : 13,
                              vertical: barH * 0.14,
                            ),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? pColor.withValues(alpha: 0.22)
                                  : const Color(0xFF2A2A30),
                              borderRadius: BorderRadius.circular(9),
                              border: Border.all(
                                color: isSelected ? pColor : Colors.white12,
                                width: 1.4,
                              ),
                              boxShadow: isAnimatingThis
                                  ? [
                                      BoxShadow(
                                        color: pColor.withValues(
                                          alpha: 0.65 * pulse,
                                        ),
                                        blurRadius: 12 * pulse,
                                        spreadRadius: 1.5 * pulse,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: child,
                          ),
                        );
                      },
                      child: Text(
                        'P$p',
                        style: TextStyle(
                          color: isSelected ? pColor : Colors.white60,
                          fontWeight: FontWeight.w800,
                          fontSize: compact ? 11.5 : 13,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  );
                }),
              ),

              SizedBox(width: screenW * 0.025),

              // 2. Interruptor Toggle D-PAD / JOYSTICK para el lado izquierdo
              Container(
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: const Color(0xFF16161A),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.white12),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildModeToggleChip(
                      label: 'D-PAD',
                      icon: Icons.gamepad_outlined,
                      selected: _leftMode == LeftControlMode.dpad,
                      accent: accent,
                      compact: compact,
                      onTap: () => _toggleLeftMode(LeftControlMode.dpad),
                    ),
                    const SizedBox(width: 4),
                    _buildModeToggleChip(
                      label: 'JOYSTICK',
                      icon: Icons.radio_button_checked,
                      selected: _leftMode == LeftControlMode.joystick,
                      accent: accent,
                      compact: compact,
                      onTap: () => _toggleLeftMode(LeftControlMode.joystick),
                    ),
                  ],
                ),
              ),

              SizedBox(width: screenW * 0.025),

              // 3. Botones superiores independientes: COIN + Privacidad + Mapeo P1..P6 + Compartir App
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHoldButton(
                    buttonId: 'top_coin',
                    action: PadAction.coin,
                    label: 'COIN',
                    subLabel: _currentMap.labelFor(PadAction.coin),
                    width: compact ? 64 : 80,
                    height: barH * 0.68,
                    borderRadius: 9,
                    icon: Icons.monetization_on_outlined,
                  ),
                  SizedBox(width: screenW * 0.008),
                  _buildPrivacyPolicyShieldButton(
                    width: compact ? 38 : 44,
                    height: barH * 0.68,
                  ),
                  SizedBox(width: screenW * 0.006),
                  _buildMappingPromptButton(
                    width: compact ? 38 : 44,
                    height: barH * 0.68,
                  ),
                  SizedBox(width: screenW * 0.006),
                  _buildShareAppButton(
                    width: compact ? 38 : 44,
                    height: barH * 0.68,
                  ),
                ],
              ),

              // Separacion responsiva en porcentaje entre botones de utilidad y BT HID
              SizedBox(width: screenW * 0.022),

              // 4. Boton de Estado Bluetooth + Diagnostico HID en tiempo real (zoom sutil si esta desconectado)
              Padding(
                padding: EdgeInsets.only(right: screenW * 0.008),
                child: Listener(
                  onPointerDown: (_) => _showBluetoothDialog(),
                  child: AnimatedBuilder(
                    animation: _btPulseController,
                    builder: (context, child) {
                      final isConnected = _hidStatusCode == 'HID_OK';
                      final scale = isConnected
                          ? 1.0
                          : 1.0 +
                                (0.065 *
                                    Curves.easeInOut.transform(
                                      _btPulseController.value,
                                    ));
                      return Transform.scale(scale: scale, child: child);
                    },
                    child: Container(
                      width: (screenW * 0.11).clamp(72.0, 112.0),
                      height: barH * 0.68,
                      padding: EdgeInsets.symmetric(
                        horizontal: compact ? 6 : 8,
                        vertical: barH * 0.08,
                      ),
                      decoration: BoxDecoration(
                        color: _hidStatusCode == 'HID_OK'
                            ? const Color(0xFF143824)
                            : const Color(0xFF33181B),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: _hidStatusCode == 'HID_OK'
                              ? const Color(0xFF4ADE80)
                              : const Color(0xFFEF4444),
                          width: 1.4,
                        ),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            _connectedDeviceName != null
                                ? Icons.bluetooth_connected
                                : Icons.bluetooth,
                            size: compact ? 15 : 17,
                            color: _hidStatusCode == 'HID_OK'
                                ? const Color(0xFF4ADE80)
                                : const Color(0xFFF87171),
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _connectedDeviceName ?? 'BT HID',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: compact ? 10.0 : 11.0,
                                    fontWeight: FontWeight.w800,
                                    color: _connectedDeviceName != null
                                        ? const Color(0xFF4ADE80)
                                        : Colors.white,
                                    height: 1.05,
                                  ),
                                ),
                                FittedBox(
                                  fit: BoxFit.scaleDown,
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    _hidStatusCode,
                                    maxLines: 1,
                                    style: TextStyle(
                                      fontSize: compact ? 7.5 : 8.5,
                                      fontWeight: FontWeight.w700,
                                      color: _hidStatusCode == 'HID_OK'
                                          ? const Color(0xFF86EFAC)
                                          : (_hidStatusCode == 'NO_HOST'
                                                ? const Color(0xFFFBBF24)
                                                : const Color(0xFFFCA5A5)),
                                      height: 1.05,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPrivacyPolicyShieldButton({
    required double width,
    required double height,
  }) {
    final accent = _currentMap.accentColor;

    return Tooltip(
      message: 'Política de Privacidad',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          HapticFeedback.lightImpact();
          _shieldPulseTimer?.cancel();
          setState(() => _shieldPressed = true);
          _shieldPulseTimer = Timer(const Duration(milliseconds: 170), () {
            if (!mounted) return;
            setState(() => _shieldPressed = false);
          });
          _showPrivacyPolicyDialog();
        },
        child: AnimatedScale(
          scale: _shieldPressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _shieldPressed
                    ? [
                        accent.withValues(alpha: 0.45),
                        accent.withValues(alpha: 0.22),
                      ]
                    : const [Color(0xFF35353C), Color(0xFF27272C)],
              ),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: _shieldPressed ? accent : accent.withValues(alpha: 0.45),
                width: _shieldPressed ? 1.8 : 1.3,
              ),
              boxShadow: _shieldPressed
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Colors.black87,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(
                Icons.verified_user_rounded,
                size: (height * 0.56).clamp(18.0, 24.0),
                color: _shieldPressed ? Colors.white : accent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMappingPromptButton({
    required double width,
    required double height,
  }) {
    final accent = _currentMap.accentColor;

    return Tooltip(
      message: 'Mapeo P1–P6 para proyectos',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          HapticFeedback.lightImpact();
          _mappingPulseTimer?.cancel();
          setState(() => _mappingPressed = true);
          _mappingPulseTimer = Timer(const Duration(milliseconds: 170), () {
            if (!mounted) return;
            setState(() => _mappingPressed = false);
          });
          _showMappingPromptDialog();
        },
        child: AnimatedScale(
          scale: _mappingPressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _mappingPressed
                    ? [
                        accent.withValues(alpha: 0.45),
                        accent.withValues(alpha: 0.22),
                      ]
                    : const [Color(0xFF35353C), Color(0xFF27272C)],
              ),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: _mappingPressed
                    ? accent
                    : accent.withValues(alpha: 0.45),
                width: _mappingPressed ? 1.8 : 1.3,
              ),
              boxShadow: _mappingPressed
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Colors.black87,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(
                Icons.code_rounded,
                size: (height * 0.56).clamp(18.0, 24.0),
                color: _mappingPressed ? Colors.white : accent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _buildMappingPromptText() {
    return '''Si estás creando un proyecto o videojuego que requiera un mando Bluetooth, añade el siguiente mapeo oficial de EduPlay Pad a tu proyecto (usa los Players P1 a P6 que necesites junto a su color correspondiente para que se enlace automáticamente por Bluetooth HID):

Mando 1 (P1) — Color: #38BDF8 (Celeste)
• Up: W (0x1A)
• Down: S (0x16)
• Left: A (0x04)
• Right: D (0x07)
• A: J (0x0D)
• B: K (0x0E)
• X: L (0x0F)
• Y: U (0x18)
• LB: Q (0x14)
• RB: E (0x08)
• LT: 1 (0x1E)
• RT: 2 (0x1F)
• PAUSE / SELECT: 5 (0x22)
• COIN: Backspace (0x2A)
• START: Enter (0x28)

Mando 2 (P2) — Color: #4ADE80 (Verde)
• Up: Flecha Arriba / ↑ (0x52)
• Down: Flecha Abajo / ↓ (0x51)
• Left: Flecha Izquierda / ← (0x50)
• Right: Flecha Derecha / → (0x4F)
• A: Z (0x1D)
• B: X (0x1B)
• X: C (0x06)
• Y: V (0x19)
• LB: B (0x05)
• RB: N (0x11)
• LT: 3 (0x20)
• RT: 4 (0x21)
• PAUSE / SELECT: 6 (0x23)
• COIN: Tab (0x2B)
• START: Espacio (0x2C)

Mando 3 (P3) — Color: #FBBF24 (Amarillo / Ámbar)
• Up: T (0x17)
• Down: G (0x0A)
• Left: F (0x09)
• Right: H (0x0B)
• A: R (0x15)
• B: Y (0x1C)
• X: I (0x0C)
• Y: O (0x12)
• LB: P (0x13)
• RB: M (0x10)
• LT: 7 (0x24)
• RT: 8 (0x25)
• PAUSE / SELECT: 9 (0x26)
• COIN: - (0x2D)
• START: 0 (0x27)

Mando 4 (P4) — Color: #F472B6 (Rosa)
• Up: Numpad 8 (0x60)
• Down: Numpad 5 (0x5D)
• Left: Numpad 4 (0x5C)
• Right: Numpad 6 (0x5E)
• A: Numpad 1 (0x59)
• B: Numpad 2 (0x5A)
• X: Numpad 3 (0x5B)
• Y: Numpad 0 (0x62)
• LB: Numpad 7 (0x5F)
• RB: Numpad 9 (0x61)
• LT: Numpad * (0x55)
• RT: Numpad + (0x57)
• PAUSE / SELECT: Numpad - (0x56)
• COIN: Numpad / (0x54)
• START: Numpad Enter (0x58)

Mando 5 (P5) — Color: #A78BFA (Violeta)
• Up: [ (0x2F)
• Down: ' (0x34)
• Left: ; (0x33)
• Right: \\ (0x31)
• A: , (0x36)
• B: . (0x37)
• X: / (0x38)
• Y: ] (0x30)
• LB: - (0x2D)
• RB: = (0x2E)
• LT: ` (0x35)
• RT: Caps Lock (0x39)
• PAUSE / SELECT: Delete (0x4C)
• COIN: Home (0x4A)
• START: End (0x4D)

Mando 6 (P6) — Color: #FB923C (Naranja)
• Up: F1 (0x3A)
• Down: F2 (0x3B)
• Left: F3 (0x3C)
• Right: F4 (0x3D)
• A: F5 (0x3E)
• B: F6 (0x3F)
• X: F7 (0x40)
• Y: F8 (0x41)
• LB: F9 (0x42)
• RB: F10 (0x43)
• LT: F11 (0x44)
• RT: F12 (0x45)
• PAUSE / SELECT: Page Up (0x4B)
• COIN: Page Down (0x4E)
• START: Pause (0x48)''';
  }

  void _showMappingPromptDialog() {
    if (!mounted) return;
    bool copied = false;

    final playersData = <({int number, String hex, Color color, String keys})>[
      (
        number: 1,
        hex: '#38BDF8',
        color: const Color(0xFF38BDF8),
        keys:
            'Up: W (0x1A) · Down: S (0x16) · Left: A (0x04) · Right: D (0x07)\n'
            'A: J (0x0D) · B: K (0x0E) · X: L (0x0F) · Y: U (0x18)\n'
            'LB: Q (0x14) · RB: E (0x08) · LT: 1 (0x1E) · RT: 2 (0x1F)\n'
            'PAUSE/SELECT: 5 (0x22) · COIN: Backspace (0x2A) · START: Enter (0x28)',
      ),
      (
        number: 2,
        hex: '#4ADE80',
        color: const Color(0xFF4ADE80),
        keys:
            'Up: ↑ (0x52) · Down: ↓ (0x51) · Left: ← (0x50) · Right: → (0x4F)\n'
            'A: Z (0x1D) · B: X (0x1B) · X: C (0x06) · Y: V (0x19)\n'
            'LB: B (0x05) · RB: N (0x11) · LT: 3 (0x20) · RT: 4 (0x21)\n'
            'PAUSE/SELECT: 6 (0x23) · COIN: Tab (0x2B) · START: Espacio (0x2C)',
      ),
      (
        number: 3,
        hex: '#FBBF24',
        color: const Color(0xFFFBBF24),
        keys:
            'Up: T (0x17) · Down: G (0x0A) · Left: F (0x09) · Right: H (0x0B)\n'
            'A: R (0x15) · B: Y (0x1C) · X: I (0x0C) · Y: O (0x12)\n'
            'LB: P (0x13) · RB: M (0x10) · LT: 7 (0x24) · RT: 8 (0x25)\n'
            'PAUSE/SELECT: 9 (0x26) · COIN: - (0x2D) · START: 0 (0x27)',
      ),
      (
        number: 4,
        hex: '#F472B6',
        color: const Color(0xFFF472B6),
        keys:
            'Up: Numpad 8 (0x60) · Down: Numpad 5 (0x5D) · Left: Numpad 4 (0x5C) · Right: Numpad 6 (0x5E)\n'
            'A: Numpad 1 (0x59) · B: Numpad 2 (0x5A) · X: Numpad 3 (0x5B) · Y: Numpad 0 (0x62)\n'
            'LB: Numpad 7 (0x5F) · RB: Numpad 9 (0x61) · LT: Numpad * (0x55) · RT: Numpad + (0x57)\n'
            'PAUSE/SELECT: Numpad - (0x56) · COIN: Numpad / (0x54) · START: Numpad Enter (0x58)',
      ),
      (
        number: 5,
        hex: '#A78BFA',
        color: const Color(0xFFA78BFA),
        keys:
            "Up: [ (0x2F) · Down: ' (0x34) · Left: ; (0x33) · Right: \\ (0x31)\n"
            'A: , (0x36) · B: . (0x37) · X: / (0x38) · Y: ] (0x30)\n'
            'LB: - (0x2D) · RB: = (0x2E) · LT: ` (0x35) · RT: Caps Lock (0x39)\n'
            'PAUSE/SELECT: Delete (0x4C) · COIN: Home (0x4A) · START: End (0x4D)',
      ),
      (
        number: 6,
        hex: '#FB923C',
        color: const Color(0xFFFB923C),
        keys:
            'Up: F1 (0x3A) · Down: F2 (0x3B) · Left: F3 (0x3C) · Right: F4 (0x3D)\n'
            'A: F5 (0x3E) · B: F6 (0x3F) · X: F7 (0x40) · Y: F8 (0x41)\n'
            'LB: F9 (0x42) · RB: F10 (0x43) · LT: F11 (0x44) · RT: F12 (0x45)\n'
            'PAUSE/SELECT: Page Up (0x4B) · COIN: Page Down (0x4E) · START: Pause (0x48)',
      ),
    ];

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              surfaceTintColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              titlePadding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
              actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.code_rounded,
                      color: Color(0xFF1D4ED8),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Mapeo Oficial P1–P6 · EduPlay Pad',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF111827),
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Prompt listo para integrar en tus videojuegos',
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFF6B7280),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              content: SizedBox(
                width: 540,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Divider(color: Color(0xFFE5E7EB), height: 14),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF3F4F6),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFE5E7EB)),
                        ),
                        child: const Text(
                          'Si estás creando un proyecto que requiera un mando de videojuegos por Bluetooth, añade este prompt a tu código con el siguiente mapeo de botones para que se enlace automáticamente al conectar tu proyecto con EduPlay Pad. Utiliza los Players (P1–P6) que necesites junto a su color correspondiente:',
                          style: TextStyle(
                            fontSize: 12,
                            height: 1.4,
                            color: Color(0xFF1F2937),
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...playersData.map(
                        (p) => Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 8),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAFAFA),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: p.color.withValues(alpha: 0.55),
                              width: 1.2,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    width: 11,
                                    height: 11,
                                    decoration: BoxDecoration(
                                      color: p.color,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  const SizedBox(width: 7),
                                  Text(
                                    'Mando ${p.number} (P${p.number})',
                                    style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF111827),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: p.color.withValues(alpha: 0.16),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Text(
                                      p.hex,
                                      style: const TextStyle(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF1F2937),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 5),
                              Text(
                                p.keys,
                                style: const TextStyle(
                                  fontSize: 11.2,
                                  height: 1.4,
                                  color: Color(0xFF374151),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF4B5563),
                  ),
                  onPressed: () => Navigator.of(ctx).pop(),
                  child: const Text(
                    'Cerrar',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: copied
                        ? const Color(0xFF16A34A)
                        : const Color(0xFF1D4ED8),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    HapticFeedback.mediumImpact();
                    await Clipboard.setData(
                      ClipboardData(text: _buildMappingPromptText()),
                    );
                    setDialogState(() {
                      copied = true;
                    });
                  },
                  icon: Icon(
                    copied ? Icons.check_rounded : Icons.copy_rounded,
                    size: 17,
                  ),
                  label: Text(
                    copied ? 'Texto copiado' : 'Copiar texto',
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildShareAppButton({required double width, required double height}) {
    final accent = _currentMap.accentColor;

    return Tooltip(
      message: 'Compartir EduPlay Pad',
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (_) {
          HapticFeedback.lightImpact();
          _sharePulseTimer?.cancel();
          setState(() => _sharePressed = true);
          _sharePulseTimer = Timer(const Duration(milliseconds: 170), () {
            if (!mounted) return;
            setState(() => _sharePressed = false);
          });
          _shareApplication();
        },
        child: AnimatedScale(
          scale: _sharePressed ? 0.85 : 1.0,
          duration: const Duration(milliseconds: 140),
          curve: Curves.easeOutBack,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            width: width,
            height: height,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: _sharePressed
                    ? [
                        accent.withValues(alpha: 0.45),
                        accent.withValues(alpha: 0.22),
                      ]
                    : const [Color(0xFF35353C), Color(0xFF27272C)],
              ),
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: _sharePressed ? accent : accent.withValues(alpha: 0.45),
                width: _sharePressed ? 1.8 : 1.3,
              ),
              boxShadow: _sharePressed
                  ? [
                      BoxShadow(
                        color: accent.withValues(alpha: 0.55),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                    ]
                  : const [
                      BoxShadow(
                        color: Colors.black87,
                        blurRadius: 6,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: Center(
              child: Icon(
                Icons.share_rounded,
                size: (height * 0.54).clamp(17.0, 23.0),
                color: _sharePressed ? Colors.white : accent,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _shareApplication() async {
    try {
      await _hidChannel.invokeMethod('shareApp');
    } catch (_) {}
  }

  Future<void> _openPlayStoreAndMarkRated() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefHasRatedApp, true);
    } catch (_) {}
    try {
      await _hidChannel.invokeMethod('openPlayStore');
    } catch (_) {}
  }

  void _showRateAppDialog() {
    if (!mounted) return;
    int selectedStars = 5;

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'Calificar EduPlay Pad',
      barrierColor: Colors.black.withValues(alpha: 0.65),
      transitionDuration: const Duration(milliseconds: 340),
      pageBuilder: (ctx, animation, secondaryAnimation) {
        return StatefulBuilder(
          builder: (ctx, setDialogState) {
            final ratingLabel = switch (selectedStars) {
              1 => '¡Gracias! Ayúdanos a mejorar',
              2 => '¡Podemos hacerlo aún mejor!',
              3 => '¡Gracias por tu apoyo!',
              4 => '¡Genial! Casi perfecto',
              _ => '¡Increíble! Gracias por tu 5 estrellas',
            };

            return Center(
              child: Material(
                color: Colors.transparent,
                child: Container(
                  width: 390,
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFEC4899).withValues(alpha: 0.30),
                        blurRadius: 24,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(22),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Encabezado vibrante con degradado
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 14,
                          ),
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Color(0xFF6366F1),
                                Color(0xFFEC4899),
                                Color(0xFFF59E0B),
                              ],
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.22),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.star_rounded,
                                  color: Color(0xFFFEF08A),
                                  size: 26,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      '¿Te gusta EduPlay Pad?',
                                      style: TextStyle(
                                        fontSize: 16.5,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                      ),
                                    ),
                                    SizedBox(height: 2),
                                    Text(
                                      'Tu calificación nos ayuda a seguir creciendo',
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Selector interactivo de 5 estrellas con animacion
                        Padding(
                          padding: const EdgeInsets.fromLTRB(20, 16, 20, 14),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(5, (index) {
                                  final starIndex = index + 1;
                                  final isFilled = starIndex <= selectedStars;
                                  return GestureDetector(
                                    onTap: () {
                                      HapticFeedback.lightImpact();
                                      setDialogState(() {
                                        selectedStars = starIndex;
                                      });
                                    },
                                    child: AnimatedScale(
                                      scale: isFilled ? 1.15 : 0.92,
                                      duration: const Duration(
                                        milliseconds: 180,
                                      ),
                                      curve: Curves.elasticOut,
                                      child: Padding(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        child: Icon(
                                          isFilled
                                              ? Icons.star_rounded
                                              : Icons.star_outline_rounded,
                                          size: 38,
                                          color: isFilled
                                              ? const Color(0xFFF59E0B)
                                              : const Color(0xFFD1D5DB),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ),
                              const SizedBox(height: 8),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 180),
                                child: Text(
                                  ratingLabel,
                                  key: ValueKey<int>(selectedStars),
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF4F46E5),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 16),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(),
                                    child: const Text(
                                      'Más tarde',
                                      style: TextStyle(
                                        color: Color(0xFF6B7280),
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  ElevatedButton.icon(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF10B981),
                                      foregroundColor: Colors.white,
                                      elevation: 2,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 10,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                    onPressed: () {
                                      HapticFeedback.mediumImpact();
                                      Navigator.of(ctx).pop();
                                      _openPlayStoreAndMarkRated();
                                    },
                                    icon: const Icon(
                                      Icons.thumb_up_alt_rounded,
                                      size: 16,
                                    ),
                                    label: const Text(
                                      'Calificar en Play Store',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
      transitionBuilder: (ctx, animation, secondaryAnimation, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutBack,
        );
        return FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: curved, child: child),
        );
      },
    );
  }

  void _showPrivacyPolicyDialog() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      barrierDismissible: true,
      builder: (ctx) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          titlePadding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
          contentPadding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
          actionsPadding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.verified_user_rounded,
                  color: Color(0xFF1D4ED8),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Política de Privacidad',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF111827),
                      ),
                    ),
                    SizedBox(height: 2),
                    Text(
                      'EduPlay Pad (com.eduplay.pad) · EduProjects BO',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF6B7280),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 520,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Divider(color: Color(0xFFE5E7EB), height: 16),
                  _buildPrivacySection(
                    title: '1. Información General y Responsable',
                    body:
                        'EduPlay Pad es una aplicación desarrollada por EduProjects BO diseñada para convertir tu dispositivo Android en un mando inalámbrico mediante Bluetooth HID (Human Interface Device) compatible con proyectores, computadoras, TV Box y consolas con soporte multimando (P1 a P6). Esta política describe de forma transparente cómo se manejan los permisos y datos del dispositivo en cumplimiento con las políticas vigentes de Google Play.',
                  ),
                  _buildPrivacySection(
                    title: '2. Recopilación y Almacenamiento de Datos',
                    body:
                        'EduPlay Pad NO recopila, almacena en servidores externos, vende ni comparte datos personales identificables del usuario (como nombre, correo electrónico, número de teléfono, contactos, fotografías, audios o ubicación GPS).\n'
                        '• Almacenamiento local exclusivo: La aplicación guarda únicamente en la memoria interna local del dispositivo (SharedPreferences) la dirección MAC del último dispositivo Bluetooth host vinculado para facilitar la reconexión automática al abrir la app. Este dato permanece siempre en tu teléfono y nunca se transmite a terceros.',
                  ),
                  _buildPrivacySection(
                    title: '3. Uso Detallado de Permisos de Android',
                    body:
                        'Para ofrecer la conectividad Bluetooth HID en Android 9 y versiones superiores (incluyendo Android 12+), la aplicación solicita únicamente los permisos estrictamente necesarios:\n'
                        '• Bluetooth (BLUETOOTH, BLUETOOTH_ADMIN, BLUETOOTH_CONNECT, BLUETOOTH_ADVERTISE, BLUETOOTH_SCAN con bandera neverForLocation): Se utilizan exclusivamente para registrar el perfil BluetoothHidDevice (subclase genérica SUBCLASS1_NONE para máxima compatibilidad entre fabricantes), consultar dispositivos ya vinculados, hacer visible el teléfono cuando el usuario lo solicita, reconectar automáticamente al último host y enviar reportes HID locales de 8 bytes con las pulsaciones del mando.\n'
                        '• Ubicación en Android 9 a 11 (ACCESS_FINE_LOCATION y ACCESS_COARSE_LOCATION): Exigidos por el sistema operativo Android en API 28–30 como requisito técnico para acceder al adaptador Bluetooth y a dispositivos vinculados. La app NO obtiene, registra ni rastrea tu ubicación física ni coordenadas GPS. En Android 12+ (API 31+) se declara explícitamente neverForLocation.\n'
                        '• Servicio en Primer Plano (FOREGROUND_SERVICE, FOREGROUND_SERVICE_CONNECTED_DEVICE) y Notificaciones (POST_NOTIFICATIONS): Utilizados por HidForegroundService para mantener viva y estable la conexión Bluetooth HID aunque se minimice la app o se apague brevemente la pantalla, mostrando una notificación persistente con botón directo "Desconectar" para que el usuario tenga control total en todo momento.\n'
                        '• Vibración (VIBRATE): Empleado únicamente para brindar respuesta háptica táctil de baja latencia al pulsar los botones del mando.',
                  ),
                  _buildPrivacySection(
                    title: '4. Publicidad y Servicios de Terceros',
                    body:
                        'La aplicación dispone de un espacio inferior para banner publicitario destinado a apoyar el mantenimiento gratuito del proyecto. Cuando se muestren anuncios provistos por redes certificadas (como Google AdMob), dichos proveedores pueden procesar el Identificador de Publicidad de Android e información técnica no personal del dispositivo de acuerdo con las Políticas de Privacidad de Google. El usuario puede limitar o restablecer su identificador de publicidad en cualquier momento desde Ajustes > Google > Anuncios en su dispositivo Android.',
                  ),
                  _buildPrivacySection(
                    title: '5. Seguridad, Transmisión Local y Uso Educativo',
                    body:
                        'Toda la comunicación del mando se realiza directamente punto a punto mediante Bluetooth local entre el teléfono móvil y el dispositivo receptor (proyector, PC o TV), sin intermediación de servidores remotos. La aplicación no requiere creación de cuentas, no contiene chats ni compras integradas y está orientada a un entorno seguro y educativo.',
                  ),
                  _buildPrivacySection(
                    title: '6. Control y Derechos del Usuario',
                    body:
                        '• Puedes desconectar la sesión Bluetooth HID en cualquier momento desde el menú Bluetooth de la app o pulsando "Desconectar" en la notificación persistente.\n'
                        '• Puedes revocar cualquiera de los permisos concedidos desde los Ajustes del sistema Android.\n'
                        '• Puedes eliminar la dirección local del último dispositivo conectado borrando los datos de la aplicación o desinstalándola.',
                  ),
                  _buildPrivacySection(
                    title: '7. Actualizaciones y Contacto',
                    body:
                        'EduProjects BO podrá actualizar esta Política de Privacidad para reflejar mejoras técnicas o cambios normativos de Google Play. Cualquier actualización estará siempre disponible dentro de este aviso en la aplicación y en la ficha oficial de Google Play Store.',
                  ),
                ],
              ),
            ),
          ),
          actions: [
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1D4ED8),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () => Navigator.of(ctx).pop(),
              child: const Text(
                'Entendido',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPrivacySection({required String title, required String body}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
              color: Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            style: const TextStyle(
              fontSize: 12,
              height: 1.45,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModeToggleChip({
    required String label,
    required IconData icon,
    required bool selected,
    required Color accent,
    required bool compact,
    required VoidCallback onTap,
  }) {
    return Listener(
      onPointerDown: (_) => onTap(),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 8 : 11,
          vertical: 5,
        ),
        decoration: BoxDecoration(
          color: selected ? accent.withValues(alpha: 0.24) : Colors.transparent,
          borderRadius: BorderRadius.circular(7),
          border: Border.all(
            color: selected ? accent : Colors.transparent,
            width: 1.2,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: compact ? 13 : 15,
              color: selected ? accent : Colors.white54,
            ),
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(
                fontSize: compact ? 10.5 : 11.5,
                fontWeight: FontWeight.w800,
                color: selected ? Colors.white : Colors.white54,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // BOTONES SUPERIORES DE HOMBRO (LT + LB A LA IZQUIERDA, RT + RB A LA DERECHA)
  // ===========================================================================
  Widget _buildShoulderRow({
    required bool leftSide,
    required double width,
    required double height,
    double outerAlignOffset = 0.0,
  }) {
    final btnWidth = (width * 0.45).clamp(80.0, 175.0);
    final btnHeight = (height * 0.88).clamp(44.0, 74.0);
    final innerGap = (width * 0.04).clamp(8.0, 18.0);

    final firstAction = leftSide ? PadAction.lt : PadAction.rb;
    final firstLabel = leftSide ? 'LT' : 'RB';
    final secondAction = leftSide ? PadAction.lb : PadAction.rt;
    final secondLabel = leftSide ? 'LB' : 'RT';

    return Transform.translate(
      offset: Offset(leftSide ? -outerAlignOffset : outerAlignOffset, 0),
      child: Row(
        mainAxisAlignment: leftSide
            ? MainAxisAlignment.start
            : MainAxisAlignment.end,
        children: [
          _buildHoldButton(
            action: firstAction,
            label: firstLabel,
            subLabel: _currentMap.labelFor(firstAction),
            width: btnWidth,
            height: btnHeight,
            borderRadius: 16,
          ),
          SizedBox(width: innerGap),
          _buildHoldButton(
            action: secondAction,
            label: secondLabel,
            subLabel: _currentMap.labelFor(secondAction),
            width: btnWidth,
            height: btnHeight,
            borderRadius: 16,
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // BOTON INDIVIDUAL CON LISTENER PURO (LATENCIA CERO)
  // ===========================================================================
  Widget _buildHoldButton({
    String? buttonId,
    required PadAction action,
    required String label,
    required String subLabel,
    required double width,
    required double height,
    double borderRadius = 14,
    IconData? icon,
    VoidCallback? onCustomTap,
    bool isPauseStyle = false,
  }) {
    final effectiveId = buttonId ?? 'btn_${action.name}';
    final isPhysicallyPressed =
        (_buttonActivePointers[effectiveId]?.isNotEmpty ?? false);
    final isPressed = isPhysicallyPressed;
    final isCenterButton =
        effectiveId == 'center_select' || effectiveId == 'center_start';
    final accent = _currentMap.accentColor;
    final usageCode = _currentMap.codeFor(action);

    final pauseRed = const Color(0xFFEF4444);
    final isBlinkingPause = isPauseStyle && _isPaused;

    final borderColor = isBlinkingPause
        ? (_pauseBlinkOn ? pauseRed : const Color(0xFF7F1D1D))
        : (isPressed ? accent : const Color(0xFF45454E));
    final gradientColors = isBlinkingPause
        ? (_pauseBlinkOn
              ? [
                  pauseRed.withValues(alpha: 0.60),
                  const Color(0xFF991B1B).withValues(alpha: 0.40),
                ]
              : const [Color(0xFF3B1D22), Color(0xFF221316)])
        : (isPressed
              ? [accent.withValues(alpha: 0.42), accent.withValues(alpha: 0.22)]
              : const [Color(0xFF35353C), Color(0xFF27272C)]);

    final displayLabel = (isBlinkingPause && _pauseBlinkOn)
        ? 'EN  PAUSA'
        : label;
    final displaySubLabel = (isBlinkingPause && _pauseBlinkOn)
        ? ''
        : (isBlinkingPause ? 'PAUSA' : subLabel);

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _buttonActivePointers.putIfAbsent(effectiveId, () => {}).add(e.pointer);
        onCustomTap?.call();
        _updatePointerKeys(e.pointer, {usageCode});
      },
      onPointerMove: (e) {
        if (e.localPosition.dx >= -12 &&
            e.localPosition.dx <= width + 12 &&
            e.localPosition.dy >= -12 &&
            e.localPosition.dy <= height + 12) {
          _buttonActivePointers
              .putIfAbsent(effectiveId, () => {})
              .add(e.pointer);
          _updatePointerKeys(e.pointer, {usageCode}, haptic: false);
        } else {
          _buttonActivePointers[effectiveId]?.remove(e.pointer);
          _removePointer(e.pointer);
        }
      },
      onPointerUp: (e) {
        _buttonActivePointers[effectiveId]?.remove(e.pointer);
        _removePointer(e.pointer);
      },
      onPointerCancel: (e) {
        _buttonActivePointers[effectiveId]?.remove(e.pointer);
        _removePointer(e.pointer);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 50),
        width: width,
        height: height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ),
          borderRadius: BorderRadius.circular(borderRadius),
          border: Border.all(
            color: borderColor,
            width: (isBlinkingPause && _pauseBlinkOn) ? 1.8 : 1.5,
          ),
          boxShadow: [
            if (isBlinkingPause && _pauseBlinkOn)
              BoxShadow(
                color: pauseRed.withValues(alpha: 0.65),
                blurRadius: 14,
                spreadRadius: 2,
              )
            else if (isPressed)
              BoxShadow(
                color: accent.withValues(alpha: 0.35),
                blurRadius: 12,
                spreadRadius: 1,
              )
            else
              const BoxShadow(
                color: Colors.black87,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: isCenterButton
              ? Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: width - 10,
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(
                          displayLabel,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: (height * 0.22).clamp(9.5, 13.5),
                            fontWeight: FontWeight.w800,
                            color: isBlinkingPause
                                ? (_pauseBlinkOn ? Colors.white : pauseRed)
                                : (isPressed
                                      ? Colors.white
                                      : const Color(0xFFE4E4EC)),
                            letterSpacing: (isBlinkingPause && _pauseBlinkOn)
                                ? 1.0
                                : 0.5,
                            height: 1.05,
                          ),
                        ),
                      ),
                    ),
                    if (displaySubLabel.isNotEmpty && height >= 44) ...[
                      SizedBox(height: height * 0.08),
                      Text(
                        displaySubLabel,
                        style: TextStyle(
                          fontSize: (height * 0.19).clamp(9.5, 12.0),
                          fontWeight: FontWeight.w700,
                          color: isBlinkingPause
                              ? (_pauseBlinkOn ? Colors.white : pauseRed)
                              : (isPressed ? accent : Colors.white38),
                          height: 1.05,
                        ),
                      ),
                    ],
                  ],
                )
              : FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (icon != null) ...[
                        Icon(
                          icon,
                          size: height * 0.34,
                          color: isPressed
                              ? Colors.white
                              : const Color(0xFFD4D4DC),
                        ),
                        const SizedBox(width: 4),
                      ],
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            displayLabel,
                            style: TextStyle(
                              fontSize: (height * 0.29).clamp(10.5, 19.0),
                              fontWeight: FontWeight.w800,
                              color: isPressed
                                  ? Colors.white
                                  : const Color(0xFFE4E4EC),
                              letterSpacing: 0.5,
                              height: 1.05,
                            ),
                          ),
                          if (displaySubLabel.isNotEmpty && height >= 44)
                            Text(
                              displaySubLabel,
                              style: TextStyle(
                                fontSize: (height * 0.16).clamp(8.0, 10.5),
                                fontWeight: FontWeight.w600,
                                color: isPressed ? accent : Colors.white38,
                                height: 1.05,
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
        ),
      ),
    );
  }

  // ===========================================================================
  // PANEL CENTRAL DE REFERENCIA VISUAL (COMO EN LA IMAGEN DE REFERENCIA)
  // ===========================================================================
  Widget _buildCenterConsoleHub(double width, double height) {
    final accent = _currentMap.accentColor;
    final btnSize = (width * 0.34).clamp(44.0, 64.0);
    final bottomLift = (height * 0.14).clamp(34.0, 56.0);

    return Padding(
      padding: EdgeInsets.only(bottom: bottomLift),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Indicador estilo mando consola (icono mas grande sin agrandar tarjeta ni texto)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF232329),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white10),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black54,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.sports_esports_rounded,
                  color: accent,
                  size: (btnSize * 0.74).clamp(30.0, 42.0),
                ),
                const SizedBox(height: 1),
                Text(
                  'JUGADOR $_selectedPlayer',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: accent,
                    letterSpacing: 0.8,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: height * 0.035),

          // Botones centrales independientes (PAUSE y START)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildHoldButton(
                buttonId: 'center_select',
                action: PadAction.select,
                label: 'PAUSE',
                subLabel: _currentMap.labelFor(PadAction.select),
                width: btnSize,
                height: btnSize,
                borderRadius: 15,
                isPauseStyle: true,
                onCustomTap: _togglePauseIndicator,
              ),
              _buildHoldButton(
                buttonId: 'center_start',
                action: PadAction.start,
                label: 'START',
                subLabel: _currentMap.labelFor(PadAction.start),
                width: btnSize,
                height: btnSize,
                borderRadius: 15,
              ),
            ],
          ),
          SizedBox(height: height * 0.028),

          // Boton rapido central para alternar D-PAD <-> JOYSTICK con animacion atractiva
          Listener(
            onPointerDown: (_) {
              _toggleLeftMode(
                _leftMode == LeftControlMode.dpad
                    ? LeftControlMode.joystick
                    : LeftControlMode.dpad,
              );
            },
            child: AnimatedScale(
              scale: _modePulse ? 1.10 : 1.0,
              duration: const Duration(milliseconds: 220),
              curve: Curves.elasticOut,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: _modePulse
                      ? accent.withValues(alpha: 0.28)
                      : const Color(0xFF28282F),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: _modePulse ? accent : accent.withValues(alpha: 0.35),
                    width: _modePulse ? 1.7 : 1.2,
                  ),
                  boxShadow: _modePulse
                      ? [
                          BoxShadow(
                            color: accent.withValues(alpha: 0.50),
                            blurRadius: 14,
                            spreadRadius: 1,
                          ),
                        ]
                      : null,
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AnimatedRotation(
                        turns: _modeIconTurns,
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutBack,
                        child: Icon(
                          Icons.swap_horiz_rounded,
                          color: _modePulse ? Colors.white : accent,
                          size: 16,
                        ),
                      ),
                      const SizedBox(width: 4),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          _leftMode == LeftControlMode.dpad
                              ? 'MODO: D-PAD'
                              : 'MODO: STICK',
                          key: ValueKey<LeftControlMode>(_leftMode),
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                            color: _modePulse ? Colors.white : Colors.white70,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          // Marca centrada inferior
          const Text(
            'EduProjects BO',
            maxLines: 1,
            softWrap: false,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.0,
              fontWeight: FontWeight.w600,
              color: Color(0xFF9E9E9E),
              letterSpacing: 0.4,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomAdBanner(double screenW, double screenH) {
    if (!_isBannerLoaded || _bannerAd == null) {
      return const SizedBox.shrink();
    }
    final adWidth = _bannerAd!.size.width.toDouble();
    final adHeight = _bannerAd!.size.height.toDouble();
    final maxAllowedWidth = screenW * 0.44;
    final maxAllowedHeight = screenH * 0.14;

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: math.max(adWidth, maxAllowedWidth),
        maxHeight: math.max(adHeight, maxAllowedHeight),
      ),
      child: SizedBox(
        width: adWidth,
        height: adHeight,
        child: AdWidget(ad: _bannerAd!),
      ),
    );
  }

  // ===========================================================================
  // LADO IZQUIERDO MODO 1: CRUCETA CIRCULAR GRANDE DE 8 DIRECCIONES (D-PAD)
  // ===========================================================================
  Widget _buildLargeCircularDPad(double diameter) {
    final upActive = _isActionActive(PadAction.up);
    final downActive = _isActionActive(PadAction.down);
    final leftActive = _isActionActive(PadAction.left);
    final rightActive = _isActionActive(PadAction.right);
    final accent = _currentMap.accentColor;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _leftZonePointerId = e.pointer;
        _handleDirectionalPointer(
          e.localPosition,
          diameter,
          e.pointer,
          isJoystick: false,
        );
      },
      onPointerMove: (e) {
        _handleDirectionalPointer(
          e.localPosition,
          diameter,
          e.pointer,
          isJoystick: false,
        );
      },
      onPointerUp: (e) {
        if (_leftZonePointerId == e.pointer) {
          _leftZonePointerId = null;
        }
        _removePointer(e.pointer);
      },
      onPointerCancel: (e) {
        if (_leftZonePointerId == e.pointer) {
          _leftZonePointerId = null;
        }
        _removePointer(e.pointer);
      },
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: CustomPaint(
          painter: _CircularDPadPainter(
            upActive: upActive,
            downActive: downActive,
            leftActive: leftActive,
            rightActive: rightActive,
            accentColor: accent,
          ),
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Flecha Arriba
              Positioned(
                top: diameter * 0.10,
                child: _buildDirectionLabel(
                  icon: Icons.keyboard_arrow_up_rounded,
                  keyHint: _currentMap.labelFor(PadAction.up),
                  active: upActive,
                  accent: accent,
                  size: diameter * 0.15,
                ),
              ),
              // Flecha Abajo
              Positioned(
                bottom: diameter * 0.10,
                child: _buildDirectionLabel(
                  icon: Icons.keyboard_arrow_down_rounded,
                  keyHint: _currentMap.labelFor(PadAction.down),
                  active: downActive,
                  accent: accent,
                  size: diameter * 0.15,
                ),
              ),
              // Flecha Izquierda
              Positioned(
                left: diameter * 0.10,
                child: _buildDirectionLabel(
                  icon: Icons.keyboard_arrow_left_rounded,
                  keyHint: _currentMap.labelFor(PadAction.left),
                  active: leftActive,
                  accent: accent,
                  size: diameter * 0.15,
                ),
              ),
              // Flecha Derecha
              Positioned(
                right: diameter * 0.10,
                child: _buildDirectionLabel(
                  icon: Icons.keyboard_arrow_right_rounded,
                  keyHint: _currentMap.labelFor(PadAction.right),
                  active: rightActive,
                  accent: accent,
                  size: diameter * 0.15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDirectionLabel({
    required IconData icon,
    required String keyHint,
    required bool active,
    required Color accent,
    required double size,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          size: size,
          color: active ? Colors.white : const Color(0xFFD4D4DC),
        ),
        Text(
          keyHint,
          style: TextStyle(
            fontSize: (size * 0.28).clamp(9.0, 12.0),
            fontWeight: FontWeight.w700,
            color: active ? accent : Colors.white38,
          ),
        ),
      ],
    );
  }

  // ===========================================================================
  // LADO IZQUIERDO MODO 2: JOYSTICK ANALOGICO GRANDE DE 8 VIAS
  // ===========================================================================
  Widget _buildLargeAnalogJoystick(double diameter) {
    final accent = _currentMap.accentColor;
    final upActive = _isActionActive(PadAction.up);
    final downActive = _isActionActive(PadAction.down);
    final leftActive = _isActionActive(PadAction.left);
    final rightActive = _isActionActive(PadAction.right);
    final anyActive = upActive || downActive || leftActive || rightActive;

    final maxKnobTravel = (diameter / 2.0) * 0.50;
    final knobDiameter = diameter * 0.46;
    final knobDx = _joystickNormalizedOffset.dx * maxKnobTravel;
    final knobDy = _joystickNormalizedOffset.dy * maxKnobTravel;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _leftZonePointerId = e.pointer;
        _handleDirectionalPointer(
          e.localPosition,
          diameter,
          e.pointer,
          isJoystick: true,
        );
      },
      onPointerMove: (e) {
        _handleDirectionalPointer(
          e.localPosition,
          diameter,
          e.pointer,
          isJoystick: true,
        );
      },
      onPointerUp: (e) {
        if (_leftZonePointerId == e.pointer) {
          _leftZonePointerId = null;
        }
        setState(() {
          _joystickNormalizedOffset = Offset.zero;
        });
        _removePointer(e.pointer);
      },
      onPointerCancel: (e) {
        if (_leftZonePointerId == e.pointer) {
          _leftZonePointerId = null;
        }
        setState(() {
          _joystickNormalizedOffset = Offset.zero;
        });
        _removePointer(e.pointer);
      },
      child: SizedBox(
        width: diameter,
        height: diameter,
        child: CustomPaint(
          painter: _JoystickBasePainter(
            accentColor: accent,
            isActive: anyActive,
          ),
          child: Center(
            child: Transform.translate(
              offset: Offset(knobDx, knobDy),
              child: Container(
                width: knobDiameter,
                height: knobDiameter,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    center: const Alignment(-0.25, -0.25),
                    radius: 0.85,
                    colors: anyActive
                        ? [
                            const Color(0xFF4A4A55),
                            const Color(0xFF282830),
                            const Color(0xFF19191E),
                          ]
                        : const [
                            Color(0xFF3E3E46),
                            Color(0xFF25252B),
                            Color(0xFF18181C),
                          ],
                  ),
                  border: Border.all(
                    color: anyActive ? accent : const Color(0xFF52525C),
                    width: anyActive ? 2.4 : 1.6,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.75),
                      blurRadius: 16,
                      offset: const Offset(0, 8),
                    ),
                    if (anyActive)
                      BoxShadow(
                        color: accent.withValues(alpha: 0.30),
                        blurRadius: 14,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Center(
                  child: Container(
                    width: knobDiameter * 0.68,
                    height: knobDiameter * 0.68,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [Color(0xFF1D1D22), Color(0xFF2F2F37)],
                      ),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.08),
                        width: 1.0,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // LADO DERECHO: ROMBO GRANDE CON LOS 4 BOTONES (Y ARRIBA, X IZQ, B DER, A ABAJO)
  // ===========================================================================
  Widget _buildLargeActionDiamond(double containerSize) {
    // Cada boton dentro del rombo tiene un tamaño grande responsivo (~80x80 o superior)
    final buttonSize = (containerSize * 0.34).clamp(74.0, 118.0);
    final centerOffset = containerSize * 0.27;

    return Listener(
      behavior: HitTestBehavior.opaque,
      onPointerDown: (e) {
        _handleDiamondPointer(e.localPosition, containerSize, e.pointer);
      },
      onPointerMove: (e) {
        _handleDiamondPointer(e.localPosition, containerSize, e.pointer);
      },
      onPointerUp: (e) {
        _diamondPointerActions.remove(e.pointer);
        _removePointer(e.pointer);
      },
      onPointerCancel: (e) {
        _diamondPointerActions.remove(e.pointer);
        _removePointer(e.pointer);
      },
      child: SizedBox(
        width: containerSize,
        height: containerSize,
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Base del rombo estilo imagen de referencia (rotada 45 grados)
            Transform.rotate(
              angle: math.pi / 4,
              child: Container(
                width: containerSize * 0.72,
                height: containerSize * 0.72,
                decoration: BoxDecoration(
                  color: const Color(0xFF1A1A1E),
                  borderRadius: BorderRadius.circular(containerSize * 0.11),
                  border: Border.all(
                    color: const Color(0xFF0E0E11),
                    width: 3.0,
                  ),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black87,
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
              ),
            ),

            // Boton Y (Arriba)
            Transform.translate(
              offset: Offset(0, -centerOffset),
              child: _buildDiamondCap(
                action: PadAction.y,
                title: 'Y',
                size: buttonSize,
              ),
            ),

            // Boton X (Izquierda)
            Transform.translate(
              offset: Offset(-centerOffset, 0),
              child: _buildDiamondCap(
                action: PadAction.x,
                title: 'X',
                size: buttonSize,
              ),
            ),

            // Boton B (Derecha)
            Transform.translate(
              offset: Offset(centerOffset, 0),
              child: _buildDiamondCap(
                action: PadAction.b,
                title: 'B',
                size: buttonSize,
              ),
            ),

            // Boton A (Abajo)
            Transform.translate(
              offset: Offset(0, centerOffset),
              child: _buildDiamondCap(
                action: PadAction.a,
                title: 'A',
                size: buttonSize,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDiamondCap({
    required PadAction action,
    required String title,
    required double size,
  }) {
    final isPressed = _isActionActive(action);
    final accent = _currentMap.accentColor;
    final keyHint = _currentMap.labelFor(action);

    return Transform.rotate(
      angle: math.pi / 4,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 45),
        width: size,
        height: size,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isPressed
                ? [
                    accent.withValues(alpha: 0.48),
                    accent.withValues(alpha: 0.24),
                  ]
                : const [Color(0xFF36363E), Color(0xFF28282E)],
          ),
          borderRadius: BorderRadius.circular(size * 0.22),
          border: Border.all(
            color: isPressed ? accent : const Color(0xFF474752),
            width: 1.8,
          ),
          boxShadow: isPressed
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.40),
                    blurRadius: 12,
                    spreadRadius: 1,
                  ),
                ]
              : const [
                  BoxShadow(
                    color: Colors.black54,
                    blurRadius: 6,
                    offset: Offset(2, 3),
                  ),
                ],
        ),
        child: Transform.rotate(
          angle: -math.pi / 4,
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: (size * 0.34).clamp(20.0, 32.0),
                      fontWeight: FontWeight.w800,
                      color: isPressed ? Colors.white : const Color(0xFFE6E6F0),
                      height: 1.05,
                    ),
                  ),
                  Text(
                    keyHint,
                    style: TextStyle(
                      fontSize: (size * 0.15).clamp(9.5, 13.0),
                      fontWeight: FontWeight.w700,
                      color: isPressed ? accent : Colors.white38,
                      height: 1.05,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// CUSTOM PAINTER: D-PAD CIRCULAR SEGMENTADO (ESTILO IMAGEN DE REFERENCIA)
// =============================================================================
class _CircularDPadPainter extends CustomPainter {
  final bool upActive;
  final bool downActive;
  final bool leftActive;
  final bool rightActive;
  final Color accentColor;

  const _CircularDPadPainter({
    required this.upActive,
    required this.downActive,
    required this.leftActive,
    required this.rightActive,
    required this.accentColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.31;

    // Sombra exterior y anillo base oscuro
    final basePaint = Paint()
      ..color = const Color(0xFF141417)
      ..style = PaintingStyle.fill;
    canvas.drawCircle(center, outerRadius, basePaint);

    final sectorRect = Rect.fromCircle(
      center: center,
      radius: outerRadius * 0.94,
    );

    void drawSector(double startAngleDeg, bool active) {
      final startRad = startAngleDeg * math.pi / 180.0;
      const sweepRad = 86.0 * math.pi / 180.0;

      final paint = Paint()
        ..shader = RadialGradient(
          colors: active
              ? [
                  accentColor.withValues(alpha: 0.50),
                  accentColor.withValues(alpha: 0.22),
                ]
              : const [Color(0xFF37373F), Color(0xFF28282E)],
        ).createShader(sectorRect)
        ..style = PaintingStyle.fill;

      canvas.drawArc(sectorRect, startRad, sweepRad, true, paint);

      final borderPaint = Paint()
        ..color = active ? accentColor : const Color(0xFF45454F)
        ..style = PaintingStyle.stroke
        ..strokeWidth = active ? 2.2 : 1.2;
      canvas.drawArc(sectorRect, startRad, sweepRad, true, borderPaint);
    }

    // 4 sectores como en la imagen: Derecha (-43..43), Abajo (47..133), Izquierda (137..223), Arriba (227..313)
    drawSector(-43.0, rightActive);
    drawSector(47.0, downActive);
    drawSector(137.0, leftActive);
    drawSector(227.0, upActive);

    // Lineas diagonales de separacion oscuras (estilo biselado de la imagen)
    final dividerPaint = Paint()
      ..color = const Color(0xFF151519)
      ..strokeWidth = size.width * 0.022
      ..strokeCap = StrokeCap.round;

    for (final angleDeg in [-45.0, 45.0, 135.0, 225.0]) {
      final rad = angleDeg * math.pi / 180.0;
      final p1 = Offset(
        center.dx + math.cos(rad) * innerRadius * 0.9,
        center.dy + math.sin(rad) * innerRadius * 0.9,
      );
      final p2 = Offset(
        center.dx + math.cos(rad) * outerRadius * 0.95,
        center.dy + math.sin(rad) * outerRadius * 0.95,
      );
      canvas.drawLine(p1, p2, dividerPaint);
    }

    // Circulo central concavo oscuro
    final centerCirclePaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFF1C1C21), Color(0xFF2B2B33)],
      ).createShader(Rect.fromCircle(center: center, radius: innerRadius));
    canvas.drawCircle(center, innerRadius, centerCirclePaint);

    final centerRingPaint = Paint()
      ..color = const Color(0xFF121215)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.0;
    canvas.drawCircle(center, innerRadius, centerRingPaint);
  }

  @override
  bool shouldRepaint(covariant _CircularDPadPainter oldDelegate) {
    return oldDelegate.upActive != upActive ||
        oldDelegate.downActive != downActive ||
        oldDelegate.leftActive != leftActive ||
        oldDelegate.rightActive != rightActive ||
        oldDelegate.accentColor != accentColor;
  }
}

// =============================================================================
// CUSTOM PAINTER: BASE DEL JOYSTICK CON ANILLO Y MARCAS AXIALES (ESTILO IMAGEN)
// =============================================================================
class _JoystickBasePainter extends CustomPainter {
  final Color accentColor;
  final bool isActive;

  const _JoystickBasePainter({
    required this.accentColor,
    required this.isActive,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width * 0.46;
    final innerWellRadius = size.width * 0.34;

    // Anillo guia exterior fino con marcas axiales (arriba, abajo, izquierda, derecha)
    final guideRingPaint = Paint()
      ..color = isActive
          ? accentColor.withValues(alpha: 0.45)
          : Colors.white.withValues(alpha: 0.14)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    canvas.drawCircle(center, outerRadius, guideRingPaint);

    final tickLen = size.width * 0.045;
    for (final angle in [0.0, math.pi / 2, math.pi, 3 * math.pi / 2]) {
      final start = Offset(
        center.dx + math.cos(angle) * (outerRadius - tickLen * 0.5),
        center.dy + math.sin(angle) * (outerRadius - tickLen * 0.5),
      );
      final end = Offset(
        center.dx + math.cos(angle) * (outerRadius + tickLen * 0.5),
        center.dy + math.sin(angle) * (outerRadius + tickLen * 0.5),
      );
      canvas.drawLine(start, end, guideRingPaint);
    }

    // Cavidad oscura central donde se mueve el stick
    final wellPaint = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFF0E0E11),
          const Color(0xFF1B1B20),
          const Color(0xFF282830),
        ],
        stops: const [0.0, 0.72, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: innerWellRadius));
    canvas.drawCircle(center, innerWellRadius, wellPaint);

    final wellBorderPaint = Paint()
      ..color = isActive
          ? accentColor.withValues(alpha: 0.55)
          : const Color(0xFF383842)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.0;
    canvas.drawCircle(center, innerWellRadius, wellBorderPaint);
  }

  @override
  bool shouldRepaint(covariant _JoystickBasePainter oldDelegate) {
    return oldDelegate.isActive != isActive ||
        oldDelegate.accentColor != accentColor;
  }
}

// =============================================================================
// CUSTOM PAINTER: ONDA EXPANSIVA DE COLOR AL SELECCIONAR JUGADOR (P1..P6)
// =============================================================================
class _PlayerShockwavePainter extends CustomPainter {
  final double progress;
  final Color color;

  const _PlayerShockwavePainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.5, size.height * 0.5);
    final maxRadius = math.sqrt(
      size.width * size.width + size.height * size.height,
    );
    final eased = Curves.easeOutCubic.transform(progress);
    final radius = maxRadius * 0.65 * eased;
    final fade = (1.0 - progress).clamp(0.0, 1.0);

    // Anillo principal luminoso expansivo
    final ringPaint = Paint()
      ..color = color.withValues(alpha: 0.65 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = (18.0 * fade).clamp(2.0, 18.0)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);
    canvas.drawCircle(center, radius, ringPaint);

    // Segundo anillo interior mas fino para efecto de explosion limpia
    final innerRadius = radius * 0.72;
    if (innerRadius > 8) {
      final innerPaint = Paint()
        ..color = Colors.white.withValues(alpha: 0.45 * fade)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (4.0 * fade).clamp(1.0, 4.0);
      canvas.drawCircle(center, innerRadius, innerPaint);
    }

    // Resplandor perimetral del borde de pantalla en el color del jugador
    final borderPaint = Paint()
      ..color = color.withValues(alpha: 0.55 * fade)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0 * fade
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
    canvas.drawRect(Offset.zero & size, borderPaint);
  }

  @override
  bool shouldRepaint(covariant _PlayerShockwavePainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
