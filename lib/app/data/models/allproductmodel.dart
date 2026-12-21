import 'homemodel.dart';
import 'productlistmodel.dart';

double _toDouble(dynamic v) =>
    double.tryParse(v?.toString().trim() ?? '') ?? 0.0;
String _toStr(dynamic v) => v?.toString() ?? '';

/// One item of /products/filter and /products/sort:
/// { id, name, image, price, offer_price }   (offer_price may be "")
class ApiProductModel {
  final int id;
  final String name;
  final String image;
  final double price; // MRP
  final double offerPrice; // 0 when there is no offer

  const ApiProductModel({
    required this.id,
    required this.name,
    required this.image,
    required this.price,
    required this.offerPrice,
  });

  bool get hasOffer => offerPrice > 0 && offerPrice < price;

  /// Price the customer pays.
  double get sellingPrice => hasOffer ? offerPrice : price;

  factory ApiProductModel.fromJson(Map<String, dynamic> json) =>
      ApiProductModel(
        id: int.tryParse(_toStr(json['id'])) ?? 0,
        name: _toStr(json['name']),
        image: _toStr(json['image']),
        price: _toDouble(json['price']),
        offerPrice: _toDouble(json['offer_price']),
      );

  /// So the existing [HomeProductCard] can show it without changes.
  HomeProductModel toHomeProduct() => HomeProductModel(
    id: id,
    name: name,
    slug: '',
    price: sellingPrice,
    originalPrice: hasOffer ? price : 0,
    badge: '',
    trendType: '',
    rating: 0,
    category: '',
    image: image,
  );
}

/// Response of /products/filter and /products/sort.
class AllProductsResponse extends ProductListResponse {
  const AllProductsResponse({required super.message, required super.products});

  factory AllProductsResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return AllProductsResponse(
      message: _toStr(json['message']),
      products: raw is List
          ? raw
          .map((e) => ApiProductModel.fromJson(
          Map<String, dynamic>.from(e as Map))
          .toHomeProduct())
          .toList()
          : <HomeProductModel>[],
    );
  }
}
