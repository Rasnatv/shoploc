// import 'dart:io';
// import 'package:dio/dio.dart';
// import 'package:flutter/material.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:path_provider/path_provider.dart';
// import '../core/theme/app_colors.dart';
// import '../core/theme/app_text_style.dart';
// import '../core/utils/object_factory.dart';
// import '../data/models/ordersmodel.dart';
// import '../widgets/appsnackbar.dart';
//
// /// Self-contained "Download Invoice" card. Shows only for paid,
// /// non-cancelled orders.
// class InvoiceDownloadCard extends StatefulWidget {
//   final OrderModel order;
//   const InvoiceDownloadCard({super.key, required this.order});
//
//   /// TODO: confirm this path with your backend (GET, returns a PDF).
//   static const String _invoicePath = '/order/invoice';
//
//   @override
//   State<InvoiceDownloadCard> createState() => _InvoiceDownloadCardState();
// }
//
// class _InvoiceDownloadCardState extends State<InvoiceDownloadCard> {
//   bool _loading = false;
//
//   Future<void> _download() async {
//     if (_loading) return;
//     setState(() => _loading = true);
//     try {
//       final o = widget.order;
//       final res = await ObjectFactory().apiClient.dio.get<List<int>>(
//         '${InvoiceDownloadCard._invoicePath}/${o.orderId}',
//         options: Options(
//           responseType: ResponseType.bytes,
//           headers: {HttpHeaders.acceptHeader: 'application/pdf'},
//         ),
//       );
//
//       final data = res.data;
//       final isPdf = data != null &&
//           data.length > 4 &&
//           data[0] == 0x25 && // %PDF
//           data[1] == 0x50 &&
//           data[2] == 0x44 &&
//           data[3] == 0x46;
//       if (!isPdf) {
//         AppSnackbar.error('Invoice is not available yet.');
//         return;
//       }
//
//       final dir = await getApplicationDocumentsDirectory();
//       final name = o.orderNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
//       final file = File('${dir.path}/Invoice-$name.pdf');
//       await file.writeAsBytes(data, flush: true);
//
//       // Opens in the phone's PDF viewer (user can save / share from there)
//       final r = await OpenFilex.open(file.path, type: 'application/pdf');
//       if (r.type != ResultType.done) {
//         AppSnackbar.error('No PDF viewer found on this phone.');
//       }
//     } on DioException catch (e) {
//       final code = e.response?.statusCode;
//       AppSnackbar.error(code == 404
//           ? 'Invoice not found for this order.'
//           : 'Could not download invoice. Please try again.');
//     } catch (_) {
//       AppSnackbar.error('Could not download invoice. Please try again.');
//     } finally {
//       if (mounted) setState(() => _loading = false);
//     }
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final o = widget.order;
//     if (!o.isPaid || o.isCancelled) return const SizedBox.shrink();
//
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.cardBackground,
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: AppColors.borderLight),
//         boxShadow: const [
//           BoxShadow(
//               color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text('Invoice',
//               style: AppTextStyle.labelLarge
//                   .copyWith(fontWeight: FontWeight.w700)),
//           const SizedBox(height: 6),
//           Text('Download the tax invoice for this order as a PDF.',
//               style: AppTextStyle.caption),
//           const SizedBox(height: 14),
//           SizedBox(
//             width: double.infinity,
//             height: 46,
//             child: OutlinedButton.icon(
//               onPressed: _loading ? null : _download,
//               style: OutlinedButton.styleFrom(
//                 foregroundColor: AppColors.primary,
//                 side: const BorderSide(color: AppColors.primary),
//                 shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(12)),
//               ),
//               icon: _loading
//                   ? const SizedBox(
//                 width: 18,
//                 height: 18,
//                 child: CircularProgressIndicator(strokeWidth: 2),
//               )
//                   : const Icon(Icons.download_rounded, size: 20),
//               label: Text(_loading ? 'Downloading...' : 'Download Invoice'),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../data/models/ordersmodel.dart';
import '../widgets/appsnackbar.dart';


/// "Download Invoice" card.
/// Uses ONLY `order.invoiceUrl` (signed PDF link from the orders API).
/// Hidden when the server sends no invoice link.
class InvoiceDownloadCard extends StatefulWidget {
  final OrderModel order;
  const InvoiceDownloadCard({super.key, required this.order});

  @override
  State<InvoiceDownloadCard> createState() => _InvoiceDownloadCardState();
}

class _InvoiceDownloadCardState extends State<InvoiceDownloadCard> {
  bool _loading = false;

  Future<void> _download() async {
    if (_loading) return;
    final o = widget.order;

    if (!o.hasInvoice) {
      AppSnackbar.error('Invoice is not available for this order.');
      return;
    }

    setState(() => _loading = true);
    try {
      debugPrint('INVOICE URL: ${o.invoiceUrl}');

      // Plain Dio on purpose: the link is already signed, so it must not go
      // through the app client (base URL + login token + 401 logout logic).
      final res = await Dio().get<List<int>>(
        o.invoiceUrl,
        options: Options(
          responseType: ResponseType.bytes,
          followRedirects: true,
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 30),
        ),
      );

      final data = res.data;
      final isPdf = data != null &&
          data.length > 4 &&
          data[0] == 0x25 && // %PDF
          data[1] == 0x50 &&
          data[2] == 0x44 &&
          data[3] == 0x46;
      if (!isPdf) {
        AppSnackbar.error('Invoice file is not valid. Please try again.');
        return;
      }

      final dir = await getApplicationDocumentsDirectory();
      final name = o.orderNumber.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
      final file = File('${dir.path}/Invoice-$name.pdf');
      await file.writeAsBytes(data, flush: true);

      // Opens in the phone's PDF viewer (user can save / share from there)
      final r = await OpenFilex.open(file.path, type: 'application/pdf');
      if (r.type != ResultType.done) {
        AppSnackbar.error('No PDF viewer found on this phone.');
      }
    } on DioException catch (e) {
      final code = e.response?.statusCode;
      debugPrint('INVOICE ERROR: $code ${e.type} ${e.message}');
      if (code == 403) {
        AppSnackbar.error(
            'Invoice link expired. Pull down to refresh orders and try again.');
      } else if (e.type == DioExceptionType.connectionError ||
          e.type == DioExceptionType.connectionTimeout) {
        AppSnackbar.error('No internet connection. Please try again.');
      } else {
        AppSnackbar.error(
            'Could not download invoice${code != null ? ' ($code)' : ''}. Please try again.');
      }
    } catch (e) {
      debugPrint('INVOICE ERROR: $e');
      AppSnackbar.error('Could not download invoice. Please try again.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.order.hasInvoice) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: const [
          BoxShadow(
              color: AppColors.shadow, blurRadius: 6, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Invoice',
              style: AppTextStyle.labelLarge
                  .copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          Text('Download the tax invoice for this order as a PDF.',
              style: AppTextStyle.caption),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 46,
            child: OutlinedButton.icon(
              onPressed: _loading ? null : _download,
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.primary),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              icon: _loading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
                  : const Icon(Icons.download_rounded, size: 20),
              label: Text(_loading ? 'Downloading...' : 'Download Invoice'),
            ),
          ),
        ],
      ),
    );
  }
}