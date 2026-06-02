import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:kedai_mas_amba/views/admin/admin_category.dart';
import '../../services/product_service.dart';
import '../../models/product_model.dart';
import 'add_product_screen.dart';
import 'dart:html' as html;

class AdminProduct extends StatefulWidget {
  @override
  _AdminProductState createState() => _AdminProductState();
}

class _AdminProductState extends State<AdminProduct> {
  List<ProductModel> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadProducts();
  }

  void exportExcel() {
    // Buka di browser
    html.window.open('http://localhost:5000/export/products', '_blank');
    Fluttertoast.showToast(msg: "Download dimulai...");
  }

  void loadProducts() async {
    setState(() => isLoading = true);
    try {
      final result = await ProductService.getProducts();
      print('Product result: $result');
      if (result['status'] == 200) {
        setState(() {
          products = (result['data'] as List)
              .map((e) => ProductModel.fromJson(e))
              .toList();
          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      print('Product error: $e');
      setState(() => isLoading = false);
    }
  }

  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Hapus Produk?"),
        content: Text("Produk akan dihapus permanen"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              final result = await ProductService.deleteProduct(id);
              Navigator.pop(context);
              Fluttertoast.showToast(msg: result['message']);
              loadProducts();
            },
            child: Text("Hapus", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Produk",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.category),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => AdminCategory()),
              );
            },
          ),
          IconButton(onPressed: exportExcel, icon: Icon(Icons.backup_table_sharp)),
        ],
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => AddProductScreen()),
          );
          if (result == true) loadProducts(); // refresh setelah tambah
        },
        child: Icon(Icons.add),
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
                    borderRadius: BorderRadius.circular(15),
                  ),
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    leading: prod.imageUrl != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.network(
                              prod.imageUrl!,
                              width: 50,
                              height: 50,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.grey.shade200,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(Icons.fastfood_sharp),
                          ),
                    title: Text(
                      prod.name,
                      style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                    ),
                    subtitle: Text(
                      "Rp. ${prod.price} | Stok: ${prod.stock}\n${prod.categoryName ?? ''}",
                      style: GoogleFonts.inter(fontSize: 12),
                    ),
                    trailing: IconButton(
                      icon: Icon(Icons.delete, color: Colors.red),
                      onPressed: () => showDeleteDialog(prod.id),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
