import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'client.dart'; // <-- 1. Added
import 'models/app_models.dart';
import 'pages/main_shell.dart';
import 'pages/profile_login_page.dart';

void main() async { // <-- 2. Made async
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient(); // <-- 3. Initialize Serverpod client
  runApp(const ShopSaathiApp());
}

class ShopSaathiApp extends StatefulWidget {
  const ShopSaathiApp({super.key});

  @override
  State<ShopSaathiApp> createState() => _ShopSaathiAppState();
}

class _ShopSaathiAppState extends State<ShopSaathiApp> {
  ShopProfile? _profile;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('shop_profile');
    if (raw != null) {
      _profile = ShopProfile.decode(raw);
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ShopSaathi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F766E),
          primary: const Color(0xFF0F766E),
          secondary: const Color(0xFFF59E0B),
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Color(0xFF0F766E),
          foregroundColor: Colors.white,
        ),
        cardTheme: CardThemeData(
          elevation: 0,
          color: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
            side: const BorderSide(color: Color(0xFFE2E8F0)),
          ),
        ),
      ),
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _profile == null
              ? ProfileLoginPage(onProfileSaved: (p) => setState(() => _profile = p))
              : MainShell(
                  profile: _profile!,
                  onProfileUpdated: (p) => setState(() => _profile = p),
                ),
    );
  }
}