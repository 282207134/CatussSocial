import 'package:catuss_social/src/catalog.dart';

import 'screen_checks.dart';

void main() => checkScreens(const [
  Screen.search,
  Screen.searchSuggestions,
  Screen.tags,
  Screen.top,
  Screen.places,
  Screen.accounts,
  Screen.nearby,
]);
