import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:kedai_mas_amba/helpers/page_transition.dart';
import 'package:kedai_mas_amba/views/admin/admin_category.dart';
import 'package:kedai_mas_amba/widgets/custom_toast.dart';
import '../../services/product_service.dart';
import '../../models/product_model.dart';
import 'add_product_screen.dart';
import 'dart:html' as html;
import 'edit_product_screen.dart';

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
    CustomToast.show(context, "Download dimulai...");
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

  void showExportDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Export to Excel"),
        content: Text("Kategori akan di export dan terunduh otomatis"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          TextButton(onPressed: exportExcel, child: Text("Export")),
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
            onPressed: () async {
              final result = await Navigator.push(
              context,
              SlideRightRoute(
                page: AdminCategory())
              );
            },
          ),
          IconButton(
            onPressed: showExportDialog,
            icon: Icon(Icons.backup_table_sharp),
          ),
          SizedBox(width: 10),
        ],
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            SlideRightRoute(
              page: AddProductScreen()),
          );
          if (result == true) loadProducts(); // refresh setelah tambah
        },
        child: Icon(
          Icons.add,
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
        backgroundColor: Colors.black,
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
                  color: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Colors.grey, width: 1),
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
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    subtitle: Text(
                      "Rp. ${prod.price} | Stok: ${prod.stock}\n${prod.categoryName ?? ''}",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    // trailing: IconButton(
                    //   icon: Icon(Icons.delete, color: Colors.red),
                    //   onPressed: () => showDeleteDialog(prod.id),
                    // ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.black),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              SlideRightRoute(
                                page: EditProductScreen(
                                  id: prod.id,
                                  name: prod.name,
                                  price: prod.price.toInt(),
                                  stock: prod.stock.toInt(),
                                  categoryId: prod.categoryId?.toInt(),
                                  description: prod.description,
                                ),
                              ),
                            );
                            if (result == true) loadProducts();
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.black),
                          onPressed: () => showDeleteDialog(prod.id),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
