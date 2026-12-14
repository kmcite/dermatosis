import 'package:dermatosis/business/authentication.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

// ============================================================
// LOGIN
// ============================================================

class AuthenticationPage extends StatelessWidget {
  const AuthenticationPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AuthenticationProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 32,
              ),
              children: [
                _Brand(),
                const SizedBox(height: 32),
                _RoleSwitch(bloc: bloc),
                const SizedBox(height: 24),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 200),
                  child: _LoginForm(key: ValueKey(bloc.type)),
                ),
                const SizedBox(height: 24),
                _Footer(scheme: scheme),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Brand extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: BoxDecoration(
            color: scheme.primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: scheme.primary.withValues(alpha: 0.3),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Icon(
            Icons.medical_services_outlined,
            size: 28,
            color: scheme.onPrimary,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Dermatosis',
          style: text.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurface,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          'Sign in to continue',
          style: text.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
        ),
      ],
    );
  }
}

class _RoleSwitch extends StatelessWidget {
  const _RoleSwitch({required this.bloc});

  final AuthenticationProvider bloc;

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<UserType>(
      segments: const [
        ButtonSegment(
          value: UserType.patient,
          label: Text('Patient'),
          icon: Icon(Icons.person_outline, size: 18),
        ),
        ButtonSegment(
          value: UserType.doctor,
          label: Text('Doctor'),
          icon: Icon(Icons.badge_outlined, size: 18),
        ),
      ],
      selected: {bloc.type},
      onSelectionChanged: (selection) =>
          bloc.call(type: selection.first),
    );
  }
}

class _LoginForm extends StatelessWidget {
  const _LoginForm({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AuthenticationProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDoctor = bloc.type == UserType.doctor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isDoctor ? 'Doctor sign in' : 'Patient sign in',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Text(
              isDoctor
                  ? 'Review cases and respond to referrals.'
                  : 'Track your consultations and reports.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.mail_outline, size: 20),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (v) => bloc.call(email: v),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Password',
                hintText: '••••••••',
                prefixIcon: Icon(Icons.lock_outline, size: 20),
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onChanged: (v) => bloc.call(password: v),
              onSubmitted: (_) => bloc.login(),
            ),
            if (bloc.error != null) ...[
              const SizedBox(height: 12),
              Text(
                bloc.error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton(
                onPressed: () => context.push('/forgot-password'),
                child: const Text('Forgot password?'),
              ),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              onPressed: bloc.invalidCredentials || bloc.loading
                  ? null
                  : bloc.login,
              icon: bloc.loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_forward, size: 18),
              label: Text(bloc.loading ? 'Signing in…' : 'Login'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.scheme});

  final ColorScheme scheme;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          "Don't have an account?",
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        TextButton(
          onPressed: () => context.push('/register'),
          child: const Text('Register'),
        ),
      ],
    );
  }
}

// ============================================================
// REGISTER
// ============================================================

class RegisterPage extends StatelessWidget {
  const RegisterPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: const [
                _RegisterHeader(),
                SizedBox(height: 24),
                _RoleSwitch2(),
                SizedBox(height: 20),
                _RegisterForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _RegisterHeader extends StatelessWidget {
  const _RegisterHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Create an account',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          'Choose your role and fill in your details.',
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _RoleSwitch2 extends StatelessWidget {
  const _RoleSwitch2();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AuthenticationProvider>();
    return SegmentedButton<UserType>(
      segments: const [
        ButtonSegment(
          value: UserType.patient,
          label: Text('Patient'),
          icon: Icon(Icons.person_outline, size: 18),
        ),
        ButtonSegment(
          value: UserType.doctor,
          label: Text('Doctor'),
          icon: Icon(Icons.badge_outlined, size: 18),
        ),
      ],
      selected: {bloc.type},
      onSelectionChanged: (selection) =>
          bloc.call(type: selection.first),
    );
  }
}

class _RegisterForm extends StatelessWidget {
  const _RegisterForm();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AuthenticationProvider>();
    final scheme = Theme.of(context).colorScheme;
    final isDoctor = bloc.type == UserType.doctor;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: InputDecoration(
                labelText: 'Full name',
                hintText: isDoctor ? 'Dr. Jane Smith' : 'Jane Smith',
                prefixIcon: const Icon(Icons.person_outline, size: 20),
              ),
              textInputAction: TextInputAction.next,
              onChanged: (v) => bloc.call(name: v),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.mail_outline, size: 20),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              onChanged: (v) => bloc.call(email: v),
            ),
            const SizedBox(height: 16),
            TextField(
              decoration: const InputDecoration(
                labelText: 'Password',
                hintText: '••••••••',
                helperText: 'At least 8 characters.',
                prefixIcon: Icon(Icons.lock_outline, size: 20),
              ),
              obscureText: true,
              textInputAction: TextInputAction.done,
              onChanged: (v) => bloc.call(password: v),
              onSubmitted: (_) => bloc.register(),
            ),
            if (bloc.error != null) ...[
              const SizedBox(height: 12),
              Text(
                bloc.error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: bloc.invalidCredentials || bloc.loading
                  ? null
                  : bloc.register,
              icon: bloc.loading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.arrow_forward, size: 18),
              label: Text(bloc.loading ? 'Creating…' : 'Create account'),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// FORGOT PASSWORD
// ============================================================

class ForgotPasswordPage extends StatelessWidget {
  const ForgotPasswordPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Reset password')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              children: const [
                _ForgotPasswordHeader(),
                SizedBox(height: 24),
                _ForgotPasswordForm(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ForgotPasswordHeader extends StatelessWidget {
  const _ForgotPasswordHeader();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 22,
          backgroundColor: scheme.surfaceContainerHighest,
          child: Icon(
            Icons.key_outlined,
            size: 20,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'Reset your password',
          style: Theme.of(
            context,
          ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 4),
        Text(
          "Enter your email and we'll send you a reset link.",
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ForgotPasswordForm extends StatelessWidget {
  const _ForgotPasswordForm();

  @override
  Widget build(BuildContext context) {
    final bloc = context.watch<AuthenticationProvider>();
    final scheme = Theme.of(context).colorScheme;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              decoration: const InputDecoration(
                labelText: 'Email',
                hintText: 'you@example.com',
                prefixIcon: Icon(Icons.mail_outline, size: 20),
              ),
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.done,
              onChanged: (v) => bloc.call(email: v),
              onSubmitted: (_) => bloc.sendPasswordReset(),
            ),
            if (bloc.error != null) ...[
              const SizedBox(height: 12),
              Text(
                bloc.error!,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: scheme.error,
                ),
              ),
            ],
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: bloc.email.isEmpty ? null : bloc.sendPasswordReset,
              icon: const Icon(Icons.arrow_forward, size: 18),
              label: const Text('Send reset link'),
            ),
          ],
        ),
      ),
    );
  }
}
