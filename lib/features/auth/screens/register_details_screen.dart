import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../core/theme/app_text.dart';
import '../../../shared/widgets/app_button.dart';
import '../../../shared/widgets/app_header.dart';
import '../../../shared/widgets/app_page.dart';
import '../../../shared/widgets/app_text_field.dart';
import '../models/registration_draft.dart';
import '../models/role.dart';
import '../../../app/providers.dart';

class RegisterDetailsScreen extends ConsumerStatefulWidget {
  const RegisterDetailsScreen({super.key, required this.role});

  final Role role;

  @override
  ConsumerState<RegisterDetailsScreen> createState() =>
      _RegisterDetailsScreenState();
}

class _RegisterDetailsScreenState extends ConsumerState<RegisterDetailsScreen> {
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _codeController = TextEditingController();
  bool _codeSent = false;
  bool _showValidation = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  bool get _detailsValid =>
      _nameController.text.trim().isNotEmpty &&
      _phoneController.text.replaceAll(RegExp(r'\D'), '').length >= 9;

  bool get _codeValid =>
      _detailsValid &&
      ref.read(authRepositoryProvider).isCodeValid(_codeController.text.trim());

  Future<void> _sendCode() async {
    if (!_detailsValid) {
      setState(() => _showValidation = true);
      return;
    }
    await ref.read(authRepositoryProvider).requestCode(_phoneController.text);
    if (!mounted) return;
    setState(() {
      _codeSent = true;
      _showValidation = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final roleLabel = widget.role == Role.grower ? 'Grower' : 'Buyer';
    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _StepIndicator(current: 2),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Your name',
          hintText: 'For example Ahmad',
          controller: _nameController,
          textInputAction: TextInputAction.next,
          onChanged: (_) => setState(() {}),
          autocorrect: false,
        ),
        const SizedBox(height: 16),
        AppTextField(
          label: 'Phone number',
          hintText: '012 345 6789',
          controller: _phoneController,
          keyboardType: TextInputType.phone,
          textInputAction: TextInputAction.done,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()-]')),
          ],
          onChanged: (_) => setState(() {}),
          onSubmitted: (_) => _sendCode(),
          autofillHints: const [AutofillHints.telephoneNumber],
        ),
        const SizedBox(height: 16),
        if (!_codeSent)
          AppButton(label: 'Send me a code', onPressed: _sendCode)
        else ...[
          Text.rich(
            const TextSpan(
              children: [
                TextSpan(
                  text: 'Code sent. ',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: 'Sample code: 4821'),
              ],
            ),
            style: AppText.body,
          ),
          const SizedBox(height: 12),
          AppTextField(
            label: '4-digit code',
            hintText: '4821',
            controller: _codeController,
            keyboardType: TextInputType.number,
            textInputAction: TextInputAction.done,
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(4),
            ],
            onChanged: (_) => setState(() {}),
            onSubmitted: (_) {
              if (_codeValid) _goToPassword();
            },
          ),
          if (_codeController.text.isNotEmpty && !_codeValid) ...[
            const SizedBox(height: 8),
            Text(
              'Enter the code 4821.',
              textAlign: TextAlign.center,
              style: AppText.bodyBold.copyWith(color: AppColors.errorText),
            ),
          ],
          if (_codeValid) ...[
            const SizedBox(height: 16),
            AppButton(label: 'Next', onPressed: _goToPassword),
          ],
        ],
        if (_showValidation) ...[
          const SizedBox(height: 8),
          Text(
            'Enter your name and phone number.',
            textAlign: TextAlign.center,
            style: AppText.bodyBold.copyWith(color: AppColors.errorText),
          ),
        ],
      ],
    );

    return AppPage(
      header: AppHeader(
        title: 'Your details',
        subtitle: '$roleLabel account',
        onBack: () => context.pop(),
        compact: true,
      ),
      body: body,
    );
  }

  void _goToPassword() {
    final draft = RegistrationDraft(
      role: widget.role,
      name: _nameController.text.trim(),
      phone: _phoneController.text,
    );
    context.push(
      widget.role == Role.grower
          ? '/register/grower/password'
          : '/register/buyer/password',
      extra: draft,
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.current});

  final int current;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Step $current of 3',
      child: Row(
        children: List.generate(3, (index) {
          final active = index < current;
          return Expanded(
            child: Container(
              height: 10,
              margin: EdgeInsets.only(
                right: index == 2 ? 0 : AppMetrics.chipGap,
              ),
              decoration: BoxDecoration(
                color: active ? AppColors.coralAccent : AppColors.borderSoft,
                borderRadius: BorderRadius.circular(5),
              ),
            ),
          );
        }),
      ),
    );
  }
}
