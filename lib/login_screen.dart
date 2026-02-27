import 'package:flutter/material.dart';
// import 'api_service.dart'; // <--- Uncomment this when you create the api_service.dart file
import 'subscription_page.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> with SingleTickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  
  // final ApiService _api = ApiService(); // <--- Uncomment for API integration

  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _scaleAnimation = CurvedAnimation(parent: _controller, curve: Curves.elasticOut);
    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    _idController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // --- STRONG VALIDATION LOGIC ---
  String? _validateID(String? value) {
    if (value == null || value.trim().isEmpty) return "User ID is required";
    if (value.trim().length < 3) return "ID must be at least 3 characters";
    return null;
  }

  String? _validatePassword(String? value) {
    if (value == null || value.isEmpty) return "Password is required";
    if (value.length < 6) return "Password must be at least 6 characters";
    return null;
  }

  // --- HYBRID LOGIN HANDLER ---
  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      final String userId = _idController.text.trim();
      final String password = _passwordController.text;

      try {
        // 1. TEMPORARY STATIC CHECK (SUJEET)
        if (userId == "sujeet@gmail.com" && password == "@Kaori#1168") {
          await Future.delayed(const Duration(seconds: 2)); // Simulate network
          _proceedToApp();
        } 
        
        /* // 2. REAL API INTEGRATION (Future)
        // Switch to this block when your API is live:
        
        final response = await _api.loginUser(userId, password);
        if (response.statusCode == 200) {
           // Save your token here (e.g., SharedPreferences)
           _proceedToApp();
        } else {
           throw "Invalid Credentials from Server";
        }
        */
        
        else {
          throw "Access Denied: Invalid ID or Password";
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(e.toString()), 
              backgroundColor: Colors.orangeAccent,
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          );
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _proceedToApp() {
    Navigator.pushReplacement(
      context,
      PageRouteBuilder(
        pageBuilder: (context, anim, second) => const SubscriptionPage(),
        transitionsBuilder: (context, anim, second, child) => 
            FadeTransition(opacity: anim, child: child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F4FF),
      body: Stack(
        children: [
          // Background Decorative Blobs
          Positioned(
            top: -100,
            right: -50,
            child: _buildBlob(600, const Color(0xFFFFE0B2).withOpacity(0.5)),
          ),
          Positioned(
            bottom: -150,
            left: -100,
            child: _buildBlob(500, const Color(0xFFC5CAE9).withOpacity(0.5)),
          ),
          
          SafeArea(
            child: Center(
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 30),
                  child: Column(
                    children: [
                      // Brand Logo Area
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(color: Colors.blue.withOpacity(0.1), blurRadius: 20, spreadRadius: 5)
                          ],
                        ),
                        child: const Icon(Icons.qr_code_scanner_rounded, size: 60, color: Color(0xFF448AFF)),
                      ),
                      const SizedBox(height: 25),
                      const Text(
                        "SmartScan",
                        style: TextStyle(fontSize: 32, fontWeight: FontWeight.w900, color: Color(0xFF1A237E)),
                      ),
                      const Text("AI Bill Extractor", style: TextStyle(color: Colors.blueGrey, fontWeight: FontWeight.w500)),
                      const SizedBox(height: 50),
                      
                      // Login Card
                      Container(
                        padding: const EdgeInsets.all(30),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(35),
                          boxShadow: [
                            BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 30, offset: const Offset(0, 15))
                          ],
                        ),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              _buildModernInput(
                                controller: _idController,
                                hint: "User ID",
                                icon: Icons.alternate_email_rounded,
                                color: const Color(0xFF448AFF),
                                validator: _validateID,
                              ),
                              const SizedBox(height: 20),
                              _buildModernInput(
                                controller: _passwordController,
                                hint: "Password",
                                icon: Icons.lock_open_rounded,
                                color: const Color(0xFF7C4DFF),
                                isPass: true,
                                validator: _validatePassword,
                              ),
                              const SizedBox(height: 40),
                              _buildAnimatedButton(),
                            ],
                          ),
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
    );
  }

  Widget _buildBlob(double size, Color color) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }

  Widget _buildModernInput({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    required Color color,
    required String? Function(String?) validator,
    bool isPass = false,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPass,
      validator: validator,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: color),
        hintText: hint,
        filled: true,
        fillColor: color.withOpacity(0.05),
        contentPadding: const EdgeInsets.symmetric(vertical: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: color, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1),
        ),
      ),
    );
  }

  Widget _buildAnimatedButton() {
    return GestureDetector(
      onTap: _isLoading ? null : _handleLogin,
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(20),
          gradient: const LinearGradient(
            colors: [Color(0xFF448AFF), Color(0xFF00E5FF)],
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
          ),
          boxShadow: [
            BoxShadow(color: const Color(0xFF448AFF).withOpacity(0.3), blurRadius: 15, offset: const Offset(0, 10))
          ],
        ),
        child: Center(
          child: _isLoading
              ? const SizedBox(
                  height: 25, 
                  width: 25, 
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 3)
                )
              : const Text(
                  "LOGIN NOW",
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16, letterSpacing: 1.5),
                ),
        ),
      ),
    );
  }
}