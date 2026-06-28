import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  Future<void> _register() async {
    String phone = _phoneController.text.trim();
    String password = _passwordController.text.trim();

    if (phone.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ဖုန်းနံပါတ်နှင့် Password အပြည့်အစုံဖြည့်ပါ'),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      // ဖုန်းနံပါတ် ရှိပြီးသားလား အရင်စစ်မယ်
      var userDoc = await FirebaseFirestore.instance
          .collection('users')
          .doc(phone)
          .get();

      if (userDoc.exists) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('ဒီဖုန်းနံပါတ်နဲ့ အကောင့်ရှိပြီးသားဖြစ်နေပါတယ်'),
          ),
        );
      } else {
        // အကောင့်မရှိသေးရင် Firestore ထဲ အကောင့်အသစ်ဆောက်မယ်
        await FirebaseFirestore.instance.collection('users').doc(phone).set({
          'phone': phone,
          'password':
              password, // လက်တွေ့လုပ်ငန်းခွင်မှာတော့ hash လုပ်သိမ်းသင့်ပါတယ်
          'createdAt': Timestamp.now(),
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('အကောင့်ဖွင့်ခြင်း အောင်မြင်ပါသည်၊ Login ဝင်ပါဗျာ'),
          ),
        );
        Navigator.pop(context); // Login screen ကို ပြန်သွားမယ်
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: $e')));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('အကောင့်အသစ်ဖွင့်ရန်')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: _phoneController,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'ဖုန်းနံပါတ်',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            _isLoading
                ? const CircularProgressIndicator()
                : ElevatedButton(
                    onPressed: _register,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size.fromHeight(50),
                    ),
                    child: const Text('Register လုပ်မည်'),
                  ),
          ],
        ),
      ),
    );
  }
}
