import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

const _darkNavy = Color(0xFF0E1B40);
const _navy900 = Color(0xFF16295E);
const _brandNavy = Color(0xFF233F8C);
const _ink = Color(0xFF131A2A);
const _muted = Color(0xFF5B6577);
const _ground = Color(0xFFF3F5F8);
const _line = Color(0xFFE1E6EE);

TextStyle _plex(double size,
        {FontWeight weight = FontWeight.w400, Color color = _ink}) =>
    GoogleFonts.ibmPlexSans(
        fontSize: size, fontWeight: weight, color: color);

InputDecoration _decoration(String hint, {Widget? suffix}) {
  OutlineInputBorder border(Color color) => OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: color),
      );
  return InputDecoration(
    hintText: hint,
    hintStyle: _plex(15, color: _muted),
    filled: true,
    fillColor: Colors.white,
    suffixIcon: suffix,
    contentPadding: const EdgeInsets.all(16),
    enabledBorder: border(_line),
    focusedBorder: border(_brandNavy),
    errorBorder: border(Colors.red),
    focusedErrorBorder: border(Colors.red),
  );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _obscure = true;
  bool _agreed = false;
  bool _loading = false;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _signIn() async {
    if (_loading || !_agreed) return;
    if (!_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() => _loading = true);

    final error = await context
        .read<AuthProvider>()
        .login(_emailCtrl.text, _passwordCtrl.text);

    // On success the router opens the home screen by itself.
    if (!mounted) return;
    setState(() => _loading = false);
    if (error != null) _showMessage(error);
  }

  Future<void> _forgotPassword() async {
    final sent = await showDialog<bool>(
      context: context,
      builder: (_) => _ForgotPasswordDialog(
        auth: context.read<AuthProvider>(),
        email: _emailCtrl.text.trim(),
      ),
    );
    if (sent == true && mounted) {
      _showMessage('We have e-mailed your password reset link.');
    }
  }

  Widget _link(String label) => InkWell(
        onTap: () => _showMessage('$label page is not added yet.'),
        child: Text(
          label,
          style: _plex(13, color: _brandNavy)
              .copyWith(decoration: TextDecoration.underline),
        ),
      );

  Widget _header() => Container(
        width: double.infinity,
        padding: EdgeInsets.fromLTRB(
            28, MediaQuery.paddingOf(context).top + 32, 28, 72),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topRight,
            end: Alignment.bottomLeft,
            colors: [_brandNavy, _darkNavy, _darkNavy],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('W',
                      style: _plex(20,
                          weight: FontWeight.w700, color: _navy900)),
                ),
                const SizedBox(width: 12),
                Text('WIESPL',
                    style: _plex(17,
                            weight: FontWeight.w700, color: Colors.white)
                        .copyWith(letterSpacing: 3)),
              ],
            ),
            const SizedBox(height: 32),
            Text(
              'Operation theatre climate and service, in one app.',
              style: _plex(28, weight: FontWeight.w700, color: Colors.white),
            ),
            const SizedBox(height: 10),
            Text(
              'Live readings, service requests and AMC for every system.',
              style: _plex(15, color: const Color(0xFFC3CCE6)),
            ),
          ],
        ),
      );

  Widget _card() => Container(
        margin: const EdgeInsets.symmetric(horizontal: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: const [
            BoxShadow(
                color: Color(0x14000000),
                blurRadius: 24,
                offset: Offset(0, 8)),
          ],
        ),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Sign in', style: _plex(22, weight: FontWeight.w700)),
              const SizedBox(height: 16),
              Text('Email', style: _plex(13, weight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _emailCtrl,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                autocorrect: false,
                style: _plex(15),
                decoration: _decoration('name@hospital.com'),
                validator: (v) {
                  final email = v?.trim() ?? '';
                  if (email.isEmpty) return 'Enter your email';
                  if (!email.contains('@')) return 'Enter a valid email';
                  return null;
                },
              ),
              const SizedBox(height: 14),
              Text('Password', style: _plex(13, weight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _passwordCtrl,
                obscureText: _obscure,
                style: _plex(15),
                onFieldSubmitted: (_) => _signIn(),
                decoration: _decoration(
                  'Your password',
                  suffix: IconButton(
                    tooltip: _obscure ? 'Show password' : 'Hide password',
                    icon: Icon(
                      _obscure
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      color: _muted,
                    ),
                    onPressed: () => setState(() => _obscure = !_obscure),
                  ),
                ),
                validator: (v) =>
                    (v == null || v.isEmpty) ? 'Enter your password' : null,
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _loading ? null : _forgotPassword,
                  child: Text('Forgot password?',
                      style: _plex(14,
                          weight: FontWeight.w600, color: _brandNavy)),
                ),
              ),
              Row(
                children: [
                  Checkbox(
                    value: _agreed,
                    activeColor: _brandNavy,
                    onChanged: (v) => setState(() => _agreed = v ?? false),
                  ),
                  Expanded(
                    child: Wrap(
                      children: [
                        Text('I agree to the ', style: _plex(13)),
                        _link('Terms'),
                        Text(' and ', style: _plex(13)),
                        _link('Privacy Policy'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: _agreed && !_loading ? _signIn : null,
                style: FilledButton.styleFrom(
                  backgroundColor: _brandNavy,
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: _line,
                  minimumSize: const Size.fromHeight(52),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                child: _loading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            'Sign in',
                            style: _plex(16,
                                weight: FontWeight.w600,
                                color: _agreed ? Colors.white : _muted),
                          ),
                          const SizedBox(width: 8),
                          Icon(Icons.arrow_forward,
                              size: 18,
                              color: _agreed ? Colors.white : _muted),
                        ],
                      ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _ground,
      body: SingleChildScrollView(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: Column(
              children: [
                _header(),
                Transform.translate(
                  offset: const Offset(0, -40),
                  child: _card(),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                  child: Text(
                    "No account yet? Your hospital's WIESPL administrator "
                    'can add you.',
                    textAlign: TextAlign.center,
                    style: _plex(13, color: _muted),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ForgotPasswordDialog extends StatefulWidget {
  final AuthProvider auth;
  final String email;
  const _ForgotPasswordDialog({required this.auth, required this.email});

  @override
  State<_ForgotPasswordDialog> createState() => _ForgotPasswordDialogState();
}

class _ForgotPasswordDialogState extends State<_ForgotPasswordDialog> {
  late final _ctrl = TextEditingController(text: widget.email);
  String? _error;
  bool _sending = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_ctrl.text.contains('@')) {
      setState(() => _error = 'Enter a valid email');
      return;
    }
    setState(() {
      _sending = true;
      _error = null;
    });
    final error = await widget.auth.forgotPassword(_ctrl.text);
    if (!mounted) return;
    if (error == null) {
      Navigator.pop(context, true);
    } else {
      setState(() {
        _sending = false;
        _error = error;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Reset password'),
      content: TextField(
        controller: _ctrl,
        keyboardType: TextInputType.emailAddress,
        decoration: InputDecoration(labelText: 'Email', errorText: _error),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _sending ? null : _send,
          child: Text(_sending ? 'Sending...' : 'Send link'),
        ),
      ],
    );
  }
}