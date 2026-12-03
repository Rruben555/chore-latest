import 'package:flutter/material.dart';
import '../../../../../app/routes/app_routes.dart';
import '../../../../../cores/ui/app_snackbar.dart';
import '../../../../../cores/ui/run_action.dart';
import '../../../../../cores/utils/validators.dart';
import '../../controllers/auth_controller.dart';
import '../../widgets/auth_widgets.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.auth});
  final AuthController auth;
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _submitting = false;
  bool _remember = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  void _setSubmitting(bool v) => setState(() => _submitting = v);

  Future<void> _submit() async {
    if (_submitting) return;
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    await runAction<void>(
      context,
      action: () => widget.auth.signIn(email: _email.text, password: _password.text),
      onBusy: _setSubmitting,
      catchUnexpected: false,
      onSuccess: (_) => Navigator.pushNamedAndRemoveUntil(context, AppRoutes.family, (_) => false),
    );
  }

  Future<void> _forgotPassword() async {
    if (_submitting) return;
    final err = Validators.email(_email.text);
    if (err != null) {
      showAppSnack(context, 'Isi email yang valid dulu, lalu tekan Lupa Password.', isError: true);
      return;
    }
    await runAction<void>(
      context,
      action: () => widget.auth.sendPasswordReset(_email.text),
      onBusy: _setSubmitting,
      catchUnexpected: false,
      onSuccess: (_) => showAppSnack(context, 'Tautan atur ulang password dikirim ke ${_email.text.trim()}'),
    );
  }

  @override
  Widget build(BuildContext context) => AuthScaffold(
        child: Form(
          key: _formKey,
          autovalidateMode: AutovalidateMode.onUserInteraction,
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Center(child: AuthLogo()),
            const SizedBox(height: 32),
            const Text('Selamat Datang',
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w800, color: AuthColors.text)),
            const SizedBox(height: 6),
            const Text('Masuk untuk melanjutkan', style: TextStyle(fontSize: 15, color: AuthColors.muted)),
            const SizedBox(height: 28),
            AuthField(
              controller: _email,
              hint: 'Email',
              icon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              validator: Validators.email,
            ),
            const SizedBox(height: 16),
            AuthPasswordField(
              controller: _password,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _submit(),
              validator: (v) => Validators.required(v, 'Password'),
            ),
            const SizedBox(height: 12),
            Row(children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _remember,
                  activeColor: AuthColors.primary,
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                  onChanged: (v) => setState(() => _remember = v ?? false),
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text('Ingat saya', style: TextStyle(fontSize: 14, color: AuthColors.text)),
              ),
              GestureDetector(
                onTap: _forgotPassword,
                behavior: HitTestBehavior.opaque,
                child: const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Lupa Password?',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: AuthColors.primary)),
                ),
              ),
            ]),
            const SizedBox(height: 24),
            AuthButton(label: 'Masuk', loading: _submitting, onPressed: _submit),
            const SizedBox(height: 24),
            const AuthDivider(),
            const SizedBox(height: 16),
            AuthFooterLink(
              prompt: 'Belum punya akun?',
              actionLabel: 'Daftar Sekarang',
              onTap: _submitting ? null : () => Navigator.pushReplacementNamed(context, AppRoutes.register),
            ),
          ]),
        ),
      );
}
