import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../state/app_state.dart';
import '../../../../utils/validators.dart';
import '../../../../widgets/animated_press_wrapper.dart';
import '../../../../widgets/entrance_motion.dart';
import '../viewmodels/auth_view_model.dart';

class AuthView extends StatefulWidget {
  final AppState state;
  final AuthViewModel? viewModel;

  const AuthView({
    super.key,
    required this.state,
    this.viewModel,
  });

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  late final AuthViewModel _viewModel;
  late final bool _ownsViewModel;

  final TextEditingController phone = TextEditingController();
  final TextEditingController name = TextEditingController();
  final TextEditingController pass = TextEditingController();
  final TextEditingController otpCode = TextEditingController();
  final TextEditingController newPass = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _phoneFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  final FocusNode _otpFocus = FocusNode();
  final FocusNode _newPassFocus = FocusNode();

  bool _obscurePassword = true;
  bool _obscureNewPassword = true;

  @override
  void initState() {
    super.initState();
    _ownsViewModel = widget.viewModel == null;
    _viewModel = widget.viewModel ?? getIt<AuthViewModel>();
  }

  @override
  void dispose() {
    phone.dispose();
    name.dispose();
    pass.dispose();
    otpCode.dispose();
    newPass.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _passFocus.dispose();
    _otpFocus.dispose();
    _newPassFocus.dispose();
    if (_ownsViewModel) {
      _viewModel.dispose();
    }
    super.dispose();
  }

  Future<void> submit() async {
    FocusScope.of(context).unfocus();
    _viewModel.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (!_viewModel.isForgotStep && !_viewModel.isRegisterMode) {
      final session = await _viewModel.login(
        phone: phone.text.trim(),
        password: pass.text.trim(),
      );
      if (session != null) {
        await widget.state.applySession(session);
        if (!mounted) return;
        if (Navigator.of(context).canPop()) {
          Navigator.of(context).pop();
        }
      }
      return;
    }

    if (_viewModel.isRegisterMode) {
      await _viewModel.sendOtp(phone: phone.text.trim(), type: 'register');
      return;
    }

    if (_viewModel.isForgotStep) {
      await _viewModel.sendOtp(phone: phone.text.trim(), type: 'forgot');
      return;
    }
  }

  Future<void> verifyAndSubmit() async {
    FocusScope.of(context).unfocus();
    _viewModel.clearError();

    if (!(_formKey.currentState?.validate() ?? false)) return;

    if (_viewModel.isForgotStep) {
      final ok = await _viewModel.submitResetPassword(
        phone: phone.text.trim(),
        otpCode: otpCode.text.trim(),
        newPassword: newPass.text.trim(),
      );
      if (!mounted) return;
      if (ok) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Password berhasil diubah! Silakan masuk.'),
            backgroundColor: green,
          ),
        );
        otpCode.clear();
        newPass.clear();
        pass.clear();
      }
      return;
    }

    final session = await _viewModel.verifyRegistrationOtp(
      phone: phone.text.trim(),
      otpCode: otpCode.text.trim(),
      name: name.text.trim(),
      password: pass.text.trim(),
    );
    if (session != null) {
      await widget.state.applySession(session);
      if (!mounted) return;
      if (Navigator.of(context).canPop()) {
        Navigator.of(context).pop();
      }
    }
  }

  void switchMode(bool isRegister) {
    FocusScope.of(context).unfocus();
    _viewModel.switchMode(isRegister);
    name.clear();
    phone.clear();
    pass.clear();
    otpCode.clear();
    newPass.clear();
    setState(() {
      _obscurePassword = true;
      _obscureNewPassword = true;
    });
    _formKey.currentState?.reset();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _viewModel,
      builder: (context, _) {
        final register = _viewModel.isRegisterMode;
        final isOtpStep = _viewModel.isOtpStep;
        final isForgotStep = _viewModel.isForgotStep;
        final busy = _viewModel.isLoading;
        final error = _viewModel.errorMessage;

        return Scaffold(
          backgroundColor: brown,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // TOMBOL BACK & HEADER ATAS
                      Row(
                        children: [
                          if (Navigator.of(context).canPop() ||
                              isOtpStep ||
                              isForgotStep) ...[
                            Container(
                              decoration: BoxDecoration(
                                color: brown2,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: border),
                              ),
                              child: IconButton(
                                icon: const Icon(Icons.arrow_back,
                                    color: Colors.white, size: 20),
                                onPressed: busy
                                    ? null
                                    : () {
                                        if (isOtpStep || isForgotStep) {
                                          _viewModel.exitSubStep();
                                        } else if (Navigator.of(context)
                                            .canPop()) {
                                          Navigator.of(context).pop();
                                        }
                                      },
                                tooltip: 'Kembali',
                              ),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Container(
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: green,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            alignment: Alignment.center,
                            child: const Text('PL',
                                style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14)),
                          ),
                          const SizedBox(width: 10),
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Puthu Lanang',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14)),
                              Text('Mobile Smart Takeaway App',
                                  style: TextStyle(color: muted, fontSize: 10)),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 30),

                      // LOGO TENGAH & JUDUL
                      EntranceMotion(
                        index: 0,
                        child: Center(
                          child: Column(
                            children: [
                              Container(
                                width: 64,
                                height: 64,
                                decoration: BoxDecoration(
                                  color: green,
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Center(
                                  child: Icon(Icons.local_fire_department,
                                      color: brown, size: 34),
                                ),
                              ),
                              const SizedBox(height: 16),
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 220),
                                child: Text(
                                  isForgotStep
                                      ? 'Pulihkan Password'
                                      : (isOtpStep
                                          ? 'Verifikasi WhatsApp'
                                          : 'Puthu Lanang Malang'),
                                  key: ValueKey<String>(
                                      '$isForgotStep-$isOtpStep'),
                                  style: const TextStyle(
                                      color: cream,
                                      fontSize: 22,
                                      fontWeight: FontWeight.w900),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                isForgotStep
                                    ? 'Masukkan nomor WA untuk reset sandi'
                                    : (isOtpStep
                                        ? 'Masukkan 4 digit kode yang dikirim via WA'
                                        : 'Pelanggan End-User Mobile App'),
                                style: const TextStyle(
                                    color: gold,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),

                      const SizedBox(height: 24),

                      // KARTU UTAMA FORM
                      EntranceMotion(
                        index: 1,
                        child: Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: brown2,
                            border: Border.all(color: border),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: Form(
                            key: _formKey,
                            child: AutofillGroup(
                              child: AnimatedSize(
                                duration: const Duration(milliseconds: 240),
                                curve: Curves.easeOutCubic,
                                alignment: Alignment.topCenter,
                                child: Column(
                                  children: [
                                    if (!isOtpStep && !isForgotStep) ...[
                                      Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: brown,
                                          borderRadius:
                                              BorderRadius.circular(14),
                                          border: Border.all(color: border),
                                        ),
                                        child: Row(
                                          children: [
                                            Expanded(
                                              child: AnimatedPressWrapper(
                                                pressedScale: 0.97,
                                                enabled: !busy,
                                                onTap: busy
                                                    ? null
                                                    : () => switchMode(false),
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 220),
                                                  curve: Curves.easeOutCubic,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: !register
                                                        ? green
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 4),
                                                      child: Text(
                                                        'Masuk Akun',
                                                        style: TextStyle(
                                                            color: !register
                                                                ? Colors.white
                                                                : muted,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                            Expanded(
                                              child: AnimatedPressWrapper(
                                                pressedScale: 0.97,
                                                enabled: !busy,
                                                onTap: busy
                                                    ? null
                                                    : () => switchMode(true),
                                                child: AnimatedContainer(
                                                  duration: const Duration(
                                                      milliseconds: 220),
                                                  curve: Curves.easeOutCubic,
                                                  padding: const EdgeInsets
                                                      .symmetric(vertical: 10),
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: register
                                                        ? green
                                                        : Colors.transparent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            10),
                                                  ),
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    child: Padding(
                                                      padding: const EdgeInsets
                                                          .symmetric(
                                                          horizontal: 4),
                                                      child: Text(
                                                        'Daftar Akun Baru',
                                                        style: TextStyle(
                                                            color: register
                                                                ? Colors.white
                                                                : muted,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            fontSize: 13),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                    ],
                                    if (isOtpStep) ...[
                                      _field(
                                        label: 'KODE OTP (4 DIGIT)',
                                        controller: otpCode,
                                        focusNode: _otpFocus,
                                        textInputAction: isForgotStep
                                            ? TextInputAction.next
                                            : TextInputAction.done,
                                        onFieldSubmitted: (_) {
                                          if (isForgotStep) {
                                            _newPassFocus.requestFocus();
                                          } else if (!busy) {
                                            verifyAndSubmit();
                                          }
                                        },
                                        icon: Icons.lock_clock_outlined,
                                        keyboardType: TextInputType.number,
                                        hint: 'Masukkan kode OTP',
                                        inputFormatters: [
                                          ...Validators.digitsOnly,
                                          LengthLimitingTextInputFormatter(4)
                                        ],
                                        validator: (v) =>
                                            Validators.otp(v, length: 4),
                                      ),
                                      if (isForgotStep) ...[
                                        _field(
                                          label: 'KATA SANDI BARU',
                                          controller: newPass,
                                          focusNode: _newPassFocus,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) {
                                            if (!busy) verifyAndSubmit();
                                          },
                                          icon: Icons.lock_reset,
                                          obscure: _obscureNewPassword,
                                          onToggleObscure: () => setState(() {
                                            _obscureNewPassword =
                                                !_obscureNewPassword;
                                          }),
                                          hint:
                                              'Password baru (min. 6 karakter)',
                                          validator: (v) => Validators.password(
                                              v,
                                              fieldName: 'Kata sandi baru',
                                              minLength: 6),
                                        ),
                                        _PasswordStrengthIndicator(
                                          controller: newPass,
                                        ),
                                      ],
                                    ] else ...[
                                      if (register)
                                        _field(
                                          label: 'NAMA LENGKAP',
                                          controller: name,
                                          focusNode: _nameFocus,
                                          textInputAction: TextInputAction.next,
                                          onFieldSubmitted: (_) =>
                                              _phoneFocus.requestFocus(),
                                          icon: Icons.person_outline,
                                          hint: 'Contoh: Budi Santoso',
                                          helperText:
                                              '3–50 karakter huruf untuk identitas pesanan',
                                          keyboardType: TextInputType.name,
                                          textCapitalization:
                                              TextCapitalization.words,
                                          autofillHints: const [
                                            AutofillHints.name,
                                          ],
                                          inputFormatters: [
                                            LengthLimitingTextInputFormatter(
                                                50),
                                          ],
                                          validator: (v) => Validators.name(v,
                                              fieldName: 'Nama lengkap'),
                                        ),
                                      _field(
                                        label: 'NOMOR WHATSAPP',
                                        controller: phone,
                                        focusNode: _phoneFocus,
                                        textInputAction: isForgotStep
                                            ? TextInputAction.done
                                            : TextInputAction.next,
                                        onFieldSubmitted: (_) {
                                          if (isForgotStep) {
                                            if (!busy) submit();
                                          } else {
                                            _passFocus.requestFocus();
                                          }
                                        },
                                        icon: Icons.phone_outlined,
                                        keyboardType: TextInputType.phone,
                                        hint: '0812-3456-7890',
                                        helperText:
                                            'Gunakan awalan 08 atau +62 (9–15 digit)',
                                        autofillHints: const [
                                          AutofillHints.telephoneNumber,
                                        ],
                                        inputFormatters:
                                            Validators.whatsappPhone,
                                        validator: (v) => Validators.phone(v),
                                      ),
                                      if (!isForgotStep) ...[
                                        _field(
                                          label: register
                                              ? 'KATA SANDI'
                                              : 'PASSWORD',
                                          controller: pass,
                                          focusNode: _passFocus,
                                          textInputAction: TextInputAction.done,
                                          onFieldSubmitted: (_) {
                                            if (!busy) submit();
                                          },
                                          icon: Icons.lock_outline,
                                          obscure: _obscurePassword,
                                          onToggleObscure: () => setState(() {
                                            _obscurePassword =
                                                !_obscurePassword;
                                          }),
                                          autofillHints: [
                                            register
                                                ? AutofillHints.newPassword
                                                : AutofillHints.password,
                                          ],
                                          hint: 'Kata Sandi Anda',
                                          validator: (v) => Validators.password(
                                            v,
                                            fieldName: register
                                                ? 'Kata sandi'
                                                : 'Password',
                                            minLength: register ? 6 : 0,
                                          ),
                                        ),
                                        if (register)
                                          _PasswordStrengthIndicator(
                                            controller: pass,
                                          ),
                                      ],
                                      if (!register && !isForgotStep)
                                        Align(
                                          alignment: Alignment.centerRight,
                                          child: TextButton(
                                            onPressed: busy
                                                ? null
                                                : () {
                                                    pass.clear();
                                                    _viewModel
                                                        .enterForgotPasswordMode();
                                                  },
                                            child: const Text(
                                              'Lupa Password?',
                                              style: TextStyle(
                                                  color: gold,
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold),
                                            ),
                                          ),
                                        ),
                                    ],
                                    AnimatedSwitcher(
                                      duration:
                                          const Duration(milliseconds: 220),
                                      switchInCurve: Curves.easeOutCubic,
                                      switchOutCurve: Curves.easeInCubic,
                                      child: error != null
                                          ? _AuthErrorBanner(
                                              key: ValueKey<String>(error),
                                              message: error,
                                              onDismiss: _viewModel.clearError,
                                            )
                                          : const SizedBox.shrink(
                                              key: ValueKey('no-auth-error'),
                                            ),
                                    ),
                                    const SizedBox(height: 8),
                                    _buildPrimaryActionButton(
                                      busy: busy,
                                      isOtpStep: isOtpStep,
                                      isForgotStep: isForgotStep,
                                      register: register,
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
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPrimaryActionButton({
    required bool busy,
    required bool isOtpStep,
    required bool isForgotStep,
    required bool register,
  }) {
    final String idleLabel = isOtpStep
        ? (isForgotStep ? 'Reset Password' : 'Verifikasi & Daftar')
        : (isForgotStep || register)
            ? 'Kirim Kode OTP'
            : 'Masuk Sekarang';
    final String loadingLabel = isOtpStep
        ? (isForgotStep
            ? 'Menyimpan Kata Sandi...'
            : 'Memverifikasi & Mendaftar...')
        : isForgotStep
            ? 'Mengirim OTP Pemulihan...'
            : (register ? 'Mengirim Kode OTP...' : 'Memverifikasi Akun...');
    final String? busyHint = busy
        ? (isOtpStep
            ? 'Memvalidasi kode OTP dengan server Puthu Lanang...'
            : register
                ? 'Menghubungkan ke layanan WhatsApp OTP...'
                : isForgotStep
                    ? 'Mengirim kode verifikasi ke WhatsApp Anda...'
                    : null)
        : null;
    final String activeLabel = busy ? loadingLabel : idleLabel;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Semantics(
          button: true,
          enabled: !busy,
          label: activeLabel,
          child: SizedBox(
            width: double.infinity,
            child: AnimatedPressWrapper(
              enabled: !busy,
              child: ElevatedButton(
                onPressed: busy ? null : (isOtpStep ? verifyAndSubmit : submit),
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: green.withValues(alpha: 0.58),
                  disabledForegroundColor: Colors.white.withValues(alpha: 0.92),
                  minimumSize: const Size.fromHeight(50),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  elevation: busy ? 0 : 2,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  child: Row(
                    key: ValueKey<String>(
                        '$busy-$isOtpStep-$isForgotStep-$register'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (busy) ...[
                        const SizedBox(
                          width: 17,
                          height: 17,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.2,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Flexible(
                        child: Text(
                          activeLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                          ),
                        ),
                      ),
                      if (!busy) ...[
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_rounded, size: 18),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        if (busyHint != null) ...[
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.sync_rounded, color: gold, size: 14),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  busyHint,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _field({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    required FormFieldValidator<String> validator,
    bool obscure = false,
    VoidCallback? onToggleObscure,
    FocusNode? focusNode,
    TextInputAction? textInputAction,
    ValueChanged<String>? onFieldSubmitted,
    TextInputType? keyboardType,
    String? hint,
    String? helperText,
    TextCapitalization textCapitalization = TextCapitalization.none,
    Iterable<String>? autofillHints,
    List<TextInputFormatter>? inputFormatters,
  }) {
    OutlineInputBorder outline(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: color, width: width),
        );

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label,
              style: const TextStyle(
                  color: muted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5)),
          const SizedBox(height: 6),
          TextFormField(
            controller: controller,
            focusNode: focusNode,
            obscureText: obscure,
            keyboardType: keyboardType,
            textInputAction: textInputAction,
            onFieldSubmitted: onFieldSubmitted,
            textCapitalization: textCapitalization,
            autofillHints: autofillHints,
            inputFormatters: inputFormatters,
            validator: validator,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            style: const TextStyle(color: cream, fontSize: 14),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: TextStyle(color: muted.withValues(alpha: 0.5)),
              helperText: helperText,
              helperStyle: TextStyle(
                color: muted.withValues(alpha: 0.78),
                fontSize: 11,
              ),
              prefixIcon: Icon(icon, color: gold, size: 20),
              suffixIcon: onToggleObscure != null
                  ? IconButton(
                      onPressed: onToggleObscure,
                      tooltip: obscure
                          ? 'Tampilkan kata sandi'
                          : 'Sembunyikan kata sandi',
                      icon: Icon(
                        obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        color: muted,
                        size: 20,
                      ),
                    )
                  : null,
              filled: true,
              fillColor: brown,
              border: outline(border),
              enabledBorder: outline(border),
              focusedBorder: outline(gold, 1.5),
              errorBorder: outline(Colors.redAccent),
              focusedErrorBorder: outline(Colors.redAccent, 1.5),
              errorStyle:
                  const TextStyle(color: Colors.redAccent, fontSize: 11),
              contentPadding: const EdgeInsets.symmetric(vertical: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _PasswordStrengthIndicator extends StatelessWidget {
  final TextEditingController controller;

  const _PasswordStrengthIndicator({required this.controller});

  int _evaluateStrength(String value) {
    final v = value.trim();
    if (v.isEmpty) return 0;
    int score = 0;
    if (v.length >= 6) score++;
    if (v.length >= 8) score++;
    if (RegExp(r'[A-Za-z]').hasMatch(v) && RegExp(r'\d').hasMatch(v)) score++;
    if (RegExp(r'[A-Z]').hasMatch(v) &&
        RegExp(r'[!@#$%^&*(),.?":{}|<>_\-]').hasMatch(v)) {
      score++;
    }
    return score.clamp(1, 4);
  }

  (String, Color) _levelInfo(int score) {
    switch (score) {
      case 1:
        return ('Lemah • Gunakan min. 6 karakter & angka', Colors.redAccent);
      case 2:
        return ('Cukup • Tambahkan angka atau huruf besar', gold);
      case 3:
        return ('Kuat • Kata sandi aman', const Color(0xFF66BB6A));
      case 4:
        return ('Sangat Kuat • Perlindungan optimal', green);
      default:
        return (
          'Minimal 6 karakter (kombinasi huruf & angka disarankan)',
          muted
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<TextEditingValue>(
      valueListenable: controller,
      builder: (context, value, _) {
        final score = _evaluateStrength(value.text);
        final (label, color) = _levelInfo(score);

        return Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: List.generate(4, (index) {
                  final active = score > index;
                  return Expanded(
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      curve: Curves.easeOutCubic,
                      height: 4,
                      margin: EdgeInsets.only(right: index < 3 ? 6 : 0),
                      decoration: BoxDecoration(
                        color: active ? color : border.withValues(alpha: 0.7),
                        borderRadius: BorderRadius.circular(99),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 6),
              Text(
                label,
                style: TextStyle(
                  color: score == 0 ? muted : color,
                  fontSize: 11,
                  fontWeight: score == 0 ? FontWeight.normal : FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AuthErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onDismiss;

  const _AuthErrorBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      label: 'Kesalahan autentikasi: $message',
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
        decoration: BoxDecoration(
          color: const Color(0xFF3A1A18),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: const Color(0xFFFF8A80).withValues(alpha: 0.45),
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 28,
              height: 28,
              margin: const EdgeInsets.only(top: 1),
              decoration: BoxDecoration(
                color: Colors.redAccent.withValues(alpha: 0.18),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.error_outline_rounded,
                color: Color(0xFFFF8A80),
                size: 16,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Gagal Memproses Permintaan',
                    style: TextStyle(
                      color: Color(0xFFFFB4AB),
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    style: const TextStyle(
                      color: Color(0xFFFFDAD6),
                      fontSize: 12,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: onDismiss,
              tooltip: 'Tutup pesan kesalahan',
              constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
              padding: EdgeInsets.zero,
              icon: const Icon(
                Icons.close_rounded,
                color: Color(0xFFFFB4AB),
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
