import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:receive_sharing_intent/receive_sharing_intent.dart';
import 'services/recipe_repository.dart';
import 'screens/home_screen.dart';

final repository = RecipeRepository();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // ステータスバーをシースルーに
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  await repository.init();

  runApp(const CookCollectApp());
}

class CookCollectApp extends StatefulWidget {
  const CookCollectApp({super.key});

  @override
  State<CookCollectApp> createState() => _CookCollectAppState();
}

class _CookCollectAppState extends State<CookCollectApp> {
  // 他アプリからの共有URLを保持
  String? _sharedUrl;

  @override
  void initState() {
    super.initState();
    _initSharingIntent();
  }

  void _initSharingIntent() {
    // アプリが起動していない状態で共有された場合
    ReceiveSharingIntent.instance.getInitialMedia().then((values) {
      final url = _extractUrlFromShared(values);
      if (url != null && mounted) {
        setState(() => _sharedUrl = url);
      }
    });

    // アプリが起動中に共有された場合
    ReceiveSharingIntent.instance.getMediaStream().listen((values) {
      final url = _extractUrlFromShared(values);
      if (url != null && mounted) {
        setState(() => _sharedUrl = url);
      }
    });
  }

  String? _extractUrlFromShared(List<SharedMediaFile> values) {
    for (final file in values) {
      final text = file.path;
      if (text.startsWith('http://') || text.startsWith('https://')) {
        return text;
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cook Collect',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE8572A), // 料理らしいオレンジ系
          brightness: Brightness.light,
        ),
        appBarTheme: const AppBarTheme(
          centerTitle: false,
          elevation: 0,
          scrolledUnderElevation: 1,
        ),
        cardTheme: CardTheme(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFEEEEEE)),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          filled: true,
          fillColor: const Color(0xFFF5F5F5),
        ),
      ),
      home: HomeScreen(
        initialSharedUrl: _sharedUrl,
        onSharedUrlConsumed: () => setState(() => _sharedUrl = null),
      ),
    );
  }
}
