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

class RecentViewsScreen extends StatelessWidget {
  const RecentViewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    Responsive.init(context);
    final double maxWidth = Responsive.value(
      mobile: double.infinity,
      tablet: 900.0,
      desktop: 1200.0,
    );

    final double sideSpace = Responsive.screenWidth > maxWidth
        ? (Responsive.screenWidth - maxWidth) / 2
        : 0.0;

    final double titleSpacing = sideSpace +
        Responsive.value(mobile: 16.0, tablet: 24.0, desktop: 24.0);

    return BlocProvider(
      create: (_) => ProductListBloc(type: ProductListType.recentViews)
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
          title: Text('Recently Viewed', style: AppTextStyle.appBarTitle),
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