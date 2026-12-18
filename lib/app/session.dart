import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/network/live_api.dart';
import '../core/providers/core_providers.dart';
import '../features/bookings/presentation/bookings_providers.dart';
import '../features/admin/data/admin_providers.dart';
import '../features/profile/presentation/profile_providers.dart';

final signedInProvider = AsyncNotifierProvider<Session, bool>(Session.new);

class Session extends AsyncNotifier<bool> {
  @override
  Future<bool> build() async {
    final tokens = ref.read(tokenStoreProvider);
    final refreshToken = await tokens.readRefreshToken();
    if (refreshToken == null || refreshToken.isEmpty) {
      await tokens.clear();
      return false;
    }
    try {
      final response = await ref
          .read(dioProvider)
          .post<Json>('/v1/refresh', data: {'refresh_token': refreshToken});
      final accessToken = response.data?['access_token'] as String?;
      if (accessToken == null || accessToken.isEmpty) {
        throw StateError('Invalid session');
      }
      await tokens.save(
        accessToken: accessToken,
        refreshToken: response.data?['refresh_token'] as String?,
      );
      return true;
    } on Object {
      await tokens.clear();
      return false;
    }
  }

  Future<void> login(String email, String password) async {
    final tokens = ref.read(tokenStoreProvider);
    await tokens.clear();
    final response = await ref
        .read(dioProvider)
        .post<Json>(
          '/v1/login',
          data: {'email': email.trim(), 'password': password},
        );
    await tokens.save(
      accessToken: response.data!['access_token'] as String,
      refreshToken: response.data!['refresh_token'] as String?,
    );
    ref.invalidate(currentUserRoleProvider);
    state = const AsyncData(true);
  }

  /// Creates a Supabase Auth account. Returns false when email confirmation
  /// is required before the server issues a session.
  Future<bool> register(String fullName, String email, String password) async {
    final tokens = ref.read(tokenStoreProvider);
    await tokens.clear();
    final response = await ref
        .read(dioProvider)
        .post<Json>(
          '/v1/register',
          data: {
            'fullName': fullName.trim(),
            'email': email.trim(),
            'password': password,
          },
        );
    final accessToken = response.data?['access_token'] as String?;
    if (accessToken == null || accessToken.isEmpty) return false;
    await tokens.save(
      accessToken: accessToken,
      refreshToken: response.data?['refresh_token'] as String?,
    );
    ref.invalidate(currentUserRoleProvider);
    state = const AsyncData(true);
    return true;
  }

  Future<void> logout() async {
    try {
      await ref.read(dioProvider).post<void>('/v1/logout');
    } on Object {
      /* Always end the device session even when offline. */
    }
    await ref.read(tokenStoreProvider).clear();
    state = const AsyncData(false);
    ref.invalidate(currentUserRoleProvider);
    ref.invalidate(bookingDraftProvider);
    ref.invalidate(bookingsProvider);
    ref.invalidate(profileProvider);
  }
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});
  @override
  ConsumerState<SignInScreen> createState() => _SignInState();
}

class _SignInState extends ConsumerState<SignInScreen> {
  final fullName = TextEditingController();
  final email = TextEditingController();
  final password = TextEditingController();
  bool busy = false;
  bool failed = false;
  bool registering = false;
  String? message;

  @override
  void dispose() {
    fullName.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    setState(() {
      busy = true;
      failed = false;
      message = null;
    });
    try {
      if (!email.text.contains('@') ||
          password.text.isEmpty ||
          (registering && fullName.text.trim().length < 2)) {
        throw const FormatException();
      }
      if (registering) {
        final signedIn = await ref
            .read(signedInProvider.notifier)
            .register(fullName.text, email.text, password.text);
        if (!signedIn && mounted) {
          setState(() {
            busy = false;
            message =
                'Account created. Check your email to confirm, then sign in.';
          });
        }
      } else {
        await ref
            .read(signedInProvider.notifier)
            .login(email.text, password.text);
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        busy = false;
        failed = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cambodia Trip')),
    body: Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: Column(
            children: [
              if (registering)
                TextField(
                  controller: fullName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(labelText: 'Full name'),
                ),
              TextField(
                controller: email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
              ),
              TextField(
                controller: password,
                obscureText: true,
                enableSuggestions: false,
                autocorrect: false,
                decoration: const InputDecoration(labelText: 'Password'),
              ),
              if (failed)
                const Text(
                  'Authentication failed. Check your details and connection.',
                ),
              if (message != null) Text(message!),
              const SizedBox(height: 20),
              if (busy)
                const CircularProgressIndicator()
              else
                FilledButton(
                  onPressed: submit,
                  child: Text(registering ? 'Create account' : 'Sign in'),
                ),
              TextButton(
                onPressed: busy
                    ? null
                    : () => setState(() {
                        registering = !registering;
                        failed = false;
                        message = null;
                      }),
                child: Text(
                  registering
                      ? 'Already have an account? Sign in'
                      : 'Create an account',
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
