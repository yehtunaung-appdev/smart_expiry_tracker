import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart'; // 👈 Login Screen ကို ချိတ်ဆက်ဖို့အတွက် Import လုပ်လိုက်တာပါ

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Smart Expiry Tracker',
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      // ========================================================
      // ⚠️ အက်ပ်စပွင့်ပွင့်ချင်းမှာ အရင်ဆုံး Login ဝင်ခိုင်းဖို့ ပြောင်းလဲလိုက်တဲ့နေရာ
      // ========================================================
      home: const LoginScreen(),
    );
  }
}
