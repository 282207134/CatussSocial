enum Screen {
  onboardOne('0:1788', 'Onboard #1'),
  onboardTwo('0:1716', 'Onboard #2'),
  onboardThree('0:1565', 'Onboard #3'),
  login('0:1543', 'Log in #1'),
  verificationFilled('0:1525', 'Verification #2'),
  verification('0:1507', 'Verification #1'),
  forgotPassword('0:1496', 'Forgot password'),
  loginEmail('0:1474', 'Log in #3'),
  loginFilled('0:1453', 'Log in #2'),
  signup('0:1425', 'Sign up #1'),
  signupFilled('0:1396', 'Sign up #3'),
  signupEmail('0:1368', 'Sign up #2'),
  home('0:1328', 'Home'),
  profile('0:1308', 'Profile'),
  search('0:1292', 'Search'),
  explore('0:1268', 'Explore'),
  comments('0:1255', 'Comments'),
  searchSuggestions('0:1237', 'Search #2'),
  capturePost('0:1209', 'Create #1'),
  captureStory('0:1182', 'Create #2'),
  captureLive('0:1154', 'Create #3'),
  direct('0:1142', 'Direct #2'),
  notifications('0:1135', 'Notifications'),
  saved('0:1103', 'Save'),
  live('0:1068', 'Live'),
  newPost('0:1055', 'New post #1'),
  newPostFilled('0:1042', 'New post #2'),
  profileExpanded('0:1017', 'Profile #2'),
  storyMenu('0:1002', 'Story #2'),
  story('0:987', 'Story #1'),
  library('0:945', 'Library'),
  video('0:927', 'Video'),
  photo('0:908', 'Photo #1'),
  emojis('0:839', 'Emojs'),
  photoFilters('0:825', 'Photo #3'),
  photoAdjust('0:806', 'Photo #2'),
  callVideoConnected('0:788', 'Call video #2'),
  callVideo('0:770', 'Call video #1'),
  cameraRoll('0:741', 'Camera roll'),
  tags('0:720', 'Tags'),
  discover('0:705', 'Discover account'),
  archive('0:693', 'Archive'),
  top('0:677', 'Top'),
  places('0:657', 'Places'),
  accounts('0:641', 'Account'),
  nearby('0:624', 'Nearby'),
  directPopup('0:483', 'Pop up'),
  directEmpty('0:83', 'Direct #1'),
  chat('0:52', 'Chat'),
  detailsMenu('0:21', 'Details #2'),
  details('0:3', 'Details #1');

  const Screen(this.pixsoId, this.title);
  final String pixsoId;
  final String title;

  static Screen fromRoute(String route) => values.firstWhere(
    (screen) => route == '/${screen.name}',
    orElse: () => onboardOne,
  );

  int get tab => switch (this) {
    home => 0,
    direct || directEmpty || directPopup => 1,
    capturePost || captureStory || captureLive => 2,
    notifications => 3,
    profile || profileExpanded || archive || discover || saved => 4,
    _ => -1,
  };
}

class Person {
  const Person(this.name, this.avatar);
  final String name;
  final String avatar;
}

const jasmine = Person('Jasmine', 'jasmine');
const jennsy = Person('Jennsy', 'jennsy');
const emill = Person('Emill', 'emill');
const sofia = Person('Sofia', 'sofia');
const anita = Person('Anita', 'anita');
const lily = Person('Lily', 'lily');
const people = [emill, sofia, anita, lily];
const gallery = [
  'venice',
  'city',
  'street',
  'sunset',
  'coast',
  'architecture',
  'palms',
  'mountain',
  'travel',
  'portrait',
  'night',
  'landscape',
];
