//
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shoploc/app/core/theme/app_colors.dart';
// import 'package:shoploc/app/core/theme/app_text_style.dart';
// import 'package:shoploc/app/core/utils/object_factory.dart';
// import 'package:shoploc/app/core/utils/validator.dart';
// import 'package:shoploc/app/widgets/appsnackbar.dart';
// import 'package:shoploc/app/widgets/responsive.dart';
// import '../bloc/authbloc/auth_bloc.dart';
//
// class CheckoutAuthScreen extends StatefulWidget {
//   final bool initialIsRegister;
//   final bool isFromOnboarding;
//
//   const CheckoutAuthScreen({
//     super.key,
//     this.initialIsRegister = true,
//     this.isFromOnboarding = false,
//   });
//
//   @override
//   State<CheckoutAuthScreen> createState() => _CheckoutAuthScreenState();
// }
//
// class _CheckoutAuthScreenState extends State<CheckoutAuthScreen> {
//   final _formKey = GlobalKey<FormState>();
//   final _nameController = TextEditingController();
//   final _emailController = TextEditingController();
//   final _referralController = TextEditingController();
//   late bool _isRegisterMode;
//
//   static const String _logoAsset = 'assets/images/shoploclogonew.png';
//
//   static const Color _themeBlue = AppColors.brandBlue;
//   static final Color _themeBlueDark =
//   Color.lerp(_themeBlue, Colors.black, 0.28)!;
//
//   @override
//   void initState() {
//     super.initState();
//     _isRegisterMode = widget.initialIsRegister;
//     _loadInitialReferralCode();
//   }
//
//   /// Autofill the code captured from the Play Store install referrer.
//   void _loadInitialReferralCode() {
//     final code = ObjectFactory().prefs.getReferralCode();
//     if (code != null && code.isNotEmpty) _referralController.text = code;
//   }
//
//   @override
//   void dispose() {
//     _nameController.dispose();
//     _emailController.dispose();
//     _referralController.dispose();
//     super.dispose();
//   }
//
//   void _handleRegister() {
//     if (!(_formKey.currentState?.validate() ?? false)) return;
//     FocusScope.of(context).unfocus();
//     context.read<AuthBloc>().add(RegisterRequested(
//       name: _nameController.text.trim(),
//       email: _emailController.text.trim(),
//       referralCode: _referralController.text.trim(),
//     ));
//   }
//
//   void _handleLogin() {
//     if (!(_formKey.currentState?.validate() ?? false)) return;
//     FocusScope.of(context).unfocus();
//     context
//         .read<AuthBloc>()
//         .add(LoginRequested(email: _emailController.text.trim()));
//   }
//
//   /// Opens the OtpScreen (route '/otp') and waits for the verify result.
//   Future<void> _openOtp(OtpSentState s) async {
//     final verified = await context.push<bool>('/otp', extra: {
//       'name': _nameController.text.trim(),
//       'email': s.email,
//       'type': s.isRegister ? 'register' : 'login',
//     });
//     if (verified == true && mounted) _onVerified();
//   }
//
//   void _onVerified() {
//     if (widget.isFromOnboarding) {
//       context.go('/home');
//     } else {
//       context.pop(true);
//     }
//   }
//
//   void _skip() => context.go('/home');
//
//   void _setMode(bool register) {
//     if (_isRegisterMode == register) return;
//     _formKey.currentState?.reset();
//     setState(() => _isRegisterMode = register);
//     if (register) _loadInitialReferralCode();
//   }
//
//   // ---------- UI helpers ----------
//   TextStyle _body({double size = 13.5, FontWeight? weight, Color? color}) =>
//       GoogleFonts.plusJakartaSans(
//         textStyle: TextStyle(
//           fontFamily: AppTextStyle.bodyFont,
//           fontSize: Responsive.sp(size),
//           fontWeight: weight,
//           color: color,
//         ),
//       );
//
//   Widget _label(String text, {bool required = false, bool optional = false}) {
//     return RichText(
//       text: TextSpan(
//         text: '$text ',
//         style: _body(
//             size: 12.5, weight: FontWeight.w700, color: AppColors.textPrimary),
//         children: [
//           if (required)
//             const TextSpan(
//               text: '*',
//               style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
//             ),
//           if (optional)
//             TextSpan(
//               text: '(Optional)',
//               style: TextStyle(
//                 color: AppColors.textTertiary,
//                 fontSize: Responsive.sp(11.5),
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//         ],
//       ),
//     );
//   }
//
//   InputDecoration _decoration(String hint,
//       {required IconData icon, double hintSize = 14}) {
//     OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
//       borderRadius: BorderRadius.circular(16),
//       borderSide: BorderSide(color: c, width: w),
//     );
//     return InputDecoration(
//       hintText: hint,
//       hintStyle: TextStyle(
//         fontFamily: AppTextStyle.bodyFont,
//         color: AppColors.textTertiary,
//         fontSize: Responsive.sp(hintSize),
//         fontWeight: FontWeight.normal,
//       ),
//       prefixIcon: Padding(
//         padding: const EdgeInsets.only(left: 12, right: 8),
//         child: Container(
//           width: Responsive.sp(34),
//           height: Responsive.sp(34),
//           margin: const EdgeInsets.symmetric(vertical: 8),
//           decoration: BoxDecoration(
//             color: _themeBlue.withOpacity(0.1),
//             borderRadius: BorderRadius.circular(10),
//           ),
//           child: Icon(icon, color: _themeBlue, size: Responsive.sp(18)),
//         ),
//       ),
//       prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
//       filled: true,
//       fillColor: AppColors.inputBackground,
//       contentPadding: EdgeInsets.symmetric(
//           horizontal: Responsive.sp(14), vertical: Responsive.sp(16)),
//       border: border(Colors.transparent),
//       enabledBorder: border(Colors.transparent),
//       focusedBorder: border(_themeBlue, 1.6),
//       errorBorder: border(AppColors.error),
//       focusedErrorBorder: border(AppColors.error, 1.6),
//     );
//   }
//
//   Widget _field({
//     required Widget label,
//     required Widget input,
//   }) =>
//       Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [label, SizedBox(height: Responsive.sp(8)), input],
//       );
//
//   Widget _nameField() => _field(
//     label: _label('Full Name', required: true),
//     input: TextFormField(
//       controller: _nameController,
//       textCapitalization: TextCapitalization.words,
//       textInputAction: TextInputAction.next,
//       style: TextStyle(
//           fontFamily: AppTextStyle.bodyFont, fontSize: Responsive.sp(14)),
//       validator: (v) => DValidator.validateName('Full name', v),
//       decoration: _decoration('Enter your full name',
//           icon: Icons.person_outline_rounded),
//     ),
//   );
//
//   Widget _emailField() => _field(
//     label: _label('Email Address', required: true),
//     input: TextFormField(
//       controller: _emailController,
//       keyboardType: TextInputType.emailAddress,
//       textInputAction:
//       _isRegisterMode ? TextInputAction.next : TextInputAction.done,
//       autocorrect: false,
//       enableSuggestions: false,
//       inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
//       onFieldSubmitted: (_) {
//         if (!_isRegisterMode) _handleLogin();
//       },
//       style: TextStyle(
//           fontFamily: AppTextStyle.bodyFont, fontSize: Responsive.sp(14)),
//       validator: DValidator.validateEmail,
//       decoration:
//       _decoration('Enter your email', icon: Icons.mail_outline_rounded),
//     ),
//   );
//
//   // Codes are case-sensitive (e.g. n4AXtPSQPq), so no forced capitals.
//   Widget _referralField() => _field(
//     label: _label('Referral Code', optional: true),
//     input: TextFormField(
//       controller: _referralController,
//       textCapitalization: TextCapitalization.none,
//       textInputAction: TextInputAction.done,
//       autocorrect: false,
//       enableSuggestions: false,
//       inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
//       onFieldSubmitted: (_) => _handleRegister(),
//       style: TextStyle(
//         fontFamily: AppTextStyle.bodyFont,
//         fontSize: Responsive.sp(14),
//         fontWeight: FontWeight.w600,
//         letterSpacing: 0.6,
//       ),
//       decoration: _decoration(
//         'Enter referral code',
//         icon: Icons.card_giftcard_outlined,
//         hintSize: 13,
//       ),
//     ),
//   );
//
//   Widget _primaryButton(String text, bool loading, VoidCallback onTap) {
//     return Container(
//       width: double.infinity,
//       height: Responsive.sp(56),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(colors: [_themeBlue, _themeBlueDark]),
//         borderRadius: BorderRadius.circular(18),
//         boxShadow: [
//           BoxShadow(
//             color: _themeBlue.withOpacity(loading ? 0.0 : 0.35),
//             blurRadius: 18,
//             offset: const Offset(0, 8),
//           ),
//         ],
//       ),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: Colors.transparent,
//           shadowColor: Colors.transparent,
//           foregroundColor: Colors.white,
//           disabledBackgroundColor: Colors.transparent,
//           elevation: 0,
//           shape:
//           RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
//         ),
//         onPressed: loading ? null : onTap,
//         child: loading
//             ? const SizedBox(
//           width: 22,
//           height: 22,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
//           ),
//         )
//             : Row(
//           mainAxisAlignment: MainAxisAlignment.center,
//           children: [
//             Text(text,
//                 style: _body(size: 15.5, weight: FontWeight.w700)),
//             SizedBox(width: Responsive.sp(10)),
//             Container(
//               padding: const EdgeInsets.all(4),
//               decoration: BoxDecoration(
//                 color: Colors.white.withOpacity(0.2),
//                 shape: BoxShape.circle,
//               ),
//               child: Icon(Icons.arrow_forward_rounded,
//                   size: Responsive.sp(16)),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   /// Segmented Sign Up / Login switch with a sliding indicator.
//   Widget _modeSwitch() {
//     Widget tab(String label, bool register) {
//       final selected = _isRegisterMode == register;
//       return Expanded(
//         child: GestureDetector(
//           behavior: HitTestBehavior.opaque,
//           onTap: () => _setMode(register),
//           child: Container(
//             alignment: Alignment.center,
//             padding: EdgeInsets.symmetric(vertical: Responsive.sp(12)),
//             child: AnimatedDefaultTextStyle(
//               duration: const Duration(milliseconds: 220),
//               style: _body(
//                 size: 13.5,
//                 weight: FontWeight.w700,
//                 color: selected ? _themeBlue : AppColors.textSecondary,
//               ),
//               child: Text(label),
//             ),
//           ),
//         ),
//       );
//     }
//
//     return Container(
//       padding: const EdgeInsets.all(4),
//       decoration: BoxDecoration(
//         color: AppColors.inputBackground,
//         borderRadius: BorderRadius.circular(18),
//       ),
//       child: Stack(
//         children: [
//           // sliding white indicator
//           Positioned.fill(
//             child: AnimatedAlign(
//               duration: const Duration(milliseconds: 260),
//               curve: Curves.easeOutCubic,
//               alignment: _isRegisterMode
//                   ? Alignment.centerLeft
//                   : Alignment.centerRight,
//               child: FractionallySizedBox(
//                 widthFactor: 0.5,
//                 heightFactor: 1,
//                 child: Container(
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(14),
//                     boxShadow: [
//                       BoxShadow(
//                         color: Colors.black.withOpacity(0.08),
//                         blurRadius: 10,
//                         offset: const Offset(0, 3),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           ),
//           Row(children: [tab('Sign Up', true), tab('Login', false)]),
//         ],
//       ),
//     );
//   }
//
//   Widget _glassPill({required Widget child, required VoidCallback onTap}) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(20),
//       child: Container(
//         padding: EdgeInsets.symmetric(
//             horizontal: Responsive.sp(14), vertical: Responsive.sp(8)),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.16),
//           borderRadius: BorderRadius.circular(20),
//           border: Border.all(color: Colors.white.withOpacity(0.3)),
//         ),
//         child: child,
//       ),
//     );
//   }
//
//   Widget _skipButton() {
//     return _glassPill(
//       onTap: _skip,
//       child: Row(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           Text('Skip',
//               style: _body(
//                   size: 13, weight: FontWeight.w700, color: Colors.white)),
//           const SizedBox(width: 4),
//           Icon(Icons.arrow_forward_ios_rounded,
//               size: Responsive.sp(11), color: Colors.white),
//         ],
//       ),
//     );
//   }
//
//   Widget _closeButton() {
//     return GestureDetector(
//       onTap: () => context.pop(false),
//       child: Container(
//         width: Responsive.sp(38),
//         height: Responsive.sp(38),
//         decoration: BoxDecoration(
//           color: Colors.white.withOpacity(0.16),
//           shape: BoxShape.circle,
//           border: Border.all(color: Colors.white.withOpacity(0.3)),
//         ),
//         child: Icon(Icons.close_rounded,
//             color: Colors.white, size: Responsive.sp(20)),
//       ),
//     );
//   }
//
//   /// Centered logo inside a white rounded card with a soft glow.
//   Widget _logoBadge() {
//     final outer = Responsive.sp(104);
//     final inner = Responsive.sp(72);
//
//     return Container(
//       width: outer,
//       height: outer,
//       decoration: BoxDecoration(
//         shape: BoxShape.circle,
//         color: Colors.white.withOpacity(0.14),
//         border: Border.all(color: Colors.white.withOpacity(0.28)),
//       ),
//       alignment: Alignment.center,
//       child: Container(
//         width: Responsive.sp(88),
//         height: Responsive.sp(88),
//         padding: EdgeInsets.all(Responsive.sp(12)),
//         decoration: BoxDecoration(
//           color: Colors.white,
//           shape: BoxShape.circle,
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.18),
//               blurRadius: 24,
//               offset: const Offset(0, 10),
//             ),
//           ],
//         ),
//         child: Image.asset(
//           _logoAsset,
//           width: inner,
//           height: inner,
//           fit: BoxFit.contain,
//           errorBuilder: (context, error, stack) => Icon(
//             Icons.storefront_rounded,
//             color: _themeBlue,
//             size: Responsive.sp(36),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _header() {
//     return Padding(
//       padding: EdgeInsets.fromLTRB(Responsive.sp(24), Responsive.sp(8),
//           Responsive.sp(24), Responsive.sp(34)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.center,
//         children: [
//           // Skip / close in the top-right corner
//           Align(
//             alignment: Alignment.centerRight,
//             child: widget.isFromOnboarding ? _skipButton() : _closeButton(),
//           ),
//           SizedBox(height: Responsive.sp(6)),
//           _logoBadge(),
//           SizedBox(height: Responsive.sp(22)),
//           AnimatedSwitcher(
//             duration: const Duration(milliseconds: 250),
//             child: Column(
//               key: ValueKey(_isRegisterMode),
//               crossAxisAlignment: CrossAxisAlignment.center,
//               children: [
//                 Container(
//                   padding: EdgeInsets.symmetric(
//                       horizontal: Responsive.sp(12),
//                       vertical: Responsive.sp(5)),
//                   decoration: BoxDecoration(
//                     color: Colors.white.withOpacity(0.16),
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: Colors.white.withOpacity(0.22)),
//                   ),
//                   child: Text(
//                     _isRegisterMode ? 'WELCOME' : 'WELCOME BACK',
//                     style: _body(
//                         size: 10.5,
//                         weight: FontWeight.w800,
//                         color: Colors.white)
//                         .copyWith(letterSpacing: 1.8),
//                   ),
//                 ),
//                 SizedBox(height: Responsive.sp(14)),
//                 Text(
//                   _isRegisterMode
//                       ? 'Create your account'
//                       : 'Sign in to continue',
//                   textAlign: TextAlign.center,
//                   style: GoogleFonts.playfairDisplay(
//                     textStyle: TextStyle(
//                       fontFamily: AppTextStyle.headingFont,
//                       fontSize: Responsive.sp(30),
//                       fontWeight: FontWeight.w700,
//                       color: Colors.white,
//                       letterSpacing: -0.4,
//                       height: 1.2,
//                     ),
//                   ),
//                 ),
//                 SizedBox(height: Responsive.sp(10)),
//                 Padding(
//                   padding: EdgeInsets.symmetric(horizontal: Responsive.sp(8)),
//                   child: Text(
//                     _isRegisterMode
//                         ? 'Join in seconds. We will verify your email with a quick code.'
//                         : 'Enter your email and we will send you a one-time code.',
//                     textAlign: TextAlign.center,
//                     style: _body(
//                         size: 13.5, color: Colors.white.withOpacity(0.85))
//                         .copyWith(height: 1.5),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _blob(double size, double opacity) => Container(
//     width: size,
//     height: size,
//     decoration: BoxDecoration(
//       shape: BoxShape.circle,
//       color: Colors.white.withOpacity(opacity),
//     ),
//   );
//
//   /// White bottom sheet-like card. Always uses its natural height; the white
//   /// filler sliver in build() covers any leftover space below it.
//   Widget _formCard(BuildContext context, bool isLoading, double gap) {
//     return Container(
//       padding: EdgeInsets.fromLTRB(
//         Responsive.sp(22),
//         Responsive.sp(12),
//         Responsive.sp(22),
//         Responsive.sp(24) + MediaQuery.of(context).padding.bottom,
//       ),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.12),
//             blurRadius: 30,
//             offset: const Offset(0, -8),
//           ),
//         ],
//       ),
//       child: Form(
//         key: _formKey,
//         autovalidateMode: AutovalidateMode.onUserInteraction,
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.stretch,
//           children: [
//             // small handle
//             Center(
//               child: Container(
//                 width: Responsive.sp(42),
//                 height: 4,
//                 decoration: BoxDecoration(
//                   color: Colors.black.withOpacity(0.10),
//                   borderRadius: BorderRadius.circular(4),
//                 ),
//               ),
//             ),
//             SizedBox(height: Responsive.sp(20)),
//             _modeSwitch(),
//             SizedBox(height: Responsive.sp(24)),
//             AnimatedSize(
//               duration: const Duration(milliseconds: 250),
//               curve: Curves.easeOut,
//               alignment: Alignment.topCenter,
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   if (_isRegisterMode) ...[
//                     _nameField(),
//                     SizedBox(height: gap),
//                     _emailField(),
//                     SizedBox(height: gap),
//                     _referralField(),
//                   ] else
//                     _emailField(),
//                 ],
//               ),
//             ),
//             SizedBox(height: Responsive.sp(26)),
//             _primaryButton(
//               _isRegisterMode ? 'Create Account' : 'Login with Email',
//               isLoading,
//               _isRegisterMode ? _handleRegister : _handleLogin,
//             ),
//             SizedBox(height: Responsive.sp(18)),
//           ],
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final gap = Responsive.sp(16);
//
//     return PopScope(
//       canPop: !widget.isFromOnboarding,
//       onPopInvokedWithResult: (didPop, result) {
//         if (didPop) return;
//         if (widget.isFromOnboarding) context.go('/home');
//       },
//       child: Scaffold(
//         backgroundColor: _themeBlue,
//         body: BlocConsumer<AuthBloc, AuthState>(
//           listenWhen: (prev, curr) =>
//           ModalRoute.of(context)?.isCurrent ?? false,
//           listener: (context, state) {
//             if (state is OtpSentState && !state.isResend) {
//               AppSnackbar.success(state.message);
//               _openOtp(state);
//             } else if (state is AuthErrorState) {
//               AppSnackbar.error(state.errorMessage);
//             }
//           },
//           builder: (context, state) {
//             final isLoading = state is AuthLoadingState;
//
//             return AnnotatedRegion<SystemUiOverlayStyle>(
//               value: SystemUiOverlayStyle.light,
//               child: Container(
//                 decoration: BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [_themeBlue, _themeBlueDark],
//                   ),
//                 ),
//                 child: Stack(
//                   children: [
//                     // decorative background shapes
//                     Positioned(top: -60, right: -50, child: _blob(210, 0.08)),
//                     Positioned(top: 140, left: -80, child: _blob(160, 0.06)),
//                     Positioned(
//                         bottom: -90, right: -60, child: _blob(220, 0.05)),
//                     SafeArea(
//                       bottom: false,
//                       child: Center(
//                         child: ConstrainedBox(
//                           constraints: const BoxConstraints(maxWidth: 480),
//                           // The card always takes its natural height (so it can
//                           // never overflow, even when validation errors appear
//                           // or the keyboard is open). An empty white filler
//                           // sliver below it covers any leftover screen height
//                           // on tall phones, so no blue shows at the bottom.
//                           child: CustomScrollView(
//                             keyboardDismissBehavior:
//                             ScrollViewKeyboardDismissBehavior.onDrag,
//                             slivers: [
//                               SliverToBoxAdapter(child: _header()),
//                               SliverToBoxAdapter(
//                                 child: _formCard(context, isLoading, gap),
//                               ),
//                               SliverFillRemaining(
//                                 hasScrollBody: false,v
//                                 child: Container(color: Colors.white),
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
// }
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shoploc/app/core/theme/app_colors.dart';
import 'package:shoploc/app/core/theme/app_text_style.dart';
import 'package:shoploc/app/core/services/referral_service.dart';
import 'package:shoploc/app/core/utils/object_factory.dart';
import 'package:shoploc/app/core/utils/validator.dart';
import 'package:shoploc/app/widgets/appsnackbar.dart';
import 'package:shoploc/app/widgets/responsive.dart';
import '../bloc/authbloc/auth_bloc.dart';

class CheckoutAuthScreen extends StatefulWidget {
  final bool initialIsRegister;
  final bool isFromOnboarding;

  const CheckoutAuthScreen({
    super.key,
    this.initialIsRegister = true,
    this.isFromOnboarding = false,
  });

  @override
  State<CheckoutAuthScreen> createState() => _CheckoutAuthScreenState();
}

class _CheckoutAuthScreenState extends State<CheckoutAuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _referralController = TextEditingController();
  late bool _isRegisterMode;

  static const String _logoAsset = 'assets/images/shoploclogonew.png';

  static const Color _themeBlue = AppColors.brandBlue;
  static final Color _themeBlueDark =
  Color.lerp(_themeBlue, Colors.black, 0.28)!;

  @override
  void initState() {
    super.initState();
    _isRegisterMode = widget.initialIsRegister;
    _loadInitialReferralCode();
  }

  /// Autofill the code from the install referrer (Android) or the
  /// landing-page clipboard (iOS).
  Future<void> _loadInitialReferralCode() async {
    final code = await ReferralService.loadForRegistration();
    if (!mounted) return;
    if (code != null && code.isNotEmpty && _referralController.text.isEmpty) {
      _referralController.text = code;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  void _handleRegister() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(RegisterRequested(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      referralCode: _referralController.text.trim(),
    ));
  }

  void _handleLogin() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    context
        .read<AuthBloc>()
        .add(LoginRequested(email: _emailController.text.trim()));
  }

  /// Opens the OtpScreen (route '/otp') and waits for the verify result.
  Future<void> _openOtp(OtpSentState s) async {
    final verified = await context.push<bool>('/otp', extra: {
      'name': _nameController.text.trim(),
      'email': s.email,
      'type': s.isRegister ? 'register' : 'login',
    });
    if (verified == true && mounted) _onVerified();
  }

  void _onVerified() {
    if (widget.isFromOnboarding) {
      context.go('/home');
    } else {
      context.pop(true);
    }
  }

  void _skip() => context.go('/home');

  void _setMode(bool register) {
    if (_isRegisterMode == register) return;
    _formKey.currentState?.reset();
    setState(() => _isRegisterMode = register);
    if (register) _loadInitialReferralCode();
  }

  // ---------- UI helpers ----------
  TextStyle _body({double size = 13.5, FontWeight? weight, Color? color}) =>
      GoogleFonts.plusJakartaSans(
        textStyle: TextStyle(
          fontFamily: AppTextStyle.bodyFont,
          fontSize: Responsive.sp(size),
          fontWeight: weight,
          color: color,
        ),
      );

  Widget _label(String text, {bool required = false, bool optional = false}) {
    return RichText(
      text: TextSpan(
        text: '$text ',
        style: _body(
            size: 12.5, weight: FontWeight.w700, color: AppColors.textPrimary),
        children: [
          if (required)
            const TextSpan(
              text: '*',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          if (optional)
            TextSpan(
              text: '(Optional)',
              style: TextStyle(
                color: AppColors.textTertiary,
                fontSize: Responsive.sp(11.5),
                fontWeight: FontWeight.w500,
              ),
            ),
        ],
      ),
    );
  }

  InputDecoration _decoration(String hint,
      {required IconData icon, double hintSize = 14}) {
    OutlineInputBorder border(Color c, [double w = 1]) => OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: c, width: w),
    );
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontFamily: AppTextStyle.bodyFont,
        color: AppColors.textTertiary,
        fontSize: Responsive.sp(hintSize),
        fontWeight: FontWeight.normal,
      ),
      prefixIcon: Padding(
        padding: const EdgeInsets.only(left: 12, right: 8),
        child: Container(
          width: Responsive.sp(34),
          height: Responsive.sp(34),
          margin: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: _themeBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: _themeBlue, size: Responsive.sp(18)),
        ),
      ),
      prefixIconConstraints: const BoxConstraints(minWidth: 0, minHeight: 0),
      filled: true,
      fillColor: AppColors.inputBackground,
      contentPadding: EdgeInsets.symmetric(
          horizontal: Responsive.sp(14), vertical: Responsive.sp(16)),
      border: border(Colors.transparent),
      enabledBorder: border(Colors.transparent),
      focusedBorder: border(_themeBlue, 1.6),
      errorBorder: border(AppColors.error),
      focusedErrorBorder: border(AppColors.error, 1.6),
    );
  }

  Widget _field({
    required Widget label,
    required Widget input,
  }) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [label, SizedBox(height: Responsive.sp(8)), input],
      );

  Widget _nameField() => _field(
    label: _label('Full Name', required: true),
    input: TextFormField(
      controller: _nameController,
      textCapitalization: TextCapitalization.words,
      textInputAction: TextInputAction.next,
      style: TextStyle(
          fontFamily: AppTextStyle.bodyFont, fontSize: Responsive.sp(14)),
      validator: (v) => DValidator.validateName('Full name', v),
      decoration: _decoration('Enter your full name',
          icon: Icons.person_outline_rounded),
    ),
  );

  Widget _emailField() => _field(
    label: _label('Email Address', required: true),
    input: TextFormField(
      controller: _emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction:
      _isRegisterMode ? TextInputAction.next : TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      onFieldSubmitted: (_) {
        if (!_isRegisterMode) _handleLogin();
      },
      style: TextStyle(
          fontFamily: AppTextStyle.bodyFont, fontSize: Responsive.sp(14)),
      validator: DValidator.validateEmail,
      decoration:
      _decoration('Enter your email', icon: Icons.mail_outline_rounded),
    ),
  );

  // Codes are case-sensitive (e.g. n4AXtPSQPq), so no forced capitals.
  Widget _referralField() => _field(
    label: _label('Referral Code', optional: true),
    input: TextFormField(
      controller: _referralController,
      textCapitalization: TextCapitalization.none,
      textInputAction: TextInputAction.done,
      autocorrect: false,
      enableSuggestions: false,
      inputFormatters: [FilteringTextInputFormatter.deny(RegExp(r'\s'))],
      onFieldSubmitted: (_) => _handleRegister(),
      style: TextStyle(
        fontFamily: AppTextStyle.bodyFont,
        fontSize: Responsive.sp(14),
        fontWeight: FontWeight.w600,
        letterSpacing: 0.6,
      ),
      decoration: _decoration(
        'Enter referral code',
        icon: Icons.card_giftcard_outlined,
        hintSize: 13,
      ),
    ),
  );

  Widget _primaryButton(String text, bool loading, VoidCallback onTap) {
    return Container(
      width: double.infinity,
      height: Responsive.sp(56),
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [_themeBlue, _themeBlueDark]),
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: _themeBlue.withOpacity(loading ? 0.0 : 0.35),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: Colors.transparent,
          elevation: 0,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        ),
        onPressed: loading ? null : onTap,
        child: loading
            ? const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(text,
                style: _body(size: 15.5, weight: FontWeight.w700)),
            SizedBox(width: Responsive.sp(10)),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded,
                  size: Responsive.sp(16)),
            ),
          ],
        ),
      ),
    );
  }

  /// Segmented Sign Up / Login switch with a sliding indicator.
  Widget _modeSwitch() {
    Widget tab(String label, bool register) {
      final selected = _isRegisterMode == register;
      return Expanded(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => _setMode(register),
          child: Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: Responsive.sp(12)),
            child: AnimatedDefaultTextStyle(
              duration: const Duration(milliseconds: 220),
              style: _body(
                size: 13.5,
                weight: FontWeight.w700,
                color: selected ? _themeBlue : AppColors.textSecondary,
              ),
              child: Text(label),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.inputBackground,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Stack(
        children: [
          // sliding white indicator
          Positioned.fill(
            child: AnimatedAlign(
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
              alignment: _isRegisterMode
                  ? Alignment.centerLeft
                  : Alignment.centerRight,
              child: FractionallySizedBox(
                widthFactor: 0.5,
                heightFactor: 1,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 10,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Row(children: [tab('Sign Up', true), tab('Login', false)]),
        ],
      ),
    );
  }

  Widget _glassPill({required Widget child, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: Responsive.sp(14), vertical: Responsive.sp(8)),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: child,
      ),
    );
  }

  Widget _skipButton() {
    return _glassPill(
      onTap: _skip,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Skip',
              style: _body(
                  size: 13, weight: FontWeight.w700, color: Colors.white)),
          const SizedBox(width: 4),
          Icon(Icons.arrow_forward_ios_rounded,
              size: Responsive.sp(11), color: Colors.white),
        ],
      ),
    );
  }

  Widget _closeButton() {
    return GestureDetector(
      onTap: () => context.pop(false),
      child: Container(
        width: Responsive.sp(38),
        height: Responsive.sp(38),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(Icons.close_rounded,
            color: Colors.white, size: Responsive.sp(20)),
      ),
    );
  }

  /// Centered logo inside a white rounded card with a soft glow.
  Widget _logoBadge() {
    final outer = Responsive.sp(104);
    final inner = Responsive.sp(72);

    return Container(
      width: outer,
      height: outer,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withOpacity(0.14),
        border: Border.all(color: Colors.white.withOpacity(0.28)),
      ),
      alignment: Alignment.center,
      child: Container(
        width: Responsive.sp(88),
        height: Responsive.sp(88),
        padding: EdgeInsets.all(Responsive.sp(12)),
        decoration: BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.18),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Image.asset(
          _logoAsset,
          width: inner,
          height: inner,
          fit: BoxFit.contain,
          errorBuilder: (context, error, stack) => Icon(
            Icons.storefront_rounded,
            color: _themeBlue,
            size: Responsive.sp(36),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.fromLTRB(Responsive.sp(24), Responsive.sp(8),
          Responsive.sp(24), Responsive.sp(34)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Skip / close in the top-right corner
          Align(
            alignment: Alignment.centerRight,
            child: widget.isFromOnboarding ? _skipButton() : _closeButton(),
          ),
          SizedBox(height: Responsive.sp(6)),
          _logoBadge(),
          SizedBox(height: Responsive.sp(22)),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 250),
            child: Column(
              key: ValueKey(_isRegisterMode),
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: Responsive.sp(12),
                      vertical: Responsive.sp(5)),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.16),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: Colors.white.withOpacity(0.22)),
                  ),
                  child: Text(
                    _isRegisterMode ? 'WELCOME' : 'WELCOME BACK',
                    style: _body(
                        size: 10.5,
                        weight: FontWeight.w800,
                        color: Colors.white)
                        .copyWith(letterSpacing: 1.8),
                  ),
                ),
                SizedBox(height: Responsive.sp(14)),
                Text(
                  _isRegisterMode
                      ? 'Create your account'
                      : 'Sign in to continue',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    textStyle: TextStyle(
                      fontFamily: AppTextStyle.headingFont,
                      fontSize: Responsive.sp(30),
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: -0.4,
                      height: 1.2,
                    ),
                  ),
                ),
                SizedBox(height: Responsive.sp(10)),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: Responsive.sp(8)),
                  child: Text(
                    _isRegisterMode
                        ? 'Join in seconds. We will verify your email with a quick code.'
                        : 'Enter your email and we will send you a one-time code.',
                    textAlign: TextAlign.center,
                    style: _body(
                        size: 13.5, color: Colors.white.withOpacity(0.85))
                        .copyWith(height: 1.5),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _blob(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(opacity),
    ),
  );

  /// White bottom sheet-like card. Always uses its natural height; the white
  /// filler sliver in build() covers any leftover space below it.
  Widget _formCard(BuildContext context, bool isLoading, double gap) {
    return Container(
      padding: EdgeInsets.fromLTRB(
        Responsive.sp(22),
        Responsive.sp(12),
        Responsive.sp(22),
        Responsive.sp(24) + MediaQuery.of(context).padding.bottom,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(36)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, -8),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // small handle
            Center(
              child: Container(
                width: Responsive.sp(42),
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.black.withOpacity(0.10),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            SizedBox(height: Responsive.sp(20)),
            _modeSwitch(),
            SizedBox(height: Responsive.sp(24)),
            AnimatedSize(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              alignment: Alignment.topCenter,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (_isRegisterMode) ...[
                    _nameField(),
                    SizedBox(height: gap),
                    _emailField(),
                    SizedBox(height: gap),
                    _referralField(),
                  ] else
                    _emailField(),
                ],
              ),
            ),
            SizedBox(height: Responsive.sp(26)),
            _primaryButton(
              _isRegisterMode ? 'Create Account' : 'Login with Email',
              isLoading,
              _isRegisterMode ? _handleRegister : _handleLogin,
            ),
            SizedBox(height: Responsive.sp(18)),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final gap = Responsive.sp(16);

    return PopScope(
      canPop: !widget.isFromOnboarding,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        if (widget.isFromOnboarding) context.go('/home');
      },
      child: Scaffold(
        backgroundColor: _themeBlue,
        body: BlocConsumer<AuthBloc, AuthState>(
          listenWhen: (prev, curr) =>
          ModalRoute.of(context)?.isCurrent ?? false,
          listener: (context, state) {
            if (state is OtpSentState && !state.isResend) {
              AppSnackbar.success(state.message);
              _openOtp(state);
            } else if (state is AuthErrorState) {
              AppSnackbar.error(state.errorMessage);
            }
          },
          builder: (context, state) {
            final isLoading = state is AuthLoadingState;

            return AnnotatedRegion<SystemUiOverlayStyle>(
              value: SystemUiOverlayStyle.light,
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [_themeBlue, _themeBlueDark],
                  ),
                ),
                child: Stack(
                  children: [
                    // decorative background shapes
                    Positioned(top: -60, right: -50, child: _blob(210, 0.08)),
                    Positioned(top: 140, left: -80, child: _blob(160, 0.06)),
                    Positioned(
                        bottom: -90, right: -60, child: _blob(220, 0.05)),
                    SafeArea(
                      bottom: false,
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 480),
                          // The card always takes its natural height (so it can
                          // never overflow, even when validation errors appear
                          // or the keyboard is open). An empty white filler
                          // sliver below it covers any leftover screen height
                          // on tall phones, so no blue shows at the bottom.
                          child: CustomScrollView(
                            keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                            slivers: [
                              SliverToBoxAdapter(child: _header()),
                              SliverToBoxAdapter(
                                child: _formCard(context, isLoading, gap),
                              ),
                              SliverFillRemaining(
                                hasScrollBody: false,
                                child: Container(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}