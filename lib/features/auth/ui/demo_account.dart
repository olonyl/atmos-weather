/// A public account shown on the login screen so reviewers can try the app.
/// Never a real credential.
class DemoAccount {
  const DemoAccount({required this.email, required this.password});

  final String email;
  final String password;
}
