import 'package:cupertino_ui/cupertino_ui.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  static const _bg = Color(0xFFF8F8FA);
  static const _ink = Color(0xFF050506);
  static const _line = Color(0xFFD2D2D8);

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _addressController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  int _step = 0;
  bool _hidePassword = true;
  bool _hideConfirmation = true;

  static const _stepCount = 5;
  

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _addressController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  void _back() {
    FocusScope.of(context).unfocus();
    if (_step == 0) {
      Navigator.of(context).pop();
    } else {
      setState(() => _step--);
    }
  }

  void _next() {
    FocusScope.of(context).unfocus();
    final error = _validateCurrentStep();
    if (error != null) {
      _showMessage('Check this step', error);
      return;
    }

    if (_step < _stepCount - 1) {
      setState(() => _step++);
      return;
    }

    _showMessage(
      'You’re all set',
      'Your registration details are ready. Account creation will be connected soon.',
      finish: true,
    );
  }

  String? _validateCurrentStep() {
    switch (_step) {
      case 0:
        if (_nameController.text.trim().isEmpty) {
          return 'Enter your full name to continue.';
        }
      case 1:
        final email = _emailController.text.trim();
        if (!email.contains('@') || !email.contains('.')) {
          return 'Enter a valid email address to continue.';
        }
      case 2:
        final digits = _phoneController.text.replaceAll(RegExp(r'\D'), '');
        if (digits.length < 7) {
          return 'Enter a valid contact number to continue.';
        }
      case 3:
        if (_addressController.text.trim().isEmpty) {
          return 'Enter your address to continue.';
        }
      case 4:
        if (_passwordController.text.length < 8) {
          return 'Use a password with at least 8 characters.';
        }
        if (_passwordController.text != _confirmPasswordController.text) {
          return 'Your passwords do not match.';
        }
    }
    return null;
  }

  void _showMessage(String title, String message, {bool finish = false}) {
    showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(message),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () {
              Navigator.of(context).pop();
              if (finish) Navigator.of(this.context).pop();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style
        .copyWith(color: _ink, decoration: TextDecoration.none);
    return CupertinoPageScaffold(
      backgroundColor: _bg,
      child: SafeArea(
        child: DefaultTextStyle(
          style: defaultStyle,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 8, 22, 14),
                child: Row(
                  children: [
                    CupertinoButton(
                      padding: const EdgeInsets.all(8),
                      minimumSize: Size.zero,
                      onPressed: _back,
                      child: const Icon(
                        CupertinoIcons.back,
                        size: 23,
                        color: _ink,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: [
                          for (var i = 0; i < _stepCount; i++) ...[
                            Expanded(
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 260),
                                curve: Curves.easeOutCubic,
                                height: 3,
                                decoration: BoxDecoration(
                                  color: i <= _step ? _ink : _line,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            if (i < _stepCount - 1) const SizedBox(width: 5),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 260),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) => SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.08, 0),
                      end: Offset.zero,
                    ).animate(animation),
                    child: FadeTransition(opacity: animation, child: child),
                  ),
                  child: _StepContent(
                    key: ValueKey(_step),
                    step: _step,
                    nameController: _nameController,
                    emailController: _emailController,
                    phoneController: _phoneController,
                    addressController: _addressController,
                    passwordController: _passwordController,
                    confirmPasswordController: _confirmPasswordController,
                    hidePassword: _hidePassword,
                    hideConfirmation: _hideConfirmation,
                    onTogglePassword: () =>
                        setState(() => _hidePassword = !_hidePassword),
                    onToggleConfirmation: () =>
                        setState(() => _hideConfirmation = !_hideConfirmation),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(
                  24,
                  12,
                  24,
                  MediaQuery.viewInsetsOf(context).bottom > 0 ? 8 : 20,
                ),
                child: CupertinoButton(
                  color: _ink,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  borderRadius: BorderRadius.circular(28),
                  onPressed: _next,
                  minimumSize: Size(double.infinity, 20),
                  child: Text(
                    _step == _stepCount - 1 ? 'Create account' : 'Next',
                    style: const TextStyle(
                      color: _bg,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      decoration: TextDecoration.none,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepContent extends StatelessWidget {
  const _StepContent({
    super.key,
    required this.step,
    required this.nameController,
    required this.emailController,
    required this.phoneController,
    required this.addressController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.hidePassword,
    required this.hideConfirmation,
    required this.onTogglePassword,
    required this.onToggleConfirmation,
  });

  static const _ink = Color(0xFF050506);
  static const _muted = Color(0xFF6C6C74);

  final int step;
  final TextEditingController nameController;
  final TextEditingController emailController;
  final TextEditingController phoneController;
  final TextEditingController addressController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final bool hidePassword;
  final bool hideConfirmation;
  final VoidCallback onTogglePassword;
  final VoidCallback onToggleConfirmation;

  static const _titles = [
    'What’s your full name?',
    'What’s your email?',
    'Enter your phone number',
    'Where should we find you?',
    'Create a password',
  ];

  static const _descriptions = [
    'Add your name so we know what to call you.',
    'We’ll use this email for your account.',
    'We’ll use this number to help protect your account.',
    'Enter your billing or home address.',
    'Choose a password to keep your account secure.',
  ];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      key: ValueKey('step-content-$step'),
      padding: const EdgeInsets.fromLTRB(28, 28, 28, 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'STEP 0${step + 1} OF 05',
                style: const TextStyle(
                  color: _muted,
                  fontSize: 11,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 25),
              Text(
                _titles[step],
                style: const TextStyle(
                  color: _ink,
                  fontSize: 29,
                  height: 1.14,
                  letterSpacing: -0.6,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                _descriptions[step],
                style: const TextStyle(
                  color: _muted,
                  fontSize: 15,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 34),
              if (step == 0)
                _RegistrationField(
                  controller: nameController,
                  placeholder: 'Full name',
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  autofocus: true,
                ),
              if (step == 1)
                _RegistrationField(
                  controller: emailController,
                  placeholder: 'Email address',
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  autofocus: true,
                ),
              if (step == 2)
                _RegistrationField(
                  controller: phoneController,
                  placeholder: 'Phone number',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.next,
                  autofocus: true,
                ),
              if (step == 3)
                _RegistrationField(
                  controller: addressController,
                  placeholder: 'Street address, city, postal code',
                  keyboardType: TextInputType.streetAddress,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  maxLines: 2,
                  autofocus: true,
                ),
              if (step == 4) ...[
                _RegistrationField(
                  controller: passwordController,
                  placeholder: 'Password (8 characters minimum)',
                  obscureText: hidePassword,
                  textInputAction: TextInputAction.next,
                  autofocus: true,
                  suffix: CupertinoButton(
                    padding: const EdgeInsets.only(right: 2),
                    minimumSize: Size.zero,
                    onPressed: onTogglePassword,
                    child: Icon(
                      hidePassword
                          ? CupertinoIcons.eye
                          : CupertinoIcons.eye_slash,
                      color: _muted,
                      size: 19,
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                _RegistrationField(
                  controller: confirmPasswordController,
                  placeholder: 'Confirm password',
                  obscureText: hideConfirmation,
                  textInputAction: TextInputAction.done,
                  suffix: CupertinoButton(
                    padding: const EdgeInsets.only(right: 2),
                    minimumSize: Size.zero,
                    onPressed: onToggleConfirmation,
                    child: Icon(
                      hideConfirmation
                          ? CupertinoIcons.eye
                          : CupertinoIcons.eye_slash,
                      color: _muted,
                      size: 19,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RegistrationField extends StatelessWidget {
  const _RegistrationField({
    required this.controller,
    required this.placeholder,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.textInputAction,
    this.obscureText = false,
    this.suffix,
    this.maxLines = 1,
    this.autofocus = false,
  });

  final TextEditingController controller;
  final String placeholder;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final bool obscureText;
  final Widget? suffix;
  final int maxLines;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    return CupertinoTextField(
      controller: controller,
      placeholder: placeholder,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      textInputAction: textInputAction,
      obscureText: obscureText,
      suffix: suffix,
      maxLines: obscureText ? 1 : maxLines,
      autofocus: autofocus,
      padding: const EdgeInsets.symmetric(vertical: 14),
      placeholderStyle: const TextStyle(color: Color(0xFF8A8A92), fontSize: 18),
      style: const TextStyle(
        color: Color(0xFF050506),
        fontSize: 20,
        decoration: TextDecoration.none,
      ),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFCFCFD6), width: 1)),
      ),
      cursorColor: const Color(0xFF050506),
    );
  }
}
