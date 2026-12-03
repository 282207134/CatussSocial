import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'catalog.dart';
import 'ui.dart';

class Onboarding extends StatefulWidget {
  const Onboarding(this.screen, {super.key});
  final Screen screen;

  @override
  State<Onboarding> createState() => _OnboardingState();
}

class _OnboardingState extends State<Onboarding> {
  static const screens = [
    Screen.onboardOne,
    Screen.onboardTwo,
    Screen.onboardThree,
  ];
  static const art = ['onboard_one', 'onboard_two', 'onboard_three'];
  static const titles = [
    'Connect with friends',
    'Add photos and videos',
    'Message friends',
  ];
  static const descriptions = [
    "Connect with friends, share what you're doing or see what's new from others around the world.",
    'Add photos and videos to your news (disappear after 24 hours), then use cool creative tools to animate them.',
    'Start an interesting conversation about what you see on News Feed and News.',
  ];

  late int index = screens.indexOf(widget.screen);
  late final PageController controller = PageController(initialPage: index);

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ScreenScaffold(
    child: Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: controller,
            itemCount: screens.length,
            onPageChanged: (value) => setState(() => index = value),
            itemBuilder: (context, page) => LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  24,
                  constraints.maxHeight * .14,
                  24,
                  16,
                ),
                child: Column(
                  children: [
                    picture(
                      art[page],
                      width: 342,
                      height: 252,
                      fit: BoxFit.contain,
                    ),
                    const SizedBox(height: 60),
                    label(
                      titles[page],
                      size: 20,
                      weight: FontWeight.w800,
                      align: TextAlign.center,
                    ),
                    const SizedBox(height: 14),
                    label(
                      descriptions[page],
                      color: bodyInk,
                      align: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(
            3,
            (page) => InkWell(
              onTap: () => controller.animateToPage(
                page,
                duration: const Duration(milliseconds: 230),
                curve: Curves.easeOut,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 2,
                  vertical: 10,
                ),
                child: Container(
                  width: page == index ? 12 : 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: page == index ? yellow : line,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 17),
          child: index == 2
              ? GoldButton('Get started!', () => context.enter(Screen.login))
              : TextButton(
                  onPressed: () => context.enter(Screen.login),
                  child: const Text('Skip'),
                ),
        ),
      ],
    ),
  );
}

class AuthPage extends StatefulWidget {
  const AuthPage(this.screen, {super.key});
  final Screen screen;

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  static const demoEmail = 'jasmine6789@gmail.com';
  static const choices = ['G+', 'f', '●'];
  static const choicesColors = [Color(0xffd5483e), Color(0xff395691), ink];
  final form = <String, String>{};
  bool agreed = false;
  bool hide = true;

  Screen get screen => widget.screen;
  bool get signup =>
      {Screen.signup, Screen.signupEmail, Screen.signupFilled}.contains(screen);
  bool get forgot => screen == Screen.forgotPassword;
  bool get verification =>
      screen == Screen.verification || screen == Screen.verificationFilled;
  bool get validEmail =>
      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
          .hasMatch(form['Email']?.trim() ?? '');
  String get title => signup
      ? 'Sign up'
      : forgot
      ? 'Forgot password'
      : verification
      ? 'Verification'
      : 'Log in';

  @override
  void initState() {
    super.initState();
    if ({
      Screen.loginEmail,
      Screen.loginFilled,
      Screen.signupEmail,
      Screen.signupFilled,
    }.contains(screen)) {
      form['Email'] = demoEmail;
    }
    if (screen == Screen.loginEmail || screen == Screen.signupFilled) {
      form['Password'] = 'catuss2026';
    }
    if (screen == Screen.signupFilled) {
      form.addAll({
        'First name': 'Jasmine',
        'Last name': 'Jasmine',
        'Phone number': '1234 567 0789',
      });
      agreed = true;
    }
    if (screen == Screen.verificationFilled) form['Code'] = '7648';
  }

  void signIn() {
    FocusScope.of(context).unfocus();
    if (!validEmail || (form['Password']?.length ?? 0) < 6) {
      showNotice(
        context,
        'Enter an email and at least six password characters.',
      );
      return;
    }
    if (signup &&
        (!agreed ||
            (form['First name'] ?? '').trim().isEmpty ||
            (form['Last name'] ?? '').trim().isEmpty ||
            (form['Phone number'] ?? '').replaceAll(RegExp(r'\D'), '').length <
                7)) {
      showNotice(context, 'Complete your details and accept the terms.');
      return;
    }
    if (signup) {
      context.social.update(
        () => context.social.name = form['First name']!.trim(),
      );
    }
    context.enter(Screen.home);
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: Colors.white,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          const Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 250,
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topRight,
                  end: Alignment.bottomLeft,
                  colors: [Color(0xffffb217), Color(0xfff18f1c)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 500),
                child: Column(
                  children: [
                    PageBar(
                      title,
                      color: Colors.white,
                      back: () => context.back(
                        signup || forgot || verification
                            ? Screen.login
                            : Screen.onboardThree,
                      ),
                    ),
                    Expanded(
                      child: ListView(
                        keyboardDismissBehavior:
                            ScrollViewKeyboardDismissBehavior.onDrag,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 32),
                            child: Stack(
                              alignment: Alignment.topCenter,
                              children: [
                                Positioned.fill(
                                  top: 40,
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                  ),
                                ),
                                picture(
                                  signup ? 'signup' : 'login',
                                  width: 210,
                                  height: 184,
                                  fit: BoxFit.contain,
                                ),
                              ],
                            ),
                          ),
                          ColoredBox(
                            color: Colors.white,
                            child: Padding(
                              padding: EdgeInsets.fromLTRB(
                                signup ? 40 : 24,
                                16,
                                signup ? 40 : 24,
                                20,
                              ),
                              child: forgot || verification
                                  ? recovery()
                                  : credentials(),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget entry(String title, {TextInputType? type, bool password = false}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Input(
          initialValue: form[title],
          hint: title,
          keyboardType: type,
          obscure: password && hide,
          onChanged: (value) => setState(() => form[title] = value),
          suffix: password
              ? Glyph(
                  hide
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  hide ? 'Show password' : 'Hide password',
                  () => setState(() => hide = !hide),
                  color: muted,
                  size: 19,
                )
              : null,
        ),
      );

  Widget credentials() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      entry('Email', type: TextInputType.emailAddress),
      if (signup) ...[
        entry('First name'),
        entry('Last name'),
        entry('Phone number', type: TextInputType.phone),
      ],
      entry('Password', password: true),
      if (signup) ...[
        Row(
          children: [
            Checkbox(
              value: agreed,
              onChanged: (value) => setState(() => agreed = value ?? false),
            ),
            Expanded(
              child: Text.rich(
                TextSpan(
                  text: 'By creating an account you agree to our ',
                  children: const [
                    TextSpan(
                      text: 'Terms and Conditions',
                      style: TextStyle(color: orange),
                    ),
                  ],
                ),
                style: const TextStyle(color: muted, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
      ] else ...[
        Align(
          alignment: Alignment.centerRight,
          child: TextButton(
            onPressed: () => context.open(Screen.forgotPassword),
            child: const Text('Forgot password?'),
          ),
        ),
        const SizedBox(height: 25),
      ],
      GoldButton(title, validEmail ? signIn : null),
      const SizedBox(height: 22),
      Row(
        children: [
          const Expanded(child: Divider(color: line)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: label('Or', size: 13, color: pale),
          ),
          const Expanded(child: Divider(color: line)),
        ],
      ),
      const SizedBox(height: 20),
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(
          choices.length,
          (index) => Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: IconButton.filled(
              tooltip: ['Google', 'Facebook', 'Apple'][index],
              onPressed: () =>
                  showNotice(context, 'Use email to enter this local demo.'),
              style: IconButton.styleFrom(
                backgroundColor: choicesColors[index],
                foregroundColor: Colors.white,
              ),
              icon: index == 2
                  ? const Icon(Icons.apple)
                  : label(
                      choices[index],
                      size: 21,
                      color: Colors.white,
                      weight: FontWeight.w800,
                    ),
            ),
          ),
        ),
      ),
      SizedBox(height: signup ? 28 : 55),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          label(
            signup ? 'Already have an account?' : 'Don’t have an account?',
            size: 14,
            color: muted,
          ),
          TextButton(
            onPressed: () =>
                context.open(signup ? Screen.login : Screen.signup),
            child: Text(signup ? 'Log in' : 'Sign up'),
          ),
        ],
      ),
    ],
  );

  Widget recovery() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      label(
        forgot
            ? 'Please enter your email to receive the instructions to reset your password.'
            : 'Please enter the verification code to reset your password.',
        size: 14,
        color: bodyInk,
      ),
      const SizedBox(height: 15),
      if (forgot)
        Input(
          hint: 'Email',
          keyboardType: TextInputType.emailAddress,
          autofocus: true,
          onChanged: (value) => setState(() => form['Email'] = value),
        )
      else
        Input(
          hint: '•     •     •     •',
          initialValue: form['Code'],
          autofocus: true,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(4),
          ],
          onChanged: (value) => setState(() => form['Code'] = value),
        ),
      const SizedBox(height: 24),
      GoldButton(
        forgot ? 'Send' : 'Verify',
        forgot
            ? (validEmail ? () => context.open(Screen.verification) : null)
            : (form['Code']?.length == 4
                  ? () => context.enter(Screen.login)
                  : null),
      ),
      if (verification)
        TextButton(
          onPressed: () => showNotice(context, 'Demo code: 7648'),
          child: const Text('Request a new verification code'),
        ),
    ],
  );
}
