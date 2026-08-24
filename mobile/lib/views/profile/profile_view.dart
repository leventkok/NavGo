import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:navgo_mobile/core/extensions/auth_validators.dart';
import 'package:navgo_mobile/core/extensions/core_extensions.dart';
import 'package:navgo_mobile/core/themes/app_colors.dart';
import 'package:navgo_mobile/core/widgets/locale_dropdown.dart';
import 'package:navgo_mobile/core/widgets/primary_button.dart';
import 'package:navgo_mobile/data/auth_service.dart';
import 'package:navgo_mobile/data/auth_token_store.dart';
import 'package:navgo_mobile/data/session_repository.dart';
import 'package:navgo_mobile/i18n/strings.g.dart';

class ProfileView extends StatefulWidget {
  const ProfileView({super.key, required this.session});

  final SessionRepository session;

  @override
  State<ProfileView> createState() => _ProfileViewState();
}

class _ProfileViewState extends State<ProfileView> {
  String? _email;

  @override
  void initState() {
    super.initState();
    AuthTokenStore.readEmail().then((value) {
      if (mounted) setState(() => _email = value);
    });
  }

  String _tempoLabel(Translations t, String id) => switch (id) {
        'calm' => t.common.tempo.calm,
        'balanced' => t.common.tempo.balanced,
        'packed' => t.common.tempo.packed,
        _ => id,
      };

  String _groupLabel(Translations t, String id) => switch (id) {
        'solo' => t.common.group.solo,
        'couple' => t.common.group.couple,
        'friends' => t.common.group.friends,
        'family' => t.common.group.family,
        _ => id,
      };

  String _transportLabel(Translations t, String id) => switch (id) {
        'walk' => t.common.transport.walk,
        'transit' => t.common.transport.transit,
        'drive' => t.common.transport.drive,
        'bike' => t.common.transport.bike,
        _ => id,
      };

  String _interestLabel(Translations t, String id) => switch (id) {
        'history' => t.common.interest.history,
        'food' => t.common.interest.food,
        'nature' => t.common.interest.nature,
        'art' => t.common.interest.art,
        'shopping' => t.common.interest.shopping,
        _ => id,
      };

  IconData _tempoIcon(String id) => switch (id) {
        'calm' => Icons.spa_outlined,
        'packed' => Icons.bolt_outlined,
        _ => Icons.balance_outlined,
      };

  IconData _groupIcon(String id) => switch (id) {
        'couple' => Icons.favorite_outline,
        'friends' => Icons.groups_outlined,
        'family' => Icons.family_restroom_outlined,
        _ => Icons.person_outline,
      };

  IconData _transportIcon(String id) => switch (id) {
        'transit' => Icons.directions_transit,
        'drive' => Icons.directions_car,
        'bike' => Icons.directions_bike,
        _ => Icons.directions_walk,
      };

  Future<void> _setLocale(AppLocale locale) async {
    await widget.session.setLocaleCode(locale.languageCode);
    await LocaleSettings.setLocale(locale);
    if (mounted) setState(() {});
  }

  Future<void> _confirmLogout() async {
    final t = context.t;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(t.profile.logoutConfirmTitle),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(t.profile.logoutConfirmNo),
            ),
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              child: Text(t.profile.logoutConfirmYes),
            ),
          ],
        );
      },
    );
    if (confirmed != true || !mounted) return;

    await AuthService().logout();
    await widget.session.resetOnboarding();
    if (mounted) context.go('/auth');
  }

  Future<void> _openChangePassword() async {
    final changed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (ctx) => const _ChangePasswordSheet(),
    );
    if (changed == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.t.profile.passwordChanged)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final session = widget.session;
    final name =
        session.displayName.isEmpty ? t.common.defaultTravelerName : session.displayName;
    final location = session.defaultArea.isEmpty
        ? t.profile.noLocation
        : session.defaultArea;
    final interestIds = session.interests;
    final selectedLocale = LocaleSettings.currentLocale;
    final email = (_email != null && _email!.isNotEmpty) ? _email! : null;
    final emailDisplay = email ?? t.profile.noEmail;

    return Scaffold(
      backgroundColor: context.cBackground,
      body: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _IdentityHeader(
              name: name,
              location: location,
              email: email,
            ),
            Padding(
              padding: context.paddingNormal,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    t.profile.sectionTravelProfile,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _TravelProfileCard(
                    tempoLabel: t.profile.labelTempo,
                    tempoValue: _tempoLabel(t, session.tempo),
                    tempoIcon: _tempoIcon(session.tempo),
                    groupLabel: t.profile.labelGroup,
                    groupValue: _groupLabel(t, session.groupType),
                    groupIcon: _groupIcon(session.groupType),
                    transportLabel: t.profile.labelTransport,
                    transportValue: _transportLabel(t, session.transportMode),
                    transportIcon: _transportIcon(session.transportMode),
                    interestsLabel: t.profile.labelInterests,
                    interestLabels: interestIds
                        .map((id) => _interestLabel(t, id))
                        .toList(),
                    emptyInterests: t.common.emDash,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    t.profile.sectionAccount,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SettingsCard(
                    children: [
                      _SettingsRow(
                        icon: Icons.mail_outline,
                        label: t.profile.labelEmail,
                        trailing: Text(
                          emailDisplay,
                          style: context.textTheme.bodyMedium?.copyWith(
                            color: AppColors.neutral,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const Divider(height: 1, color: AppColors.surfaceMuted),
                      _SettingsRow(
                        icon: Icons.lock_outline,
                        label: t.profile.changePassword,
                        onTap: _openChangePassword,
                        trailing: Icon(
                          Icons.chevron_right_rounded,
                          color: AppColors.neutral,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text(
                    t.profile.sectionApp,
                    style: context.textTheme.titleMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  _SettingsCard(
                    children: [
                      _SettingsRow(
                        icon: Icons.language_outlined,
                        label: t.profile.labelLanguage,
                        trailing: LocaleCodeDropdown(
                          value: selectedLocale,
                          onChanged: _setLocale,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  SizedBox(
                    width: double.infinity,
                    child: Material(
                      color: AppColors.danger.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(16),
                      child: InkWell(
                        onTap: _confirmLogout,
                        borderRadius: BorderRadius.circular(16),
                        splashColor: AppColors.danger.withValues(alpha: 0.12),
                        highlightColor:
                            AppColors.danger.withValues(alpha: 0.06),
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 15),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.28),
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.logout_rounded,
                                size: 20,
                                color: AppColors.danger,
                              ),
                              const SizedBox(width: 10),
                              Text(
                                t.profile.logout,
                                style: context.textTheme.titleMedium?.copyWith(
                                  color: AppColors.danger,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChangePasswordSheet extends StatefulWidget {
  const _ChangePasswordSheet();

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();

  var _obscureCurrent = true;
  var _obscureNew = true;
  var _obscureConfirm = true;
  var _loading = false;
  String? _currentError;
  String? _newError;
  String? _confirmError;
  String? _formError;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  bool _validate(Translations t) {
    final current = _currentCtrl.text;
    final next = _newCtrl.text;
    final confirm = _confirmCtrl.text;

    setState(() {
      _formError = null;
      _currentError =
          current.isEmpty ? t.auth.errorPasswordRequired : null;
      _newError = next.isValidPassword ? null : t.profile.passwordMin;
      if (confirm.isEmpty) {
        _confirmError = t.auth.errorPasswordRequired;
      } else if (confirm != next) {
        _confirmError = t.profile.passwordMismatch;
      } else {
        _confirmError = null;
      }
    });

    return _currentError == null &&
        _newError == null &&
        _confirmError == null;
  }

  String _mapError(Translations t, Object error) {
    return switch (AuthService.errorCode(error)) {
      'invalidCredentials' => t.profile.passwordWrong,
      'validation' => t.auth.errorValidation,
      'connection' => t.auth.errorConnection,
      'authRequired' => t.auth.errorGeneric,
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
      await AuthService().changePassword(
        currentPassword: _currentCtrl.text,
        newPassword: _newCtrl.text,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _formError = _mapError(t, e);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 20 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.surfaceMuted,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            t.profile.changePassword,
            style: context.textTheme.titleLarge?.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 20),
          TextField(
            controller: _currentCtrl,
            obscureText: _obscureCurrent,
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: t.profile.currentPassword,
              errorText: _currentError,
              suffixIcon: IconButton(
                onPressed: _loading
                    ? null
                    : () => setState(() => _obscureCurrent = !_obscureCurrent),
                icon: Icon(
                  _obscureCurrent
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _newCtrl,
            obscureText: _obscureNew,
            enabled: !_loading,
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(
              labelText: t.profile.newPassword,
              hintText: t.auth.passwordHintRegister,
              errorText: _newError,
              suffixIcon: IconButton(
                onPressed: _loading
                    ? null
                    : () => setState(() => _obscureNew = !_obscureNew),
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _confirmCtrl,
            obscureText: _obscureConfirm,
            enabled: !_loading,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: t.profile.confirmPassword,
              errorText: _confirmError,
              suffixIcon: IconButton(
                onPressed: _loading
                    ? null
                    : () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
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
          const SizedBox(height: 24),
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
              label: t.profile.changePasswordCta,
              onPressed: _submit,
            ),
        ],
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: children,
      ),
    );
  }
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: context.textTheme.titleMedium),
          ),
          Flexible(child: trailing),
        ],
      ),
    );

    if (onTap == null) return row;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: row,
      ),
    );
  }
}

class _IdentityHeader extends StatelessWidget {
  const _IdentityHeader({
    required this.name,
    required this.location,
    this.email,
  });

  final String name;
  final String location;
  final String? email;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 28, 20, 28),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withValues(alpha: 0.18),
            AppColors.primary.withValues(alpha: 0.06),
            AppColors.background,
          ],
          stops: const [0.0, 0.55, 1.0],
        ),
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 44,
            backgroundColor: AppColors.surface,
            child: CircleAvatar(
              radius: 40,
              backgroundColor: AppColors.primary.withValues(alpha: 0.18),
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : 'N',
                style: context.textTheme.headlineMedium?.copyWith(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            name,
            textAlign: TextAlign.center,
            style: context.textTheme.headlineSmall?.copyWith(
              color: AppColors.secondary,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (email != null) ...[
            const SizedBox(height: 4),
            Text(
              email!,
              textAlign: TextAlign.center,
              style: context.textTheme.bodySmall?.copyWith(
                color: AppColors.neutral,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.9),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppColors.primary.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 16,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    location,
                    style: context.textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TravelProfileCard extends StatelessWidget {
  const _TravelProfileCard({
    required this.tempoLabel,
    required this.tempoValue,
    required this.tempoIcon,
    required this.groupLabel,
    required this.groupValue,
    required this.groupIcon,
    required this.transportLabel,
    required this.transportValue,
    required this.transportIcon,
    required this.interestsLabel,
    required this.interestLabels,
    required this.emptyInterests,
  });

  final String tempoLabel;
  final String tempoValue;
  final IconData tempoIcon;
  final String groupLabel;
  final String groupValue;
  final IconData groupIcon;
  final String transportLabel;
  final String transportValue;
  final IconData transportIcon;
  final String interestsLabel;
  final List<String> interestLabels;
  final String emptyInterests;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _PreferenceRow(
            icon: tempoIcon,
            label: tempoLabel,
            value: tempoValue,
          ),
          const Divider(height: 1, color: AppColors.surfaceMuted),
          _PreferenceRow(
            icon: groupIcon,
            label: groupLabel,
            value: groupValue,
          ),
          const Divider(height: 1, color: AppColors.surfaceMuted),
          _PreferenceRow(
            icon: transportIcon,
            label: transportLabel,
            value: transportValue,
          ),
          const Divider(height: 1, color: AppColors.surfaceMuted),
          Padding(
            padding: const EdgeInsets.only(top: 14, bottom: 4),
            child: Row(
              children: [
                Icon(
                  Icons.interests_outlined,
                  size: 22,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 12),
                Text(
                  interestsLabel,
                  style: context.textTheme.titleMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          if (interestLabels.isEmpty)
            Text(
              emptyInterests,
              style: context.textTheme.bodyMedium?.copyWith(
                color: AppColors.neutral,
              ),
            )
          else
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final label in interestLabels)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      label,
                      style: context.textTheme.bodyMedium?.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

class _PreferenceRow extends StatelessWidget {
  const _PreferenceRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Icon(icon, size: 22, color: AppColors.primary),
          const SizedBox(width: 12),
          Expanded(
            child: Text(label, style: context.textTheme.titleMedium),
          ),
          Text(
            value,
            style: context.textTheme.bodyMedium?.copyWith(
              color: AppColors.neutral,
            ),
          ),
        ],
      ),
    );
  }
}
