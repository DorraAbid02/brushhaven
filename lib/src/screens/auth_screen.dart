import 'package:material_ui/material_ui.dart';
import '../engine/app_state_controller.dart';
import '../l10n/app_strings.dart';
import '../models/app_models.dart';
import '../theme/app_theme.dart';
import '../theme/seasonal_atmosphere.dart';
import '../widgets/brush_haven_logo.dart';
import '../widgets/seasonal_particles.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.appState,
    this.themeController,
    this.atmosphere,
  });

  final AppStateController appState;
  final AppThemeController? themeController;
  final SeasonalAtmosphereProvider? atmosphere;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool _isSignUp = false;
  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _isSubmitting = false;
  String? _errorText;

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  int _selectedColorIdx = 0;
  int _selectedIconIdx = 0;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _isSubmitting = true;
      _errorText = null;
    });

    String? error;
    if (_isSignUp) {
      error = await widget.appState.signUp(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        avatarColorValue: UserAccount.avatarColors[_selectedColorIdx].toARGB32(),
        avatarIconIndex: _selectedIconIdx,
      );
    } else {
      error = await widget.appState.signIn(
        email: _emailController.text,
        password: _passwordController.text,
        rememberMe: _rememberMe,
      );
    }

    if (!mounted) return;
    setState(() {
      _isSubmitting = false;
      _errorText = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors =
        widget.themeController?.colors ?? widget.appState.settings.deskColors;
    final season =
        widget.atmosphere?.season ?? widget.appState.settings.currentSeason;
    final accent = colors.accent;

    final surface = colors.surfaceTheme;
    final darkInk = colors.textPrimary;
    final str = AppStrings.current;
    final currentLang = widget.appState.settings.language;

    return Scaffold(
      backgroundColor: colors.background,
      body: Stack(
        children: [
          // Soft ambient color studio washes behind the welcome sheet
          Positioned(
            top: -110,
            right: -90,
            child: IgnorePointer(
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      accent.withValues(alpha: colors.isDark ? 0.24 : 0.16),
                      accent.withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -120,
            left: -90,
            child: IgnorePointer(
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      const Color(0xFF7C3AED)
                          .withValues(alpha: colors.isDark ? 0.2 : 0.12),
                      const Color(0xFF7C3AED).withValues(alpha: 0.0),
                    ],
                  ),
                ),
              ),
            ),
          ),
          Positioned.fill(
            child: RepaintBoundary(
              child: SeasonalParticlesOverlay(
                season: season,
                isDark: colors.isDark,
                density: 14,
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                // Pinned Atelier top bar: stays fixed across Sign In & Sign Up
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 4),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: Row(
                        key: const ValueKey('auth_pinned_top_bar'),
                        children: [
                          Flexible(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(99),
                                border: Border.all(color: colors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(season.icon, size: 14, color: accent),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      widget.atmosphere?.editionBadgeText ??
                                          season.editionLabel,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: darkInk,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const Spacer(),
                          PopupMenuButton<AppLanguage>(
                            key: const ValueKey('btn_auth_language'),
                            tooltip: str.languageLabel,
                            initialValue: currentLang,
                            onSelected: (lang) =>
                                widget.appState.setAppLanguage(lang),
                            itemBuilder: (_) => [
                              for (final lang in AppLanguage.values)
                                PopupMenuItem<AppLanguage>(
                                  key: ValueKey('auth_lang_${lang.code}'),
                                  value: lang,
                                  child: Row(
                                    children: [
                                      Text(
                                        lang.shortCode,
                                        style: TextStyle(
                                          fontWeight: FontWeight.w800,
                                          fontSize: 11.5,
                                          color: colors.accent,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          lang.nativeName,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ),
                                      if (lang == currentLang)
                                        Icon(
                                          Icons.check_rounded,
                                          size: 16,
                                          color: colors.accent,
                                        ),
                                    ],
                                  ),
                                ),
                            ],
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: colors.surface.withValues(alpha: 0.92),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: colors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.language_rounded,
                                    size: 15,
                                    color: accent,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    currentLang.shortCode,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w800,
                                      color: colors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: 'Theme: ${surface.label}',
                            child: InkWell(
                              borderRadius: BorderRadius.circular(14),
                              onTap: () {
                                final next = widget.themeController
                                        ?.cycleSurfaceTheme() ??
                                    widget.appState.settings.surfaceTheme.next;
                                widget.appState.updateSettings(
                                  widget.appState.settings
                                      .copyWith(surfaceTheme: next),
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surface.withValues(alpha: 0.92),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: colors.border),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(surface.icon, size: 15, color: accent),
                                    const SizedBox(width: 5),
                                    Text(
                                      surface.label.split(' ').first,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Editorial Studio Hero Emblem & Palette Strip
                      Column(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: colors.surface,
                              border: Border.all(
                                color: accent.withValues(alpha: 0.28),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withValues(alpha: 0.18),
                                  blurRadius: 24,
                                  offset: const Offset(0, 8),
                                ),
                              ],
                            ),
                            child: const BrushHavenBadge(size: 70),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'BrushHaven',
                            style: TextStyle(
                              fontSize: 30,
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.7,
                              color: darkInk,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _isSignUp
                                ? str.authSubtitleSignUp
                                : str.authSubtitleSignIn,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: colors.textSecondary,
                              height: 1.35,
                            ),
                          ),
                          const SizedBox(height: 12),
                          // Miniature 5-dot studio pigment harmony strip
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              for (final swatchColor in [
                                accent,
                                const Color(0xFFFF6B8B),
                                const Color(0xFFF59E0B),
                                const Color(0xFF10B981),
                                const Color(0xFF6366F1),
                              ])
                                Container(
                                  margin:
                                      const EdgeInsets.symmetric(horizontal: 4),
                                  width: 11,
                                  height: 11,
                                  decoration: BoxDecoration(
                                    color: swatchColor,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                        color:
                                            swatchColor.withValues(alpha: 0.35),
                                        blurRadius: 6,
                                      ),
                                    ],
                                  ),
                                ),
                            ],
                          ),
                        ],
                      ),

                      const SizedBox(height: 22),

                      // Sculpted Auth Card
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: colors.border),
                          boxShadow: [
                            BoxShadow(
                              color: colors.shadow,
                              blurRadius: 24,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            // Tactile pill switcher
                            Container(
                              padding: const EdgeInsets.all(4),
                              decoration: BoxDecoration(
                                color: colors.surfaceMuted,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(color: colors.border),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: _AuthModePill(
                                      label: str.signIn,
                                      icon: Icons.login_rounded,
                                      selected: !_isSignUp,
                                      colors: colors,
                                      onTap: () => setState(() {
                                        _isSignUp = false;
                                        _errorText = null;
                                      }),
                                    ),
                                  ),
                                  Expanded(
                                    child: _AuthModePill(
                                      label: str.signUp,
                                      icon: Icons.person_add_alt_1_rounded,
                                      selected: _isSignUp,
                                      colors: colors,
                                      onTap: () => setState(() {
                                        _isSignUp = true;
                                        _errorText = null;
                                      }),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 18),

                            if (_isSignUp) ...[
                              _buildStyledField(
                                controller: _nameController,
                                label: str.artistName,
                                icon: Icons.person_outline_rounded,
                                colors: colors,
                                capitalization: TextCapitalization.words,
                              ),
                              const SizedBox(height: 12),
                            ],

                            _buildStyledField(
                              controller: _emailController,
                              label: _isSignUp ? str.email : '${str.email} / Username',
                              icon: _isSignUp
                                  ? Icons.email_outlined
                                  : Icons.person_outline_rounded,
                              colors: colors,
                              keyboardType: _isSignUp
                                  ? TextInputType.emailAddress
                                  : TextInputType.text,
                            ),
                            const SizedBox(height: 12),

                            _buildStyledField(
                              controller: _passwordController,
                              label: str.password,
                              icon: Icons.lock_outline_rounded,
                              colors: colors,
                              obscureText: _obscurePassword,
                              onSubmitted: (_) => _submit(),
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                  color: colors.textSecondary,
                                  size: 20,
                                ),
                                onPressed: () => setState(
                                  () => _obscurePassword = !_obscurePassword,
                                ),
                              ),
                            ),

                            if (_isSignUp) ...[
                              const SizedBox(height: 16),
                              Row(
                                children: [
                                  Container(
                                    width: 30,
                                    height: 30,
                                    decoration: BoxDecoration(
                                      color: UserAccount
                                          .avatarColors[_selectedColorIdx],
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      UserAccount.avatarIcons[_selectedIconIdx],
                                      size: 16,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    str.artistAvatar,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: darkInk,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(
                                  UserAccount.avatarColors.length,
                                  (i) {
                                    final c = UserAccount.avatarColors[i];
                                    final selected = i == _selectedColorIdx;
                                    return GestureDetector(
                                      onTap: () =>
                                          setState(() => _selectedColorIdx = i),
                                      child: Container(
                                        width: 32,
                                        height: 32,
                                        decoration: BoxDecoration(
                                          color: c,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: selected
                                                ? darkInk
                                                : Colors.transparent,
                                            width: 2.5,
                                          ),
                                        ),
                                        child: selected
                                            ? const Icon(
                                                Icons.check_rounded,
                                                size: 16,
                                                color: Colors.white,
                                              )
                                            : null,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 10),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: List.generate(
                                  UserAccount.avatarIcons.length,
                                  (i) {
                                    final ic = UserAccount.avatarIcons[i];
                                    final selected = i == _selectedIconIdx;
                                    return GestureDetector(
                                      onTap: () =>
                                          setState(() => _selectedIconIdx = i),
                                      child: Container(
                                        width: 38,
                                        height: 38,
                                        decoration: BoxDecoration(
                                          color: selected
                                              ? UserAccount.avatarColors[
                                                  _selectedColorIdx]
                                              : colors.surfaceMuted,
                                          borderRadius:
                                              BorderRadius.circular(11),
                                          border: Border.all(
                                            color: selected
                                                ? Colors.transparent
                                                : colors.border,
                                          ),
                                        ),
                                        child: Icon(
                                          ic,
                                          size: 19,
                                          color: selected
                                              ? Colors.white
                                              : colors.textSecondary,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],

                            if (!_isSignUp) ...[
                              const SizedBox(height: 10),
                              InkWell(
                                key: const ValueKey('chk_remember_me'),
                                borderRadius: BorderRadius.circular(10),
                                onTap: () =>
                                    setState(() => _rememberMe = !_rememberMe),
                                child: Padding(
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 4),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 22,
                                        height: 22,
                                        child: Checkbox(
                                          value: _rememberMe,
                                          activeColor: accent,
                                          materialTapTargetSize:
                                              MaterialTapTargetSize.shrinkWrap,
                                          onChanged: (v) => setState(
                                            () => _rememberMe = v ?? true,
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          str.rememberMeLabel,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            color: colors.textSecondary,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            if (_errorText != null) ...[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFEF2F2),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: const Color(0xFFFECACA),
                                  ),
                                ),
                                child: Text(
                                  _errorText!,
                                  style: const TextStyle(
                                    color: Color(0xFFB91C1C),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ],

                            const SizedBox(height: 18),
                            SizedBox(
                              height: 50,
                              child: FilledButton(
                                onPressed: _isSubmitting ? null : _submit,
                                style: FilledButton.styleFrom(
                                  backgroundColor: accent,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                ),
                                child: _isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2.2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : FittedBox(
                                        fit: BoxFit.scaleDown,
                                        child: Text(
                                          _isSignUp
                                              ? str.createAccount
                                              : str.signIn,
                                          maxLines: 1,
                                          softWrap: false,
                                          style: const TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.w800,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Expanded(child: Divider(color: colors.border)),
                                Flexible(
                                  flex: 3,
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                    ),
                                    child: Text(
                                      str.orStartSketching,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ),
                                ),
                                Expanded(child: Divider(color: colors.border)),
                              ],
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 46,
                              child: OutlinedButton.icon(
                                onPressed: _isSubmitting
                                    ? null
                                    : () => widget.appState.continueAsGuest(),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: darkInk,
                                  side: BorderSide(color: colors.border),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                icon: Icon(
                                  Icons.brush_rounded,
                                  size: 17,
                                  color: accent,
                                ),
                                label: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Text(
                                    str.continueAsGuest,
                                    maxLines: 1,
                                    softWrap: false,
                                    style: const TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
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

  Widget _buildStyledField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    required AppThemeColors colors,
    TextInputType? keyboardType,
    TextCapitalization capitalization = TextCapitalization.none,
    bool obscureText = false,
    ValueChanged<String>? onSubmitted,
    Widget? suffixIcon,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: capitalization,
      obscureText: obscureText,
      onSubmitted: onSubmitted,
      style: TextStyle(
        color: colors.textPrimary,
        fontSize: 14,
        fontWeight: FontWeight.w600,
      ),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: TextStyle(
          color: colors.textSecondary,
          fontSize: 13,
          fontWeight: FontWeight.w600,
        ),
        filled: true,
        fillColor: colors.surfaceMuted,
        prefixIcon: Icon(icon, size: 20, color: colors.textSecondary),
        suffixIcon: suffixIcon,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.accent, width: 1.6),
        ),
      ),
    );
  }
}

class _AuthModePill extends StatelessWidget {
  const _AuthModePill({
    required this.label,
    required this.icon,
    required this.selected,
    required this.colors,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final AppThemeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(
          color: selected ? colors.surface : Colors.transparent,
          borderRadius: BorderRadius.circular(11),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: colors.shadow,
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ]
              : null,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: selected ? colors.accent : colors.textSecondary,
            ),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
