import 'package:atmos_weather/features/auth/data/session.dart';
import 'package:atmos_weather/features/auth/ui/auth_state.dart';
import 'package:atmos_weather/features/auth/ui/auth_view_model.dart';
import 'package:atmos_weather/features/auth/ui/demo_account.dart';
import 'package:atmos_weather/features/auth/ui/login_page.dart';
import 'package:material_ui/material_ui.dart';

/// Shows [signedInBuilder] while there is a valid session, the login page
/// otherwise. This is a UX guard, not authorization.
class AuthGate extends StatefulWidget {
  const AuthGate({
    required this.viewModel,
    required this.signedInBuilder,
    this.demoAccount,
    super.key,
  });

  final AuthViewModel viewModel;
  final Widget Function(BuildContext context, Session session) signedInBuilder;
  final DemoAccount? demoAccount;

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // A throttled background timer may have missed the expiry.
    _lifecycle = AppLifecycleListener(
      onResume: () => widget.viewModel.checkSession(),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) => switch (widget.viewModel.state) {
        // The key drops all state of the signed-in subtree when the session
        // ends, so nothing from one session can outlive it.
        SignedIn(:final session) => KeyedSubtree(
          key: ValueKey(session.token),
          child: widget.signedInBuilder(context, session),
        ),
        SignedOut() || SigningIn() => LoginPage(
          viewModel: widget.viewModel,
          demoAccount: widget.demoAccount,
        ),
      },
    );
  }
}
