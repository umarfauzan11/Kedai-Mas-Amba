import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/product_service.dart';
import '../../services/category_service.dart';
import '../../models/category_model.dart';
// import 'dart:io'; buat android
import 'package:image_picker/image_picker.dart';

class AddProductScreen extends StatefulWidget {
  const AddProductScreen({super.key});

  @override
  _AddProductScreenState createState() => _AddProductScreenState();
}

class _AddProductScreenState extends State<AddProductScreen> {
  final nameController = TextEditingController();
  final priceController = TextEditingController();
  final stockController = TextEditingController();
  final descController = TextEditingController();
  // File? _selectedImage;
  XFile? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  int? selectedCategoryId;
  List<CategoryModel> categories = [];
  bool isLoading = false;

  Future<void> _pickImageFromGallery() async {
    final XFile? pickedFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (pickedFile != null) {
      setState(() {
        // _selectedImage = XFile(pickedFile.path);
        _selectedImage = pickedFile;
      });
    }
  }

  @override
  void initState() {
    super.initState();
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

  void handleAdd() async {
    if (nameController.text.isEmpty ||
        priceController.text.isEmpty ||
        stockController.text.isEmpty ||
        selectedCategoryId == null) {
      Fluttertoast.showToast(msg: "Semua field wajib diisi");
      return;
    }

    setState(() => isLoading = true);

    // Baca bytes dari XFile
    List<int>? imageBytes;
    String? imageFilename;
    if (_selectedImage != null) {
      imageBytes = await _selectedImage!.readAsBytes();
      imageFilename = _selectedImage!.name;
    }

    final result = await ProductService.createProduct(
      name: nameController.text.trim(),
      price: int.parse(priceController.text),
      stock: int.parse(stockController.text),
      categoryId: selectedCategoryId!,
      description: descController.text.trim(),
      imageBytes: imageBytes,
      imageFilename: imageFilename,
    );

    setState(() => isLoading = false);

    if (result['status'] == 201) {
      Fluttertoast.showToast(msg: "Produk berhasil ditambahkan");
      Navigator.pop(context, true);
    } else {
      Fluttertoast.showToast(msg: result['message'] ?? 'Gagal');
    }
  }

  // void handleAdd() async {
  //   if (nameController.text.isEmpty ||
  //       priceController.text.isEmpty ||
  //       stockController.text.isEmpty ||
  //       selectedCategoryId == null) {
  //     Fluttertoast.showToast(msg: "Semua field wajib diisi");
  //     return;
  //   }

  //   setState(() => isLoading = true);

  //   final result = await ProductService.createProduct(
  //     name: nameController.text.trim(),
  //     price: int.parse(priceController.text),
  //     stock: int.parse(stockController.text),
  //     categoryId: selectedCategoryId!,
  //     description: descController.text.trim(),
  //     imagePath: _selectedImage?.path,
  //   );

  //   setState(() => isLoading = false);

  //   if (result['status'] == 201) {
  //     Fluttertoast.showToast(msg: "Produk berhasil ditambahkan");
  //     Navigator.pop(context, true); // return true untuk refresh
  //   } else {
  //     Fluttertoast.showToast(msg: result['message'] ?? 'Gagal');
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Tambah Produk",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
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
              initialValue: selectedCategoryId,
              hint: Text("Pilih Kategori"),
              decoration: InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
              ),
              items: categories.map((cat) {
                return DropdownMenuItem(value: cat.id, child: Text(cat.name));
              }).toList(),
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
                onPressed: _pickImageFromGallery,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  'Pilih Gambar',
                  style: TextStyle(color: Colors.black),
                ),
              ),
            ),
            SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: isLoading ? null : handleAdd,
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
                        style: GoogleFonts.inter(color: Colors.white),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
