import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../services/auth_service.dart';
import '../dashboard/dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  final bool initialCreateMode;

  const LoginScreen({super.key, this.initialCreateMode = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late bool _isCreateAccount;
  bool _obscurePassword = true;
  bool _isBusy = false;
  String? _errorMessage;

  late final TextEditingController _emailController;
  late final TextEditingController _passwordController;
  late final TextEditingController _nameController;
  late final TextEditingController _institutionController;
  late final TextEditingController _majorController;

  @override
  void initState() {
    super.initState();
    _isCreateAccount = widget.initialCreateMode;
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _nameController = TextEditingController();
    _institutionController = TextEditingController();
    _majorController = TextEditingController();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    _institutionController.dispose();
    _majorController.dispose();
    super.dispose();
  }

  void _enterDashboard() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const DashboardScreen()),
    );
  }

  Future<void> _submitManualAuth() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final auth = AuthService.instance;
    final AuthResult result;
    if (_isCreateAccount) {
      result = await auth.registerManual(
        name: _nameController.text,
        email: _emailController.text,
        password: _passwordController.text,
        institution: _institutionController.text,
        major: _majorController.text,
      );
    } else {
      result = await auth.signInManual(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }

    if (!mounted) return;
    setState(() => _isBusy = false);

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      _enterDashboard();
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  Future<void> _handleGoogleSignIn() async {
    if (_isBusy) return;
    setState(() {
      _isBusy = true;
      _errorMessage = null;
    });

    final result = await AuthService.instance.signInWithGoogle();
    if (!mounted) return;
    setState(() => _isBusy = false);

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(result.message)),
      );
      _enterDashboard();
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  Future<void> _continueOffline() async {
    if (_isBusy) return;
    await AuthService.instance.continueAsOfflineGuest();
    if (!mounted) return;
    _enterDashboard();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDark;
    return Scaffold(
      backgroundColor: context.bgColor,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 20, 22, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: SizedBox(
                    width: 72,
                    height: 72,
                    child: Image.asset(
                      'assets/images/app_logo.png',
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        color: isDark
                            ? AppColors.primaryLight.withValues(alpha: 0.2)
                            : AppColors.primarySoft,
                        child: Icon(
                          Icons.school_rounded,
                          size: 36,
                          color: context.primaryColor,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _isCreateAccount ? 'Create Student Account' : 'Welcome Back',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: context.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _isCreateAccount
                    ? 'Register locally or connect your Google profile.'
                    : 'Sign in manually or continue with Google.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  color: context.textSecondary,
                ),
              ),
              const SizedBox(height: 22),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: context.surfaceColor,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: context.borderColor),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildModeButton(
                        label: 'Sign In',
                        selected: !_isCreateAccount,
                        onTap: () => setState(() {
                          _isCreateAccount = false;
                          _errorMessage = null;
                        }),
                      ),
                    ),
                    Expanded(
                      child: _buildModeButton(
                        label: 'Create Account',
                        selected: _isCreateAccount,
                        onTap: () => setState(() {
                          _isCreateAccount = true;
                          _errorMessage = null;
                        }),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              if (_errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.danger.withValues(alpha: 0.2)
                        : AppColors.dangerSurface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF991B1B)
                          : const Color(0xFFFCA5A5),
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        size: 18,
                        color: isDark
                            ? const Color(0xFFFCA5A5)
                            : AppColors.dangerDark,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: isDark
                                ? const Color(0xFFFCA5A5)
                                : AppColors.dangerDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              if (_isCreateAccount) ...[
                _buildFieldLabel(context, 'Full Name'),
                const SizedBox(height: 6),
                _buildInput(
                  context,
                  controller: _nameController,
                  hint: 'e.g., Alex Rivera',
                  icon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),
              ],
              _buildFieldLabel(context, 'Student Email'),
              const SizedBox(height: 6),
              _buildInput(
                context,
                controller: _emailController,
                hint: 'alex.rivera@pacifictech.edu',
                icon: Icons.email_outlined,
                keyboardType: TextInputType.emailAddress,
              ),
              if (_isCreateAccount) ...[
                const SizedBox(height: 14),
                _buildFieldLabel(context, 'University / Institution'),
                const SizedBox(height: 6),
                _buildInput(
                  context,
                  controller: _institutionController,
                  hint: 'Pacific Institute of Technology',
                  icon: Icons.school_outlined,
                ),
                const SizedBox(height: 14),
                _buildFieldLabel(context, 'Degree & Major'),
                const SizedBox(height: 6),
                _buildInput(
                  context,
                  controller: _majorController,
                  hint: 'B.S. Computer Science',
                  icon: Icons.menu_book_outlined,
                ),
              ],
              const SizedBox(height: 14),
              _buildFieldLabel(context, 'Password'),
              const SizedBox(height: 6),
              _buildInput(
                context,
                controller: _passwordController,
                hint: _isCreateAccount
                    ? 'At least 6 characters'
                    : 'Demo: student123',
                icon: Icons.lock_outline_rounded,
                obscureText: _obscurePassword,
                suffix: IconButton(
                  onPressed: () =>
                      setState(() => _obscurePassword = !_obscurePassword),
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 20,
                    color: context.textSecondary,
                  ),
                ),
              ),
              const SizedBox(height: 22),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _isBusy ? null : _submitManualAuth,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: _isBusy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          _isCreateAccount ? 'Create Account' : 'Sign In',
                          style: const TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(child: Divider(color: context.dividerColor)),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Text(
                      'or continue with',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: context.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Expanded(child: Divider(color: context.dividerColor)),
                ],
              ),
              const SizedBox(height: 18),
              SizedBox(
                height: 52,
                child: OutlinedButton(
                  onPressed: _isBusy ? null : _handleGoogleSignIn,
                  style: OutlinedButton.styleFrom(
                    backgroundColor: context.surfaceColor,
                    side: BorderSide(color: context.borderColor),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(
                          color: isDark
                              ? Colors.white
                              : const Color(0xFFF1F5F9),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: Text(
                            'G',
                            style: TextStyle(
                              color: Color(0xFF4285F4),
                              fontWeight: FontWeight.w900,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        'Continue with Google',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: context.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              TextButton(
                onPressed: _isBusy ? null : _continueOffline,
                child: Text(
                  'Continue Offline (Demo Profile)',
                  style: TextStyle(
                    color: context.primaryColor,
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModeButton({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final isDark = context.isDark;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 11),
        decoration: BoxDecoration(
          color: selected
              ? (isDark ? AppColors.primaryLight : AppColors.primarySoft)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Center(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: selected
                  ? (isDark ? AppColors.darkBackground : AppColors.primaryDark)
                  : context.textSecondary,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFieldLabel(BuildContext context, String text) {
    return Text(
      text,
      style: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.bold,
        color: context.textPrimary,
      ),
    );
  }

  Widget _buildInput(
    BuildContext context, {
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      style: TextStyle(
        fontSize: 14.5,
        color: context.textPrimary,
        fontWeight: FontWeight.w500,
      ),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: context.textSecondary, fontSize: 14),
        prefixIcon: Icon(icon, color: context.textSecondary, size: 20),
        suffixIcon: suffix,
        filled: true,
        fillColor: context.surfaceColor,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: context.borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: context.borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: context.primaryColor, width: 1.5),
        ),
      ),
    );
  }
}
