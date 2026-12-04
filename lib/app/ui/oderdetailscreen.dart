// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import '../bloc/myorders/myorders_bloc.dart';
// import '../bloc/myorders/myorders_event.dart';
// import '../bloc/myorders/myorders_state.dart';
// import '../core/theme/app_colors.dart';
// import '../core/theme/app_text_style.dart';
// import '../core/utils/formatters.dart';
// import '../data/models/ordersmodel.dart';
// import '../router/app_router.dart';
// import '../widgets/network_image_with_fallback.dart';
//
// /// Order details page (same layout as the website):
// /// items + timeline, delivery details, price details, cancel order, help.
// class OrderDetailsScreen extends StatelessWidget {
//   /// Used until the bloc has a newer copy of the same order.
//   final OrderModel order;
//   const OrderDetailsScreen({super.key, required this.order});
//
//   static const List<String> cancelReasons = [
//     'Changed my mind',
//     'Found cheaper price elsewhere',
//     'Delivery time too long',
//     'Ordered by mistake',
//     'No longer needed',
//     'Other',
//   ];
//
//   // ------------------------------------------------------------------
//   // helpers
//   // ------------------------------------------------------------------
//
//   OrderModel _latest(OrderState state) {
//     if (state is OrderLoadedState) {
//       for (final o in state.orders) {
//         if (o.orderId == order.orderId) return o;
//       }
//     }
//     return order;
//   }
//
//   Color _paymentColor(String status) {
//     switch (status.toLowerCase()) {
//       case 'paid':
//         return AppColors.success;
//       case 'failed':
//         return AppColors.error;
//       case 'pending':
//         return AppColors.warning;
//       case 'refunded':
//         return AppColors.info;
//       default:
//         return AppColors.textSecondary;
//     }
//   }
//
//   Color _statusColor(String status) {
//     switch (status.toLowerCase()) {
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
//   void _snack(BuildContext context, String msg, Color color) {
//     ScaffoldMessenger.of(context)
//       ..hideCurrentSnackBar()
//       ..showSnackBar(SnackBar(
//         content: Text(msg),
//         backgroundColor: color,
//         behavior: SnackBarBehavior.floating,
//       ));
//   }
//
//   Future<void> _askCancel(BuildContext context, OrderModel o) async {
//     final bloc = context.read<OrderBloc>();
//     final reason = await showDialog<String>(
//       context: context,
//       builder: (_) => _CancelDialog(orderNumber: o.orderNumber),
//     );
//     if (reason == null || reason.trim().isEmpty) return;
//     bloc.add(CancelOrderEvent(orderId: o.orderId, reason: reason.trim()));
//   }
//
//   // ------------------------------------------------------------------
//   // build
//   // ------------------------------------------------------------------
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.scaffoldBackground,
//       appBar: AppBar(
//         backgroundColor: AppColors.surface,
//         surfaceTintColor: Colors.transparent,
//         scrolledUnderElevation: 1,
//         elevation: 0,
//         systemOverlayStyle: SystemUiOverlayStyle.dark,
//         title: Text('Order Details', style: AppTextStyle.appBarTitle),
//       ),
//       body: BlocConsumer<OrderBloc, OrderState>(
//         listener: (context, state) {
//           if (state is OrderCancelSuccessState &&
//               state.orderId == order.orderId) {
//             _snack(context, state.message, AppColors.success);
//           } else if (state is OrderCancelFailureState &&
//               state.orderId == order.orderId) {
//             _snack(context, state.message, AppColors.error);
//           }
//         },
//         builder: (context, state) {
//           final o = _latest(state);
//           final cancelling =
//               state is OrderCancellingState && state.orderId == o.orderId;
//
//           return ListView(
//             padding: const EdgeInsets.all(16),
//             children: [
//               _itemsAndTimeline(o),
//               const SizedBox(height: 14),
//               _deliveryCard(o),
//               const SizedBox(height: 14),
//               _priceCard(o),
//               const SizedBox(height: 14),
//               _cancelCard(context, o, cancelling),
//               _helpCard(context, o),
//             ],
//           );
//         },
//       ),
//     );
//   }
//
//   // ------------------------------------------------------------------
//   // cards
//   // ------------------------------------------------------------------
//
//   Widget _card({required Widget child, Color? color, EdgeInsets? padding}) =>
//       Container(
//         width: double.infinity,
//         padding: padding ?? const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: color ?? AppColors.cardBackground,
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: AppColors.borderLight),
//           boxShadow: const [
//             BoxShadow(
//                 color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
//           ],
//         ),
//         child: child,
//       );
//
//   Widget _title(String t) => Padding(
//     padding: const EdgeInsets.only(bottom: 12),
//     child: Text(t,
//         style: AppTextStyle.labelLarge
//             .copyWith(fontWeight: FontWeight.w800, fontSize: 16)),
//   );
//
//   String _itemMeta(OrderItemModel i) {
//     final parts = <String>[
//       if (i.hasColor) 'Color: ${i.color}',
//       if (i.hasSize) 'Size: ${i.size}',
//       'Qty: ${i.quantity}',
//     ];
//     return parts.join('   ');
//   }
//
//   // ---- items + timeline ----
//   Widget _itemsAndTimeline(OrderModel o) {
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           // order number + status
//           Row(
//             children: [
//               Expanded(
//                 child: Text(o.orderNumber,
//                     style: AppTextStyle.caption
//                         .copyWith(color: AppColors.textTertiary)),
//               ),
//               _statusBadge(o),
//             ],
//           ),
//           const SizedBox(height: 10),
//           ...o.items.map((i) => _itemRow(i)),
//           const Divider(height: 28),
//           _timeline(o.effectiveTimeline),
//         ],
//       ),
//     );
//   }
//
//   Widget _statusBadge(OrderModel o) {
//     final color = _statusColor(o.status);
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
//       decoration: BoxDecoration(
//         color: color.withValues(alpha: 0.12),
//         borderRadius: BorderRadius.circular(6),
//       ),
//       child: Text(o.statusLabel.toUpperCase(),
//           style: AppTextStyle.badgeText
//               .copyWith(color: color, fontWeight: FontWeight.w700)),
//     );
//   }
//
//   Widget _itemRow(OrderItemModel i) {
//     final price = i.sellingPrice ?? i.lineTotal;
//     return Builder(
//       builder: (context) => Padding(
//         padding: const EdgeInsets.only(bottom: 12),
//         child: InkWell(
//           onTap: i.productId > 0
//               ? () => context.push(AppRouter.productPath(i.productId))
//               : null,
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Expanded(
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(i.productName,
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                         style: AppTextStyle.labelLarge.copyWith(
//                             fontWeight: FontWeight.w800, fontSize: 16)),
//                     if (price != null) ...[
//                       const SizedBox(height: 6),
//                       Text(Formatters.formatPrice(price, showDecimals: true),
//                           style: AppTextStyle.productPriceLarge),
//                     ],
//                     const SizedBox(height: 6),
//                     Text(_itemMeta(i), style: AppTextStyle.caption),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               ClipRRect(
//                 borderRadius: BorderRadius.circular(12),
//                 child: SizedBox(
//                   width: 70,
//                   height: 70,
//                   child: NetworkImageWithFallback(
//                       imageUrl: i.image, fit: BoxFit.cover),
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _timeline(List<TimelineStep> steps) {
//     return Column(
//       children: List.generate(steps.length, (idx) {
//         final s = steps[idx];
//         final last = idx == steps.length - 1;
//         final isCancel = s.key == 'cancelled';
//         final dot = !s.done
//             ? AppColors.border
//             : isCancel
//             ? AppColors.error
//             : AppColors.success;
//         final nextDone = !last && steps[idx + 1].done && s.done;
//         final line = nextDone ? AppColors.success : AppColors.border;
//
//         return IntrinsicHeight(
//           child: Row(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               SizedBox(
//                 width: 24,
//                 child: Column(
//                   children: [
//                     Container(
//                       width: 20,
//                       height: 20,
//                       alignment: Alignment.center,
//                       decoration: BoxDecoration(
//                         shape: BoxShape.circle,
//                         color: dot.withValues(alpha: 0.18),
//                       ),
//                       child: Container(
//                         width: 10,
//                         height: 10,
//                         decoration:
//                         BoxDecoration(shape: BoxShape.circle, color: dot),
//                       ),
//                     ),
//                     if (!last)
//                       Expanded(
//                           child: Container(width: 2, color: line)),
//                   ],
//                 ),
//               ),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: Padding(
//                   padding: EdgeInsets.only(bottom: last ? 0 : 18),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(s.label,
//                           style: AppTextStyle.labelLarge.copyWith(
//                               fontWeight: FontWeight.w800,
//                               color: s.done
//                                   ? AppColors.textPrimary
//                                   : AppColors.textSecondary)),
//                       const SizedBox(height: 2),
//                       Text(s.description, style: AppTextStyle.caption),
//                       if (s.at != null)
//                         Padding(
//                           padding: const EdgeInsets.only(top: 2),
//                           child: Text(Formatters.formatDateTime(s.at!),
//                               style: AppTextStyle.caption.copyWith(
//                                   color: AppColors.textTertiary,
//                                   fontSize: 11)),
//                         ),
//                     ],
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         );
//       }),
//     );
//   }
//
//   // ---- delivery ----
//   Widget _deliveryCard(OrderModel o) {
//     final ship = o.shipping;
//     final hasShip = ship != null;
//
//     final line2 = hasShip
//         ? [ship.city, ship.state, ship.pincode]
//         .where((e) => e.trim().isNotEmpty)
//         .join(', ')
//         : '';
//
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _title('Delivery details'),
//           Row(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Icon(Icons.location_on,
//                   size: 20, color: Color(0xFFE91E63)),
//               const SizedBox(width: 12),
//               Expanded(
//                 child: hasShip
//                     ? Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     if (ship.address.trim().isNotEmpty)
//                       Text(ship.address,
//                           style: AppTextStyle.bodySmall
//                               .copyWith(fontWeight: FontWeight.w700)),
//                     if (line2.isNotEmpty)
//                       Text(line2,
//                           style: AppTextStyle.bodySmall
//                               .copyWith(fontWeight: FontWeight.w700)),
//                     if (ship.country.trim().isNotEmpty)
//                       Text(ship.country, style: AppTextStyle.bodySmall),
//                   ],
//                 )
//                     : Text(o.shippingAddress, style: AppTextStyle.bodySmall),
//               ),
//             ],
//           ),
//           if (hasShip && ship.name.trim().isNotEmpty) ...[
//             const Divider(height: 24),
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 const Icon(Icons.person, size: 20, color: Color(0xFF5E2B97)),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(ship.name,
//                           style: AppTextStyle.bodySmall
//                               .copyWith(fontWeight: FontWeight.w700)),
//                       if (ship.phone.trim().isNotEmpty)
//                         Text(ship.phone, style: AppTextStyle.bodySmall),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   // ---- price ----
//   Widget _row(String k, Widget v, {bool bold = false}) => Padding(
//     padding: const EdgeInsets.symmetric(vertical: 6),
//     child: Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         Text(k,
//             style: bold
//                 ? AppTextStyle.labelLarge
//                 .copyWith(fontWeight: FontWeight.w800)
//                 : AppTextStyle.bodySmall),
//         v,
//       ],
//     ),
//   );
//
//   Widget _priceCard(OrderModel o) {
//     final pd = o.priceDetails;
//     String money(double v) => Formatters.formatPrice(v, showDecimals: true);
//
//     return _card(
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           _title('Price details'),
//           if (pd != null) ...[
//             _row('Listing price', Text(money(pd.listing), style: AppTextStyle.bodySmall)),
//             _row('Selling price', Text(money(pd.selling), style: AppTextStyle.bodySmall)),
//             _row(
//               'Other discount',
//               Text('-${money(pd.discount)}',
//                   style: AppTextStyle.bodySmall.copyWith(
//                       color: AppColors.success, fontWeight: FontWeight.w700)),
//             ),
//             const Divider(height: 22),
//           ],
//           _row(
//             'Total amount',
//             Text(money(pd?.total ?? o.totalPrice),
//                 style: AppTextStyle.labelLarge
//                     .copyWith(fontWeight: FontWeight.w800)),
//             bold: true,
//           ),
//           if (o.hasPaymentInfo) ...[
//             const Divider(height: 22),
//             if (o.paymentMethodLabel.isNotEmpty)
//               _row(
//                 'Payment method',
//                 Text(o.paymentMethodLabel,
//                     style: AppTextStyle.bodySmall
//                         .copyWith(fontWeight: FontWeight.w800)),
//               ),
//             if (o.paymentStatusLabel.isNotEmpty)
//               _row(
//                 'Payment status',
//                 Text(o.paymentStatusLabel,
//                     style: AppTextStyle.bodySmall.copyWith(
//                         color: _paymentColor(o.paymentStatus),
//                         fontWeight: FontWeight.w800)),
//               ),
//           ],
//         ],
//       ),
//     );
//   }
//
//   // ---- cancel ----
//   Widget _cancelCard(BuildContext context, OrderModel o, bool cancelling) {
//     // already cancelled -> summary
//     if (o.isCancelled) {
//       return Padding(
//         padding: const EdgeInsets.only(bottom: 14),
//         child: _card(
//           color: AppColors.errorLight,
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(children: [
//                 const Icon(Icons.cancel_outlined,
//                     size: 18, color: AppColors.error),
//                 const SizedBox(width: 6),
//                 Text(o.isPaymentFailed ? 'Payment failed' : 'Order cancelled',
//                     style: AppTextStyle.labelLarge.copyWith(
//                         color: AppColors.error, fontWeight: FontWeight.w800)),
//               ]),
//               if (o.cancelledAt != null) ...[
//                 const SizedBox(height: 6),
//                 Text('On ${Formatters.formatDateTime(o.cancelledAt!)}',
//                     style: AppTextStyle.caption),
//               ],
//               if (o.cancelReason.trim().isNotEmpty) ...[
//                 const SizedBox(height: 4),
//                 Text('Reason: ${o.cancelReason}',
//                     style: AppTextStyle.bodySmall),
//               ],
//               if (o.hasRefundInfo) ...[
//                 const SizedBox(height: 4),
//                 Text('Refund: ${o.refundStatus}',
//                     style: AppTextStyle.bodySmall
//                         .copyWith(fontWeight: FontWeight.w700)),
//               ],
//             ],
//           ),
//         ),
//       );
//     }
//
//     if (!o.canCancelNow) {
//       // show why it can't be cancelled, if the server said so
//       if (o.cancelMessage.trim().isEmpty || o.isDelivered) {
//         return const SizedBox.shrink();
//       }
//       return Padding(
//         padding: const EdgeInsets.only(bottom: 14),
//         child: _card(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _title('Cancel order'),
//               Text(o.cancelMessage, style: AppTextStyle.bodySmall),
//             ],
//           ),
//         ),
//       );
//     }
//
//     final msg = o.cancelMessage.trim().isNotEmpty
//         ? o.cancelMessage
//         : (o.cancelUntil != null
//         ? 'You can cancel this order before it is shipped, until '
//         '${Formatters.formatDateTime(o.cancelUntil!)}.'
//         : 'You can cancel this order before it is shipped.');
//
//     return Padding(
//       padding: const EdgeInsets.only(bottom: 14),
//       child: _card(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             _title('Cancel order'),
//             Text(msg, style: AppTextStyle.bodySmall),
//             const SizedBox(height: 14),
//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: cancelling ? null : () => _askCancel(context, o),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primary,
//                   foregroundColor: Colors.white,
//                   padding: const EdgeInsets.symmetric(vertical: 14),
//                   shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12)),
//                 ),
//                 child: cancelling
//                     ? const SizedBox(
//                     width: 18,
//                     height: 18,
//                     child: CircularProgressIndicator(
//                         strokeWidth: 2, color: Colors.white))
//                     : const Text('Cancel Order'),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   // ---- help ----
//   Widget _helpCard(BuildContext context, OrderModel o) {
//     return _card(
//       color: AppColors.primary,
//       padding: const EdgeInsets.all(20),
//       child: Column(
//         children: [
//           Container(
//             width: 44,
//             height: 44,
//             decoration: BoxDecoration(
//               shape: BoxShape.circle,
//               color: Colors.white.withValues(alpha: 0.18),
//             ),
//             child: const Icon(Icons.chat_bubble_outline,
//                 color: Colors.white, size: 20),
//           ),
//           const SizedBox(height: 12),
//           Text('Need help with this order?',
//               textAlign: TextAlign.center,
//               style: AppTextStyle.labelLarge
//                   .copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
//           const SizedBox(height: 6),
//           Text(
//               'For any other queries about order ${o.orderNumber}, please visit our contact page.',
//               textAlign: TextAlign.center,
//               style: AppTextStyle.caption
//                   .copyWith(color: Colors.white.withValues(alpha: 0.9))),
//           const SizedBox(height: 14),
//           SizedBox(
//             width: double.infinity,
//             child: ElevatedButton.icon(
//               onPressed: () => context.push(AppRouter.enquiry),
//               style: ElevatedButton.styleFrom(
//                 backgroundColor: Colors.white,
//                 foregroundColor: AppColors.primary,
//                 padding: const EdgeInsets.symmetric(vertical: 14),
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//               label: const Text('Go to Contact Page'),
//               icon: const Icon(Icons.arrow_forward, size: 16),
//               iconAlignment: IconAlignment.end,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
//
// // ---------------------------------------------------------------------------
// // reason dialog:  "Cancel Order #.." / "Please select a reason:"
// // ---------------------------------------------------------------------------
// class _CancelDialog extends StatefulWidget {
//   final String orderNumber;
//   const _CancelDialog({required this.orderNumber});
//
//   @override
//   State<_CancelDialog> createState() => _CancelDialogState();
// }
//
// class _CancelDialogState extends State<_CancelDialog> {
//   String? _selected;
//   final _other = TextEditingController();
//
//   bool get _isOther => _selected == 'Other';
//   String get _value => _isOther ? _other.text.trim() : (_selected ?? '');
//   bool get _valid => _selected != null && (!_isOther || _value.length >= 3);
//
//   @override
//   void dispose() {
//     _other.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Dialog(
//       backgroundColor: AppColors.surface,
//       insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
//       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//       child: SingleChildScrollView(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Expanded(
//                   child: Padding(
//                     padding: const EdgeInsets.only(top: 8),
//                     child: Text('Cancel Order ${widget.orderNumber}',
//                         style: AppTextStyle.labelLarge.copyWith(
//                             fontWeight: FontWeight.w800, fontSize: 20)),
//                   ),
//                 ),
//                 InkWell(
//                   onTap: () => Navigator.pop(context),
//                   borderRadius: BorderRadius.circular(10),
//                   child: Container(
//                     padding: const EdgeInsets.all(8),
//                     decoration: BoxDecoration(
//                       color: AppColors.surfaceVariant,
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                     child: const Icon(Icons.close, size: 20),
//                   ),
//                 ),
//               ],
//             ),
//             const SizedBox(height: 14),
//             Text('Please select a reason:', style: AppTextStyle.bodySmall),
//             const SizedBox(height: 6),
//             ...OrderDetailsScreen.cancelReasons.map((r) {
//               final sel = r == _selected;
//               return InkWell(
//                 onTap: () => setState(() => _selected = r),
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(vertical: 9),
//                   child: Row(
//                     children: [
//                       Icon(
//                         sel
//                             ? Icons.radio_button_checked
//                             : Icons.radio_button_off,
//                         size: 20,
//                         color:
//                         sel ? AppColors.primary : AppColors.textTertiary,
//                       ),
//                       const SizedBox(width: 12),
//                       Expanded(child: Text(r, style: AppTextStyle.bodySmall)),
//                     ],
//                   ),
//                 ),
//               );
//             }),
//             if (_isOther)
//               Padding(
//                 padding: const EdgeInsets.only(top: 6),
//                 child: TextField(
//                   controller: _other,
//                   maxLines: 3,
//                   maxLength: 200,
//                   onChanged: (_) => setState(() {}),
//                   decoration: const InputDecoration(
//                     hintText: 'Write your reason',
//                     border: OutlineInputBorder(),
//                   ),
//                 ),
//               ),
//             const SizedBox(height: 14),
//             Row(
//               children: [
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed: () => Navigator.pop(context),
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFF6C757D),
//                       foregroundColor: Colors.white,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     child: const Text('Close'),
//                   ),
//                 ),
//                 const SizedBox(width: 12),
//                 Expanded(
//                   child: ElevatedButton(
//                     onPressed:
//                     _valid ? () => Navigator.pop(context, _value) : null,
//                     style: ElevatedButton.styleFrom(
//                       backgroundColor: const Color(0xFFDC3545),
//                       foregroundColor: Colors.white,
//                       disabledBackgroundColor:
//                       const Color(0xFFDC3545).withValues(alpha: 0.4),
//                       disabledForegroundColor: Colors.white70,
//                       padding: const EdgeInsets.symmetric(vertical: 14),
//                       shape: RoundedRectangleBorder(
//                           borderRadius: BorderRadius.circular(12)),
//                     ),
//                     child: const Text('Confirm Cancel'),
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

  // ------------------------------------------------------------------
  // cancel flow
  // ------------------------------------------------------------------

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
          padding: const EdgeInsets.all(16),
          children: [
            _itemsAndTimelineCard(),
            const SizedBox(height: 14),
            _deliveryCard(),
            const SizedBox(height: 14),
            _priceCard(),
            const SizedBox(height: 14),
            if (_order.isCancelled) _cancelledCard() else _cancelCard(),
            if (_order.isCancelled || _order.canCancelNow)
              const SizedBox(height: 14),
            _helpCard(),
            const SizedBox(height: 12),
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