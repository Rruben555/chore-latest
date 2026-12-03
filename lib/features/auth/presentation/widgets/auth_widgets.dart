import 'package:flutter/material.dart';

/// Warna & bentuk khusus layar masuk / daftar (mengikuti desain referensi).
class AuthColors {
  static const background = Color(0xFFF2F6F5);
  static const primary = Color(0xFF008075);
  static const text = Color(0xFF1A3A36);
  static const muted = Color(0xFF637A77);
  static const hint = Color(0xFF829995);
  static const border = Color(0xFFD5E5E1);
}

/// Logo kotak bulat lembut berisi ikon denyut.
class AuthLogo extends StatelessWidget {
  const AuthLogo({super.key});

  @override
  Widget build(BuildContext context) => Container(
        width: 76,
        height: 76,
        decoration: BoxDecoration(
          color: const Color(0xFFDCF2EE),
          borderRadius: BorderRadius.circular(20),
        ),
        child: const Icon(Icons.home_rounded, size: 44, color: AuthColors.primary),
      );
}

/// Kolom isian putih membulat dengan ikon di kiri (tanpa label di atasnya).
class AuthField extends StatelessWidget {
  const AuthField({
    super.key,
    required this.controller,
    required this.hint,
    required this.icon,
    this.validator,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.obscureText = false,
    this.suffix,
    this.onSubmitted,
    this.autofillHints,
    this.maxLength,
    this.textCapitalization = TextCapitalization.none,
  });

  final TextEditingController controller;
  final String hint;
  final IconData icon;
  final FormFieldValidator<String>? validator;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final bool obscureText;
  final Widget? suffix;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final int? maxLength;
  final TextCapitalization textCapitalization;

  static OutlineInputBorder _border(Color c, [double w = 1]) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide(color: c, width: w),
      );

  @override
  Widget build(BuildContext context) => TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        obscureText: obscureText,
        maxLines: 1,
        maxLength: maxLength,
        onFieldSubmitted: onSubmitted,
        autofillHints: autofillHints,
        textCapitalization: textCapitalization,
        style: const TextStyle(fontSize: 16, color: AuthColors.text),
        decoration: InputDecoration(
          hintText: hint,
          counterText: '',
          hintStyle: const TextStyle(color: AuthColors.hint, fontSize: 16),
          prefixIcon: Icon(icon, color: AuthColors.text, size: 22),
          suffixIcon: suffix,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          border: _border(AuthColors.border),
          enabledBorder: _border(AuthColors.border),
          focusedBorder: _border(AuthColors.primary, 1.6),
          errorBorder: _border(const Color(0xFFC0392B)),
          focusedErrorBorder: _border(const Color(0xFFC0392B), 1.6),
        ),
      );
}

/// Kolom password dengan tombol mata untuk menampilkan / menyembunyikan isinya.
class AuthPasswordField extends StatefulWidget {
  const AuthPasswordField({
    super.key,
    required this.controller,
    this.hint = 'Password',
    this.validator,
    this.textInputAction = TextInputAction.next,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final String hint;
  final FormFieldValidator<String>? validator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onSubmitted;

  @override
  State<AuthPasswordField> createState() => _AuthPasswordFieldState();
}

class _AuthPasswordFieldState extends State<AuthPasswordField> {
  bool _hidden = true;

  @override
  Widget build(BuildContext context) => AuthField(
        controller: widget.controller,
        hint: widget.hint,
        icon: Icons.lock_outline,
        obscureText: _hidden,
        validator: widget.validator,
        textInputAction: widget.textInputAction,
        onSubmitted: widget.onSubmitted,
        suffix: IconButton(
          tooltip: _hidden ? 'Tampilkan password' : 'Sembunyikan password',
          onPressed: () => setState(() => _hidden = !_hidden),
          icon: Icon(_hidden ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AuthColors.text, size: 22),
        ),
      );
}

/// Tombol utama biru berukuran penuh.
class AuthButton extends StatelessWidget {
  const AuthButton({super.key, required this.label, required this.onPressed, this.loading = false});
  final String label;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 54,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: AuthColors.primary,
            foregroundColor: Colors.white,
            disabledBackgroundColor: const Color(0xFF9DB3CC),
            disabledForegroundColor: Colors.white,
            elevation: 0,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          onPressed: loading ? null : onPressed,
          child: loading
              ? const SizedBox(
                  width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
              : Text(label),
        ),
      );
}

/// Garis pemisah dengan tulisan di tengah ("atau").
class AuthDivider extends StatelessWidget {
  const AuthDivider({super.key, this.label = 'atau'});
  final String label;

  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider(color: AuthColors.border, thickness: 1)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(label, style: const TextStyle(color: AuthColors.muted, fontSize: 14)),
        ),
        const Expanded(child: Divider(color: AuthColors.border, thickness: 1)),
      ]);
}

/// Baris "Belum punya akun? Daftar Sekarang" / "Sudah punya akun? Masuk Sekarang".
class AuthFooterLink extends StatelessWidget {
  const AuthFooterLink({super.key, required this.prompt, required this.actionLabel, required this.onTap});
  final String prompt;
  final String actionLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Text(prompt, style: const TextStyle(color: AuthColors.text, fontSize: 14)),
        const SizedBox(width: 6),
        GestureDetector(
          onTap: onTap,
          behavior: HitTestBehavior.opaque,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Text(actionLabel,
                style: const TextStyle(color: AuthColors.primary, fontWeight: FontWeight.w700, fontSize: 14)),
          ),
        ),
      ]);
}

/// Kerangka halaman masuk / daftar: latar abu muda, konten di tengah dan bisa digulir.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: AuthColors.background,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, c) => SingleChildScrollView(
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: c.maxHeight - 48),
                child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 440), child: child)),
              ),
            ),
          ),
        ),
      );
}
