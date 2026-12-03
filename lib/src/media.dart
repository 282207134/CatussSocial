import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'catalog.dart';
import 'community.dart';
import 'ui.dart';

class MediaPage extends StatelessWidget {
  const MediaPage(this.screen, {super.key});
  final Screen screen;

  @override
  Widget build(BuildContext context) => switch (screen) {
    Screen.newPost ||
    Screen.newPostFilled => _PostEditor(filled: screen == Screen.newPostFilled),
    Screen.emojis => const _EmojiPicker(),
    Screen.capturePost ||
    Screen.captureStory ||
    Screen.captureLive => _Capture(screen),
    Screen.story ||
    Screen.storyMenu => _Story(alternate: screen == Screen.storyMenu),
    Screen.live => const _Live(),
    _ => _Editor(screen),
  };
}

class _DarkMedia extends StatelessWidget {
  const _DarkMedia({
    required this.image,
    required this.child,
    this.gradient = true,
    this.tint,
  });
  final String image;
  final Widget child;
  final bool gradient;
  final Color? tint;

  @override
  Widget build(BuildContext context) => AnnotatedRegion<SystemUiOverlayStyle>(
    value: SystemUiOverlayStyle.light.copyWith(
      statusBarColor: Colors.transparent,
      systemNavigationBarColor: ink,
    ),
    child: Scaffold(
      backgroundColor: ink,
      resizeToAvoidBottomInset: false,
      body: Stack(
        fit: StackFit.expand,
        children: [
          picture(image),
          if (tint != null) ColoredBox(color: tint!),
          if (gradient)
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0, .25, .59, 1],
                  colors: [
                    Colors.black54,
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black54,
                  ],
                ),
              ),
            ),
          SafeArea(child: child),
        ],
      ),
    ),
  );
}

Widget _mediaIcon(
  IconData icon,
  String tooltip,
  VoidCallback tap, {
  Color color = Colors.white,
}) => Glyph(icon, tooltip, tap, color: color, size: 21);

Widget _bubbleIcon(
  IconData icon,
  String tooltip,
  VoidCallback tap, {
  bool highlighted = false,
}) => DecoratedBox(
  decoration: BoxDecoration(
    shape: BoxShape.circle,
    color: highlighted ? orange : Colors.white24,
  ),
  child: _mediaIcon(icon, tooltip, tap),
);

class _Capture extends StatefulWidget {
  const _Capture(this.screen);
  final Screen screen;

  @override
  State<_Capture> createState() => _CaptureState();
}

class _CaptureState extends State<_Capture> {
  static const modes = [
    Screen.capturePost,
    Screen.captureStory,
    Screen.captureLive,
  ];
  static const tools = <(String, IconData)>[
    ('Create', Icons.text_fields),
    ('Boomerang', Icons.all_inclusive),
    ('Layout', Icons.grid_view_outlined),
    ('Multi Capture', Icons.layers_outlined),
    ('Hands-Free', Icons.radio_button_checked),
  ];
  int activeTool = -1;
  bool flash = false, flipped = false;

  @override
  Widget build(BuildContext context) {
    final index = modes.indexOf(widget.screen);
    return _DarkMedia(
      image: flipped ? 'call_one' : 'camera',
      gradient: false,
      child: LayoutBuilder(
        builder: (context, viewport) => Stack(
          children: [
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _mediaIcon(
                    Icons.settings_outlined,
                    'Capture settings',
                    () => _showTools(context),
                  ),
                  _mediaIcon(
                    flash ? Icons.flash_on : Icons.flash_off,
                    'Flash preview',
                    () => setState(() => flash = !flash),
                  ),
                  _mediaIcon(
                    Icons.chevron_right,
                    'Close camera',
                    () => context.back(),
                  ),
                ],
              ),
            ),
            Positioned(
              right: 24,
              top: viewport.maxHeight * .33,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(
                  tools.length,
                  (i) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        label(tools[i].$1, size: 13, color: Colors.white),
                        const SizedBox(width: 8),
                        _bubbleIcon(
                          tools[i].$2,
                          tools[i].$1,
                          () => setState(() => activeTool = i),
                          highlighted: activeTool == i,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              bottom: 84,
              left: 0,
              right: 0,
              child: Center(
                child: Semantics(
                  button: true,
                  label: index == 2 ? 'Start live preview' : 'Capture',
                  child: GestureDetector(
                    onTap: () {
                      final social = context.social;
                      social.update(() {
                        social.draftImage = 'photo';
                        social.filter = 'Normal';
                        social.sticker = '';
                      });
                      context.open(
                        index == 2
                            ? Screen.live
                            : index == 1
                            ? Screen.photoFilters
                            : Screen.photoAdjust,
                      );
                    },
                    child: Container(
                      width: 78,
                      height: 78,
                      padding: const EdgeInsets.all(5),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                      child: const DecoratedBox(
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 24,
              right: 24,
              bottom: 21,
              child: Row(
                children: [
                  photoTile(
                    'venice',
                    width: 44,
                    height: 44,
                    radius: 10,
                    onTap: () => context.open(Screen.library),
                  ),
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                        modes.length,
                        (i) => TextButton(
                          onPressed: i == index
                              ? null
                              : () => Navigator.of(context)
                                    .pushReplacementNamed('/${modes[i].name}'),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                            disabledForegroundColor: yellow,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            minimumSize: const Size(48, 42),
                          ),
                          child: Text(['Post', 'Story', 'Live'][i]),
                        ),
                      ),
                    ),
                  ),
                  _mediaIcon(
                    Icons.cameraswitch_outlined,
                    'Switch camera preview',
                    () => setState(() => flipped = !flipped),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showTools(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < tools.length; i++)
            ListTile(
              leading: Icon(tools[i].$2),
              title: Text(tools[i].$1),
              onTap: () {
                setState(() => activeTool = i);
                Navigator.pop(sheet);
              },
            ),
        ],
      ),
    ),
  );
}

class _Story extends StatelessWidget {
  const _Story({required this.alternate});
  final bool alternate;

  @override
  Widget build(BuildContext context) => _DarkMedia(
    image: alternate ? 'story_two' : 'story_one',
    child: GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => alternate
          ? context.back(Screen.profile)
          : context.open(Screen.storyMenu),
      child: Stack(
        children: [
          Positioned(
            top: 16,
            left: 24,
            right: 24,
            child: Column(
              children: [
                Row(
                  children: List.generate(
                    3,
                    (i) => Expanded(
                      child: Padding(
                        padding: EdgeInsets.only(right: i == 2 ? 0 : 10),
                        child: LinearProgressIndicator(
                          value: i < (alternate ? 2 : 1) ? 1 : .22,
                          minHeight: 3,
                          color: Colors.white,
                          backgroundColor: Colors.white30,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    avatar(jasmine, size: 36, radius: 28),
                    const SizedBox(width: 8),
                    Expanded(
                      child: label(
                        'Neeshaan El Pasha',
                        size: 14,
                        weight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                    _mediaIcon(
                      Icons.close,
                      'Close story',
                      () => context.back(Screen.profile),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Align(
            alignment: alternate
                ? const Alignment(0, .26)
                : const Alignment(0, -.60),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 40),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (!alternate)
                    const Icon(
                      Icons.diamond_outlined,
                      color: Colors.white,
                      size: 24,
                    ),
                  Text(
                    alternate
                        ? 'Traveling with us is engaging'
                        : 'Neeshaan El Pasha',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 33,
                      fontStyle: FontStyle.italic,
                      color: Colors.white,
                      fontFamily: 'serif',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _Editor extends StatefulWidget {
  const _Editor(this.screen);
  final Screen screen;

  @override
  State<_Editor> createState() => _EditorState();
}

class _EditorState extends State<_Editor> {
  static const filters = <(String, Color)>[
    ('Option 1', Colors.transparent),
    ('Option 2', Color(0x445053f0)),
    ('Option 3', Color(0x440be2d4)),
    ('Option 4', Color(0x44f02670)),
  ];
  bool playing = false;
  bool mirrored = false;

  Screen get screen => widget.screen;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final library = screen == Screen.library;
    final video = screen == Screen.video;
    final adjust = screen == Screen.photoAdjust;
    final effects = screen == Screen.photoFilters;
    final image = video ? 'video' : social.draftImage ?? 'photo';
    return _DarkMedia(
      image: image,
      tint: filters
          .firstWhere(
            (option) => option.$1 == social.filter,
            orElse: () => filters.first,
          )
          .$2,
      child: LayoutBuilder(
        builder: (context, viewport) => Stack(
          children: [
            if (mirrored)
              Positioned.fill(
                child: Transform.flip(flipX: true, child: picture(image)),
              ),
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: adjust
                  ? PageBar(
                      'Details',
                      color: Colors.white,
                      trailing: TextButton(
                        onPressed: () => _continue(context, image),
                        child: const Text('Next'),
                      ),
                    )
                  : video
                  ? PageBar('Video', color: Colors.white)
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        _mediaIcon(
                          Icons.close,
                          'Close editor',
                          () => context.back(Screen.capturePost),
                        ),
                      ],
                    ),
            ),
            if (!effects && !video && image == 'photo')
              Align(
                alignment: const Alignment(0, -.54),
                child: Text(
                  'Neeshaan El Pasha',
                  style: const TextStyle(
                    fontSize: 31,
                    color: Colors.white,
                    fontStyle: FontStyle.italic,
                    fontFamily: 'serif',
                  ),
                ),
              ),
            if (social.sticker.isNotEmpty)
              Align(
                alignment: const Alignment(-.5, -.09),
                child: label(social.sticker, size: 68),
              ),
            if (video)
              Center(
                child: _bubbleIcon(
                  playing ? Icons.pause : Icons.play_arrow,
                  playing ? 'Pause clip preview' : 'Play clip preview',
                  () => setState(() => playing = !playing),
                ),
              ),
            Positioned(
              right: 24,
              bottom: library
                  ? viewport.maxHeight * .48
                  : adjust
                  ? 220
                  : 150,
              child: Column(
                children: [
                  _bubbleIcon(
                    Icons.emoji_emotions_outlined,
                    'Stickers',
                    () => context.open(Screen.emojis),
                  ),
                  const SizedBox(height: 12),
                  _bubbleIcon(
                    Icons.auto_awesome_outlined,
                    'Filters',
                    () => context.open(Screen.photoAdjust),
                  ),
                  const SizedBox(height: 12),
                  _bubbleIcon(
                    Icons.flip,
                    'Flip preview',
                    () => setState(() => mirrored = !mirrored),
                  ),
                ],
              ),
            ),
            if (library)
              Align(
                alignment: Alignment.bottomCenter,
                child: _library(context, viewport, social),
              )
            else if (adjust)
              Align(alignment: Alignment.bottomCenter, child: _filters(social))
            else if (effects)
              Positioned(
                left: 24,
                right: 24,
                bottom: 22,
                child: Row(
                  children: [
                    _bubbleIcon(Icons.download_outlined, 'Save photo', () {
                      social.update(() => social.saved.add(image));
                      showNotice(context, 'Photo saved in this demo.');
                    }),
                    const SizedBox(width: 10),
                    _bubbleIcon(
                      Icons.flip,
                      'Flip preview',
                      () => setState(() => mirrored = !mirrored),
                    ),
                    const Spacer(),
                    _bubbleIcon(
                      Icons.send_outlined,
                      'Next',
                      () => _continue(context, image),
                      highlighted: true,
                    ),
                  ],
                ),
              )
            else
              Positioned(
                left: 24,
                right: 24,
                bottom: 22,
                child: _modeBar(context, video ? 2 : 1),
              ),
          ],
        ),
      ),
    );
  }

  void _continue(BuildContext context, String image) {
    context.social.update(() => context.social.draftImage = image);
    context.open(Screen.newPost);
  }

  Widget _library(
    BuildContext context,
    BoxConstraints viewport,
    SocialState social,
  ) => Container(
    constraints: BoxConstraints(
      maxHeight: viewport.maxHeight * .46,
      maxWidth: 540,
    ),
    padding: const EdgeInsets.fromLTRB(24, 10, 24, 10),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    child: Column(
      children: [
        Container(
          width: 64,
          height: 4,
          decoration: BoxDecoration(
            color: pale,
            borderRadius: BorderRadius.circular(10),
          ),
        ),
        const SizedBox(height: 14),
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              mainAxisSpacing: 8,
              crossAxisSpacing: 8,
            ),
            itemCount: gallery.length,
            itemBuilder: (_, i) => photoTile(
              gallery[i],
              onTap: () {
                social.update(() => social.draftImage = gallery[i]);
                context.open(Screen.photoAdjust);
              },
            ),
          ),
        ),
        const SizedBox(height: 6),
        _modeBar(context, 0),
      ],
    ),
  );

  Widget _modeBar(BuildContext context, int selected) {
    const modes = [Screen.library, Screen.photo, Screen.video];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
        color: selected == 0 ? field : Colors.white24,
      ),
      child: Row(
        children: List.generate(
          modes.length,
          (i) => Expanded(
            child: TextButton(
              onPressed: i == selected
                  ? null
                  : () =>
                        Navigator.of(context)
                            .pushReplacementNamed('/${modes[i].name}'),
              style: TextButton.styleFrom(
                foregroundColor: selected == 0 ? muted : Colors.white70,
                disabledForegroundColor: selected == 0 ? orange : yellow,
              ),
              child: Text(['Library', 'Photo', 'Video'][i]),
            ),
          ),
        ),
      ),
    );
  }

  Widget _filters(SocialState social) => Container(
    height: 140,
    padding: const EdgeInsets.fromLTRB(24, 11, 0, 8),
    decoration: const BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      itemCount: filters.length,
      separatorBuilder: (_, _) => const SizedBox(width: 12),
      itemBuilder: (_, i) => InkWell(
        onTap: () => social.update(() => social.filter = filters[i].$1),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(
                children: [
                  picture(social.draftImage ?? 'photo', width: 96, height: 94),
                  Positioned.fill(child: ColoredBox(color: filters[i].$2)),
                ],
              ),
            ),
            const SizedBox(height: 4),
            label(
              filters[i].$1,
              size: 13,
              color: social.filter == filters[i].$1 ? orange : ink,
            ),
          ],
        ),
      ),
    ),
  );
}

class _PostEditor extends StatefulWidget {
  const _PostEditor({required this.filled});
  final bool filled;

  @override
  State<_PostEditor> createState() => _PostEditorState();
}

class _PostEditorState extends State<_PostEditor> {
  late String caption = widget.filled
      ? 'I am a UI/UX designer for Website & Mobile with pixel…'
      : '';
  final tagged = <Person>{};
  bool facebook = true, twitter = false;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final image = social.draftImage ?? 'portrait';
    return ScreenScaffold(
      child: Column(
        children: [
          PageBar(
            'New post',
            trailing: Glyph(
              Icons.send_outlined,
              'Publish',
              () {
                social.update(() {
                  social.posts.add((image: image, caption: caption.trim()));
                  social.draftImage = null;
                  social.location = '';
                  social.sticker = '';
                });
                context.enter(Screen.home);
              },
              color: orange,
              size: 21,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 24, 24, 24),
              children: [
                CardPanel(
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      photoTile(
                        image,
                        width: 64,
                        height: 64,
                        onTap: () => context.open(Screen.photoAdjust),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: TextFormField(
                          initialValue: caption,
                          maxLines: 3,
                          onChanged: (value) => caption = value,
                          decoration: const InputDecoration.collapsed(
                            hintText: 'Write a caption…',
                          ),
                          style: const TextStyle(color: bodyInk, fontSize: 15),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                CardPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.person_add_alt, size: 20),
                        title: label(
                          tagged.isEmpty
                              ? 'Tag people'
                              : tagged.map((person) => person.name).join(', '),
                          size: 15,
                        ),
                        trailing: const Icon(Icons.chevron_right, color: pale),
                        onTap: () => _tag(context),
                      ),
                      const Divider(height: 1, color: line),
                      ListTile(
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(
                          Icons.location_on_outlined,
                          size: 20,
                        ),
                        title: label(
                          social.location.isEmpty
                              ? 'Add location'
                              : social.location,
                          size: 15,
                        ),
                        trailing: const Icon(Icons.chevron_right, color: pale),
                        onTap: () => context.open(Screen.nearby),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                CardPanel(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Column(
                    children: [
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.facebook,
                          color: Color(0xff395691),
                        ),
                        title: label('Facebook', size: 15),
                        activeThumbColor: yellow,
                        value: facebook,
                        onChanged: (value) => setState(() => facebook = value),
                      ),
                      SwitchListTile(
                        contentPadding: EdgeInsets.zero,
                        secondary: const Icon(
                          Icons.alternate_email,
                          color: Colors.lightBlue,
                        ),
                        title: label('Twitter', size: 15),
                        activeThumbColor: yellow,
                        value: twitter,
                        onChanged: (value) => setState(() => twitter = value),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _tag(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => StatefulBuilder(
      builder: (context, setSheetState) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final person in people)
              CheckboxListTile(
                secondary: avatar(person),
                title: Text(person.name),
                value: tagged.contains(person),
                onChanged: (value) {
                  setState(() {
                    if (!tagged.remove(person)) tagged.add(person);
                  });
                  setSheetState(() {});
                },
              ),
          ],
        ),
      ),
    ),
  );
}

class _EmojiPicker extends StatefulWidget {
  const _EmojiPicker();

  @override
  State<_EmojiPicker> createState() => _EmojiPickerState();
}

class _EmojiPickerState extends State<_EmojiPicker> {
  static const faces = [
    '🤩',
    '😇',
    '😛',
    '😄',
    '😟',
    '😉',
    '🥺',
    '😯',
    '😫',
    '🙂',
    '😣',
    '😁',
    '😍',
    '😕',
    '😲',
    '😭',
    '😤',
    '😊',
    '😎',
    '😂',
    '😆',
    '😶',
    '😳',
    '😔',
    '😘',
    '🤫',
    '😚',
    '🙃',
    '😮',
    '🤗',
    '😵',
    '😜',
    '😵‍💫',
    '😅',
    '😌',
    '😬',
    '🤓',
    '🤔',
    '🙄',
    '😝',
    '😃',
    '😐',
    '😏',
    '😴',
    '😑',
    '🤭',
    '🥳',
    '😋',
    '😠',
    '🤯',
    '🧐',
    '💛',
    '❤️',
    '😱',
    '😨',
    '😰',
    '😞',
    '😓',
    '😢',
    '🤪',
  ];
  String query = '';
  static const named = {
    'smile': '😄',
    'heart': '❤️',
    'love': '😍',
    'laugh': '😂',
    'sad': '😢',
  };

  @override
  Widget build(BuildContext context) {
    final q = query.toLowerCase().trim();
    final found = q.isEmpty
        ? faces
        : named.entries
              .where((item) => item.key.contains(q))
              .map((item) => item.value)
              .toList();
    return ScreenScaffold(
      child: Column(
        children: [
          PageBar(
            '',
            back: () => context.back(Screen.photoFilters),
            trailing: Glyph(
              Icons.close,
              'Close stickers',
              () => context.back(Screen.photoFilters),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 10),
            child: SearchInput(
              onChanged: (value) => setState(() => query = value),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Row(
              children: [
                ActionChip(
                  label: const Text('☺'),
                  onPressed: () => setState(() => query = ''),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  label: const Text('#HASHTAG'),
                  onPressed: () => _pick(context, '#HASHTAG'),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: ActionChip(
                    avatar: const Icon(Icons.location_on_outlined, size: 18),
                    label: const Text('LOCATION'),
                    onPressed: () => _pick(context, '📍'),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.fromLTRB(24, 9, 24, 18),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
              ),
              itemCount: found.length,
              itemBuilder: (_, i) => InkWell(
                onTap: () => _pick(context, found[i]),
                child: Center(child: label(found[i], size: 30)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _pick(BuildContext context, String value) {
    context.social.update(() => context.social.sticker = value);
    context.back(Screen.photoFilters);
  }
}

class _Live extends StatefulWidget {
  const _Live();

  @override
  State<_Live> createState() => _LiveState();
}

class _LiveState extends State<_Live> {
  final session = <String>[
    'It’s amazing!',
    'It’s so nice. Love it!',
    'It’s amazing!',
    'It’s so nice. Love it!',
  ];
  bool heart = false;

  @override
  Widget build(BuildContext context) => _DarkMedia(
    image: 'live',
    child: Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 12, 0),
          child: Row(
            children: [
              avatar(emill, size: 40, radius: 25),
              const SizedBox(width: 8),
              Expanded(
                child: label(
                  'Emill',
                  color: Colors.white,
                  weight: FontWeight.w800,
                ),
              ),
              _mediaIcon(
                Icons.close,
                'End live preview',
                () => context.back(Screen.captureLive),
              ),
            ],
          ),
        ),
        const Spacer(),
        Flexible(
          flex: 2,
          child: ListView.builder(
            reverse: true,
            shrinkWrap: true,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: session.length,
            itemBuilder: (_, index) {
              final message = session[session.length - 1 - index];
              final person = session.length - 1 - index < 4 ? emill : jasmine;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  children: [
                    avatar(person, size: 40, radius: 25),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black38,
                        borderRadius: BorderRadius.circular(15),
                      ),
                      constraints: const BoxConstraints(maxWidth: 220),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          label(
                            person.name,
                            size: 13,
                            weight: FontWeight.w800,
                            color: Colors.white,
                          ),
                          label(
                            message,
                            size: 14,
                            color: Colors.white,
                            maxLines: 2,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 15),
          child: Row(
            children: [
              Expanded(
                child: ComposeField(
                  onSend: (text) => setState(() => session.add(text)),
                ),
              ),
              const SizedBox(width: 8),
              _bubbleIcon(
                heart ? Icons.favorite : Icons.favorite_border,
                'React',
                () => setState(() => heart = !heart),
                highlighted: heart,
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
