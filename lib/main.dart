import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'services/database_service.dart';
import 'providers/cart_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/search_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  bool firebaseInitialized = false;
  try {
    // Cấu hình Firebase thủ công cho Android để không phụ thuộc vào file google-services.json
    if (kIsWeb) {
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDSLn-bGqcQt9ItK8BOlRrYy_sAtxTr330",
          authDomain: "banhoa-3f7cc.firebaseapp.com",
          projectId: "banhoa-3f7cc",
          storageBucket: "banhoa-3f7cc.firebasestorage.app",
          messagingSenderId: "820951057976",
          appId: "1:820951057976:web:8f4c45bb2c59c5f93788cd",
          measurementId: "G-863TBBD73G"
        )
      );
    } else {
      // Ép cấu hình Android bằng tay để fix lỗi [core/no-app]
      await Firebase.initializeApp(
        options: const FirebaseOptions(
          apiKey: "AIzaSyDSLn-bGqcQt9ItK8BOlRrYy_sAtxTr330",
          appId: "1:820951057976:android:83f9828456f91f1a3788cd", // App ID Android của bạn
          messagingSenderId: "820951057976",
          projectId: "banhoa-3f7cc",
          storageBucket: "banhoa-3f7cc.firebasestorage.app",
        ),
      );
    }
    firebaseInitialized = true;
    debugPrint('Firebase initialized successfully');
  } catch (e) {
    debugPrint('Firebase initialization failed: $e');
    // Nếu vẫn lỗi, chuyển sang dùng Mock data để app không bị đỏ màn hình
    DatabaseService.useFirebase = false;
  }
  
  runApp(FlowerApp(isFirebaseEnabled: firebaseInitialized));
}

class FlowerApp extends StatelessWidget {
  final bool isFirebaseEnabled;
  const FlowerApp({super.key, required this.isFirebaseEnabled});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => CartProvider()),
        ChangeNotifierProvider(create: (_) => ThemeProvider()..loadTheme()),
        ChangeNotifierProvider(create: (_) => SearchProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, theme, child) {
          return MaterialApp(
            title: 'Cửa hàng hoa',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.pinkAccent,
                brightness: Brightness.light,
              ),
            ),
            darkTheme: ThemeData(
              useMaterial3: true,
              colorScheme: ColorScheme.fromSeed(
                seedColor: Colors.pinkAccent,
                brightness: Brightness.dark,
              ),
            ),
            themeMode: theme.themeMode,
            home: const HomeScreen(),
          );
        },
      ),
    );
  }
}
