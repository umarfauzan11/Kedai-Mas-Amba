import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:kedai_mas_amba/views/user/checkout_screen.dart';
import '../../services/product_service.dart';
import '../../services/auth_services.dart';
import '../../models/product_model.dart';
import '../login_screen.dart';
import 'user_transaction.dart';
// import 'checkout_screen.dart';

class UserHome extends StatefulWidget {
  @override
  _UserHomeState createState() => _UserHomeState();
}

class _UserHomeState extends State<UserHome> {
  List<ProductModel> products = [];
  bool isLoading = true;
  String username = '';

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadProducts();
  }

  void loadProfile() async {
    final result = await AuthService.getProfile();
    if (result['status'] == 200) {
      setState(() => username = result['data']['username'] ?? 'User');
    }
  }

  void loadProducts() async {
    setState(() => isLoading = true);
    try {
      final result = await ProductService.getProducts();
      print('User product result: $result');
      if (result['status'] == 200) {
        setState(() {
          products = (result['data'] as List)
              .map((e) => ProductModel.fromJson(e))
              .toList();
          isLoading = false;
        });
      } else {
        print('User product error: ${result['message']}');
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('User product exception: $e');
      setState(() => isLoading = false);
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
        // title: Text(
        //   "Kedai Mas Amba",
        //   style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 18),
        // ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => UserTransaction()),
              );
            },
          ),
          Spacer(),
          Text(
            "Kedai Mas Amba",
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 18),
          ),
          Spacer(),
          IconButton(icon: Icon(Icons.logout), onPressed: handleLogout),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
          ? Center(child: Text("Belum ada produk"))
          : ListView.separated(
              padding: EdgeInsets.all(16),
              itemCount: products.length,
              separatorBuilder: (context, index) => SizedBox(height: 12),
              itemBuilder: (context, index) {
                final prod = products[index];
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 2,
                  child: Column(
                    children: [
                      Container(
                        height: 160,
                        width: double.infinity,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(25),
                          ),
                          color: Colors.grey.shade300,
                          image: prod.imageUrl != null
                              ? DecorationImage(
                                  image: NetworkImage(prod.imageUrl!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: prod.imageUrl == null
                            ? Icon(
                                Icons.fastfood,
                                size: 60,
                                color: Colors.white,
                              )
                            : null,
                      ),
                      Padding(
                        padding: EdgeInsets.all(12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              prod.name,
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w500,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              prod.categoryName ?? '',
                              style: GoogleFonts.inter(
                                color: Colors.grey.shade600,
                                fontSize: 12,
                              ),
                            ),
                            SizedBox(height: 8),
                            Row(
                              children: [
                                Text(
                                  "Rp. ${prod.price}",
                                  style: GoogleFonts.inter(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 16,
                                  ),
                                ),
                                Spacer(),
                                Text(
                                  "Stok: ${prod.stock}",
                                  style: GoogleFonts.inter(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                                SizedBox(width: 12),
                                GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: ((context) => CheckoutScreen(
                                          productName: prod.name,
                                          productId: prod.id,
                                          price: prod.price.toInt(),
                                        )),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.black,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      "Beli",
                                      style: GoogleFonts.inter(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
    );
  }
}
