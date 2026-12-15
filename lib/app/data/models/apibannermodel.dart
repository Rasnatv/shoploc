/// Values of the admin-panel "App Screen" dropdown.
/// They must match the strings the backend sends in `app_screen`.
class BannerScreen {
  BannerScreen._();

  static const String none = '';
  static const String allProducts = 'AllProductsScreen';
  static const String bestSellers = 'BestSellersScreen';
  static const String trending = 'TrendingScreen';
  static const String subCategoryProducts = 'SubCategoryProductsScreen';
  static const String categories = 'CategoriesScreen';
  static const String productDetails = 'ProductDetailsScreen';
}

/// One banner from GET /banners
class BannerApiModel {
  final int id;
  final String image;

  /// Which app screen to open on tap (see [BannerScreen]).
  /// Empty / "None" = no navigation.
  final String appScreen;
  final String appTargetId;

  const BannerApiModel({
    required this.id,
    required this.image,
    this.appScreen = '',
    this.appTargetId = '',
  });

  /// Target id as an int (null when empty / not a number).
  int? get targetId => int.tryParse(appTargetId.trim());

  bool get hasAction {
    final s = appScreen.trim();
    return s.isNotEmpty && s.toLowerCase() != 'none';
  }

  factory BannerApiModel.fromJson(Map<String, dynamic> json) => BannerApiModel(
    id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
    image: json['image']?.toString() ?? '',
    appScreen: json['app_screen']?.toString().trim() ?? '',
    appTargetId: json['app_target_id']?.toString().trim() ?? '',
  );
}

/// GET /banners ->
/// { status, status_code, message, data: [ {id, image, app_screen, app_target_id}, ... ] }
class BannersResponse {
  final String status;
  final String statusCode;
  final String message;
  final List<BannerApiModel> banners;

  const BannersResponse({
    this.status = '',
    this.statusCode = '',
    required this.message,
    required this.banners,
  });

  factory BannersResponse.fromJson(Map<String, dynamic> json) {
    final raw = json['data'];
    return BannersResponse(
      status: json['status']?.toString() ?? '',
      statusCode: json['status_code']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      banners: raw is List
          ? raw
          .map((e) =>
          BannerApiModel.fromJson(Map<String, dynamic>.from(e as Map)))
          .where((b) => b.image.isNotEmpty)
          .toList()
          : const [],
    );
  }
}