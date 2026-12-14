//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:intl/intl.dart';
// import '../bloc/myorders/myorders_bloc.dart';
// import '../bloc/myorders/myorders_event.dart';
// import '../bloc/ordercancel/ordercancel_bloc.dart';
// import '../bloc/ordercancel/ordercancel_event.dart';
// import '../bloc/ordercancel/ordercancel_state.dart';
// import '../core/theme/app_colors.dart';
// import '../core/theme/app_text_style.dart';
// import '../core/utils/formatters.dart';
// import '../data/models/ordersmodel.dart';
// import '../router/app_router.dart';
// import '../widgets/appsnackbar.dart';
// import '../widgets/network_image_with_fallback.dart';
// import '../widgets/paymentstatuschip.dart';
// import 'invoice_servicescreen.dart';
//
// class OrderDetailsScreen extends StatelessWidget {
//   final OrderModel order;
//   const OrderDetailsScreen({super.key, required this.order});
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocProvider<OrderCancelBloc>(
//       create: (_) => OrderCancelBloc(),
//       child: _OrderDetailsView(order: order),
//     );
//   }
// }
//
// class _OrderDetailsView extends StatefulWidget {
//   final OrderModel order;
//   const _OrderDetailsView({required this.order});
//
//   @override
//   State<_OrderDetailsView> createState() => _OrderDetailsViewState();
// }
//
// class _OrderDetailsViewState extends State<_OrderDetailsView> {
//   late OrderModel _order = widget.order;
//   String _reason = '';
//
//   static final DateFormat _dt = DateFormat('MMM dd, yyyy hh:mm a');
//   String _fmt(DateTime? d) => d == null ? '' : _dt.format(d);
//
//   /// Returns true (and hides the button) if cancelling is no longer allowed.
//   bool _cancelExpired() {
//     if (_order.canCancelNow) return false;
//     setState(() {});
//     AppSnackbar.error('The cancellation period for this order has ended.');
//     return true;
//   }
//
//   Future<void> _onCancelTap() async {
//     if (_cancelExpired()) return;
//
//     final reason = await showDialog<String>(
//       context: context,
//       barrierDismissible: false,
//       builder: (_) => _CancelReasonDialog(orderId: _order.orderId),
//     );
//     if (reason == null || !mounted || _cancelExpired()) return;
//
//     _reason = reason;
//     context
//         .read<OrderCancelBloc>()
//         .add(CancelOrderEvent(orderId: _order.orderId, reason: reason));
//   }
//
//   void _onCancelled(OrderCancelSuccessState s) {
//     final at = s.response.cancelledAt ?? DateTime.now();
//     setState(() {
//       _order = _order.copyWith(
//         status: 'cancelled',
//         canCancel: false,
//         cancelledAt: at,
//         cancelReason: _reason,
//         timeline: const [],
//       );
//     });
//     // update My Orders list (only if the list bloc is available)
//     try {
//       context.read<OrderBloc>().add(MarkOrderCancelledEvent(
//           orderId: _order.orderId, cancelledAt: at, reason: _reason));
//     } catch (_) {}
//     AppSnackbar.success(s.response.message.isEmpty
//         ? 'Order cancelled successfully.'
//         : s.response.message);
//   }
//
//   // ------------------------------------------------------------------
//   // build
//   // ------------------------------------------------------------------
//
//   @override
//   Widget build(BuildContext context) {
//     return BlocListener<OrderCancelBloc, OrderCancelState>(
//       listener: (context, state) {
//         if (state is OrderCancelSuccessState) _onCancelled(state);
//         if (state is OrderCancelFailureState) {
//           AppSnackbar.error(state.errorMessage);
//         }
//       },
//       child: Scaffold(
//         backgroundColor: AppColors.scaffoldBackground,
//         appBar: AppBar(
//           backgroundColor: AppColors.surface,
//           surfaceTintColor: Colors.transparent,
//           scrolledUnderElevation: 1,
//           elevation: 0,
//           systemOverlayStyle: SystemUiOverlayStyle.dark,
//           title: Text('Order #${_order.orderId}',
//               style: AppTextStyle.appBarTitle),
//         ),
//         body: ListView(
//           padding: const EdgeInsets.all(16),
//           children: [
//             _itemsAndTimelineCard(),
//             const SizedBox(height: 14),
//             _deliveryCard(),
//             const SizedBox(height: 14),
//             _priceCard(),
//             // ---- NEW: invoice download ----
//             InvoiceDownloadCard(order: _order),
//             if (_order.isPaid && !_order.isCancelled) const SizedBox(height: 14),
//
//             if (_order.isCancelled) _cancelledCard() else _cancelCard(),
//             const SizedBox(height: 14),
//             if (_order.isCancelled) _cancelledCard() else _cancelCard(),
//             if (_order.isCancelled || _order.canCancelNow)
//               const SizedBox(height: 14),
//             _helpCard(),
//             const SizedBox(height: 12),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ------------------------------------------------------------------
//   // cards
//   // ------------------------------------------------------------------
//
//   Widget _card({required Widget child, EdgeInsets? padding}) => Container(
//     width: double.infinity,
//     padding: padding ?? const EdgeInsets.all(16),
//     decoration: BoxDecoration(
//       color: AppColors.cardBackground,
//       borderRadius: BorderRadius.circular(16),
//       border: Border.all(color: AppColors.borderLight),
//       boxShadow: const [
//         BoxShadow(
//             color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
//       ],
//     ),
//     child: child,
//   );
//
//   Widget _title(String t) => Text(t,
//       style: AppTextStyle.labelLarge.copyWith(fontWeight: FontWeight.w700));
//
//   // ---- items + status + timeline ----
//   Widget _itemsAndTimelineCard() {
//     final steps = _order.effectiveTimeline;
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Flexible(
//                 child: Text(_order.orderNumber,
//                     overflow: TextOverflow.ellipsis,
//                     style: AppTextStyle.labelLarge
//                         .copyWith(fontWeight: FontWeight.w700)),
//               ),
//               const SizedBox(width: 8),
//               _badge(_order.statusLabel, _statusColor(_order)),
//             ],
//           ),
//           const SizedBox(height: 4),
//           Text(
//             'Placed on ${_order.orderDate != null ? Formatters.formatDateTime(_order.orderDate!) : _order.orderDateRaw}',
//             style: AppTextStyle.caption.copyWith(color: AppColors.textTertiary),
//           ),
//           if (_order.paymentStatusLabel.isNotEmpty) ...[
//             const SizedBox(height: 8),
//             PaymentStatusChip(order: _order),
//           ],
//           const Divider(height: 26),
//           ..._order.items.map(_itemRow),
//           const Divider(height: 26),
//           for (var i = 0; i < steps.length; i++)
//             _timelineRow(steps[i], isLast: i == steps.length - 1),
//         ],
//       ),
//     );
//   }
//
//   Widget _itemRow(OrderItemModel i) {
//     final meta = <String>[
//       if (i.hasColor) 'Color: ${i.color}',
//       if (i.hasSize) 'Size: ${i.size}',
//       'Qty: ${i.quantity}',
//     ].join('   ');
//     final price = i.lineTotal ?? i.sellingPrice;
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 12),
//       child: GestureDetector(
//         behavior: HitTestBehavior.opaque,
//         onTap: i.productId <= 0
//             ? null
//             : () => context.push(AppRouter.productPath(i.productId)),
//         child: Row(
//           children: [
//             ClipRRect(
//               borderRadius: BorderRadius.circular(10),
//               child: SizedBox(
//                 width: 64,
//                 height: 72,
//                 child: NetworkImageWithFallback(
//                     imageUrl: i.image, fit: BoxFit.cover),
//               ),
//             ),
//             const SizedBox(width: 12),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(i.productName,
//                       maxLines: 2,
//                       overflow: TextOverflow.ellipsis,
//                       style: AppTextStyle.bodySmall
//                           .copyWith(fontWeight: FontWeight.w700)),
//                   if (price != null) ...[
//                     const SizedBox(height: 3),
//                     Text(Formatters.formatPrice(price, showDecimals: true),
//                         style: AppTextStyle.labelLarge
//                             .copyWith(fontWeight: FontWeight.w800)),
//                   ],
//                   const SizedBox(height: 3),
//                   Text(meta, style: AppTextStyle.caption),
//                 ],
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _timelineRow(TimelineStep s, {required bool isLast}) {
//     final isCancelStep = s.key == 'cancelled';
//     final color = !s.done
//         ? AppColors.border
//         : (isCancelStep ? AppColors.error : AppColors.success);
//
//     return IntrinsicHeight(
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.stretch,
//         children: [
//           SizedBox(
//             width: 22,
//             child: Column(
//               children: [
//                 const SizedBox(height: 3),
//                 Container(
//                   width: 14,
//                   height: 14,
//                   decoration: BoxDecoration(
//                     color: color,
//                     shape: BoxShape.circle,
//                     border: Border.all(
//                         color: color.withValues(alpha: 0.25), width: 3),
//                   ),
//                 ),
//                 if (!isLast)
//                   Expanded(
//                       child: Container(width: 2, color: AppColors.divider)),
//               ],
//             ),
//           ),
//           const SizedBox(width: 10),
//           Expanded(
//             child: Padding(
//               padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(s.label,
//                       style: AppTextStyle.labelLarge.copyWith(
//                           fontWeight: FontWeight.w700,
//                           color: s.done
//                               ? AppColors.textPrimary
//                               : AppColors.textSecondary)),
//                   const SizedBox(height: 2),
//                   Text(s.description, style: AppTextStyle.caption),
//                   if (s.done && s.at != null)
//                     Padding(
//                       padding: const EdgeInsets.only(top: 2),
//                       child: Text(_fmt(s.at),
//                           style: AppTextStyle.caption
//                               .copyWith(color: AppColors.textTertiary)),
//                     ),
//                 ],
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ---- delivery ----
//   Widget _deliveryCard() {
//     final sh = _order.shipping;
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _title('Delivery details'),
//           const SizedBox(height: 12),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(Icons.location_on_rounded,
//                   size: 20, color: AppColors.error),
//               const SizedBox(width: 10),
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (sh != null && sh.name.isNotEmpty)
//                       Text(sh.name,
//                           style: AppTextStyle.bodySmall
//                               .copyWith(fontWeight: FontWeight.w700)),
//                     Text(
//                       sh != null && sh.addressLine.trim().isNotEmpty
//                           ? sh.addressLine
//                           : _order.shippingAddress,
//                       style: AppTextStyle.bodySmall,
//                     ),
//                   ],
//                 ),
//               ),
//             ],
//           ),
//           if (sh != null && sh.phone.isNotEmpty) ...[
//             const Divider(height: 24),
//             Row(
//               children: [
//                 const Icon(Icons.person_rounded,
//                     size: 20, color: AppColors.primary),
//                 const SizedBox(width: 10),
//                 Text(sh.phone, style: AppTextStyle.bodySmall),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   // ---- price ----
//   Widget _priceCard() {
//     final p = _order.priceDetails;
//     String money(double v) => Formatters.formatPrice(v, showDecimals: true);
//
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _title('Price details'),
//           const SizedBox(height: 12),
//           if (p != null) ...[
//             _kv('Listing price', money(p.listing)),
//             _kv('Selling price', money(p.selling)),
//             _kv('Other discount', '-${money(p.discount)}',
//                 valueColor: AppColors.success),
//             const Divider(height: 22),
//             _kv('Total amount', money(p.total), bold: true),
//           ] else
//             _kv('Total amount', money(_order.totalPrice), bold: true),
//           const Divider(height: 22),
//           if (_order.paymentMethodLabel.isNotEmpty)
//             _kv('Payment method', _order.paymentMethodLabel, bold: true),
//           if (_order.paymentStatusLabel.isNotEmpty)
//             Padding(
//               padding: const EdgeInsets.only(top: 8),
//               child: Row(
//                 mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                 children: [
//                   Text('Payment status', style: AppTextStyle.bodySmall),
//                   PaymentStatusChip(order: _order),
//                 ],
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   Widget _kv(String k, String v, {bool bold = false, Color? valueColor}) =>
//       Padding(
//         padding: const EdgeInsets.symmetric(vertical: 4),
//         child: Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Text(k,
//                 style: AppTextStyle.bodySmall.copyWith(
//                     fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
//             Text(v,
//                 style: AppTextStyle.bodySmall.copyWith(
//                     fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
//                     color: valueColor)),
//           ],
//         ),
//       );
//
//   // ---- cancel (only when allowed) ----
//   Widget _cancelCard() {
//     if (!_order.canCancelNow) return const SizedBox.shrink();
//
//     final text = _order.cancelMessage.trim().isNotEmpty
//         ? _order.cancelMessage
//         : 'You can cancel this order until ${_fmt(_order.cancelDeadline)}. '
//         'Refund will be processed manually.';
//
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _title('Cancel order'),
//           const SizedBox(height: 6),
//           Text(text, style: AppTextStyle.caption),
//           const SizedBox(height: 14),
//           BlocBuilder<OrderCancelBloc, OrderCancelState>(
//             builder: (context, state) {
//               final loading = state is OrderCancelLoadingState;
//               return SizedBox(
//                 width: double.infinity,
//                 height: 46,
//                 child: ElevatedButton(
//                   onPressed: loading ? null : _onCancelTap,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: AppColors.error,
//                     foregroundColor: Colors.white,
//                     shape: RoundedRectangleBorder(
//                         borderRadius: BorderRadius.circular(12)),
//                   ),
//                   child: loading
//                       ? const SizedBox(
//                     width: 20,
//                     height: 20,
//                     child: CircularProgressIndicator(
//                         strokeWidth: 2, color: Colors.white),
//                   )
//                       : const Text('Cancel Order'),
//                 ),
//               );
//             },
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ---- shown after cancel ----
//   Widget _cancelledCard() {
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(Icons.cancel_rounded,
//                   size: 20, color: AppColors.error),
//               const SizedBox(width: 8),
//               _title('Order cancelled'),
//             ],
//           ),
//           const SizedBox(height: 10),
//           if (_order.cancelledAt != null)
//             _kv('Cancelled on', _fmt(_order.cancelledAt)),
//           if (_order.cancelReason.trim().isNotEmpty)
//             _kv('Reason', _order.cancelReason),
//           if (_order.hasRefundInfo)
//             _kv('Refund', _order.refundStatus, bold: true),
//           if (_order.isPaid && !_order.hasRefundInfo)
//             Padding(
//               padding: const EdgeInsets.only(top: 6),
//               child: Text('Your refund will be processed manually.',
//                   style: AppTextStyle.caption),
//             ),
//         ],
//       ),
//     );
//   }
//
//   // ---- help ----
//   Widget _helpCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: AppColors.primary,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         children: [
//           const Icon(Icons.chat_bubble_outline_rounded,
//               color: Colors.white, size: 26),
//           const SizedBox(height: 8),
//           Text('Need help with this order?',
//               style: AppTextStyle.labelLarge.copyWith(
//                   color: Colors.white, fontWeight: FontWeight.w800)),
//           const SizedBox(height: 4),
//           Text(
//             'For any other queries about order #${_order.orderId}, please visit our contact page.',
//             textAlign: TextAlign.center,
//             style: AppTextStyle.caption.copyWith(color: Colors.white70),
//           ),
//           const SizedBox(height: 12),
//           SizedBox(
//             width: double.infinity,
//             height: 44,
//             child: ElevatedButton.icon(
//               onPressed: () => context.push(AppRouter.enquiry),
//               icon: const Icon(Icons.arrow_forward, size: 16),
//               label: const Text('Go to Contact Page'),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 foregroundColor: AppColors.primary,
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   // ---- helpers ----
//   Color _statusColor(OrderModel o) {
//     switch (o.statusLower) {
//       case 'delivered':
//         return AppColors.success;
//       case 'shipped':
//         return AppColors.info;
//       case 'confirmed':
//       case 'processing':
//         return AppColors.warning;
//       case 'cancelled':
//         return AppColors.error;
//       default:
//         return AppColors.textSecondary;
//     }
//   }
//
//   Widget _badge(String label, Color color) => Container(
//     padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//     decoration: BoxDecoration(
//       color: color.withValues(alpha: 0.12),
//       borderRadius: BorderRadius.circular(6),
//     ),
//     child: Text(label.toUpperCase(),
//         style: AppTextStyle.badgeText
//             .copyWith(color: color, fontWeight: FontWeight.w700)),
//   );
// }
//
// // ======================================================================
// // Cancel reason dialog  (returns the chosen reason, or null if closed)
// // ======================================================================
// class _CancelReasonDialog extends StatefulWidget {
//   final int orderId;
//   const _CancelReasonDialog({required this.orderId});
//
//   @override
//   State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
// }
//
// class _CancelReasonDialogState extends State<_CancelReasonDialog> {
//   static const _reasons = [
//     'Changed my mind',
//     'Found cheaper price elsewhere',
//     'Delivery time too long',
//     'Ordered by mistake',
//     'No longer needed',
//     'Other',
//   ];
//
//   String? _selected;
//   final _other = TextEditingController();
//
//   @override
//   void dispose() {
//     _other.dispose();
//     super.dispose();
//   }
//
//   void _confirm() {
//     final sel = _selected;
//     if (sel == null) return;
//     final extra = _other.text.trim();
//     Navigator.of(context).pop(sel == 'Other' && extra.isNotEmpty ? extra : sel);
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
//       backgroundColor: AppColors.surface,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Expanded(
//                   child: Text('Cancel Order #${widget.orderId}',
//                       style: AppTextStyle.sectionHeading),
//                 ),
//                 IconButton(
//                   onPressed: () => Navigator.of(context).pop(),
//                   icon: const Icon(Icons.close_rounded),
//                   style: IconButton.styleFrom(
//                       backgroundColor: AppColors.surfaceVariant),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 6),
//             Text('Please select a reason:', style: AppTextStyle.bodySmall),
//             const SizedBox(height: 6),
//             ..._reasons.map((r) {
//               final on = _selected == r;
//               return InkWell(
//                 borderRadius: BorderRadius.circular(8),
//                 onTap: () => setState(() => _selected = r),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 10),
//                   child: Row(
//                     children: [
//                       Icon(
//                         on
//                             ? Icons.radio_button_checked
//                             : Icons.radio_button_unchecked,
//                         size: 20,
//                         color: on ? AppColors.primary : AppColors.textTertiary,
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(child: Text(r, style: AppTextStyle.bodyMedium)),
//                     ],
//                   ),
//                 ),
//               );
//             }),
//             if (_selected == 'Other') ...[
//               const SizedBox(height: 4),
//               TextField(
//                 controller: _other,
//                 maxLength: 200,
//                 maxLines: 2,
//                 decoration: InputDecoration(
//                   hintText: 'Tell us more (optional)',
//                   border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(10)),
//                 ),
//               ),
//             ],
//             const SizedBox(height: 12),
//             Row(
//               children: [
//                 Expanded(
//                   child: SizedBox(
//                     height: 46,
//                     child: ElevatedButton(
//                       onPressed: () => Navigator.of(context).pop(),
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.textSecondary,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                       ),
//                       child: const Text('Close'),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: SizedBox(
//                     height: 46,
//                     child: ElevatedButton(
//                       onPressed: _selected == null ? null : _confirm,
//                       style: ElevatedButton.styleFrom(
//                         backgroundColor: AppColors.error,
//                         foregroundColor: Colors.white,
//                         shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12)),
//                       ),
//                       child: const Text('Confirm Cancel'),
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../bloc/myorders/myorders_bloc.dart';
import '../bloc/myorders/myorders_event.dart';
import '../bloc/ordercancel/ordercancel_bloc.dart';
import '../bloc/ordercancel/ordercancel_event.dart';
import '../bloc/ordercancel/ordercancel_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../core/utils/formatters.dart';
import '../data/models/ordersmodel.dart';
import '../router/app_router.dart';
import '../widgets/appsnackbar.dart';
import '../widgets/network_image_with_fallback.dart';
import '../widgets/paymentstatuschip.dart';
import 'invoice_servicescreen.dart';

class OrderDetailsScreen extends StatelessWidget {
  final OrderModel order;
  const OrderDetailsScreen({super.key, required this.order});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<OrderCancelBloc>(
      create: (_) => OrderCancelBloc(),
      child: _OrderDetailsView(order: order),
    );
  }
}

class _OrderDetailsView extends StatefulWidget {
  final OrderModel order;
  const _OrderDetailsView({required this.order});

  @override
  State<_OrderDetailsView> createState() => _OrderDetailsViewState();
}

class _OrderDetailsViewState extends State<_OrderDetailsView> {
  late OrderModel _order = widget.order;
  String _reason = '';

  static final DateFormat _dt = DateFormat('MMM dd, yyyy hh:mm a');
  String _fmt(DateTime? d) => d == null ? '' : _dt.format(d);

  /// Returns true (and hides the button) if cancelling is no longer allowed.
  bool _cancelExpired() {
    if (_order.canCancelNow) return false;
    setState(() {});
    AppSnackbar.error('The cancellation period for this order has ended.');
    return true;
  }

  Future<void> _onCancelTap() async {
    if (_cancelExpired()) return;

    final reason = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _CancelReasonDialog(orderId: _order.orderId),
    );
    if (reason == null || !mounted || _cancelExpired()) return;

    _reason = reason;
    context
        .read<OrderCancelBloc>()
        .add(CancelOrderEvent(orderId: _order.orderId, reason: reason));
  }

  void _onCancelled(OrderCancelSuccessState s) {
    final at = s.response.cancelledAt ?? DateTime.now();
    setState(() {
      _order = _order.copyWith(
        status: 'cancelled',
        canCancel: false,
        cancelledAt: at,
        cancelReason: _reason,
        timeline: const [],
      );
    });
    // update My Orders list (only if the list bloc is available)
    try {
      context.read<OrderBloc>().add(MarkOrderCancelledEvent(
          orderId: _order.orderId, cancelledAt: at, reason: _reason));
    } catch (_) {}
    AppSnackbar.success(s.response.message.isEmpty
        ? 'Order cancelled successfully.'
        : s.response.message);
  }

  // ------------------------------------------------------------------
  // build
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    // Height of the system navigation bar (edge-to-edge on Android 15+),
    // so the last card is never hidden behind it.
    final bottomInset = MediaQuery.of(context).viewPadding.bottom;

    return BlocListener<OrderCancelBloc, OrderCancelState>(
      listener: (context, state) {
        if (state is OrderCancelSuccessState) _onCancelled(state);
        if (state is OrderCancelFailureState) {
          AppSnackbar.error(state.errorMessage);
        }
      },
      child: Scaffold(
        backgroundColor: AppColors.scaffoldBackground,
        appBar: AppBar(
          backgroundColor: AppColors.surface,
          surfaceTintColor: Colors.transparent,
          scrolledUnderElevation: 1,
          elevation: 0,
          systemOverlayStyle: SystemUiOverlayStyle.dark,
          title: Text('Order #${_order.orderId}',
              style: AppTextStyle.appBarTitle),
        ),
        body: ListView(
          padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
          children: [
            _itemsAndTimelineCard(),
            const SizedBox(height: 14),
            _deliveryCard(),
            const SizedBox(height: 14),
            _priceCard(),
            // ---- invoice download ----
            InvoiceDownloadCard(order: _order),
            if (_order.isPaid && !_order.isCancelled) const SizedBox(height: 14),

            // ---- cancelled / cancel (built ONCE) ----
            if (_order.isCancelled) ...[
              const SizedBox(height: 14),
              _cancelledCard(),
            ] else if (_order.canCancelNow) ...[
              if (!_order.isPaid) const SizedBox(height: 14),
              _cancelCard(),
            ],

            const SizedBox(height: 14),
            _helpCard(),
          ],
        ),
      ),
    );
  }

  // ------------------------------------------------------------------
  // cards
  // ------------------------------------------------------------------

  Widget _card({required Widget child, EdgeInsets? padding}) => Container(
    width: double.infinity,
    padding: padding ?? const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AppColors.cardBackground,
      borderRadius: BorderRadius.circular(16),
      border: Border.all(color: AppColors.borderLight),
      boxShadow: const [
        BoxShadow(
            color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
      ],
    ),
    child: child,
  );

  Widget _title(String t) => Text(t,
      style: AppTextStyle.labelLarge.copyWith(fontWeight: FontWeight.w700));

  // ---- items + status + timeline ----
  Widget _itemsAndTimelineCard() {
    final steps = _order.effectiveTimeline;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(_order.orderNumber,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyle.labelLarge
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
              const SizedBox(width: 8),
              _badge(_order.statusLabel, _statusColor(_order)),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Placed on ${_order.orderDate != null ? Formatters.formatDateTime(_order.orderDate!) : _order.orderDateRaw}',
            style: AppTextStyle.caption.copyWith(color: AppColors.textTertiary),
          ),
          if (_order.paymentStatusLabel.isNotEmpty) ...[
            const SizedBox(height: 8),
            PaymentStatusChip(order: _order),
          ],
          const Divider(height: 26),
          ..._order.items.map(_itemRow),
          const Divider(height: 26),
          for (var i = 0; i < steps.length; i++)
            _timelineRow(steps[i], isLast: i == steps.length - 1),
        ],
      ),
    );
  }

  Widget _itemRow(OrderItemModel i) {
    final meta = <String>[
      if (i.hasColor) 'Color: ${i.color}',
      if (i.hasSize) 'Size: ${i.size}',
      'Qty: ${i.quantity}',
    ].join('   ');
    final price = i.lineTotal ?? i.sellingPrice;

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: i.productId <= 0
            ? null
            : () => context.push(AppRouter.productPath(i.productId)),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: SizedBox(
                width: 64,
                height: 72,
                child: NetworkImageWithFallback(
                    imageUrl: i.image, fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(i.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyle.bodySmall
                          .copyWith(fontWeight: FontWeight.w700)),
                  if (price != null) ...[
                    const SizedBox(height: 3),
                    Text(Formatters.formatPrice(price, showDecimals: true),
                        style: AppTextStyle.labelLarge
                            .copyWith(fontWeight: FontWeight.w800)),
                  ],
                  const SizedBox(height: 3),
                  Text(meta, style: AppTextStyle.caption),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _timelineRow(TimelineStep s, {required bool isLast}) {
    final isCancelStep = s.key == 'cancelled';
    final color = !s.done
        ? AppColors.border
        : (isCancelStep ? AppColors.error : AppColors.success);

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 22,
            child: Column(
              children: [
                const SizedBox(height: 3),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                    border: Border.all(
                        color: color.withValues(alpha: 0.25), width: 3),
                  ),
                ),
                if (!isLast)
                  Expanded(
                      child: Container(width: 2, color: AppColors.divider)),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(s.label,
                      style: AppTextStyle.labelLarge.copyWith(
                          fontWeight: FontWeight.w700,
                          color: s.done
                              ? AppColors.textPrimary
                              : AppColors.textSecondary)),
                  const SizedBox(height: 2),
                  Text(s.description, style: AppTextStyle.caption),
                  if (s.done && s.at != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(_fmt(s.at),
                          style: AppTextStyle.caption
                              .copyWith(color: AppColors.textTertiary)),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- delivery ----
  Widget _deliveryCard() {
    final sh = _order.shipping;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Delivery details'),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(Icons.location_on_rounded,
                  size: 20, color: AppColors.error),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (sh != null && sh.name.isNotEmpty)
                      Text(sh.name,
                          style: AppTextStyle.bodySmall
                              .copyWith(fontWeight: FontWeight.w700)),
                    Text(
                      sh != null && sh.addressLine.trim().isNotEmpty
                          ? sh.addressLine
                          : _order.shippingAddress,
                      style: AppTextStyle.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (sh != null && sh.phone.isNotEmpty) ...[
            const Divider(height: 24),
            Row(
              children: [
                const Icon(Icons.person_rounded,
                    size: 20, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(sh.phone, style: AppTextStyle.bodySmall),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // ---- price ----
  Widget _priceCard() {
    final p = _order.priceDetails;
    String money(double v) => Formatters.formatPrice(v, showDecimals: true);

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Price details'),
          const SizedBox(height: 12),
          if (p != null) ...[
            _kv('Listing price', money(p.listing)),
            _kv('Selling price', money(p.selling)),
            _kv('Other discount', '-${money(p.discount)}',
                valueColor: AppColors.success),
            const Divider(height: 22),
            _kv('Total amount', money(p.total), bold: true),
          ] else
            _kv('Total amount', money(_order.totalPrice), bold: true),
          const Divider(height: 22),
          if (_order.paymentMethodLabel.isNotEmpty)
            _kv('Payment method', _order.paymentMethodLabel, bold: true),
          if (_order.paymentStatusLabel.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Payment status', style: AppTextStyle.bodySmall),
                  PaymentStatusChip(order: _order),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _kv(String k, String v, {bool bold = false, Color? valueColor}) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(k,
                style: AppTextStyle.bodySmall.copyWith(
                    fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
            Text(v,
                style: AppTextStyle.bodySmall.copyWith(
                    fontWeight: bold ? FontWeight.w800 : FontWeight.w600,
                    color: valueColor)),
          ],
        ),
      );

  // ---- cancel (only when allowed) ----
  Widget _cancelCard() {
    if (!_order.canCancelNow) return const SizedBox.shrink();

    final text = _order.cancelMessage.trim().isNotEmpty
        ? _order.cancelMessage
        : 'You can cancel this order until ${_fmt(_order.cancelDeadline)}. '
        'Refund will be processed manually.';

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _title('Cancel order'),
          const SizedBox(height: 6),
          Text(text, style: AppTextStyle.caption),
          const SizedBox(height: 14),
          BlocBuilder<OrderCancelBloc, OrderCancelState>(
            builder: (context, state) {
              final loading = state is OrderCancelLoadingState;
              return SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: loading ? null : _onCancelTap,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.error,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: loading
                      ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                        strokeWidth: 2, color: Colors.white),
                  )
                      : const Text('Cancel Order'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // ---- shown after cancel ----
  Widget _cancelledCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.cancel_rounded,
                  size: 20, color: AppColors.error),
              const SizedBox(width: 8),
              _title('Order cancelled'),
            ],
          ),
          const SizedBox(height: 10),
          if (_order.cancelledAt != null)
            _kv('Cancelled on', _fmt(_order.cancelledAt)),
          if (_order.cancelReason.trim().isNotEmpty)
            _kv('Reason', _order.cancelReason),
          if (_order.hasRefundInfo)
            _kv('Refund', _order.refundStatus, bold: true),
          if (_order.isPaid && !_order.hasRefundInfo)
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text('Your refund will be processed manually.',
                  style: AppTextStyle.caption),
            ),
        ],
      ),
    );
  }

  // ---- help ----
  Widget _helpCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          const Icon(Icons.chat_bubble_outline_rounded,
              color: Colors.white, size: 26),
          const SizedBox(height: 8),
          Text('Need help with this order?',
              style: AppTextStyle.labelLarge.copyWith(
                  color: Colors.white, fontWeight: FontWeight.w800)),
          const SizedBox(height: 4),
          Text(
            'For any other queries about order #${_order.orderId}, please visit our contact page.',
            textAlign: TextAlign.center,
            style: AppTextStyle.caption.copyWith(color: Colors.white70),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 44,
            child: ElevatedButton.icon(
              onPressed: () => context.push(AppRouter.enquiry),
              icon: const Icon(Icons.arrow_forward, size: 16),
              label: const Text('Go to Contact Page'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primary,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---- helpers ----
  Color _statusColor(OrderModel o) {
    switch (o.statusLower) {
      case 'delivered':
        return AppColors.success;
      case 'shipped':
        return AppColors.info;
      case 'confirmed':
      case 'processing':
        return AppColors.warning;
      case 'cancelled':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }

  Widget _badge(String label, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.12),
      borderRadius: BorderRadius.circular(6),
    ),
    child: Text(label.toUpperCase(),
        style: AppTextStyle.badgeText
            .copyWith(color: color, fontWeight: FontWeight.w700)),
  );
}

// ======================================================================
// Cancel reason dialog  (returns the chosen reason, or null if closed)
// ======================================================================
class _CancelReasonDialog extends StatefulWidget {
  final int orderId;
  const _CancelReasonDialog({required this.orderId});

  @override
  State<_CancelReasonDialog> createState() => _CancelReasonDialogState();
}

class _CancelReasonDialogState extends State<_CancelReasonDialog> {
  static const _reasons = [
    'Changed my mind',
    'Found cheaper price elsewhere',
    'Delivery time too long',
    'Ordered by mistake',
    'No longer needed',
    'Other',
  ];

  String? _selected;
  final _other = TextEditingController();

  @override
  void dispose() {
    _other.dispose();
    super.dispose();
  }

  void _confirm() {
    final sel = _selected;
    if (sel == null) return;
    final extra = _other.text.trim();
    Navigator.of(context).pop(sel == 'Other' && extra.isNotEmpty ? extra : sel);
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      backgroundColor: AppColors.surface,
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Cancel Order #${widget.orderId}',
                      style: AppTextStyle.sectionHeading),
                ),
                IconButton(
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(Icons.close_rounded),
                  style: IconButton.styleFrom(
                      backgroundColor: AppColors.surfaceVariant),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text('Please select a reason:', style: AppTextStyle.bodySmall),
            const SizedBox(height: 6),
            ..._reasons.map((r) {
              final on = _selected == r;
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () => setState(() => _selected = r),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      Icon(
                        on
                            ? Icons.radio_button_checked
                            : Icons.radio_button_unchecked,
                        size: 20,
                        color: on ? AppColors.primary : AppColors.textTertiary,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(r, style: AppTextStyle.bodyMedium)),
                    ],
                  ),
                ),
              );
            }),
            if (_selected == 'Other') ...[
              const SizedBox(height: 4),
              TextField(
                controller: _other,
                maxLength: 200,
                maxLines: 2,
                decoration: InputDecoration(
                  hintText: 'Tell us more (optional)',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(context).pop(),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.textSecondary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Close'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 46,
                    child: ElevatedButton(
                      onPressed: _selected == null ? null : _confirm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.error,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('Confirm Cancel'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}