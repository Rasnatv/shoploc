import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shoploc/app/widgets/product_card.dart';
import '../bloc/allproductbloc/allproduct_bloc.dart';
import '../bloc/allproductbloc/allproduct_event.dart';
import '../bloc/allproductbloc/allproduct_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/formatters.dart';
import '../core/utils/productsort.dart';
import '../data/models/homemodel.dart';
import 'allproductsheet.dart';

/// Sort / Filter bar + paginated grid. Needs an [AllProductsBloc] above it.
class AllProductsBody extends StatefulWidget {
  final void Function(HomeProductModel product) onProductTap;
  const AllProductsBody({super.key, required this.onProductTap});

  @override
  State<AllProductsBody> createState() => _AllProductsBodyState();
}

class _AllProductsBodyState extends State<AllProductsBody> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 300) {
      context.read<AllProductsBloc>().add(const LoadMoreAllProductsEvent());
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _onRefresh() async {
    final bloc = context.read<AllProductsBloc>();
    bloc.add(const RefreshAllProductsEvent());
    await bloc.stream.first;
  }

  Future<void> _pickSort(AllProductsState state) async {
    final bloc = context.read<AllProductsBloc>();
    final picked = await showSortSheet(context, state.sort);
    if (picked != null) {
      bloc.add(ChangeProductSortEvent(picked));
      _jumpToTop();
    }
  }

  Future<void> _pickFilter(AllProductsState state) async {
    final bloc = context.read<AllProductsBloc>();
    final range = await showPriceFilterSheet(context, state.priceRange);
    if (range != null) {
      bloc.add(ApplyPriceFilterEvent(range));
      _jumpToTop();
    }
  }

  void _jumpToTop() {
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AllProductsBloc, AllProductsState>(
      builder: (context, state) {
        return Column(
          children: [
            _Toolbar(
              state: state,
              onSort: () => _pickSort(state),
              onFilter: () => _pickFilter(state),
              onClearFilter: () => context
                  .read<AllProductsBloc>()
                  .add(const ClearPriceFilterEvent()),
            ),
            Expanded(child: _content(context, state)),
          ],
        );
      },
    );
  }

  Widget _content(BuildContext context, AllProductsState state) {
    if (state is AllProductsLoadingState || state is AllProductsInitialState) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
        ),
      );
    }

    if (state is AllProductsErrorState) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.cloud_off_rounded,
                  size: 44, color: AppColors.textTertiary),
              const SizedBox(height: 12),
              Text(state.errorMessage,
                  textAlign: TextAlign.center, style: AppTextStyle.caption),
              const SizedBox(height: 14),
              ElevatedButton(
                onPressed: () => context
                    .read<AllProductsBloc>()
                    .add(const LoadAllProductsEvent()),
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    if (state is AllProductsLoadedState) {
      if (state.products.isEmpty) {
        return RefreshIndicator(
          color: AppColors.primary,
          onRefresh: _onRefresh,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              const SizedBox(height: 140),
              Center(
                child: Text(
                  state.hasFilter
                      ? 'No products in this price range.'
                      : 'No products found.',
                  style: AppTextStyle.caption,
                ),
              ),
              if (state.hasFilter)
                Center(
                  child: TextButton(
                    onPressed: () => context
                        .read<AllProductsBloc>()
                        .add(const ClearPriceFilterEvent()),
                    child: const Text('Clear filter'),
                  ),
                ),
            ],
          ),
        );
      }

      return RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate(
                      (context, i) {
                    final p = state.products[i];
                    return HomeProductCard(
                      product: p,
                      onTap: () => widget.onProductTap(p),
                    );
                  },
                  childCount: state.products.length,
                ),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 0.66,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Center(
                  child: state.isLoadingMore
                      ? const SizedBox(
                    height: 22,
                    width: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.4,
                      valueColor:
                      AlwaysStoppedAnimation<Color>(AppColors.primary),
                    ),
                  )
                      : (!state.hasMore
                      ? Text("You're all caught up",
                      style: AppTextStyle.caption)
                      : const SizedBox(height: 22)),
                ),
              ),
            ),
          ],
        ),
      );
    }

    return const SizedBox.shrink();
  }
}

class _Toolbar extends StatelessWidget {
  final AllProductsState state;
  final VoidCallback onSort;
  final VoidCallback onFilter;
  final VoidCallback onClearFilter;

  const _Toolbar({
    required this.state,
    required this.onSort,
    required this.onFilter,
    required this.onClearFilter,
  });

  @override
  Widget build(BuildContext context) {
    final range = state.priceRange;
    return Container(
      color: AppColors.surface,
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _BarButton(
                  icon: Icons.swap_vert_rounded,
                  label: state.sort.label,
                  onTap: onSort,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BarButton(
                  icon: Icons.tune_rounded,
                  label: 'Filter',
                  active: state.hasFilter,
                  onTap: onFilter,
                ),
              ),
            ],
          ),
          if (range != null) ...[
            const SizedBox(height: 8),
            InputChip(
              label: Text(
                '${Formatters.formatPrice(range.min)} - '
                    '${Formatters.formatPrice(range.max)}'
                    '${range.max >= PriceLimits.max ? '+' : ''}',
                style: AppTextStyle.categoryChip
                    .copyWith(color: AppColors.primary),
              ),
              backgroundColor: AppColors.primaryMuted,
              side: BorderSide.none,
              onDeleted: onClearFilter,
              deleteIconColor: AppColors.primary,
            ),
          ],
        ],
      ),
    );
  }
}

class _BarButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _BarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.active = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = active ? AppColors.primary : AppColors.textPrimary;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        height: 42,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: active ? AppColors.primaryMuted : AppColors.inputBackground,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
              color: active ? AppColors.primary : AppColors.borderLight),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 18, color: color),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyle.labelLarge.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
