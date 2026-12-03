import 'package:atmos_weather/app/theme.dart';
import 'package:atmos_weather/core/ui/atmos_card.dart';
import 'package:atmos_weather/core/ui/atmos_logo.dart';
import 'package:atmos_weather/core/ui/breakpoints.dart';
import 'package:atmos_weather/core/ui/sky_scene.dart';
import 'package:atmos_weather/features/auth/ui/auth_state.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:material_ui/material_ui.dart';

const _tagline = 'A clearer view of your day.';

class LoginPage extends StatefulWidget {
  const LoginPage({required this.viewModel, this.demoAccount, super.key});

  final AuthViewModel viewModel;
  final DemoAccount? demoAccount;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    await widget.viewModel.signIn(email: _email.text, password: _password.text);
    // Do not keep a rejected password around.
    if (mounted) _password.clear();
  }

  void _fillDemo() {
    final demo = widget.demoAccount;
    if (demo == null) return;
    _email.text = demo.email;
    _password.text = demo.password;
    // Clears any "required" errors left from an earlier attempt. Not reset():
    // that would also empty the fields.
    _formKey.currentState?.validate();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= Breakpoints.wide;
            return Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(wide ? 32 : 16),
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: wide ? 1040 : 460),
                  child: wide ? _buildWide(context) : _buildCompact(context),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildWide(BuildContext context) {
    return DecoratedBox(
      decoration: AtmosCard.decoration(radius: 28),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(child: _BrandPanel()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 40,
                  ),
                  child: _buildForm(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompact(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Center(child: AtmosLogo(size: 40)),
        const SizedBox(height: 8),
        Text(
          _tagline,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: AtmosColors.primary),
        ),
        const SizedBox(height: 24),
        AtmosCard(child: _buildForm(context)),
      ],
    );
  }

  Widget _buildForm(BuildContext context) {
    final state = widget.viewModel.state;
    final busy = state is SigningIn;
    final notice = state is SignedOut ? state.notice : null;
    final demo = widget.demoAccount;
    final text = Theme.of(context).textTheme;

    return AutofillGroup(
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Semantics(
              header: true,
              child: Text('Welcome back', style: text.headlineMedium),
            ),
            const SizedBox(height: 8),
            Text(
              'Sign in to see the weather at your location.',
              style: text.bodyLarge?.copyWith(
                color: AtmosColors.onSurfaceMuted,
              ),
            ),
            const SizedBox(height: 28),
            if (notice != null) ...[
              _NoticeBanner(notice: notice),
              const SizedBox(height: 16),
            ],
            TextFormField(
              controller: _email,
              readOnly: busy,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.username],
              decoration: const InputDecoration(
                labelText: 'Email address',
                prefixIcon: Icon(Icons.mail_outline),
              ),
              validator: (value) =>
                  (value ?? '').trim().isEmpty ? 'Enter your email.' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _password,
              readOnly: busy,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              autofillHints: const [AutofillHints.password],
              onFieldSubmitted: (_) => _submit(),
              decoration: InputDecoration(
                labelText: 'Password',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                  icon: Icon(
                    _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              validator: (value) =>
                  (value ?? '').isEmpty ? 'Enter your password.' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: busy ? null : _submit,
              child: busy
                  ? const SizedBox.square(
                      dimension: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5),
                    )
                  : const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('Sign in'),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 20),
                      ],
                    ),
            ),
            if (demo != null) ...[
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: busy ? null : _fillDemo,
                child: const Text('Use demo credentials'),
              ),
              const SizedBox(height: 24),
              _DemoInfo(account: demo),
            ],
          ],
        ),
      ),
    );
  }
}

/// The left half of the wide login: brand, tagline and what the app offers.
class _BrandPanel extends StatelessWidget {
  const _BrandPanel();

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    const palette = SkyPalette.dusk;

    return SkyScene(
      palette: palette,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 560),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(32, 56, 32, 32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                children: [
                  const AtmosLogo(size: 76),
                  const SizedBox(height: 12),
                  Text(
                    _tagline,
                    textAlign: TextAlign.center,
                    style: text.titleMedium?.copyWith(
                      color: AtmosColors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
              const Padding(
                padding: EdgeInsets.only(top: 140),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: _Feature(
                        icon: Icons.my_location,
                        title: 'Local weather',
                        caption: 'At your location',
                      ),
                    ),
                    Expanded(
                      child: _Feature(
                        icon: Icons.cloud_queue,
                        title: 'Live conditions',
                        caption: 'From Open-Meteo',
                      ),
                    ),
                    Expanded(
                      child: _Feature(
                        icon: Icons.lock_outline,
                        title: 'Private',
                        caption: 'Never stored',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature({
    required this.icon,
    required this.title,
    required this.caption,
  });

  final IconData icon;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return MergeSemantics(
      child: Column(
        children: [
          ExcludeSemantics(
            child: Icon(icon, color: AtmosColors.primary, size: 26),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            textAlign: TextAlign.center,
            style: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(
              color: SkyPalette.dusk.foregroundMuted,
            ),
          ),
        ],
      ),
    );
  }
}

class _DemoInfo extends StatelessWidget {
  const _DemoInfo({required this.account});

  final DemoAccount account;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x1F6EC1FF),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AtmosColors.surfaceBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const ExcludeSemantics(
              child: Icon(Icons.info_outline, color: AtmosColors.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Public demo account',
                    style: text.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  SelectableText(
                    'Email: ${account.email}\nPassword: ${account.password}',
                    style: text.bodySmall?.copyWith(
                      color: AtmosColors.onSurfaceMuted,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.notice});

  final SignedOutNotice notice;

  @override
  Widget build(BuildContext context) {
    final isError = notice != SignedOutNotice.sessionExpired;
    final background = isError
        ? AtmosColors.errorContainer
        : AtmosColors.infoContainer;
    final foreground = isError
        ? AtmosColors.onErrorContainer
        : AtmosColors.onInfoContainer;
    final message = switch (notice) {
      SignedOutNotice.invalidCredentials => 'Incorrect email or password.',
      SignedOutNotice.sessionExpired =>
        'Your session expired. Please sign in again.',
      SignedOutNotice.unavailable =>
        'Sign-in is unavailable right now. Please try again.',
    };

    return Semantics(
      liveRegion: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              ExcludeSemantics(
                child: Icon(
                  isError ? Icons.error_outline : Icons.info_outline,
                  color: foreground,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(message, style: TextStyle(color: foreground)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
