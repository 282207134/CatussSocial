import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'auth.dart';
import 'catalog.dart';
import 'community.dart';
import 'media.dart';
import 'messages.dart';
import 'ui.dart';

class SocialState extends ChangeNotifier {
  String name = 'Jasmine';
  Person contact = anita;
  final liked = <String>{};
  final saved = <String>{};
  final followed = <String>{};
  final blocked = <String>{};
  final restricted = <String>{};
  final posts = <({String image, String caption})>[];
  final comments = <String>[];
  final messages = <String, List<String>>{};
  String previewImage = 'venice';
  String? draftImage;
  String filter = 'Normal';
  String sticker = '';
  String location = '';
  bool muteMessages = false;
  bool muteCalls = false;

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  void toggle(Set<String> set, String item) => update(() {
    if (!set.remove(item)) set.add(item);
  });

  void send(String text) =>
      update(() => messages.putIfAbsent(contact.name, () => []).add(text));
}

class SocialScope extends InheritedNotifier<SocialState> {
  const SocialScope({
    required SocialState state,
    required super.child,
    super.key,
  }) : super(notifier: state);

  static SocialState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SocialScope>()!.notifier!;
}

extension SocialNavigation on BuildContext {
  SocialState get social => SocialScope.of(this);

  void open(Screen screen) => Navigator.of(this).pushNamed('/${screen.name}');

  void enter(Screen screen) =>
      Navigator.of(this)
          .pushNamedAndRemoveUntil('/${screen.name}', (route) => false);

  void back([Screen fallback = Screen.home]) {
    final navigator = Navigator.of(this);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      enter(fallback);
    }
  }
}

class CatussApp extends StatefulWidget {
  const CatussApp({super.key, this.initialScreen});
  final Screen? initialScreen;

  @override
  State<CatussApp> createState() => _CatussAppState();
}

class _CatussAppState extends State<CatussApp> {
  final state = SocialState();

  @override
  void dispose() {
    state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SocialScope(
    state: state,
    child: MaterialApp(
      title: 'Catuss',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        fontFamily: 'Lato',
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: yellow, primary: orange),
        scaffoldBackgroundColor: Colors.white,
        textTheme: ThemeData.light().textTheme.apply(
          fontFamily: 'Lato',
          bodyColor: ink,
          displayColor: ink,
        ),
        splashFactory: InkRipple.splashFactory,
      ),
      builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark.copyWith(
          statusBarColor: Colors.transparent,
          systemNavigationBarColor: Colors.white,
          systemNavigationBarIconBrightness: Brightness.dark,
        ),
        child: child!,
      ),
      initialRoute: widget.initialScreen == null
          ? null
          : '/${widget.initialScreen!.name}',
      onGenerateInitialRoutes: (route) => [_route(RouteSettings(name: route))],
      onGenerateRoute: _route,
    ),
  );

  Route<void> _route(RouteSettings settings) {
    final screen = Screen.fromRoute(settings.name ?? '/');
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => KeyedSubtree(
        key: ValueKey(screen.name),
        child: switch (screen) {
          Screen.onboardOne ||
          Screen.onboardTwo ||
          Screen.onboardThree => Onboarding(screen),
          Screen.login ||
          Screen.loginEmail ||
          Screen.loginFilled ||
          Screen.signup ||
          Screen.signupEmail ||
          Screen.signupFilled ||
          Screen.verification ||
          Screen.verificationFilled ||
          Screen.forgotPassword => AuthPage(screen),
          Screen.home ||
          Screen.profile ||
          Screen.profileExpanded ||
          Screen.explore ||
          Screen.comments ||
          Screen.notifications ||
          Screen.saved ||
          Screen.archive ||
          Screen.discover => CommunityPage(screen),
          Screen.search ||
          Screen.searchSuggestions ||
          Screen.top ||
          Screen.accounts ||
          Screen.tags ||
          Screen.places ||
          Screen.nearby => SearchPage(screen),
          Screen.direct ||
          Screen.directEmpty ||
          Screen.directPopup ||
          Screen.chat ||
          Screen.details ||
          Screen.detailsMenu ||
          Screen.callVideo ||
          Screen.callVideoConnected ||
          Screen.cameraRoll => MessagesPage(screen),
          _ => MediaPage(screen),
        },
      ),
    );
  }
}
