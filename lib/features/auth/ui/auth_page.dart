import 'package:famflow/app/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _loading = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return SafeArea(
      top: false,
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
        ),
        body: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Welcome back!',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Sign in to your account to continue.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: "Email"
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter an email.';
                  return null;
                },
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _passwordController,
                focusNode: _passwordFocus,
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.password],
                decoration: InputDecoration(
                  hintText: "Password"
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) return 'Please enter a password.';
                  return null;
                },
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : _signIn, 
                  child: _loading 
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ) 
                  : Text("Sign In")
                ),
              ),
              SizedBox(height: 5),
              Center(
                child: TextButton(
                  child: Text(
                    "Forgot Password?"
                  ),
                  onPressed: () {},
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: TextButton(
          child: Text(
            "Don't have an account? Sign Up"
          ),
          onPressed: () {
            context.push("/signup");
          },
        )
      ),
    );
  }

  Future<void> _signIn() async {
    setState(() => _loading = true);
    FocusManager.instance.primaryFocus?.unfocus();

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    var authRepository = ref.read(authRepositoryProvider);

    try {
      await authRepository.signInWithEmailAndPassword(email: email, password: password);
    } catch (e) {
      _showError(e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }
}