import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/env.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/extensions/context_ext.dart';
import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/auth_bloc.dart';
import '../cubit/login_cubit.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(create: (_) => getIt<LoginCubit>(), child: const _LoginView());
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  // DEV: điền sẵn tài khoản admin được seed ở backend (chỉ có trong môi trường Development).
  final _emailController = TextEditingController(
    text: Env.current.isDev ? 'administrator@localhost' : null,
  );
  final _passwordController = TextEditingController(
    text: Env.current.isDev ? 'Administrator1!' : null,
  );

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _submit() {
    FocusScope.of(context).unfocus();
    if (!_formKey.currentState!.validate()) return;
    context.read<LoginCubit>().submit(
      email: _emailController.text,
      password: _passwordController.text,
    );
  }

  String? _required(String? value) {
    return (value == null || value.trim().isEmpty) ? context.l10n.fieldRequired : null;
  }

  String? _email(String? value) {
    final required = _required(value);
    if (required != null) return required;
    // Kiểm tra nhẹ ở client; server kiểm tra đầy đủ.
    return value!.contains('@') ? null : context.l10n.invalidEmail;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return BlocListener<LoginCubit, LoginState>(
      listenWhen: (prev, curr) => prev.status != curr.status,
      listener: (context, state) {
        switch (state.status) {
          case LoginStatus.success:
            context.read<AuthBloc>().add(AuthLoggedIn(state.user!));
          case LoginStatus.failure:
            context.showSnackBar(state.failure!.localizedMessage(context), isError: true);
          case LoginStatus.initial:
          case LoginStatus.loading:
            break;
        }
      },
      child: Scaffold(
        body: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(Icons.flutter_dash, size: 96, color: context.colors.primary),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.appTitle,
                      textAlign: TextAlign.center,
                      style: context.textTheme.headlineMedium,
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    TextFormField(
                      controller: _emailController,
                      decoration: InputDecoration(
                        labelText: l10n.email,
                        prefixIcon: const Icon(Icons.email_outlined),
                      ),
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      autocorrect: false,
                      textInputAction: TextInputAction.next,
                      validator: _email,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    BlocSelector<LoginCubit, LoginState, bool>(
                      selector: (state) => state.obscurePassword,
                      builder: (context, obscure) => TextFormField(
                        controller: _passwordController,
                        obscureText: obscure,
                        decoration: InputDecoration(
                          labelText: l10n.password,
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            icon: Icon(obscure ? Icons.visibility : Icons.visibility_off),
                            onPressed: context.read<LoginCubit>().togglePasswordVisibility,
                          ),
                        ),
                        textInputAction: TextInputAction.done,
                        onFieldSubmitted: (_) => _submit(),
                        validator: _required,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    BlocSelector<LoginCubit, LoginState, bool>(
                      selector: (state) => state.status == LoginStatus.loading,
                      builder: (context, isLoading) => FilledButton(
                        onPressed: isLoading ? null : _submit,
                        child: isLoading
                            ? const SizedBox.square(
                                dimension: 22,
                                child: CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(l10n.login),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    TextButton(
                      onPressed: () => context.go(AppRoutes.register),
                      child: Text(l10n.noAccount),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
