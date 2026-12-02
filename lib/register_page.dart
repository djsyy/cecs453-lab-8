import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:provider/provider.dart';

import 'auth_repository.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  bool isLoading = false;
  String? errorMessage;

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (isLoading || !formKey.currentState!.validate()) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await context.read<AuthRepository>().register(
        emailController.text.trim(),
        passwordController.text,
      );
      if (mounted) Navigator.pop(context);
    } on FirebaseAuthException catch (error) {
      if (!mounted) return;
      setState(() {
        switch (error.code) {
          case 'invalid-email':
            errorMessage = 'Please enter a valid email address.';
          case 'email-already-in-use':
            errorMessage = 'This email is already registered.';
          case 'weak-password':
            errorMessage = 'Please choose a stronger password.';
          default:
            errorMessage =
                error.message ?? 'Unable to register. Please try again.';
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => errorMessage = 'Unable to register. Please try again.');
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> googleLogin() async {
    if (isLoading) return;
    setState(() {
      isLoading = true;
      errorMessage = null;
    });
    try {
      await context.read<AuthRepository>().googleLogin();
      if (mounted) Navigator.pop(context);
    } on GoogleSignInException catch (error) {
      if (mounted) {
        setState(
          () => errorMessage = error.code == GoogleSignInExceptionCode.canceled
              ? 'Google sign-in was canceled.'
              : 'Google sign-in failed. Please try again.',
        );
      }
    } on FirebaseAuthException catch (error) {
      if (mounted) {
        setState(
          () => errorMessage =
              error.message ?? 'Google sign-in failed. Please try again.',
        );
      }
    } catch (_) {
      if (mounted) {
        setState(
          () => errorMessage = 'Google sign-in failed. Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Form(
          key: formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (value) =>
                    value == null || !value.trim().contains('@')
                    ? 'Enter a valid email.'
                    : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passwordController,
                obscureText: true,
                decoration: const InputDecoration(labelText: 'Password'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Enter a password.' : null,
              ),
              const SizedBox(height: 24),
              if (errorMessage != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    errorMessage!,
                    style: const TextStyle(color: Colors.red),
                  ),
                ),
              ElevatedButton(
                onPressed: isLoading ? null : register,
                child: const Text('Register'),
              ),
              ElevatedButton(
                onPressed: isLoading ? null : googleLogin,
                child: const Text('Sign in with Google'),
              ),
              if (isLoading) const Center(child: CircularProgressIndicator()),
            ],
          ),
        ),
      ),
    );
  }
}
