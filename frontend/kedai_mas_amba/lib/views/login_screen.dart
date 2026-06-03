import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import '../services/auth_services.dart';
import '../widgets/button.dart';
import 'register_screen.dart';
import 'admin/admin_dashboard.dart';
import 'user/user_home.dart';

class LoginScreen extends StatefulWidget {
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  bool obscurePassword = true;

  void handleLogin() async {
    if (usernameController.text.isEmpty || passwordController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Username & Password kudu di isi");
      return;
    }

    setState(() => isLoading = true);

    final result = await AuthService.login(
      usernameController.text.trim(),
      passwordController.text,
    );

    setState(() => isLoading = false);

    if (result['status'] == 200) {
      final role = result['data']['user']['role'];

      // navigasi berdasarkan role
      if (role == 'admin') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => AdminDashboard()),
        );
      } else {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => UserHome()),
        );
      }
    } else {
      Fluttertoast.showToast(msg: result['message'] ?? 'Login gagal');
    }
  }

    @override
    Widget build(BuildContext context) {
      return Scaffold(
        body: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: 30),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                //logo icon
                Container(
                  width: double.infinity,
                  height: 240,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    color: Colors.black,
                  ),
                  child: Center(
                    child: Icon(Icons.store, size: 80, color: Colors.white),
                  ),
                ),
                SizedBox(height: 20),

                //judul
                Text(
                  "Kedai Mas Amba",
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.bold,
                    fontSize: 24,
                  ),
                ),
                SizedBox(height: 3),
                Text(
                  "Login untuk melanjutkan",
                  style: GoogleFonts.inter(color: Colors.grey.shade600),
                ),
                SizedBox(height: 110),

                //username
                TextField(
                  controller: usernameController,
                  decoration: InputDecoration(
                    labelText: "Username",
                    prefixIcon: Icon(Icons.person),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                SizedBox(height: 15),

                //password
                TextField(
                  controller: passwordController,
                  obscureText: obscurePassword,
                  decoration: InputDecoration(
                    labelText: "Password",
                    prefixIcon: Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        obscurePassword
                            ? Icons.visibility_off
                            : Icons.visibility,
                      ),
                      onPressed: () {
                        setState(() => obscurePassword = !obscurePassword);
                      },
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                ),
                SizedBox(height: 25),

                //button login
                isLoading
                    ? CircularProgressIndicator()
                    : CustomButton(buttonText: "Login", onPressed: handleLogin),
                SizedBox(height: 15),

                //link ke register
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text("Belum ada akun? ", style: GoogleFonts.inter()),
                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RegisterScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "Register",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  Widget build(BuildContext context) {
    return const Placeholder();
  }
