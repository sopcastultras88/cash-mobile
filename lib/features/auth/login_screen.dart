import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/app_state.dart';
import '../../core/l10n_ext.dart';
import '../shell/shell_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _login = TextEditingController(text: 'cashier.a');
  final _password = TextEditingController(text: 'demo');
  String? _error;
  bool _busy = false;

  @override
  void dispose() {
    _login.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final state = context.read<AppState>();
    final ok = await state.signIn(_login.text, _password.text);
    if (!mounted) return;
    setState(() => _busy = false);
    if (!ok) {
      setState(() => _error = 'invalid');
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ShellScreen()));
  }

  void _fill(String login) {
    setState(() {
      _login.text = login;
      _password.text = 'demo';
      _error = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final l = context.watch<AppState>();
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _brand(t),
                  const SizedBox(height: 26),
                  Text(context.l10n.loginTitle, style: t.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text(context.l10n.loginSubtitle,
                      style: t.textTheme.bodyMedium?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.62))),
                  const SizedBox(height: 22),
                  TextField(
                    controller: _login,
                    autofillHints: const [AutofillHints.username],
                    decoration: InputDecoration(labelText: context.l10n.loginLabel, prefixIcon: const Icon(Icons.person_outline)),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _password,
                    obscureText: true,
                    onSubmitted: (_) => _submit(),
                    decoration: InputDecoration(labelText: context.l10n.passwordLabel, prefixIcon: const Icon(Icons.lock_outline)),
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 10),
                    Text(context.l10n.invalidCredentials, style: TextStyle(color: t.colorScheme.error)),
                  ],
                  const SizedBox(height: 18),
                  FilledButton(
                    onPressed: _busy ? null : _submit,
                    child: _busy
                        ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                        : Text(context.l10n.signIn),
                  ),
                  const SizedBox(height: 26),
                  Text(context.l10n.demoAccounts, style: t.textTheme.labelLarge),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _demoChip('cashier.a', context.l10n.accountA),
                      _demoChip('cashier.b', context.l10n.accountB),
                    ],
                  ),
                  const SizedBox(height: 26),
                  const Divider(),
                  const SizedBox(height: 12),
                  _switches(l),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _brand(ThemeData t) {
    return Row(
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: t.colorScheme.primary,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(Icons.account_balance_wallet_outlined, color: t.colorScheme.onPrimary, size: 22),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.appTitle, style: t.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(context.l10n.appSubtitle,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurface.withValues(alpha: 0.6))),
          ],
        ),
      ],
    );
  }

  Widget _demoChip(String login, String label) {
    return ActionChip(
      avatar: const Icon(Icons.person, size: 16),
      label: Text(label),
      onPressed: () => _fill(login),
    );
  }

  Widget _switches(AppState state) {
    final t = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.language, size: 18, color: t.colorScheme.onSurface.withValues(alpha: 0.6)),
            const SizedBox(width: 8),
            DropdownButton<String>(
          value: state.locale.languageCode,
          underline: const SizedBox.shrink(),
          items: const [
            DropdownMenuItem(value: 'ru', child: Text('Русский')),
            DropdownMenuItem(value: 'az', child: Text('Azərbaycanca')),
            DropdownMenuItem(value: 'en', child: Text('English')),
          ],
          onChanged: (v) {
            if (v != null) context.read<AppState>().setLocale(Locale(v));
          },
        ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ChoiceChip(
              label: Text(context.l10n.themeBs),
              selected: state.theme == AppThemeKind.bs,
              onSelected: (_) => context.read<AppState>().setTheme(AppThemeKind.bs),
            ),
            ChoiceChip(
              label: Text(context.l10n.themeAlt),
              selected: state.theme == AppThemeKind.alternative,
              onSelected: (_) => context.read<AppState>().setTheme(AppThemeKind.alternative),
            ),
          ],
        ),
      ],
    );
  }
}
