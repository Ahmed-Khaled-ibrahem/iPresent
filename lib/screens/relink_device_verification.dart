import 'package:flutter/material.dart';

class RelinkDeviceVerificationScreen extends StatefulWidget {
  const RelinkDeviceVerificationScreen({super.key});

  @override
  State<RelinkDeviceVerificationScreen> createState() =>
      _RelinkDeviceVerificationScreenState();
}

class _RelinkDeviceVerificationScreenState
    extends State<RelinkDeviceVerificationScreen> {
  // OTP controllers (4 digits)
  final List<TextEditingController> _controllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  // Focus nodes to auto-move between boxes
  final List<FocusNode> _focusNodes = List.generate(4, (_) => FocusNode());

  @override
  void dispose() {
    // Dispose controllers and focus nodes
    for (final c in _controllers) {
      c.dispose();
    }
    for (final f in _focusNodes) {
      f.dispose();
    }
    super.dispose();
  }

  String get _otp => _controllers.map((c) => c.text).join();

  bool get _isOtpComplete =>
      _controllers.every((c) => c.text.trim().isNotEmpty);

  void _onOtpChanged(String value, int index) {
    // Move to next box when user enters a digit
    if (value.length == 1 && index < _focusNodes.length - 1) {
      _focusNodes[index + 1].requestFocus();
    }

    // If user clears, move back
    if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    setState(() {});
  }

  void _onVerify() {
    // Example: print OTP for now
    final code = _otp;
    debugPrint("OTP: $code");

    // TODO: connect verification API / Firebase here
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text("Verifying code: $code")));
  }

  void _onResend() {
    // TODO: resend OTP logic here
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("OTP resent")));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        // Background gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5B5BD6), Color(0xFF3F3FBF)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            // Controls the whole content top position
            padding: const EdgeInsets.only(top: 60),
            child: Column(
              children: [
                // Top logo circle
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  alignment: Alignment.center,
                  child: ClipOval(
                    child: Image.asset(
                      'lib/assests/logo.png',
                      width: 80,
                      height: 80,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                // App name
                const Text(
                  "iPresent",
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),

                const SizedBox(height: 4),

                // University subtitle
                const Text(
                  "Princess Nourah University",
                  style: TextStyle(fontSize: 13, color: Colors.white70),
                ),

                const SizedBox(height: 26),

                // White card container
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 18,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.10),
                          blurRadius: 18,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Top row with back arrow + title
                        Row(
                          children: [
                            InkWell(
                              borderRadius: BorderRadius.circular(20),
                              onTap: () => Navigator.pop(context),
                              child: const Padding(
                                padding: EdgeInsets.all(6),
                                child: Icon(
                                  Icons.arrow_back_ios_new_rounded,
                                  size: 18,
                                  color: Colors.black87,
                                ),
                              ),
                            ),
                            const Spacer(),
                            const Text(
                              "Verify Email",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            const Spacer(),
                            // Dummy spacer to balance the row
                            const SizedBox(width: 28),
                          ],
                        ),

                        const SizedBox(height: 14),

                        // Message
                        const Text(
                          "We have sent a verification code to",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: Colors.black54,
                          ),
                        ),

                        const SizedBox(height: 6),

                        const Text(
                          "44******67@pnu.edu.sa",
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2F73FF),
                          ),
                        ),

                        const SizedBox(height: 18),

                        // OTP boxes
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: List.generate(4, (i) {
                            return Padding(
                              padding: EdgeInsets.only(right: i == 3 ? 0 : 12),
                              child: SizedBox(
                                width: 52,
                                height: 52,
                                child: TextField(
                                  controller: _controllers[i],
                                  focusNode: _focusNodes[i],
                                  keyboardType: TextInputType.number,
                                  textAlign: TextAlign.center,
                                  maxLength: 1,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  decoration: InputDecoration(
                                    counterText: "",
                                    filled: true,
                                    fillColor: const Color(0xFFF2F2F2),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide.none,
                                    ),
                                  ),
                                  onChanged: (v) => _onOtpChanged(v, i),
                                ),
                              ),
                            );
                          }),
                        ),

                        const SizedBox(height: 18),

                        // Gradient button
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(24),
                              gradient: const LinearGradient(
                                begin: Alignment.centerLeft,
                                end: Alignment.centerRight,
                                colors: [Color(0xFF2F73FF), Color(0xFF4CCBFF)],
                              ),
                            ),
                            child: ElevatedButton(
                              onPressed: _isOtpComplete ? _onVerify : null,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.transparent,
                                shadowColor: Colors.transparent,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(24),
                                ),
                              ),
                              child: const Text(
                                "Verify & Continue",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // Resend OTP
                        InkWell(
                          onTap: _onResend,
                          child: Text(
                            "Resend OTP",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.black.withValues(alpha: 0.35),
                              fontWeight: FontWeight.w600,
                            ),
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
      ),
    );
  }
}
