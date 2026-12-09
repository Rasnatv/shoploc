//
// import 'dart:async';
// import 'package:flutter/material.dart';
// import 'package:flutter/services.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import 'package:go_router/go_router.dart';
// import 'package:google_fonts/google_fonts.dart';
// import 'package:shoploc/app/core/theme/app_colors.dart';
// import 'package:shoploc/app/core/theme/app_text_style.dart';
// import 'package:shoploc/app/widgets/appsnackbar.dart';
// import 'package:shoploc/app/widgets/responsive.dart';
// import 'package:shoploc/app/widgets/shoploc_logo.dart';
//
// import '../bloc/authbloc/auth_bloc.dart';
//
// class OtpScreen extends StatefulWidget {
//   final String userName;
//   final String destination; // email
//   final String verificationType; // 'register' | 'login'
//
//   const OtpScreen({
//     super.key,
//     required this.userName,
//     required this.destination,
//     required this.verificationType,
//   });
//
//   @override
//   State<OtpScreen> createState() => _OtpScreenState();
// }
//
// class _OtpScreenState extends State<OtpScreen> {
//   static const int _otpLength = 6;
//   static const Color _themeBlue = AppColors.brandBlue;
//
//   final _otpController = TextEditingController();
//   final _focusNode = FocusNode();
//   Timer? _timer;
//   int _secondsLeft = 60;
//
//   bool get _isRegister => widget.verificationType == 'register';
//
//   @override
//   void initState() {
//     super.initState();
//     _startTimer();
//     _otpController.addListener(() => setState(() {}));
//     _focusNode.addListener(() => setState(() {}));
//   }
//
//   void _startTimer() {
//     _timer?.cancel();
//     _secondsLeft = 60;
//     if (mounted) setState(() {});
//     _timer = Timer.periodic(const Duration(seconds: 1), (t) {
//       if (!mounted) {
//         t.cancel();
//         return;
//       }
//       if (_secondsLeft <= 1) t.cancel();
//       setState(() => _secondsLeft--);
//     });
//   }
//
//   @override
//   void dispose() {
//     _timer?.cancel();
//     _otpController.dispose();
//     _focusNode.dispose();
//     super.dispose();
//   }
//
//   void _verify() {
//     final otp = _otpController.text.trim();
//     if (otp.length != _otpLength) {
//       AppSnackbar.error('Please enter the 6 digit OTP');
//       return;
//     }
//     FocusScope.of(context).unfocus();
//     context.read<AuthBloc>().add(VerifyOtpRequested(
//       email: widget.destination,
//       otp: otp,
//       isRegister: _isRegister,
//     ));
//   }
//
//   void _resend() {
//     if (_secondsLeft > 0) return;
//     _otpController.clear();
//     context.read<AuthBloc>().add(ResendOtpRequested());
//     _startTimer();
//   }
//
//   // ---------- UI helpers ----------
//   Widget _backButton() {
//     return Padding(
//       padding: EdgeInsets.only(left: Responsive.sp(16), top: Responsive.sp(8)),
//       child: GestureDetector(
//         onTap: () => context.pop(false),
//         child: Container(
//           width: Responsive.sp(36),
//           height: Responsive.sp(36),
//           decoration: const BoxDecoration(
//             color: Colors.white,
//             shape: BoxShape.circle,
//             boxShadow: [
//               BoxShadow(
//                 color: Color(0x18000000),
//                 blurRadius: 8,
//                 offset: Offset(0, 2),
//               ),
//             ],
//           ),
//           child: Icon(Icons.arrow_back_ios_new_rounded,
//               color: AppColors.textPrimary, size: Responsive.sp(16)),
//         ),
//       ),
//     );
//   }
//
//   Widget _otpBoxes() {
//     final text = _otpController.text;
//     final activeIndex = text.length.clamp(0, _otpLength - 1);
//     final hasFocus = _focusNode.hasFocus;
//
//     return GestureDetector(
//       onTap: () => _focusNode.requestFocus(),
//       child: Stack(
//         children: [
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: List.generate(_otpLength, (i) {
//               final filled = i < text.length;
//               final isActive = hasFocus && i == activeIndex;
//               return Container(
//                 width: Responsive.sp(42),
//                 height: Responsive.sp(52),
//                 alignment: Alignment.center,
//                 decoration: BoxDecoration(
//                   color: AppColors.inputBackground,
//                   borderRadius: BorderRadius.circular(10),
//                   border: Border.all(
//                     color: isActive
//                         ? _themeBlue
//                         : (filled ? _themeBlue.withOpacity(0.5) : AppColors.border),
//                     width: isActive ? 1.8 : 1,
//                   ),
//                 ),
//                 child: Text(
//                   filled ? text[i] : '',
//                   style: GoogleFonts.plusJakartaSans(
//                     textStyle: TextStyle(
//                       fontFamily: AppTextStyle.bodyFont,
//                       fontSize: Responsive.sp(22),
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                 ),
//               );
//             }),
//           ),
//           // Invisible field that actually captures the input / autofill.
//           Positioned.fill(
//             child: Opacity(
//               opacity: 0,
//               child: TextField(
//                 controller: _otpController,
//                 focusNode: _focusNode,
//                 autofocus: true,
//                 keyboardType: TextInputType.number,
//                 maxLength: _otpLength,
//                 autofillHints: const [AutofillHints.oneTimeCode],
//                 enableInteractiveSelection: false,
//                 showCursor: false,
//                 inputFormatters: [FilteringTextInputFormatter.digitsOnly],
//                 decoration: const InputDecoration(
//                   counterText: '',
//                   border: InputBorder.none,
//                 ),
//                 onChanged: (v) {
//                   final loading = context.read<AuthBloc>().state is AuthLoadingState;
//                   if (v.length == _otpLength && !loading) _verify();
//                 },
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _primaryButton(String text, bool loading, VoidCallback onTap) {
//     return SizedBox(
//       width: double.infinity,
//       height: Responsive.sp(50),
//       child: ElevatedButton(
//         style: ElevatedButton.styleFrom(
//           backgroundColor: _themeBlue,
//           foregroundColor: Colors.white,
//           elevation: 0,
//           shape:
//           RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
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
//             : Text(
//           text,
//           style: GoogleFonts.plusJakartaSans(
//             textStyle: TextStyle(
//               fontFamily: AppTextStyle.bodyFont,
//               fontSize: Responsive.sp(15.5),
//               fontWeight: FontWeight.w700,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _resendRow(bool loading) {
//     final base = GoogleFonts.plusJakartaSans(
//       textStyle: TextStyle(
//         fontFamily: AppTextStyle.bodyFont,
//         fontSize: Responsive.sp(13.5),
//         color: AppColors.textSecondary,
//       ),
//     );
//
//     return Center(
//       child: _secondsLeft > 0
//           ? RichText(
//         text: TextSpan(
//           text: 'Resend code in ',
//           style: base,
//           children: [
//             TextSpan(
//               text: '00:${_secondsLeft.toString().padLeft(2, '0')}',
//               style: TextStyle(
//                 color: _themeBlue,
//                 fontWeight: FontWeight.w700,
//               ),
//             ),
//           ],
//         ),
//       )
//           : GestureDetector(
//         onTap: loading ? null : _resend,
//         child: RichText(
//           text: TextSpan(
//             text: "Didn't get the code? ",
//             style: base,
//             children: const [
//               TextSpan(
//                 text: 'Resend',
//                 style: TextStyle(
//                   color: _themeBlue,
//                   fontWeight: FontWeight.bold,
//                   decoration: TextDecoration.underline,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.scaffoldBackground,
//       appBar: AppBar(
//         backgroundColor: Colors.transparent,
//         elevation: 0,
//         automaticallyImplyLeading: false,
//         leadingWidth: Responsive.sp(60),
//         leading: _backButton(),
//       ),
//       body: BlocConsumer<AuthBloc, AuthState>(
//         listenWhen: (prev, curr) => ModalRoute.of(context)?.isCurrent ?? false,
//         listener: (context, state) {
//           if (state is AuthenticatedState) {
//             AppSnackbar.success(
//                 'Welcome, ${state.user.name}! Your account is verified.');
//             context.pop(true); // CheckoutAuthScreen handles the next navigation
//           } else if (state is OtpSentState && state.isResend) {
//             AppSnackbar.success(state.message);
//           } else if (state is AuthErrorState) {
//             AppSnackbar.error(state.errorMessage);
//           }
//         },
//         builder: (context, state) {
//           final loading = state is AuthLoadingState;
//
//           return SafeArea(
//             child: Center(
//               child: SingleChildScrollView(
//                 keyboardDismissBehavior:
//                 ScrollViewKeyboardDismissBehavior.onDrag,
//                 padding: EdgeInsets.symmetric(
//                     horizontal: Responsive.sp(20), vertical: Responsive.sp(12)),
//                 child: Container(
//                   width: double.infinity,
//                   constraints: const BoxConstraints(maxWidth: 420),
//                   padding: EdgeInsets.symmetric(
//                       horizontal: Responsive.sp(24),
//                       vertical: Responsive.sp(26)),
//                   decoration: BoxDecoration(
//                     color: Colors.white,
//                     borderRadius: BorderRadius.circular(20),
//                     border: Border.all(color: AppColors.borderLight),
//                     boxShadow: const [
//                       BoxShadow(
//                         color: AppColors.shadowMedium,
//                         blurRadius: 20,
//                         offset: Offset(0, 6),
//                       ),
//                     ],
//                   ),
//                   child: Column(
//                     mainAxisSize: MainAxisSize.min,
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Center(
//                         child: ShoplocLogo(
//                             fontSize: Responsive.sp(40), showTagline: false),
//                       ),
//                       SizedBox(height: Responsive.sp(20)),
//                       Text(
//                         'VERIFICATION',
//                         style: GoogleFonts.plusJakartaSans(
//                           textStyle: TextStyle(
//                             fontFamily: AppTextStyle.bodyFont,
//                             color: _themeBlue,
//                             fontSize: Responsive.sp(12),
//                             fontWeight: FontWeight.w800,
//                             letterSpacing: 1.5,
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: Responsive.sp(6)),
//                       Text(
//                         'Verify your email',
//                         style: GoogleFonts.playfairDisplay(
//                           textStyle: TextStyle(
//                             fontFamily: AppTextStyle.headingFont,
//                             fontSize: Responsive.sp(26),
//                             fontWeight: FontWeight.w700,
//                             color: AppColors.textPrimary,
//                             letterSpacing: -0.4,
//                           ),
//                         ),
//                       ),
//                       SizedBox(height: Responsive.sp(6)),
//                       RichText(
//                         text: TextSpan(
//                           text: 'We sent a 6 digit code to\n',
//                           style: GoogleFonts.plusJakartaSans(
//                             textStyle: TextStyle(
//                               fontFamily: AppTextStyle.bodyFont,
//                               fontSize: Responsive.sp(13.5),
//                               height: 1.4,
//                               color: AppColors.textSecondary,
//                             ),
//                           ),
//                           children: [
//                             TextSpan(
//                               text: widget.destination,
//                               style: TextStyle(
//                                 fontWeight: FontWeight.w700,
//                                 color: AppColors.textPrimary,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                       SizedBox(height: Responsive.sp(24)),
//                       _otpBoxes(),
//                       SizedBox(height: Responsive.sp(24)),
//                       _primaryButton('Verify & Continue', loading, _verify),
//                       SizedBox(height: Responsive.sp(18)),
//                       _resendRow(loading),
//                       SizedBox(height: Responsive.sp(10)),
//                       Center(
//                         child: GestureDetector(
//                           onTap: () => context.pop(false),
//                           child: Text(
//                             'Change email',
//                             style: GoogleFonts.plusJakartaSans(
//                               textStyle: TextStyle(
//                                 fontFamily: AppTextStyle.bodyFont,
//                                 fontSize: Responsive.sp(13),
//                                 fontWeight: FontWeight.w600,
//                                 color: _themeBlue,
//                                 decoration: TextDecoration.underline,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//             ),
//           );
//         },
//       ),
//     );
//   }
// }

import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shoploc/app/core/theme/app_colors.dart';
import 'package:shoploc/app/core/theme/app_text_style.dart';
import 'package:shoploc/app/widgets/appsnackbar.dart';
import 'package:shoploc/app/widgets/responsive.dart';
import 'package:shoploc/app/widgets/shoploc_logo.dart';

import '../bloc/authbloc/auth_bloc.dart';

class OtpScreen extends StatefulWidget {
  final String userName;
  final String destination; // email
  final String verificationType; // 'register' | 'login'

  const OtpScreen({
    super.key,
    required this.userName,
    required this.destination,
    required this.verificationType,
  });

  @override
  State<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends State<OtpScreen> {
  static const int _otpLength = 6;
  static const int _resendSeconds = 60;
  static const Color _themeBlue = AppColors.brandBlue;
  static final Color _themeBlueDark = Color.lerp(_themeBlue, Colors.black, 0.28)!;

  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;
  int _secondsLeft = _resendSeconds;

  bool get _isRegister => widget.verificationType == 'register';

  @override
  void initState() {
    super.initState();
    _startTimer();
    _otpController.addListener(() => setState(() {}));
    _focusNode.addListener(() => setState(() {}));
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsLeft = _resendSeconds;
    if (mounted) setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      if (_secondsLeft <= 1) t.cancel();
      setState(() => _secondsLeft--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _verify() {
    final otp = _otpController.text.trim();
    if (otp.length != _otpLength) {
      AppSnackbar.error('Please enter the 6 digit OTP');
      return;
    }
    FocusScope.of(context).unfocus();
    context.read<AuthBloc>().add(VerifyOtpRequested(
      email: widget.destination,
      otp: otp,
      isRegister: _isRegister,
    ));
  }

  void _resend() {
    if (_secondsLeft > 0) return;
    _otpController.clear();
    context.read<AuthBloc>().add(ResendOtpRequested());
    _startTimer();
  }

  // ---------- UI helpers ----------
  TextStyle _body({double size = 13.5, FontWeight? weight, Color? color, double? height}) =>
      GoogleFonts.plusJakartaSans(
        textStyle: TextStyle(
          fontFamily: AppTextStyle.bodyFont,
          fontSize: Responsive.sp(size),
          fontWeight: weight,
          color: color,
          height: height,
        ),
      );


  Widget _blob(double size, double opacity) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: Colors.white.withOpacity(opacity),
    ),
  );

  Widget _circleButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: Responsive.sp(38),
        height: Responsive.sp(38),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.16),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white.withOpacity(0.3)),
        ),
        child: Icon(icon, color: Colors.white, size: Responsive.sp(16)),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
          Responsive.sp(24), Responsive.sp(8), Responsive.sp(24), Responsive.sp(30)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _circleButton(Icons.arrow_back_ios_new_rounded, () => context.pop(false)),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: Responsive.sp(12), vertical: Responsive.sp(7)),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.12),
                      blurRadius: 14,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ShoplocLogo(fontSize: Responsive.sp(22), showTagline: false),
              ),
            ],
          ),
          SizedBox(height: Responsive.sp(30)),
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.sp(10), vertical: Responsive.sp(4)),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.16),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'VERIFICATION',
              style: _body(size: 10.5, weight: FontWeight.w800, color: Colors.white)
                  .copyWith(letterSpacing: 1.6),
            ),
          ),
          SizedBox(height: Responsive.sp(12)),
          Text(
            'Check your\ninbox',
            style: GoogleFonts.playfairDisplay(
              textStyle: TextStyle(
                fontFamily: AppTextStyle.headingFont,
                fontSize: Responsive.sp(34),
                fontWeight: FontWeight.w700,
                color: Colors.white,
                letterSpacing: -0.5,
                height: 1.15,
              ),
            ),
          ),
          SizedBox(height: Responsive.sp(8)),
          Text(
            'Enter the code we sent to confirm it is really you.',
            style: _body(size: 13.5, color: Colors.white.withOpacity(0.85), height: 1.45),
          ),
        ],
      ),
    );
  }

  Widget _emailChip() {
    return Container(
      padding: EdgeInsets.all(Responsive.sp(12)),
      decoration: BoxDecoration(
        color: _themeBlue.withOpacity(0.06),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _themeBlue.withOpacity(0.12)),
      ),
      child: Row(
        children: [
          Container(
            width: Responsive.sp(44),
            height: Responsive.sp(44),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [_themeBlue, _themeBlueDark]),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: _themeBlue.withOpacity(0.3),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(Icons.mark_email_read_outlined,
                color: Colors.white, size: Responsive.sp(22)),
          ),
          SizedBox(width: Responsive.sp(12)),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('We sent a 6 digit code to',
                    style: _body(size: 12, color: AppColors.textSecondary)),
                SizedBox(height: Responsive.sp(2)),
                Text(
                  widget.destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: _body(
                      size: 14, weight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: () => context.pop(false),
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: Icon(Icons.edit_outlined,
                  size: Responsive.sp(18), color: _themeBlue),
            ),
          ),
        ],
      ),
    );
  }

  Widget _otpBoxes() {
    final text = _otpController.text;
    final activeIndex = text.length.clamp(0, _otpLength - 1);
    final hasFocus = _focusNode.hasFocus;

    return GestureDetector(
      onTap: () => _focusNode.requestFocus(),
      child: Stack(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: List.generate(_otpLength, (i) {
              final filled = i < text.length;
              final isActive = hasFocus && i == activeIndex;
              return AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                curve: Curves.easeOut,
                width: Responsive.sp(47),
                height: Responsive.sp(60),
                alignment: Alignment.center,
                transform: Matrix4.identity()..scale(isActive ? 1.06 : 1.0),
                transformAlignment: Alignment.center,
                decoration: BoxDecoration(
                  color: filled
                      ? _themeBlue.withOpacity(0.08)
                      : AppColors.inputBackground,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: isActive
                        ? _themeBlue
                        : (filled ? _themeBlue.withOpacity(0.45) : Colors.transparent),
                    width: isActive ? 2 : 1.4,
                  ),
                  boxShadow: isActive
                      ? [
                    BoxShadow(
                      color: _themeBlue.withOpacity(0.22),
                      blurRadius: 14,
                      offset: const Offset(0, 5),
                    )
                  ]
                      : null,
                ),
                child: filled
                    ? Text(
                  text[i],
                  style: GoogleFonts.plusJakartaSans(
                    textStyle: TextStyle(
                      fontFamily: AppTextStyle.bodyFont,
                      fontSize: Responsive.sp(24),
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                )
                    : (isActive
                    ? Container(
                  width: 2,
                  height: Responsive.sp(24),
                  decoration: BoxDecoration(
                    color: _themeBlue,
                    borderRadius: BorderRadius.circular(2),
                  ),
                )
                    : null),
              );
            }),
          ),
          // Invisible field that actually captures the input / autofill.
          Positioned.fill(
            child: Opacity(
              opacity: 0,
              child: TextField(
                controller: _otpController,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                maxLength: _otpLength,
                autofillHints: const [AutofillHints.oneTimeCode],
                enableInteractiveSelection: false,
                showCursor: false,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                  counterText: '',
                  border: InputBorder.none,
                ),
                onChanged: (v) {
                  final loading = context.read<AuthBloc>().state is AuthLoadingState;
                  if (v.length == _otpLength && !loading) _verify();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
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
            Text(text, style: _body(size: 15.5, weight: FontWeight.w700)),
            SizedBox(width: Responsive.sp(10)),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.arrow_forward_rounded, size: Responsive.sp(16)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _resendRow(bool loading) {
    final base = _body(size: 13.5, color: AppColors.textSecondary);

    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: _secondsLeft > 0
            ? Container(
          key: const ValueKey('timer'),
          padding: EdgeInsets.symmetric(
              horizontal: Responsive.sp(14), vertical: Responsive.sp(9)),
          decoration: BoxDecoration(
            color: AppColors.inputBackground,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: Responsive.sp(18),
                height: Responsive.sp(18),
                child: CircularProgressIndicator(
                  value: _secondsLeft / _resendSeconds,
                  strokeWidth: 2.4,
                  backgroundColor: _themeBlue.withOpacity(0.15),
                  valueColor: const AlwaysStoppedAnimation<Color>(_themeBlue),
                ),
              ),
              SizedBox(width: Responsive.sp(10)),
              RichText(
                text: TextSpan(
                  text: 'Resend code in ',
                  style: base,
                  children: [
                    TextSpan(
                      text: '00:${_secondsLeft.toString().padLeft(2, '0')}',
                      style: const TextStyle(
                        color: _themeBlue,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            : GestureDetector(
          key: const ValueKey('resend'),
          onTap: loading ? null : _resend,
          child: Container(
            padding: EdgeInsets.symmetric(
                horizontal: Responsive.sp(16), vertical: Responsive.sp(10)),
            decoration: BoxDecoration(
              color: _themeBlue.withOpacity(0.08),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.refresh_rounded,
                    size: Responsive.sp(16), color: _themeBlue),
                SizedBox(width: Responsive.sp(6)),
                Text("Didn't get the code? ", style: base),
                Text('Resend',
                    style: _body(
                        size: 13.5,
                        weight: FontWeight.w800,
                        color: _themeBlue)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _themeBlue,
      body: BlocConsumer<AuthBloc, AuthState>(
        listenWhen: (prev, curr) => ModalRoute.of(context)?.isCurrent ?? false,
        listener: (context, state) {
          if (state is AuthenticatedState) {
            AppSnackbar.success(
                'Welcome, ${state.user.name}! Your account is verified.');
            context.pop(true); // CheckoutAuthScreen handles the next navigation
          } else if (state is OtpSentState && state.isResend) {
            AppSnackbar.success(state.message);
          } else if (state is AuthErrorState) {
            AppSnackbar.error(state.errorMessage);
          }
        },
        builder: (context, state) {
          final loading = state is AuthLoadingState;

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
                  Positioned(top: -60, right: -50, child: _blob(210, 0.08)),
                  Positioned(top: 120, left: -70, child: _blob(150, 0.06)),
                  SafeArea(
                    bottom: false,
                    child: LayoutBuilder(
                      builder: (context, constraints) => SingleChildScrollView(
                        keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                        child: Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 480),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _header(),
                                Container(
                                  constraints: BoxConstraints(
                                      minHeight: constraints.maxHeight * 0.62),
                                  padding: EdgeInsets.fromLTRB(
                                      Responsive.sp(22),
                                      Responsive.sp(28),
                                      Responsive.sp(22),
                                      Responsive.sp(24) +
                                          MediaQuery.of(context).padding.bottom),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(36)),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.12),
                                        blurRadius: 30,
                                        offset: const Offset(0, -8),
                                      ),
                                    ],
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.stretch,
                                    children: [
                                      _emailChip(),
                                      SizedBox(height: Responsive.sp(28)),
                                      _otpBoxes(),
                                      SizedBox(height: Responsive.sp(30)),
                                      _primaryButton(
                                          'Verify & Continue', loading, _verify),
                                      SizedBox(height: Responsive.sp(20)),
                                      _resendRow(loading),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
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
    );
  }
}