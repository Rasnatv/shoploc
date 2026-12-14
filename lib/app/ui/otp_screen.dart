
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

class _OtpScreenState extends State<OtpScreen> with WidgetsBindingObserver {
  static const int _otpLength = 6;

  /// OTP validity: 5 minutes (5:00). Change here if needed.
  static const int _otpSeconds = 300;

  static const Color _themeBlue = AppColors.brandBlue;
  static final Color _themeBlueDark = Color.lerp(_themeBlue, Colors.black, 0.28)!;

  final _otpController = TextEditingController();
  final _focusNode = FocusNode();
  Timer? _timer;
  late DateTime _expiresAt;
  int _secondsLeft = _otpSeconds;

  bool get _isRegister => widget.verificationType == 'register';
  bool get _expired => _secondsLeft <= 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _startTimer();
    _otpController.addListener(() => setState(() {}));
    _focusNode.addListener(() => setState(() {}));
  }

  /// Starts a fresh 5:00 countdown.
  void _startTimer() {
    _timer?.cancel();
    _expiresAt = DateTime.now().add(const Duration(seconds: _otpSeconds));
    _secondsLeft = _otpSeconds;
    if (mounted) setState(() {});
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  /// Time is calculated from the end time, so it stays correct even if the
  /// app was in the background.
  void _tick() {
    if (!mounted) {
      _timer?.cancel();
      return;
    }
    final left = _expiresAt.difference(DateTime.now()).inSeconds;
    setState(() => _secondsLeft = left < 0 ? 0 : left);
    if (left <= 0) _timer?.cancel();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _tick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _timer?.cancel();
    _otpController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  String get _timeText {
    final m = (_secondsLeft ~/ 60).toString().padLeft(2, '0');
    final s = (_secondsLeft % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  void _verify() {
    if (_expired) {
      AppSnackbar.error('OTP expired. Please resend a new code.');
      return;
    }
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
    if (!_expired) return;
    _otpController.clear();
    context.read<AuthBloc>().add(ResendOtpRequested());
    _startTimer();
    _focusNode.requestFocus();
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
    final hasFocus = _focusNode.hasFocus && !_expired;

    return GestureDetector(
      onTap: _expired ? null : () => _focusNode.requestFocus(),
      child: Opacity(
        opacity: _expired ? 0.45 : 1,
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
                          : (filled
                          ? _themeBlue.withOpacity(0.45)
                          : Colors.transparent),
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
                  enabled: !_expired,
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
                    final loading =
                    context.read<AuthBloc>().state is AuthLoadingState;
                    if (v.length == _otpLength && !loading && !_expired) {
                      _verify();
                    }
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _primaryButton(
      String text, bool loading, bool enabled, VoidCallback onTap) {
    final active = enabled && !loading;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        width: double.infinity,
        height: Responsive.sp(56),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [_themeBlue, _themeBlueDark]),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: _themeBlue.withOpacity(active ? 0.35 : 0.0),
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
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          ),
          onPressed: active ? onTap : null,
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
      ),
    );
  }

  /// 5:00 countdown while the code is valid, Resend button once it expires.
  Widget _resendRow(bool loading) {
    final base = _body(size: 13.5, color: AppColors.textSecondary);
    final lowTime = _secondsLeft <= 30;
    final timeColor = lowTime ? AppColors.error : _themeBlue;

    return Center(
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: !_expired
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
                  value: _secondsLeft / _otpSeconds,
                  strokeWidth: 2.4,
                  backgroundColor: timeColor.withOpacity(0.15),
                  valueColor: AlwaysStoppedAnimation<Color>(timeColor),
                ),
              ),
              SizedBox(width: Responsive.sp(10)),
              RichText(
                text: TextSpan(
                  text: 'Code expires in ',
                  style: base,
                  children: [
                    TextSpan(
                      text: _timeText,
                      style: TextStyle(
                        color: timeColor,
                        fontWeight: FontWeight.w700,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        )
            : Column(
          key: const ValueKey('resend'),
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Code expired',
              style: _body(
                  size: 13.5, weight: FontWeight.w700, color: AppColors.error),
            ),
            SizedBox(height: Responsive.sp(8)),
            GestureDetector(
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
          ],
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
                                      _primaryButton('Verify & Continue', loading,
                                          !_expired, _verify),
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