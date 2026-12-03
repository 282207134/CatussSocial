import 'package:catuss_social/src/catalog.dart';

import 'screen_checks.dart';

void main() => checkScreens(const [
  Screen.direct,
  Screen.callVideoConnected,
  Screen.callVideo,
  Screen.cameraRoll,
  Screen.directPopup,
  Screen.directEmpty,
  Screen.chat,
  Screen.detailsMenu,
  Screen.details,
]);
