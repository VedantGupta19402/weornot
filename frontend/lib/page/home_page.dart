import 'package:cupertino_ui/cupertino_ui.dart';

import 'register_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  static const _ink = Color(0xFF20203A);
  static const _canvas = Color(0xFF07070A);

  @override
  Widget build(BuildContext context) {
    final defaultStyle = DefaultTextStyle.of(context).style
        .copyWith(color: _ink, decoration: TextDecoration.none);

    return CupertinoPageScaffold(
      backgroundColor: _canvas,
      child: DefaultTextStyle(
        style: defaultStyle,
        child: SingleChildScrollView(
          child: Column(
            children: [
              const _HeroArtwork(),
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 14, 20, 24),
                    child: _SignInPanel(
                      onGoogle: () => _showGoogleMessage(context),
                      onRegister: () => _openRegister(context),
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


  static Future<void> _openRegister(BuildContext context) {
    return Navigator.of(context).push(
      CupertinoPageRoute<void>(builder: (context) => const RegisterPage()),
    );
  }

  static Future<void> _showGoogleMessage(BuildContext context) {
    return showCupertinoDialog<void>(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Google sign-in'),
        content: const Padding(
          padding: EdgeInsets.only(top: 8),
          child: Text('Google sign-in will be available soon.'),
        ),
        actions: [
          CupertinoDialogAction(
            isDefaultAction: true,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
}

class _HeroArtwork extends StatelessWidget {
  const _HeroArtwork();

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.only(
        bottomLeft: Radius.circular(25),
        bottomRight: Radius.circular(25),
      ),
      child: AspectRatio(
        aspectRatio: 0.72,
        child: Image.asset(
          'assets/home-image.png',
          fit: BoxFit.cover,
          alignment: Alignment.topCenter,
          width: double.infinity,
          semanticLabel: 'Blue illustration of a payment calendar, clock, payment card, and security shield',
        ),
      ),
    );
  }
}

class _SignInPanel extends StatefulWidget {
  const _SignInPanel({
    required this.onGoogle,
    required this.onRegister,
  });

  final VoidCallback onGoogle;
  final VoidCallback onRegister;

  @override
  State<_SignInPanel> createState() => _SignInPanelState();
}

class _SignInPanelState extends State<_SignInPanel> {
  static const _muted = Color(0xFF8C8C92);
  static const _purple = Color(0xFF8D78FF);

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _showPassword = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    final email = _emailController.text.trim();
    if (!email.contains('@') || !email.contains('.')) {
      _showMessage('Enter a valid email', 'Add your email address to continue.');
      return;
    }
    setState(() => _showPassword = true);
  }

  void _login() {
    FocusScope.of(context).unfocus();
    final password = _passwordController.text;
    if (password.isEmpty) {
      _showMessage('Enter your password', 'Type your password to log in.');
      return;
    }
    _showMessage('Log in', 'Login will be connected soon.');
  }

  void _showMessage(String title, String message) {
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
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(5, 15, 24, 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A20203A),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Email Address',
            style: TextStyle(
              color: _muted,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 9),
          CupertinoTextField(
            controller: _emailController,
            placeholder: 'you@example.com',
            keyboardType: TextInputType.emailAddress,
            textInputAction: _showPassword ? TextInputAction.next : TextInputAction.go,
            autocorrect: false,
            onSubmitted: (_) => _showPassword ? null : _continue(),
            onChanged: (_) {
              if (_showPassword) setState(() => _showPassword = false);
            },
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            placeholderStyle: const TextStyle(color: Color(0xFF85858B)),
            style: const TextStyle(
              color: CupertinoColors.white,
              fontSize: 15,
              decoration: TextDecoration.none,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFF202023),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: const Color(0xFF2C2C31)),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: !_showPassword
                ? const SizedBox.shrink(key: ValueKey('no-password'))
                : Column(
                    key: const ValueKey('password'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 14),
                      const Text(
                        'Password',
                        style: TextStyle(
                          color: _muted,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 9),
                      CupertinoTextField(
                        controller: _passwordController,
                        placeholder: 'Enter your password',
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _login(),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        placeholderStyle: const TextStyle(color: Color(0xFF85858B)),
                        style: const TextStyle(
                          color: CupertinoColors.white,
                          fontSize: 15,
                          decoration: TextDecoration.none,
                        ),
                        suffix: CupertinoButton(
                          padding: const EdgeInsets.only(right: 10),
                          minimumSize: Size.zero,
                          onPressed: () =>
                              setState(() => _obscurePassword = !_obscurePassword),
                          child: Icon(
                            _obscurePassword ? CupertinoIcons.eye : CupertinoIcons.eye_slash,
                            size: 20,
                            color: _muted,
                          ),
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF202023),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: const Color(0xFF2C2C31)),
                        ),
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),
          CupertinoButton(
            color: CupertinoColors.white,
            padding: const EdgeInsets.symmetric(vertical: 14),
            borderRadius: BorderRadius.circular(30),
            onPressed: _showPassword ? _login : _continue,
            child: Text(
              _showPassword ? 'Log in' : 'Continue',
              style: const TextStyle(
                color: Color(0xFF25252B),
                fontSize: 15,
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.none,
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Row(
            children: [
              Expanded(child: _DividerLine()),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 13),
                child: Text(
                  'or',
                  style: TextStyle(color: Color(0xFF77777E), fontSize: 12),
                ),
              ),
              Expanded(child: _DividerLine()),
            ],
          ),
          const SizedBox(height: 16),
          CupertinoButton(
            color: const Color(0xFF202023),
            padding: const EdgeInsets.symmetric(vertical: 13),
            borderRadius: BorderRadius.circular(30),
            onPressed: widget.onGoogle,
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                _GoogleMark(),
                SizedBox(width: 9),
                Text(
                  'Continue with Google',
                  style: TextStyle(
                    color: Color(0xFFE4E4E8),
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    decoration: TextDecoration.none,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'New to WeOrNot? ',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              CupertinoButton(
                padding: EdgeInsets.zero,
                minimumSize: Size.zero,
                onPressed: widget.onRegister,
                child: const Text(
                  'Create account',
                  style: TextStyle(
                    color: _purple,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    decoration: TextDecoration.none,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DividerLine extends StatelessWidget {
  const _DividerLine();

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: const Color(0xFF303035));
}

class _GoogleMark extends StatelessWidget {
  const _GoogleMark();

  @override
  Widget build(BuildContext context) {
    return const Text(
      'G',
      style: TextStyle(
        color: Color(0xFF4285F4),
        fontSize: 18,
        fontWeight: FontWeight.w700,
        decoration: TextDecoration.none,
      ),
    );
  }
}
