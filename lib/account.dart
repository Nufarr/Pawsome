import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

void showUpgradeDialog(BuildContext context) {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLogin = false;

  showDialog(
    context: context,
    builder: (context) => StatefulBuilder(
      builder: (context, setState) => AlertDialog(
        title: Text(isLogin ? "Log into your account" : "Create an account"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () {
                setState(() {
                  isLogin = !isLogin;
                });
              },
              child: Text(isLogin
                  ? "Don't have an account? Create one"
                  : "Already have an account? Log in"),
            )
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              try {
                final auth = FirebaseAuth.instance;
                final email = emailController.text.trim();
                final password = passwordController.text.trim();
                final user = auth.currentUser;

                if (user != null && user.isAnonymous) {
                  final credential = EmailAuthProvider.credential(
                    email: email,
                    password: password,
                  );
                  await user.linkWithCredential(credential);
                } else if (isLogin) {
                  await auth.signInWithEmailAndPassword(
                      email: email, password: password);
                } else {
                  await auth.createUserWithEmailAndPassword(
                      email: email, password: password);
                }

                if (context.mounted) {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(isLogin
                          ? "Logged in successfully"
                          : "Account created successfully"),
                    ),
                  );
                }
              } catch (e) {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text("Error: ${e.toString()}")),
                );
              }
            },
            child: Text(isLogin ? "Log In" : "Create Account"),
          ),
        ],
      ),
    ),
  );
}
