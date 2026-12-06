class Guitar {
  final int id;
  final int categoryId;
  final String name;
  final double price;
  final int stock;
  final String specifications;
  final String description;
  final String? imageUrl;
  final String categoryName;

  Guitar({
    required this.id,
    required this.categoryId,
    required this.name,
    required this.price,
    required this.stock,
    required this.specifications,
    required this.description,
    this.imageUrl,
    required this.categoryName,
  });

  factory Guitar.fromJson(Map<String, dynamic> json) {
    return Guitar(
      id: json['id'] ?? 0,
      categoryId: json['category_id'] ?? 1,
      name: json['name'] ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0,
      stock: int.tryParse(json['stock'].toString()) ?? 0,
      specifications: json['specifications'] ?? '-',
      description: json['description'] ?? '-',
      imageUrl: json['image_url'],
      categoryName: json['category_name'] ?? 'Umum',
    );
  }
}