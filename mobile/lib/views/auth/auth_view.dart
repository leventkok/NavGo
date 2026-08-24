import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/core/extensions/auth_validators.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/core/widgets/locale_dropdown.dart';
import 'package:navgo_mobile/core/widgets/primary_button.dart';
import 'package:navgo_mobile/data/auth_service.dart';
import 'package:navgo_mobile/data/session_repository.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';

enum _AuthMode { login, register }

class AuthView extends StatefulWidget {
  const AuthView({super.key, required this.session, this.authService});

  final SessionRepository session;
  final AuthService? authService;

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  late final AuthService _auth = widget.authService ?? AuthService();

  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _firstNameCtrl = TextEditingController();
  final _lastNameCtrl = TextEditingController();

  var _mode = _AuthMode.login;
  var _obscure = true;
  var _loading = false;
  String? _formError;
  String? _emailError;
  String? _passwordError;
  String? _firstNameError;
  String? _lastNameError;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    super.dispose();
  }

  Future<void> _setLocale(AppLocale locale) async {
    await widget.session.setLocaleCode(locale.languageCode);
    await LocaleSettings.setLocale(locale);
    if (mounted) setState(() {});
  }

  bool _validate(Translations t) {
    var ok = true;
    final email = _emailCtrl.text;
    final password = _passwordCtrl.text;

    setState(() {
      _formError = null;
      _emailError = email.isValidEmail ? null : t.auth.errorEmail;
      _passwordError = (_mode == _AuthMode.register
              ? password.isValidPassword
              : password.isNotEmpty)
          ? null
          : (_mode == _AuthMode.register
              ? t.auth.errorPasswordMin
              : t.auth.errorPasswordRequired);
      if (_mode == _AuthMode.register) {
        _firstNameError = _firstNameCtrl.text.isValidPersonName
            ? null
            : t.auth.errorFirstName;
        _lastNameError =
            _lastNameCtrl.text.isValidPersonName ? null : t.auth.errorLastName;
      } else {
        _firstNameError = null;
        _lastNameError = null;
      }
    });

    ok = _emailError == null &&
        _passwordError == null &&
        _firstNameError == null &&
        _lastNameError == null;
    return ok;
  }

  String _mapError(Translations t, Object error) {
    return switch (AuthService.errorCode(error)) {
      'invalidCredentials' => t.auth.errorInvalidCredentials,
      'emailTaken' => t.auth.errorEmailTaken,
      'validation' => t.auth.errorValidation,
      'connection' => t.auth.errorConnection,
      _ => t.auth.errorGeneric,
    };
  }

  Future<void> _submit() async {
    final t = context.t;
    if (!_validate(t)) return;

    setState(() {
      _loading = true;
      _formError = null;
    });

    try {
      if (_mode == _AuthMode.login) {
        await _auth.login(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
        );
      } else {
        await _auth.register(
          email: _emailCtrl.text,
          password: _passwordCtrl.text,
          firstName: _firstNameCtrl.text,
          lastName: _lastNameCtrl.text,
        );
      }
      if (!mounted) return;
      final next =
          widget.session.onboardingComplete ? '/plan' : '/onboarding';
      context.go(next);
    } catch (e) {
      if (!mounted) return;
      setState(() => _formError = _mapError(t, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final isRegister = _mode == _AuthMode.register;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: LocaleCodeDropdown(
                value: LocaleSettings.currentLocale,
                onChanged: _setLocale,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              t.common.brand,
              style: context.textTheme.headlineLarge,
            ),
            const SizedBox(height: 8),
            Text(
              isRegister ? t.auth.registerSubtitle : t.auth.loginSubtitle,
              style: context.textTheme.bodyLarge?.copyWith(
                color: AppColors.neutral,
              ),
            ),
            const SizedBox(height: 28),
            SegmentedButton<_AuthMode>(
              segments: [
                ButtonSegment(
                  value: _AuthMode.login,
                  label: Text(t.auth.tabLogin),
                ),
                ButtonSegment(
                  value: _AuthMode.register,
                  label: Text(t.auth.tabRegister),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: _loading
                  ? null
                  : (next) {
                      if (next.isEmpty) return;
                      setState(() {
                        _mode = next.first;
                        _formError = null;
                        _emailError = null;
                        _passwordError = null;
                        _firstNameError = null;
                        _lastNameError = null;
                      });
                    },
              style: const ButtonStyle(
                visualDensity: VisualDensity.compact,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
            ),
            const SizedBox(height: 24),
            if (isRegister) ...[
              TextField(
                controller: _firstNameCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                decoration: InputDecoration(
                  labelText: t.auth.firstNameLabel,
                  errorText: _firstNameError,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _lastNameCtrl,
                textCapitalization: TextCapitalization.words,
                textInputAction: TextInputAction.next,
                enabled: !_loading,
                decoration: InputDecoration(
                  labelText: t.auth.lastNameLabel,
                  errorText: _lastNameError,
                ),
              ),
              const SizedBox(height: 12),
            ],
            TextField(
              controller: _emailCtrl,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              enabled: !_loading,
              decoration: InputDecoration(
                labelText: t.auth.emailLabel,
                hintText: t.auth.emailHint,
                errorText: _emailError,
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _passwordCtrl,
              obscureText: _obscure,
              textInputAction: TextInputAction.done,
              enabled: !_loading,
              onSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: t.auth.passwordLabel,
                hintText: isRegister ? t.auth.passwordHintRegister : null,
                errorText: _passwordError,
                suffixIcon: IconButton(
                  onPressed: _loading
                      ? null
                      : () => setState(() => _obscure = !_obscure),
                  icon: Icon(
                    _obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            if (_formError != null) ...[
              const SizedBox(height: 16),
              Text(
                _formError!,
                style: context.textTheme.bodyMedium?.copyWith(
                  color: AppColors.danger,
                ),
              ),
            ],
            const SizedBox(height: 28),
            if (_loading)
              const Center(
                child: SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: AppColors.primary,
                  ),
                ),
              )
            else
              PrimaryButton(
                label: isRegister ? t.auth.registerCta : t.auth.loginCta,
                onPressed: _submit,
              ),
          ],
        ),
      ),
    );
  }
}
