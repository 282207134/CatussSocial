import 'package:catuss_social/src/catalog.dart';

import 'screen_checks.dart';

void main() => checkScreens(const [
  Screen.capturePost,
  Screen.captureStory,
  Screen.captureLive,
  Screen.live,
  Screen.newPost,
  Screen.newPostFilled,
  Screen.storyMenu,
  Screen.story,
  Screen.library,
  Screen.video,
  Screen.photo,
  Screen.emojis,
  Screen.photoFilters,
  Screen.photoAdjust,
]);
