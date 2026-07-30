import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:kedai_mas_amba/helpers/page_transition.dart';
// import 'package:fluttertoast/fluttertoast.dart';
import 'package:kedai_mas_amba/views/user/checkout_screen.dart';
import 'package:kedai_mas_amba/views/user/user_account.dart';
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
  Map<int, Map<String, dynamic>> keranjang = {};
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        centerTitle: true,
        actions: [
          IconButton(
            icon: Icon(Icons.person),
            onPressed: () {
              Navigator.push(context, SlideRightRoute(page: UserAccount()));
            },
          ),
          IconButton(
            icon: Icon(Icons.receipt_long),
            onPressed: () {
              Navigator.push(context, SlideRightRoute(page: UserTransaction()));
            },
          ),
          Spacer(),
          Text(
            "Kedai Mas Amba",
            style: GoogleFonts.inter(fontWeight: FontWeight.w600, fontSize: 18),
          ),
          Spacer(),
          IconButton(icon: Icon(Icons.logout), onPressed: showLogoutDialog),
        ],
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : products.isEmpty
          ? Center(child: Text("Belum ada produk"))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: products.length,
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
                                if (keranjang.containsKey(prod.id)) ...[
                                  IconButton(
                                    icon: Icon(Icons.remove_circle_outline),
                                    onPressed: () {
                                      setState(() {
                                        if (keranjang[prod.id]!['quantity'] >
                                            1) {
                                          keranjang[prod.id]!['quantity']--;
                                        } else {
                                          keranjang.remove(prod.id);
                                        }
                                      });
                                    },
                                  ),
                                  Text(
                                    "${keranjang[prod.id]!['quantity']}",
                                    style: GoogleFonts.inter(
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  IconButton(
                                    icon: Icon(Icons.add_circle_outline),
                                    onPressed: () {
                                      setState(() {
                                        if (keranjang[prod.id]!['quantity'] <
                                            prod.stock) {
                                          keranjang[prod.id]!['quantity']++;
                                        }
                                      });
                                    },
                                  ),
                                ] else ...[
                                  GestureDetector(
                                    onTap: () {
                                      setState(() {
                                        keranjang[prod.id] = {
                                          'product_id': prod.id,
                                          'product_name': prod.name,
                                          'price': prod.price.toInt(),
                                          'quantity': 1,
                                        };
                                      });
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
                                        "+ Keranjang",
                                        style: GoogleFonts.inter(
                                          color: Colors.white,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                // GestureDetector(
                                //   onTap: () {
                                //     Navigator.push(
                                //       context,
                                //       MaterialPageRoute(
                                //         builder: ((context) => CheckoutScreen(
                                //           productName: prod.name,
                                //           productId: prod.id,
                                //           price: prod.price.toInt(),
                                //         )),
                                //       ),
                                //     );
                                //   },
                                //   child: Container(
                                //     padding: EdgeInsets.symmetric(
                                //       horizontal: 16,
                                //       vertical: 6,
                                //     ),
                                //     decoration: BoxDecoration(
                                //       color: Colors.black,
                                //       borderRadius: BorderRadius.circular(20),
                                //     ),
                                //     child: Text(
                                //       "Beli",
                                //       style: GoogleFonts.inter(
                                //         color: Colors.white,
                                //         fontSize: 12,
                                //       ),
                                //     ),
                                //   ),
                                // ),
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
      floatingActionButton: keranjang.isEmpty
          ? null
          : FloatingActionButton.extended(
              onPressed: () {
                showModalBottomSheet(
                  context: context,
                  shape: const RoundedRectangleBorder(
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(20),
                    ),
                  ),
                  builder: (BuildContext context) {
                    int totalItems = keranjang.values
                        .fold(0, (sum, item) => sum + (item['quantity'] as int));
                    int totalPrice = keranjang.values.fold(
                      0,
                      (sum, item) =>
                          sum +
                          ((item['price'] as int) * (item['quantity'] as int)),
                    );

                    return Container(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            "Ringkasan Pesanan",
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.w600,
                              fontSize: 18,
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              itemCount: keranjang.length,
                              itemBuilder: (context, index) {
                                final item =
                                    keranjang.values.toList()[index];
                                return Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 8),
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Expanded(
                                        child: Text(
                                          "${item['product_name']} x${item['quantity']}",
                                          style: GoogleFonts.inter(
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        "Rp. ${(item['price'] as int) * (item['quantity'] as int)}",
                                        style: GoogleFonts.inter(
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                          ),
                          const Divider(),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "Total: ",
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                "Rp. $totalPrice",
                                style: GoogleFonts.inter(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: () async {
                                Navigator.pop(context);
                                final muatUlang = await Navigator.push(
                                  context,
                                  SlideRightRoute(
                                    page: CheckoutScreen(
                                      cartItems: keranjang.values.toList(),
                                    ),
                                  ),
                                );

                                if (muatUlang == true) {
                                  setState(() {
                                    keranjang.clear();
                                    loadProducts();
                                  });
                                }
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.black,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: Text(
                                "Lanjut ke Checkout",
                                style: GoogleFonts.inter(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
              label: Text(
                "Checkout (${keranjang.length} Barang)",
                style: GoogleFonts.inter(color: Colors.white),
              ),
              icon: const Icon(Icons.shopping_cart, color: Colors.white,),
              backgroundColor: Colors.black,
            ),
    );
  }
}
