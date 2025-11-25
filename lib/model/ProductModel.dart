class ProductModel {
  final int productId;
  final String productName;
  final String productSubtitle;
  final String productPrice;
  final String productImage;
  final int categoryId;

  ProductModel({
    required this.productId,
    required this.productName,
    required this.productSubtitle,
    required this.productPrice,
    required this.productImage,
    required this.categoryId,
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      productId: int.parse(json['product_id'].toString()),
      productName: json['product_name'] ?? "",
      productSubtitle: json['product_subtitle'] ?? "",
      productPrice: json['product_price'] ?? "0",
      productImage: json['product_image'] ?? "",
      categoryId: int.parse(json['category_id'].toString()),
    );
  }
}
