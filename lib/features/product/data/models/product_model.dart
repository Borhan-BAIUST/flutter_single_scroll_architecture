/// Product model maps the Fakestore /products response.
class Product {
  final int id;
  final String title;
  final double price;
  final String category;
  final String image;
  final String description;
  final double rating;
  final int ratingCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.category,
    required this.image,
    required this.description,
    required this.rating,
    required this.ratingCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final r = json['rating'] as Map<String, dynamic>? ?? {};
    return Product(
      id: json['id'] as int,
      title: json['title'] as String,
      price: (json['price'] as num).toDouble(),
      category: json['category'] as String,
      image: json['image'] as String,
      description: json['description'] as String? ?? '',
      rating: (r['rate'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (r['count'] as num?)?.toInt() ?? 0,
    );
  }
}
