import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'relink_device.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  bool rememberMe = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF5864D8),
              Color(0xFF4C4FB2),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [

              const SizedBox(height: 20),

              /// Logo
              Container(
                padding: const EdgeInsets.all(25),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                ),
                child: Image.asset(
                  'lib/assests/logo.png',
                  width: 70,
                  height: 70,
                ),
              ),

              const SizedBox(height: 20),

              const Text(
                "iPresent",
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),

              const SizedBox(height: 6),

              const Text(
                "Princess Nourah University",
                style: TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 40),

              /// White Card
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                      horizontal: 24, vertical: 30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(35),
                    ),
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        const Text(
                          "Sign In",
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 25),

                        const Text("ID"),
                        const SizedBox(height: 8),
                        _buildInput("Enter your ID"),

                        const SizedBox(height: 18),

                        const Text("Email"),
                        const SizedBox(height: 8),
                        _buildInput("Enter your Email"),

                        const SizedBox(height: 18),

                        const Text("Password"),
                        const SizedBox(height: 8),
                        _buildInput("Enter your password",
                            obscure: true),

                        const SizedBox(height: 15),

                        /// Remember Me
                        Row(
                          children: [
                            Checkbox(
                              value: rememberMe,
                              onChanged: (value) {
                                setState(() {
                                  rememberMe =
                                      value ?? false;
                                });
                              },
                            ),
                            const Text(
                              "Remember me",
                              style: TextStyle(
                                  color: Colors.grey),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),

                        /// Sign In Button
                        GestureDetector(
                          onTap: () {
                            Navigator.pushReplacement(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    const HomeScreen(),
                              ),
                            );
                          },
                          child: Container(
                            width: double.infinity,
                            height: 50,
                            decoration: BoxDecoration(
                              borderRadius:
                                  BorderRadius.circular(30),
                              gradient:
                                  const LinearGradient(
                                colors: [
                                  Color(0xFF3A7BFF),
                                  Color(0xFF56C6FF),
                                ],
                              ),
                            ),
                            child: const Center(
                              child: Text(
                                "Sign in",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight:
                                      FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 20),

                        Center(
                          child: Column(
                            children: [

                              GestureDetector(
                                onTap: () {},
                                child: const Text(
                                  "Forgot password?",
                                  style: TextStyle(
                                    color: Colors.blue,
                                  ),
                                ),
                              ),

                              const SizedBox(height: 8),

                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const RelinkDeviceScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Relink device",
                                  style: TextStyle(
                                    color: Colors.blue,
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
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInput(String hint,
      {bool obscure = false}) {
    return TextField(
      obscureText: obscure,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: const Color(0xFFF2F2F2),
        contentPadding:
            const EdgeInsets.symmetric(
                horizontal: 16, vertical: 14),
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}