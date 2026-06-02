class ProductModel {
  final int id;
  final String name;
  final double price;
  final double stock;
  final String? categoryName;
  final String? image;
  final String? description;
  // perubahan = int price dan stock ke double

  ProductModel({
    required this.id,
    required this.name,
    required this.price,
    required this.stock,
    this.categoryName,
    this.image,
    this.description,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'],
      name: json['name'],
      price: double.parse(json['price'].toString()),
      stock: double.parse(json['stock'].toString()),
      categoryName: json['category_name'],
      image: json['image'],
      description: json['description'],
    );
  }

  // URL lengkap buat gambar
  String? get imageUrl {
    if (image == null || image!.isEmpty) return null;
    return 'http://localhost:5000/uploads/$image';
  }
}
