/// One banner from GET /banners
class BannerApiModel {
  final int id;
  final String image;

  /// Where the banner goes when tapped, e.g.
  /// "https://shoploc.in/product/elegant-solid-top". Empty = no link.
  final String link;

  /// Optional: if the backend sends "product_id" the app opens that product
  /// directly (best option, no slug lookup needed).
  final int productId;

  const BannerApiModel({
    required this.id,
    required this.image,
    this.link = '',
    this.productId = 0,
  });

  bool get hasLink => link.trim().isNotEmpty;

  factory BannerApiModel.fromJson(Map<String, dynamic> json) => BannerApiModel(
    id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
    image: json['image']?.toString() ?? '',
    link: json['link']?.toString().trim() ?? '',
    productId: int.tryParse(json['product_id']?.toString() ?? '') ?? 0,
  );
}

/// GET /banners -> { message, data: [ {id, image, link}, ... ] }
class BannersResponse {
  final String message;
  final List<BannerApiModel> banners;

  const BannersResponse({required this.message, required this.banners});

  factory BannersResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return BannersResponse(
      message: json['message']?.toString() ?? '',
      banners: raw is List
          ? raw
          .map((e) => BannerApiModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((b) => b.image.isNotEmpty)
          .toList()
          : const [],
    );
  }
}