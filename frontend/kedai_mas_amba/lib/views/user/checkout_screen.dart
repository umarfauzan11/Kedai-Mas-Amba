import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/transaction_service.dart';
// import '../login_screen.dart';

class CheckoutScreen extends StatefulWidget {
  final List<Map<String, dynamic>> cartItems;

  CheckoutScreen({required this.cartItems});
  // final String productName;
  // final int productId;
  // final int price;

  // CheckoutScreen({
  //   required this.productName,
  //   required this.productId,
  //   required this.price,
  // });

  @override
  _CheckoutScreenState createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  // int quantity = 1;
  final customerController = TextEditingController();
  String paymentMethod = 'Tunai';
  bool isLoading = false;
  // int get total => widget.price * quantity;
  int get total {
    int t = 0;
    for (var item in widget.cartItems) {
      t += (item['price'] as int) * (item['quantity'] as int);
    }
    return t;
  }

  void handleCheckout() async {
    if (customerController.text.isEmpty) {
      Fluttertoast.showToast(msg: "Nama customer harus diisi");
      return;
    }

    setState(() => isLoading = true);

    // final result = await TransactionService.createTransaction(
    //   items: [
    //     {
    //       'product_id': widget.productId,
    //       'price': widget.price,
    //       'quantity': quantity,
    //     },
    //   ],
    //   totalAmount: total,
    //   paymentAmount: total,
    //   customerName: customerController.text.trim(),
    // );

    final List<Map<String, dynamic>> formattedItems = widget.cartItems.map((
      item,
    ) {
      return {
        'product_id': item['product_id'],
        'price': item['price'],
        'quantity': item['quantity'],
      };
    }).toList();

    final result = await TransactionService.createTransaction(
      items: formattedItems,
      totalAmount: total,
      paymentAmount: total,
      customerName: customerController.text.trim(),
    );

    setState(() => isLoading = false);

    if (result['status'] == 201) {
      Fluttertoast.showToast(msg: "Transaksi berhasil!");
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(msg: result['message'] ?? 'Transaksi gagal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Checkout",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 30, vertical: 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Nama Produk
            // Text(
            //   widget.productName,
            //   style: GoogleFonts.inter(
            //     fontWeight: FontWeight.w600,
            //     fontSize: 18,
            //   ),
            // ),
            // Text(
            //   "Rp. ${widget.price}",
            //   style: GoogleFonts.inter(color: Colors.grey.shade600),
            // ),
            // SizedBox(height: 20),

            // Nama Customer
            TextField(
              controller: customerController,
              decoration: InputDecoration(
                labelText: "Nama Customer",
                prefixIcon: Icon(Icons.person),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
            SizedBox(height: 15),
            Text(
              "Daftar Belanjaan:",
              style: GoogleFonts.inter(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: widget.cartItems.length,
                itemBuilder: (context, index) {
                  final item = widget.cartItems[index];
                  return Card(
                    margin: EdgeInsets.symmetric(vertical: 5),
                    child: ListTile(
                      title: Text(
                        item['product_name'],
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                      subtitle: Text(
                        "${item['quantity']} x Rp. ${item['price']}",
                      ),
                      trailing: Text(
                        "Rp. ${item['quantity'] * item['price']}",
                        style: GoogleFonts.inter(fontWeight: FontWeight.bold),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Quantity
            // Row(
            //   children: [
            //     Text("Jumlah:", style: GoogleFonts.inter(fontSize: 16)),
            //     Spacer(),
            //     IconButton(
            //       icon: Icon(Icons.remove_circle_outline),
            //       onPressed: () {
            //         if (quantity > 1) setState(() => quantity--);
            //       },
            //     ),
            //     Text(
            //       "$quantity",
            //       style: GoogleFonts.inter(
            //         fontSize: 16,
            //         fontWeight: FontWeight.w600,
            //       ),
            //     ),
            //     IconButton(
            //       icon: Icon(Icons.add_circle_outline),
            //       onPressed: () => setState(() => quantity++),
            //     ),
            //   ],
            // ),
            // SizedBox(height: 15),

            //Metode Bayar
            Text("Metode Bayar:", style: GoogleFonts.inter(fontSize: 16)),
            SizedBox(height: 8),
            Row(
              children: [
                _buildPaymentOption('Tunai', Icons.money),
                SizedBox(width: 10),
                _buildPaymentOption('QRIS', Icons.qr_code),
                SizedBox(width: 10),
                _buildPaymentOption('Transfer', Icons.account_balance),
              ],
            ),
            Spacer(),

            // Total & Bayar
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Total",
                        style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                      ),
                      Text(
                        "Rp. $total",
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 20,
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  isLoading
                      ? CircularProgressIndicator()
                      : ElevatedButton(
                          onPressed: handleCheckout,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.black,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(20),
                            ),
                            padding: EdgeInsets.symmetric(
                              horizontal: 30,
                              vertical: 12,
                            ),
                          ),
                          child: Text(
                            "Bayar",
                            style: GoogleFonts.inter(color: Colors.white),
                          ),
                        ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentOption(String label, IconData icon) {
    final isSelected = paymentMethod == label;
    return GestureDetector(
      onTap: () => setState(() => paymentMethod = label),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected ? Colors.black : Colors.white,
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(15),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 18,
              color: isSelected ? Colors.white : Colors.black,
            ),
            SizedBox(width: 6),
            Text(
              label,
              style: GoogleFonts.inter(
                color: isSelected ? Colors.white : Colors.black,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
