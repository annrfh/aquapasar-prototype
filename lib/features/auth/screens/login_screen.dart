import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/mock/mock_api.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/auth_repository.dart';
import '../models/role.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  Role? _submittingRole;
  String? _errorText;

  bool get _isSubmitting => _submittingRole != null;

  @override
  void dispose() {
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _signIn(Role role) async {
    setState(() {
      _submittingRole = role;
      _errorText = null;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .signIn(_phoneController.text, _passwordController.text, role);
      if (!mounted) return;
      context.go(
        role == Role.grower ? AppRoutes.growerHome : AppRoutes.buyerMarket,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() => _errorText = error.message);
    } on MockApiException {
      if (!mounted) return;
      setState(() => _errorText = 'Could not log in. Please try again.');
    } finally {
      if (mounted) setState(() => _submittingRole = null);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppPage(
      header: AppHeader(
        title: 'Log in',
        subtitle: 'Welcome back',
        onBack: () => context.pop(),
        compact: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppTextField(
            label: 'Phone number',
            hintText: '012 345 6789',
            controller: _phoneController,
            keyboardType: TextInputType.phone,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.telephoneNumber],
            onChanged: (_) {
              setState(() => _errorText = null);
            },
          ),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Password',
            hintText: 'Your password',
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
            onChanged: (_) {
              setState(() => _errorText = null);
            },
          ),
          const SizedBox(height: 12),
          AppButton(
            label: _obscurePassword ? 'Show password' : 'Hide password',
            variant: AppButtonVariant.white,
            expanded: false,
            onPressed: () {
              setState(() => _obscurePassword = !_obscurePassword);
            },
          ),
          if (_errorText != null) ...[
            const SizedBox(height: 12),
            Text(
              _errorText!,
              textAlign: TextAlign.center,
              style: AppText.bodyBold.copyWith(color: AppColors.errorText),
            ),
          ],
          const SizedBox(height: 16),
          AppButton(
            label: 'Log in as grower',
            loading: _submittingRole == Role.grower,
            onPressed: _isSubmitting ? null : () => _signIn(Role.grower),
          ),
          const SizedBox(height: 12),
          AppButton(
            label: 'Log in as buyer',
            variant: AppButtonVariant.white,
            loading: _submittingRole == Role.buyer,
            onPressed: _isSubmitting ? null : () => _signIn(Role.buyer),
          ),
        ],
      ),
    );
  }
}
