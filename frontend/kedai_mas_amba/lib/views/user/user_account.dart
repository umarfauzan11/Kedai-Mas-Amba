import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:kedai_mas_amba/providers/theme_provider.dart';
import 'package:kedai_mas_amba/views/login_screen.dart';

class UserAccount extends StatefulWidget {
  const UserAccount({super.key});

  @override
  State<UserAccount> createState() => _UserAccountState();
}

class _UserAccountState extends State<UserAccount> {
  String? username;
  String? email;
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      username = prefs.getString('username') ?? 'User';
      email = prefs.getString('email') ?? 'user@example.com';
      isLoading = false;
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Akun Saya",
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Center(
                      child: Column(
                        children: [
                          Padding(padding: const EdgeInsets.all(10)),
                          CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.blue,
                            child: Text(
                              username![0].toUpperCase(),
                              style: const TextStyle(
                                fontSize: 40,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            username!,
                            style: GoogleFonts.inter(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            email!,
                            style: GoogleFonts.inter(
                              fontSize: 14,
                              color: Colors.grey,
                            ),
                          ),
                          Padding(padding: const EdgeInsets.all(10)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),

                  Text(
                    "Tema",
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Card(
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.light_mode),
                          title: Text("Light Mode", style: GoogleFonts.inter()),
                          trailing: Consumer<ThemeProvider>(
                            builder: (context, ThemeProvider, _) {
                              return Radio<ThemeModeOption>(
                                value: ThemeModeOption.light,
                                onChanged: (value) {
                                  if (value != null) {
                                    ThemeProvider.setThemeMode(value);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(Icons.dark_mode),
                          title: Text("Dark Mode", style: GoogleFonts.inter()),
                          trailing: Consumer<ThemeProvider>(
                            builder: (context, ThemeProvider, _) {
                              return Radio<ThemeModeOption>(
                                value: ThemeModeOption.dark,
                                onChanged: (value) {
                                  if (value != null) {
                                    ThemeProvider.setThemeMode(value);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                        ListTile(
                          leading: const Icon(Icons.brightness_auto),
                          title: Text(
                            "System Default",
                            style: GoogleFonts.inter(),
                          ),
                          trailing: Consumer<ThemeProvider>(
                            builder: (context, ThemeProvider, _) {
                              return Radio<ThemeModeOption>(
                                value: ThemeModeOption.system,
                                onChanged: (value) {
                                  if (value != null) {
                                    ThemeProvider.setThemeMode(value);
                                  }
                                },
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 60,
                    child: ElevatedButton(
                      onPressed: _logout,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(
                        "Logout",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
