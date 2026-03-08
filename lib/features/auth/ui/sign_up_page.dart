import 'package:famflow/app/providers.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {

  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final _firstNameFocus = FocusNode();
  final _lastNameFocus = FocusNode();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();

  bool _loading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _firstNameFocus.dispose();
    _lastNameFocus.dispose();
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
        appBar: AppBar(),
        body: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Create your account',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              Text(
                'Join your family and start collaborating.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
              ),
              const SizedBox(height: 18),
              TextFormField(
                controller: _firstNameController,
                focusNode: _firstNameFocus,
                keyboardType: TextInputType.name,
                autofillHints: [AutofillHints.givenName],
                decoration: InputDecoration(
                  hintText: "First Name"
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _lastNameController,
                focusNode: _lastNameFocus,
                keyboardType: TextInputType.name,
                autofillHints: [AutofillHints.familyName],
                decoration: InputDecoration(
                  hintText: "Last Name"
                ),
              ),
              SizedBox(height: 10),
              TextFormField(
                controller: _emailController,
                focusNode: _emailFocus,
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: "Email"
                ),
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
              ),
              SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _loading ? null : () => _signUp(context),
                  child: _loading 
                  ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ) 
                  : Text("Sign Up")
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: TextButton(
          child: Text(
            "Already have an account? Sign In"
          ),
          onPressed: () {
            context.pop();
          },
        )
      ),
    );
  }

  Future<void> _signUp(BuildContext context) async {
    setState(() => _loading = true);
    FocusManager.instance.primaryFocus?.unfocus();

    final firstName = _firstNameController.text.trim();
    final lastName = _lastNameController.text.trim();
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    
    var authRepository = ref.read(authRepositoryProvider);
    var userRepository = ref.read(userRepositoryProvider);

    try {
      await authRepository.signUpWithEmailAndPassword(email: email, password: password);

      final user = authRepository.currentUser;
      if (user == null) return;

      await userRepository.createIfMissing(
        uid: authRepository.currentUser!.uid, 
        email: email, 
        displayName: "$firstName $lastName"
      );

      await FirebaseAuth.instance.currentUser?.updateDisplayName("$firstName $lastName");
      if (context.mounted) context.push("/family");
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