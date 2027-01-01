import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/providers.dart';
import '../../../app/routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../data/auth_repository.dart';
import '../models/registration_draft.dart';
import '../models/role.dart';

class RegisterPasswordScreen extends ConsumerStatefulWidget {
  const RegisterPasswordScreen({super.key, required this.draft});

  final RegistrationDraft draft;

  @override
  ConsumerState<RegisterPasswordScreen> createState() =>
      _RegisterPasswordScreenState();
}

class _RegisterPasswordScreenState
    extends ConsumerState<RegisterPasswordScreen> {
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _isSubmitting = false;
  String? _errorText;
  bool _duplicatePhone = false;

  @override
  void dispose() {
    _passwordController.dispose();
    super.dispose();
  }

  bool get _passwordValid => _passwordController.text.length >= 6;

  Future<void> _register() async {
    if (!_passwordValid) {
      setState(() {
        _errorText = 'Use at least 6 characters.';
        _duplicatePhone = false;
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorText = null;
      _duplicatePhone = false;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .register(widget.draft, _passwordController.text);
      if (!mounted) return;
      context.go(
        widget.draft.role == Role.grower
            ? AppRoutes.growerHome
            : AppRoutes.buyerMarket,
      );
    } on AuthException catch (error) {
      if (!mounted) return;
      setState(() {
        _errorText = error.message;
        _duplicatePhone = error.code == AuthErrorCode.duplicatePhone;
      });
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final roleLabel = widget.draft.role == Role.grower ? 'Grower' : 'Buyer';

    return AppPage(
      header: AppHeader(
        title: 'Choose a password',
        subtitle: '$roleLabel account',
        onBack: () => context.pop(),
        compact: true,
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StepIndicator(),
          const SizedBox(height: 16),
          AppTextField(
            label: 'Password',
            hintText: 'At least 6 characters',
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            onChanged: (_) {
              setState(() {
                _errorText = null;
                _duplicatePhone = false;
              });
            },
            onSubmitted: (_) {
              if (_passwordValid) _register();
            },
            suffixIcon: IconButton(
              tooltip: _obscurePassword ? 'Show password' : 'Hide password',
              onPressed: () {
                setState(() => _obscurePassword = !_obscurePassword);
              },
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
              ),
            ),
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
          if (_errorText != null || !_passwordValid) ...[
            const SizedBox(height: 12),
            Text(
              _errorText ?? 'Use at least 6 characters.',
              textAlign: TextAlign.center,
              style: AppText.bodyBold.copyWith(color: AppColors.errorText),
            ),
          ],
          if (_duplicatePhone) ...[
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => context.go(AppRoutes.login),
              child: const Text('Log in instead'),
            ),
          ],
          if (_passwordValid) ...[
            const SizedBox(height: 16),
            AppButton(
              label: 'Done',
              loading: _isSubmitting,
              onPressed: _register,
            ),
          ],
        ],
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step 3 of 3',
      child: Row(
        children: List.generate(3, (index) {
          return Expanded(
            child: Container(
              height: 10,
              margin: EdgeInsets.only(
                right: index == 2 ? 0 : AppMetrics.chipGap,
              ),
              decoration: BoxDecoration(
                color: AppColors.coralAccent,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          );
        }),
      ),
    );
  }
}
