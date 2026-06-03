import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/product_service.dart';
import '../../services/category_service.dart';
import '../../models/category_model.dart';

class EditProductScreen extends StatefulWidget {
  final int id;
  final String name;
  final int price;
  final int stock;
  final int? categoryId;
  final String? description;

  EditProductScreen({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.categoryId,
    this.description,
  });

  @override
  _EditProductScreenState createState() => _EditProductScreenState();
}

class _EditProductScreenState extends State<EditProductScreen> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController stockController;
  late TextEditingController descController;
  int? selectedCategoryId;
  List<CategoryModel> categories = [];
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.name);
    priceController = TextEditingController(text: widget.price.toString());
    stockController = TextEditingController(text: widget.stock.toString());
    descController = TextEditingController(text: widget.description ?? '');
    selectedCategoryId = widget.categoryId;
    loadCategories();
  }

  void loadCategories() async {
    final result = await CategoryService.getCategories();
    if (result['status'] == 200) {
      setState(() {
        categories = (result['data'] as List)
            .map((e) => CategoryModel.fromJson(e))
            .toList();
      });
    }
  }

  void handleUpdate() async {
    if (nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        stockController.text.isEmpty ||
        selectedCategoryId == null) {
      Fluttertoast.showToast(msg: "Semua field wajib diisi");
      return;
    }
    setState(() => isLoading = true);
    final result = await ProductService.updateProduct(
      id: widget.id,
      name: nameController.text.trim(),
      price: int.parse(priceController.text),
      stock: int.parse(stockController.text),
      categoryId: selectedCategoryId!,
      description: descController.text.trim(),
    );
    setState(() => isLoading = false);
    if (result['status'] == 200) {
      Fluttertoast.showToast(msg: "Berhasil diupdate");
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(msg: result['message'] ?? 'Gagal');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Edit Produk",
          style: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "Nama Produk",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Harga (Rp)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 12),
            TextField(
              controller: stockController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "Stok",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 12),
            DropdownButtonFormField<int>(
              value: selectedCategoryId,
              hint: Text("Pilih Kategori"),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: categories
                  .map(
                    (cat) =>
                        DropdownMenuItem(value: cat.id, child: Text(cat.name)),
                  )
                  .toList(),
              onChanged: (val) => setState(() => selectedCategoryId = val),
            ),
            SizedBox(height: 12),
            TextField(
              controller: descController,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: "Deskripsi",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : handleUpdate,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.black,
                  padding: EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: isLoading
                    ? CircularProgressIndicator(color: Colors.white)
                    : Text(
                        "Simpan",
                        style: GoogleFonts.poppins(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
