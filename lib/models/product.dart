class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double? discountPrice;
  final String category;
  final List<String> images;
  final double rating;
  final int reviewCount;
  final int stock;
  final bool isActive;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    this.discountPrice,
    required this.category,
    required this.images,
    this.rating = 0,
    this.reviewCount = 0,
    required this.stock,
    this.isActive = true,
  });

  double get effectivePrice => discountPrice ?? price;
  bool get hasDiscount => discountPrice != null && discountPrice! < price;
  bool get isInStock => stock > 0;
  String get primaryImage => images.isNotEmpty
      ? images[0]
      : 'https://picsum.photos/400/400?random=1';

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      discountPrice: json['discountPrice'] != null
          ? (json['discountPrice']).toDouble()
          : null,
      category: json['category'] ?? '',
      images: List<String>.from(json['images'] ?? []),
      rating: (json['rating'] ?? 0).toDouble(),
      reviewCount: json['reviewCount'] ?? 0,
      stock: json['stock'] ?? 0,
      isActive: json['isActive'] ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'discountPrice': discountPrice,
      'category': category,
      'images': images,
      'rating': rating,
      'reviewCount': reviewCount,
      'stock': stock,
      'isActive': isActive,
    };
  }

  // Dummy products for testing
  static List<Product> getDummyProducts() {
    return [
      Product(
        id: '1',
        name: 'Samsung Galaxy A54',
        description:
        'Samsung Galaxy A54 5G with 6.4 inch Super AMOLED display, 50MP camera, and 5000mAh battery.',
        price: 45000,
        discountPrice: 42000,
        category: 'Electronics',
        images: [
          'https://picsum.photos/400/400?random=10',
          'https://picsum.photos/400/400?random=11',
        ],
        rating: 4.5,
        reviewCount: 128,
        stock: 15,
      ),
      Product(
        id: '2',
        name: 'Men\'s Formal Shirt',
        description:
        'Premium cotton formal shirt for men, perfect for office and casual occasions.',
        price: 1500,
        discountPrice: 1200,
        category: 'Fashion',
        images: [
          'https://picsum.photos/400/400?random=20',
          'https://picsum.photos/400/400?random=21',
        ],
        rating: 4.2,
        reviewCount: 56,
        stock: 50,
      ),
      Product(
        id: '3',
        name: 'Clean Code by Robert Martin',
        description:
        'A handbook of agile software craftsmanship. This book is a must-read for every developer.',
        price: 800,
        category: 'Books',
        images: ['https://picsum.photos/400/400?random=30'],
        rating: 4.8,
        reviewCount: 312,
        stock: 30,
      ),
      Product(
        id: '4',
        name: 'Non-Stick Frying Pan',
        description:
        '24cm non-stick frying pan with ergonomic handle. Perfect for everyday cooking.',
        price: 1200,
        discountPrice: 999,
        category: 'Home & Kitchen',
        images: ['https://picsum.photos/400/400?random=40'],
        rating: 4.3,
        reviewCount: 89,
        stock: 25,
      ),
      Product(
        id: '5',
        name: 'Football (Size 5)',
        description: 'FIFA approved size 5 football for professional and recreational use.',
        price: 1500,
        category: 'Sports',
        images: ['https://picsum.photos/400/400?random=50'],
        rating: 4.6,
        reviewCount: 43,
        stock: 20,
      ),
      Product(
        id: '6',
        name: 'Face Moisturizer SPF 30',
        description:
        'Daily face moisturizer with SPF 30 protection. Suitable for all skin types.',
        price: 650,
        discountPrice: 550,
        category: 'Beauty',
        images: ['https://picsum.photos/400/400?random=60'],
        rating: 4.4,
        reviewCount: 167,
        stock: 60,
      ),
      Product(
        id: '7',
        name: 'Wireless Bluetooth Earbuds',
        description:
        'True wireless earbuds with active noise cancellation and 24 hour battery life.',
        price: 3500,
        discountPrice: 2999,
        category: 'Electronics',
        images: ['https://picsum.photos/400/400?random=70'],
        rating: 4.1,
        reviewCount: 234,
        stock: 40,
      ),
      Product(
        id: '8',
        name: 'Women\'s Kurti',
        description: 'Elegant cotton kurti with beautiful embroidery work. Available in multiple sizes.',
        price: 1200,
        discountPrice: 950,
        category: 'Fashion',
        images: ['https://picsum.photos/400/400?random=80'],
        rating: 4.7,
        reviewCount: 78,
        stock: 35,
      ),
    ];
  }
}