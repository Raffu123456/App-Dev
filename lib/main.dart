import 'package:flutter/material.dart';
import 'package:ralphapp/LoginForm1.dart';
import 'home_page.dart';
import 'SignUpForm.dart';

void main() {
  runApp(const MyApp());
}

Color const_gradientStart = Color(0xFFEDE8FF); // light purple
Color const_gradientEnd   = Color(0xFFDFF0FF); // light blue
Color const_primary       = Color(0xFF7C77FF); // soft purple
Color const_secondary     = Color(0xFF6AA6FF); // soft blue;

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'TaskTeka',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const_primary),
        fontFamily: 'Roboto',
      ),
      home: const LoginPage(),
    );
  }
}

/// ----- BG + LOGO -----
class SoftGradient extends StatelessWidget {
  final Widget child;
  const SoftGradient({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft, end: Alignment.bottomRight,
          colors: [const_gradientStart, const_gradientEnd],
        ),
      ),
      child: child,
    );
  }
}

class AppLogo extends StatelessWidget {
  const AppLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          height: 64, width: 64,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              colors: [Color(0xFFB8B4FF), Color(0xFFAED2FF)],
              begin: Alignment.topLeft, end: Alignment.bottomRight,
            ),
            boxShadow: [BoxShadow(blurRadius: 10, color: Colors.black26)],
          ),
          child: const Icon(Icons.notifications_none, color: Colors.white, size: 32),
        ),
        const SizedBox(height: 10),
        const Text("TaskTeka",
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const Text("Classroom Task & Reminder",
            style: TextStyle(fontSize: 13, color: Colors.black54)),
      ],
    );
  }
}

/// ----- LOGIN PAGE -----
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final email = TextEditingController();
    final pass = TextEditingController();

    return SoftGradient(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              color: Colors.white.withOpacity(.85),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const AppLogo(),
                    const SizedBox(height: 20),
                    TextField(
                      controller: email,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(labelText: 'Email'),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: pass,
                      obscureText: true,
                      decoration: const InputDecoration(labelText: 'Password'),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const_secondary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: () {
                          if (email.text.isNotEmpty && pass.text.isNotEmpty) {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(builder: (_) => const HomePage()),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Please enter email and password'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: const Text("Log In"),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text("Don’t have an account? "),
                        GestureDetector(
                          onTap: () => Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const LoginPage()),
                          ),
                          child: Text("Sign up",
                              style: TextStyle(
                                  color: const_primary, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
