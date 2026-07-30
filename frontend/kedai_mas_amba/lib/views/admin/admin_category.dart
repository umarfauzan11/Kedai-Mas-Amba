import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/category_service.dart';
import '../../models/category_model.dart';
import 'dart:html' as html;

import 'edit_category_screen.dart';
import '/helpers/page_transition.dart';

class AdminCategory extends StatefulWidget {
  const AdminCategory({super.key});

  @override
  _AdminCategoryState createState() => _AdminCategoryState();
}

class _AdminCategoryState extends State<AdminCategory> {
  List<CategoryModel> categories = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  void exportExcelCategory() {
    html.window.open('http://localhost:5000/export/categories', '_blank');
    Fluttertoast.showToast(msg: "Download Category Berhasil");
  }

  void loadCategories() async {
    setState(() => isLoading = true);
    final result = await CategoryService.getCategories();
    if (result['status'] == 200) {
      setState(() {
        categories = (result['data'] as List)
            .map((e) => CategoryModel.fromJson(e))
            .toList();
        isLoading = false;
      });
    } else {
      setState(() => isLoading = false);
    }
  }

  void showAddDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Tambah Kategori"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: "Nama"),
            ),
            TextField(
              controller: descController,
              decoration: InputDecoration(labelText: "Deskripsi"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              final result = await CategoryService.createCategory(
                nameController.text,
                descController.text,
              );
              Navigator.pop(context);
              Fluttertoast.showToast(msg: result['message']);
              loadCategories();
            },
            child: Text("Simpan"),
          ),
        ],
      ),
    );
  }

  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text("Hapus Kategori?"),
        content: Text("Kategori akan dihapus permanen"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text("Batal"),
          ),
          TextButton(
            onPressed: () async {
              final result = await CategoryService.deleteCategory(id);
              Navigator.pop(context);
              Fluttertoast.showToast(msg: result['message']);
              loadCategories();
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
          TextButton(
            onPressed: exportExcelCategory,
            child: Text("Export"),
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
          "Kategori",
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: showExportDialog,
            icon: Icon(Icons.backup_table_sharp),
          ),
          SizedBox(width: 10),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: showAddDialog,
        backgroundColor: Colors.black,
        child: Icon(
          Icons.add,
          color: Colors.white,
          fontWeight: FontWeight.w800,
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : categories.isEmpty
          ? Center(child: Text("Belum ada kategori"))
          : ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: categories.length,
              itemBuilder: (context, index) {
                final cat = categories[index];
                return Card(
                  color: Colors.transparent,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: const Color.fromARGB(186, 158, 158, 158), width: 1),
                  ),
                  margin: EdgeInsets.only(bottom: 10),
                  child: ListTile(
                    title: Text(
                      cat.name,
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.w600,
                        color: Colors.black,
                        fontSize: 20,
                      ),
                    ),
                    subtitle: Text(
                      cat.description ?? '-',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: Icon(Icons.edit, color: Colors.black),
                          onPressed: () async {
                            final result = await Navigator.push(
                              context,
                              SlideRightRoute(
                                page: EditCategoryScreen(
                                  id: cat.id,
                                  name: cat.name,
                                  description: cat.description,
                                ),
                              ),
                            );
                            if (result == true) loadCategories();
                          },
                        ),
                        IconButton(
                          icon: Icon(Icons.delete, color: Colors.red),
                          onPressed: () => showDeleteDialog(cat.id),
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
