import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/productlistbloc/productlist_bloc.dart';
import '../bloc/productlistbloc/productlist_event.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/productlisttype.dart';
import '../widgets/productlistbody.dart';
import '../widgets/responsive.dart';
import 'package:go_router/go_router.dart';
import '../router/app_router.dart';

/// New Arrivals - full list (GET /products/new-arrivals)
class NewArrivalsScreen extends StatelessWidget {
  const NewArrivalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Refresh screen metrics (re-runs on rotation / window resize).
    Responsive.init(context);

    // A product list needs more room than the 480/520 that
    // Responsive.contentMaxWidth gives, so it has its own caps.
    final double maxWidth = Responsive.value(
      mobile: double.infinity,
      tablet: 900.0,
      desktop: 1200.0,
    );

    // Space left on each side when the content is centered. Used to line
    // the app bar title up with the content instead of the screen edge.
    final double sideSpace = Responsive.screenWidth > maxWidth
        ? (Responsive.screenWidth - maxWidth) / 2
        : 0.0;

    final double titleSpacing = sideSpace +
        Responsive.value(mobile: 16.0, tablet: 24.0, desktop: 24.0);

    return BlocProvider(
      create: (_) => ProductListBloc(type: ProductListType.newArrivals)
        ..add(const LoadProductListEvent()),
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 1,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          titleSpacing: titleSpacing,
          // was 'Shopping Cart' (copy-paste leftover)
          title: Text('New Arrivals', style: AppTextStyle.appBarTitle),
        ),
        body: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: maxWidth),
            child: ProductListBody(
              onProductTap: (product) {
                context.push(AppRouter.productPath(product.id));
              },
            ),
          ),
        ),
      ),
    );
  }
}