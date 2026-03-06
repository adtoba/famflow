import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignUpPage extends ConsumerStatefulWidget {
  const SignUpPage({super.key});

  @override
  ConsumerState<ConsumerStatefulWidget> createState() => _SignUpPageState();
}

class _SignUpPageState extends ConsumerState<SignUpPage> {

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
              TextField(
                keyboardType: TextInputType.name,
                autofillHints: [AutofillHints.givenName],
                decoration: InputDecoration(
                  hintText: "First Name"
                ),
              ),
              SizedBox(height: 10),
              TextField(
                keyboardType: TextInputType.name,
                autofillHints: [AutofillHints.familyName],
                decoration: InputDecoration(
                  hintText: "Last Name"
                ),
              ),
              SizedBox(height: 10),
              TextField(
                keyboardType: TextInputType.emailAddress,
                autofillHints: [AutofillHints.email],
                decoration: InputDecoration(
                  hintText: "Email"
                ),
              ),
              SizedBox(height: 10),
              TextField(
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
                  onPressed: () {
                    context.push("/family");
                  }, 
                  child: Text("Sign Up")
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
}