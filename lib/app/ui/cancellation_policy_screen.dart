import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:google_fonts/google_fonts.dart';
import '../bloc/cancelationbloc/cancelation_bloc.dart';
import '../bloc/cancelationbloc/cancelation_event.dart';
import '../bloc/cancelationbloc/cancelation_state.dart';
import '../core/theme/app_colors.dart';
import '../core/theme/app_text_style.dart';
import '../data/models/cancelationpolicymodel.dart';
import '../data/models/privacypolicymodel.dart';
import '../widgets/responsive.dart';
import 'package:go_router/go_router.dart';
import '../router/app_router.dart';

/// Cancellation policy loaded from GET /cancellation-policy.
class CancellationPolicyScreen extends StatelessWidget {
  const CancellationPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => CancellationBloc()..add(const LoadCancellationPolicyEvent()),
      child: const _CancellationView(),
    );
  }
}

class _CancellationView extends StatefulWidget {
  const _CancellationView();

  @override
  State<_CancellationView> createState() => _CancellationViewState();
}

class _CancellationViewState extends State<_CancellationView> {
  static const Color _ink = Color(0xFF111827);
  static const Color _accent = Color(0xFFDC2626); // cancellation red

  /// One key per section, used by the contents chips to scroll to a card.
  final Map<int, GlobalKey> _sectionKeys = {};

  GlobalKey _keyFor(int i) => _sectionKeys.putIfAbsent(i, () => GlobalKey());

  // ---------------- text styles ----------------
  TextStyle _body(double size,
      {Color color = const Color(0xFF374151),
        FontWeight weight = FontWeight.normal,
        double? height,
        double? letterSpacing,
        TextDecoration? decoration}) =>
      GoogleFonts.plusJakartaSans(
        textStyle: TextStyle(
          fontFamily: AppTextStyle.bodyFont,
          fontSize: Responsive.sp(size),
          fontWeight: weight,
          color: color,
          height: height,
          letterSpacing: letterSpacing,
          decoration: decoration,
        ),
      );

  TextStyle _heading(double size, {FontWeight weight = FontWeight.w700}) =>
      GoogleFonts.playfairDisplay(
        textStyle: TextStyle(
          fontFamily: AppTextStyle.headingFont,
          fontSize: Responsive.sp(size),
          fontWeight: weight,
          color: _ink,
          letterSpacing: -0.2,
        ),
      );

  // ---------------- actions ----------------
  void _scrollToSection(int index) {
    final ctx = _keyFor(index).currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(
        ctx,
        alignment: 0.04, // small gap from the top
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    }
  }

  void _copyToClipboard(String label, String value) {
    Clipboard.setData(ClipboardData(text: value));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$label copied: $value',
            style: TextStyle(fontFamily: AppTextStyle.bodyFont)),
        backgroundColor: AppColors.brandBlue,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _openEnquiry() {
    context.push(AppRouter.enquiry);
  }

  Future<void> _refresh() async {
    final bloc = context.read<CancellationBloc>();
    bloc.add(const RefreshCancellationPolicyEvent());
    await bloc.stream.first
        .timeout(const Duration(seconds: 15), onTimeout: () => bloc.state);
  }

  // ---------------- build ----------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFBFBFD),
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 1,
        elevation: 0,
        systemOverlayStyle: SystemUiOverlayStyle.dark,
        titleSpacing: 16,
        title: Text('Cancellation Policy', style: AppTextStyle.appBarTitle),
      ),
      body: SafeArea(
        child: BlocBuilder<CancellationBloc, CancellationState>(
          builder: (context, state) {
            if (state is CancellationLoadedState) {
              return _loaded(state.policy);
            }
            if (state is CancellationErrorState) {
              return _error(state.errorMessage);
            }
            return const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _error(String message) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(Responsive.sp(24)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off_rounded,
                size: 44, color: AppColors.textTertiary),
            SizedBox(height: Responsive.sp(12)),
            Text('Could not load cancellation policy',
                style: AppTextStyle.sectionHeading),
            SizedBox(height: Responsive.sp(6)),
            Text(message,
                textAlign: TextAlign.center, style: AppTextStyle.caption),
            SizedBox(height: Responsive.sp(14)),
            ElevatedButton(
              onPressed: () => context
                  .read<CancellationBloc>()
                  .add(const LoadCancellationPolicyEvent()),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _loaded(CancellationPolicyResponse policy) {
    final sections = policy.sections;
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: _refresh,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: ResponsiveCenter(
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.sp(18), vertical: Responsive.sp(12)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _header(policy.title),
                SizedBox(height: Responsive.sp(18)),
                if (sections.isNotEmpty) ...[
                  _contents(sections),
                  SizedBox(height: Responsive.sp(22)),
                ],
                for (int i = 0; i < sections.length; i++) ...[
                  _card(index: i, section: sections[i]),
                  SizedBox(height: Responsive.sp(16)),
                ],
                SizedBox(height: Responsive.sp(4)),
                _contactButton(),
                SizedBox(height: Responsive.sp(28)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------- header ----------------
  Widget _header(String title) {
    return Container(
      padding: EdgeInsets.all(Responsive.sp(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x06000000), blurRadius: 10, offset: Offset(0, 3)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.sp(10), vertical: Responsive.sp(4)),
            decoration: BoxDecoration(
              color: _accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              'ORDER CANCELLATION GUIDELINES',
              style: _body(11,
                  color: _accent,
                  weight: FontWeight.w800,
                  letterSpacing: 0.8),
            ),
          ),
          SizedBox(height: Responsive.sp(12)),
          Text(title, style: _heading(26, weight: FontWeight.w800)),
          SizedBox(height: Responsive.sp(8)),
          Text(
            'Please review how order cancellations work before you place an order.',
            style: _body(13, color: const Color(0xFF6B7280), height: 1.45),
          ),
        ],
      ),
    );
  }

  // ---------------- contents chips (neat grid, black, button feel) ----------------
  Widget _contents(List<PolicySectionModel> sections) {
    const double gap = 10;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTENTS',
          style: _body(12,
              color: const Color(0xFF9CA3AF),
              weight: FontWeight.w800,
              letterSpacing: 1.2),
        ),
        SizedBox(height: Responsive.sp(10)),
        LayoutBuilder(
          builder: (context, c) {
            // 2 chips per row on phones, 3 on wide screens
            final columns = c.maxWidth >= 560 ? 3 : 2;
            final chipWidth = (c.maxWidth - gap * (columns - 1)) / columns;

            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: List.generate(sections.length, (i) {
                return SizedBox(
                  width: chipWidth,
                  child: _contentsChip(i, sections[i].title),
                );
              }),
            );
          },
        ),
      ],
    );
  }

  Widget _contentsChip(int index, String title) {
    return Material(
      color: Colors.white,
      elevation: 2.5, // raised, button feel
      shadowColor: const Color(0x33000000),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: () => _scrollToSection(index),
        borderRadius: BorderRadius.circular(12),
        splashColor: const Color(0x1F111827),
        highlightColor: const Color(0x0F111827),
        child: Container(
          constraints: BoxConstraints(minHeight: Responsive.sp(50)),
          padding: EdgeInsets.symmetric(
              horizontal: Responsive.sp(10), vertical: Responsive.sp(8)),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE5E7EB)),
          ),
          child: Row(
            children: [
              // number badge (black)
              Container(
                width: Responsive.sp(22),
                height: Responsive.sp(22),
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                  color: _ink,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '${index + 1}',
                  style: _body(11, color: Colors.white, weight: FontWeight.w800),
                ),
              ),
              SizedBox(width: Responsive.sp(8)),
              // title (black)
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: _body(12.5,
                      color: _ink, weight: FontWeight.w700, height: 1.25),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ---------------- section card ----------------
  Widget _card({required int index, required PolicySectionModel section}) {
    final isContact = section.title.toLowerCase().contains('contact');
    return Container(
      key: _keyFor(index),
      padding: EdgeInsets.all(Responsive.sp(20)),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: const [
          BoxShadow(
              color: Color(0x04000000), blurRadius: 8, offset: Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Responsive.sp(9), vertical: Responsive.sp(4)),
                decoration: BoxDecoration(
                  color: _ink,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text((index + 1).toString().padLeft(2, '0'),
                    style: _body(12,
                        color: Colors.white, weight: FontWeight.w800)),
              ),
              SizedBox(width: Responsive.sp(12)),
              Expanded(child: Text(section.title, style: _heading(19))),
            ],
          ),
          SizedBox(height: Responsive.sp(14)),
          const Divider(height: 1, color: Color(0xFFF3F4F6)),
          SizedBox(height: Responsive.sp(14)),
          ..._blocks(section, isContact: isContact),
        ],
      ),
    );
  }

  /// Turns parsed blocks into widgets.
  ///  - highlight-box                              -> blue info box
  ///  - labelled bullets in the contact section    -> tappable contact rows
  List<Widget> _blocks(PolicySectionModel section, {required bool isContact}) {
    final out = <Widget>[];

    for (final b in section.blocks) {
      switch (b.type) {
        case PolicyBlockType.paragraph:
          out.add(Padding(
            padding: EdgeInsets.only(bottom: Responsive.sp(10)),
            child: Text(b.text, style: _body(13.5, height: 1.5)),
          ));
          break;

        case PolicyBlockType.highlight:
          out.add(Padding(
            padding: EdgeInsets.only(bottom: Responsive.sp(10)),
            child: _infoBox(b.text),
          ));
          break;

        case PolicyBlockType.bullet:
          if (isContact && b.label.isNotEmpty) {
            out.add(_contactRow(b));
          } else {
            out.add(_bullet(b));
          }
          break;
      }
    }
    return out;
  }

  // ---------------- block widgets ----------------
  Widget _bullet(PolicyBlock b) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: Responsive.sp(4)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(top: Responsive.sp(6)),
            child: const Icon(Icons.circle, size: 6, color: _accent),
          ),
          SizedBox(width: Responsive.sp(10)),
          Expanded(
              child: _richText(
                  b, _body(13.5, color: const Color(0xFF4B5563), height: 1.45))),
        ],
      ),
    );
  }

  Widget _richText(PolicyBlock b, TextStyle base) {
    return RichText(
      text: TextSpan(
        style: base,
        children: [
          if (b.label.isNotEmpty)
            TextSpan(
              text: '${b.label} ',
              style: base.copyWith(color: _ink, fontWeight: FontWeight.w700),
            ),
          TextSpan(text: b.text),
        ],
      ),
    );
  }

  Widget _infoBox(String text) {
    return Container(
      padding: EdgeInsets.all(Responsive.sp(14)),
      decoration: BoxDecoration(
        color: const Color(0xFFEFF6FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFBFDBFE)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline,
              size: Responsive.sp(18), color: AppColors.brandBlue),
          SizedBox(width: Responsive.sp(10)),
          Expanded(
            child: Text(
              text,
              style: _body(13,
                  color: const Color(0xFF1E3A8A),
                  weight: FontWeight.w600,
                  height: 1.4),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------- contact rows ----------------
  Widget _contactRow(PolicyBlock b) {
    final label = b.label.toLowerCase();
    final isEmail = label.contains('email');
    final isHours = label.contains('hour');
    final isPage = label.contains('page') ||
        label.contains('website') ||
        label.contains('contact');
    final isPhone = label.contains('phone') || label.contains('call');

    final IconData icon = isEmail
        ? Icons.email_outlined
        : isHours
        ? Icons.access_time_rounded
        : isPhone
        ? Icons.phone_outlined
        : Icons.language_rounded;

    VoidCallback? onTap;
    if (isEmail) {
      onTap = () => _copyToClipboard('Email', b.text);
    } else if (isPhone) {
      onTap = () => _copyToClipboard('Phone', b.text);
    } else if (isPage) {
      onTap = _openEnquiry;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: Responsive.sp(5)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: Responsive.sp(16), color: _accent),
            SizedBox(width: Responsive.sp(8)),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: _body(13, color: _ink),
                  children: [
                    TextSpan(
                      text: '${b.label} ',
                      style: _body(13, color: _ink, weight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: b.text,
                      style: onTap != null
                          ? _body(13,
                          color: _accent,
                          decoration: TextDecoration.underline)
                          : _body(13, color: const Color(0xFF4B5563)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------- bottom button ----------------
  Widget _contactButton() {
    return SizedBox(
      width: double.infinity,
      height: Responsive.sp(48),
      child: ElevatedButton.icon(
        style: ElevatedButton.styleFrom(
          backgroundColor: _ink,
          foregroundColor: Colors.white,
          elevation: 0,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
        onPressed: _openEnquiry,
        icon: Icon(Icons.support_agent_rounded, size: Responsive.sp(18)),
        label: Text('Contact Support Desk',
            style: _body(14, color: Colors.white, weight: FontWeight.w800)),
      ),
    );
  }
}