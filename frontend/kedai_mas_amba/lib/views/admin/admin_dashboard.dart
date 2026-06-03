import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kedai_mas_amba/helpers/page_transition.dart';
// import 'package:fluttertoast/fluttertoast.dart';
// import 'package:http/http.dart' as http;
import '../../services/auth_services.dart';
import '../login_screen.dart';
import 'admin_category.dart';
import 'admin_product.dart';
import 'admin_transaction.dart';

class AdminDashboard extends StatefulWidget {
  @override
  _AdminDashboardState createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  String username = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  void loadProfile() async {
    final result = await AuthService.getProfile();
    if (result['status'] == 200) {
      setState(() {
        username = result['data']['username'] ?? 'Admin';
      });
    }
  }

  void handleLogout() async {
    await AuthService.logout();
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Dashboard",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        centerTitle: true,
        actions: [
          IconButton(onPressed: showLogoutDialog, icon: Icon(Icons.logout)),
          SizedBox(width: 8),
        ],
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Selamat Datang, ",
              style: GoogleFonts.inter(
                fontSize: 20,
                color: Colors.grey.shade600,
              ),
            ),
            Text(
              "$username",
              style: GoogleFonts.inter(
                fontSize: 28,
                color: Colors.grey.shade800,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 20),
            _buildMenuCard(
              context,
              icon: Icons.category,
              title: "Kategori",
              subtitle: "Kelola kategori produk",
              onTap: () {
                Navigator.push(context, SlideRightRoute(page: AdminCategory()));
              },
            ),
            SizedBox(height: 12),
            _buildMenuCard(
              context,
              icon: Icons.inventory,
              title: "Produk",
              subtitle: "Kelola produk kedai",
              onTap: () {
                Navigator.push(context, SlideRightRoute(page: AdminProduct()));
              },
            ),
            SizedBox(height: 12),
            _buildMenuCard(
              context,
              icon: Icons.receipt_long,
              title: "Transaksi",
              subtitle: "Lihat riwayat transaksi",
              onTap: () {
                Navigator.push(
                  context,
                  SlideRightRoute(page: AdminTransaction()),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  void showLogoutDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Logout?"),
        content: Text("Admin mau keluar? cius?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          TextButton(
            onPressed: handleLogout,
            child: Text("Logout", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade500, width: 1),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(shape: BoxShape.circle),
              child: Icon(icon, size: 28),
            ),
            SizedBox(width: 15),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w600,
                    fontSize: 16,
                  ),
                ),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(color: Colors.grey, fontSize: 12),
                ),
              ],
            ),
            Spacer(),
            Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
