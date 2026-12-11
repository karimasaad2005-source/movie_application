import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../common/app_assets.dart';
import '../../../../common/app_color.dart';
import '../../../../core/utils/app_snackbar.dart';
import '../../../../core/utils/validators.dart';
import '../../../../core/widgets/primary_button.dart';
import '../../data/auth_repository.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/auth_text_field.dart';
import '../widgets/avatar_selector.dart';

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(context.read<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();
  int _avaterId = 1;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    context.read<AuthBloc>().add(
      RegisterSubmitted(
        name: _nameController.text.trim(),
        email: _emailController.text.trim(),
        password: _passwordController.text,
        confirmPassword: _confirmController.text,
        phone: _phoneController.text.trim(),
        avaterId: _avaterId,
      ),
    );
  }

  void _onStateChanged(BuildContext context, AuthState state) {
    if (state is RegisterSuccess) {
      showAppSnackBar(context, state.message);
      Navigator.pop(context);
    } else if (state is AuthFailure) {
      showAppSnackBar(context, state.message, isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        foregroundColor: AppColors.yellowColor,
        centerTitle: true,
        title: const Text(
          'Register',
          style: TextStyle(color: AppColors.yellowColor),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<AuthBloc, AuthState>(
          listener: _onStateChanged,
          builder: (context, state) {
            final isLoading = state is AuthLoading;
            return Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 480),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AvatarSelector(
                          selectedId: _avaterId,
                          onChanged: (id) => setState(() => _avaterId = id),
                        ),
                        const SizedBox(height: 8),
                        const Text(
                          'Avatar',
                          style: TextStyle(color: AppColors.whiteColor),
                        ),
                        const SizedBox(height: 24),
                        AuthTextField(
                          controller: _nameController,
                          hint: 'Name',
                          icon: Icons.person_outline,
                          textInputAction: TextInputAction.next,
                          validator: Validators.name,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _emailController,
                          hint: 'Email',
                          svgIcon: AppAssets.emailIcon,
                          keyboardType: TextInputType.emailAddress,
                          textInputAction: TextInputAction.next,
                          validator: Validators.email,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _passwordController,
                          hint: 'Password',
                          svgIcon: AppAssets.passwordIcon,
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: Validators.strongPassword,
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _confirmController,
                          hint: 'Confirm Password',
                          svgIcon: AppAssets.passwordIcon,
                          isPassword: true,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.confirmPassword(
                            value,
                            _passwordController.text,
                          ),
                        ),
                        const SizedBox(height: 16),
                        AuthTextField(
                          controller: _phoneController,
                          hint: 'Phone, e.g. +201141209334',
                          icon: Icons.phone_outlined,
                          keyboardType: TextInputType.phone,
                          textInputAction: TextInputAction.done,
                          validator: Validators.phone,
                        ),
                        const SizedBox(height: 32),
                        PrimaryButton(
                          label: 'Create Account',
                          isLoading: isLoading,
                          onPressed: _submit,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}