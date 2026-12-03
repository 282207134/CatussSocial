import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'catalog.dart';
import 'community.dart';
import 'ui.dart';

class MessagesPage extends StatelessWidget {
  const MessagesPage(this.screen, {super.key});
  final Screen screen;

  @override
  Widget build(BuildContext context) => switch (screen) {
    Screen.chat => const _Chat(),
    Screen.details ||
    Screen.detailsMenu => _Details(menu: screen == Screen.detailsMenu),
    Screen.callVideo || Screen.callVideoConnected => _Call(
      catalog: screen == Screen.callVideoConnected,
    ),
    Screen.cameraRoll => const _CameraRoll(),
    _ => _Direct(screen),
  };
}

class _Direct extends StatefulWidget {
  const _Direct(this.screen);
  final Screen screen;

  @override
  State<_Direct> createState() => _DirectState();
}

class _DirectState extends State<_Direct> {
  String query = '';

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final empty = widget.screen != Screen.direct;
    final popup = widget.screen == Screen.directPopup;
    final results = people
        .where(
          (person) =>
              !social.blocked.contains(person.name) &&
              person.name.toLowerCase().contains(query.trim().toLowerCase()),
        )
        .toList();
    return ScreenScaffold(
      child: Stack(
        children: [
          Column(
            children: [
              PageBar(
                'Direct',
                trailing: Glyph(
                  empty ? Icons.add : Icons.edit_outlined,
                  'New message',
                  () => context.open(
                    empty ? Screen.directPopup : Screen.directEmpty,
                  ),
                  size: 21,
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 12, 24, 6),
                child: SearchInput(
                  onChanged: (value) => setState(() => query = value),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
                  children: empty && query.isEmpty
                      ? [
                          const SizedBox(height: 38),
                          picture('direct', height: 190, fit: BoxFit.contain),
                          const SizedBox(height: 18),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 15),
                            child: label(
                              'Send private photos, videos and messages to a friends or group',
                              align: TextAlign.center,
                              color: bodyInk,
                            ),
                          ),
                          const SizedBox(height: 34),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: GoldButton(
                              'Send messages',
                              () => context.open(Screen.directPopup),
                            ),
                          ),
                        ]
                      : [
                          label('Messages', size: 20, weight: FontWeight.w800),
                          const SizedBox(height: 13),
                          if (results.isEmpty)
                            label('No matching conversations', color: muted),
                          for (final person in results.take(3))
                            _messageRow(context, person, social),
                          if (results.length > 3) ...[
                            const SizedBox(height: 6),
                            label(
                              'Suggestions',
                              size: 19,
                              weight: FontWeight.w800,
                            ),
                            const SizedBox(height: 12),
                            for (final person in results.skip(3))
                              _messageRow(context, person, social),
                          ],
                        ],
                ),
              ),
            ],
          ),
          if (popup) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => context.back(Screen.directEmpty),
                child: const ColoredBox(color: Color(0xb51a1b21)),
              ),
            ),
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: CardPanel(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: Alignment.centerRight,
                        child: Glyph(
                          Icons.close,
                          'Close',
                          () => context.back(Screen.directEmpty),
                          size: 20,
                        ),
                      ),
                      picture('discover', height: 165, fit: BoxFit.contain),
                      const SizedBox(height: 13),
                      label(
                        'Send disappearing photos and videos',
                        size: 20,
                        weight: FontWeight.w800,
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: 9),
                      label(
                        'Photos and videos disappear after they are watched',
                        color: muted,
                        align: TextAlign.center,
                      ),
                      const SizedBox(height: 20),
                      GoldButton('Try it!', () => context.open(Screen.direct)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _messageRow(BuildContext context, Person person, SocialState social) {
    final message = social.messages[person.name]?.lastOrNull ?? invitation;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: PersonRow(
        person,
        subtitle: message.startsWith('photo:') ? 'Photo' : message,
        trailing: const Icon(
          Icons.chat_bubble_rounded,
          size: 20,
          color: yellow,
        ),
        onTap: () => openChat(context, person),
      ),
    );
  }
}

class _Chat extends StatelessWidget {
  const _Chat();

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final contact = social.contact;
    final blocked = social.blocked.contains(contact.name);
    return ScreenScaffold(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
            child: Row(
              children: [
                Glyph(
                  Icons.chevron_left,
                  'Back',
                  () => context.back(Screen.direct),
                ),
                avatar(contact),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      label(contact.name, weight: FontWeight.w900),
                      label('Online', size: 13, color: pale),
                    ],
                  ),
                ),
                Glyph(
                  Icons.videocam_outlined,
                  'Video call',
                  () => context.open(Screen.callVideo),
                  size: 21,
                ),
                Glyph(
                  Icons.info_outline,
                  'Details',
                  () => context.open(Screen.details),
                  size: 21,
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: line),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 8),
              children: [
                _bubble(
                  contact,
                  'Hey, can we plan our own trip to keep memories, honey?',
                  false,
                  '26 min ago',
                ),
                _bubble(
                  jasmine,
                  "Oh that's a good plan, dear. That's what I want to tell you too.",
                  true,
                  '27 min ago',
                ),
                for (final message
                    in social.messages[contact.name] ?? <String>[])
                  _bubble(jasmine, message, true, 'Now'),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 6, 24, 12),
            child: blocked
                ? label('This conversation is blocked', color: muted)
                : ComposeField(
                    autofocus: true,
                    onSend: social.send,
                    prefix: Glyph(
                      Icons.photo_camera_outlined,
                      'Camera roll',
                      () => context.open(Screen.cameraRoll),
                      size: 18,
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _bubble(Person person, String text, bool mine, String time) {
    final colors = mine ? (yellow, Colors.white) : (field, bodyInk);
    final content = text.startsWith('photo:')
        ? photoTile(text.substring(6), width: 126, height: 112)
        : label(text, size: 14, color: colors.$2);
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        textDirection: mine ? TextDirection.rtl : TextDirection.ltr,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          avatar(person, size: 24, radius: 14),
          const SizedBox(width: 9),
          Flexible(
            child: Column(
              crossAxisAlignment: mine
                  ? CrossAxisAlignment.start
                  : CrossAxisAlignment.end,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.$1,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: content,
                ),
                const SizedBox(height: 4),
                label(time, size: 11, color: pale),
              ],
            ),
          ),
          const SizedBox(width: 42),
        ],
      ),
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.menu});
  final bool menu;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    return ScreenScaffold(
      child: Stack(
        children: [
          Column(
            children: [
              PageBar(
                'Details',
                trailing: Glyph(
                  Icons.more_horiz,
                  'Conversation options',
                  () => context.open(Screen.detailsMenu),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(24, 13, 24, 24),
                  children: [
                    _setting(
                      Icons.chat_bubble_outline,
                      'Mute messages',
                      social.muteMessages,
                      (value) =>
                          social.update(() => social.muteMessages = value),
                    ),
                    const SizedBox(height: 16),
                    _setting(
                      Icons.videocam_outlined,
                      'Mute video chat',
                      social.muteCalls,
                      (value) => social.update(() => social.muteCalls = value),
                    ),
                    const SizedBox(height: 24),
                    label('Member', size: 18, weight: FontWeight.w900),
                    const SizedBox(height: 12),
                    FollowRow(social.contact),
                  ],
                ),
              ),
            ],
          ),
          if (menu) ...[
            Positioned.fill(
              child: GestureDetector(
                onTap: () => context.back(Screen.details),
                child: const ColoredBox(color: Color(0xe1111111)),
              ),
            ),
            Positioned(
              right: 24,
              top: 62,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Glyph(
                    Icons.cancel,
                    'Close',
                    () => context.back(Screen.details),
                    color: Colors.white,
                    size: 20,
                  ),
                  CardPanel(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final item in [
                          (
                            Icons.person_remove_outlined,
                            social.restricted.contains(social.contact.name)
                                ? 'Unrestrict'
                                : 'Restrict',
                            bodyInk,
                          ),
                          (Icons.flag_outlined, 'Report', bodyInk),
                          (
                            Icons.block,
                            social.blocked.contains(social.contact.name)
                                ? 'Unblock'
                                : 'Block',
                            red,
                          ),
                        ])
                          TextButton.icon(
                            onPressed: () {
                              if (item.$2 == 'Report') {
                                showNotice(
                                  context,
                                  'Report recorded for this preview.',
                                );
                              } else {
                                social.toggle(
                                  item.$1 == Icons.block
                                      ? social.blocked
                                      : social.restricted,
                                  social.contact.name,
                                );
                              }
                              context.back(Screen.details);
                            },
                            icon: Icon(item.$1, size: 17, color: item.$3),
                            label: label(item.$2, size: 14, color: item.$3),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _setting(
    IconData icon,
    String title,
    bool value,
    ValueChanged<bool> change,
  ) => CardPanel(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    child: SwitchListTile(
      contentPadding: EdgeInsets.zero,
      secondary: Icon(icon, size: 24),
      title: label(title),
      activeThumbColor: yellow,
      value: value,
      onChanged: change,
    ),
  );
}

class _CameraRoll extends StatelessWidget {
  const _CameraRoll();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xff181818),
    body: SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) => Align(
          alignment: Alignment.bottomCenter,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: constraints.maxHeight * .57,
              maxWidth: 540,
            ),
            child: Material(
              color: Colors.white,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Column(
                children: [
                  PageBar('Camera roll', back: () => context.back(Screen.chat)),
                  Expanded(
                    child: GridView.builder(
                      padding: const EdgeInsets.fromLTRB(24, 3, 24, 16),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 4,
                            mainAxisSpacing: 8,
                            crossAxisSpacing: 8,
                          ),
                      itemCount: gallery.length,
                      itemBuilder: (_, index) => photoTile(
                        gallery[index],
                        onTap: () {
                          context.social.send('photo:${gallery[index]}');
                          context.back(Screen.chat);
                        },
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Call extends StatefulWidget {
  const _Call({required this.catalog});
  final bool catalog;

  @override
  State<_Call> createState() => _CallState();
}

class _CallState extends State<_Call> {
  bool mutedMic = false;
  bool cameraOff = false;
  String? backdrop;

  @override
  Widget build(BuildContext context) {
    final contact = context.social.contact;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: ink,
        resizeToAvoidBottomInset: false,
        body: Stack(
          fit: StackFit.expand,
          children: [
            if (!cameraOff) picture(backdrop ?? 'call_one'),
            SafeArea(
              child: Stack(
                children: [
                  if (widget.catalog)
                    Positioned(
                      top: 12,
                      right: 16,
                      child: Glyph(
                        Icons.close,
                        'Close',
                        () => context.back(Screen.callVideo),
                        color: Colors.white,
                      ),
                    )
                  else ...[
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 12,
                      child: Row(
                        children: [
                          Glyph(
                            Icons.chevron_left,
                            'Back',
                            () => context.back(Screen.chat),
                            color: Colors.white,
                          ),
                          avatar(contact),
                          const SizedBox(width: 8),
                          Expanded(
                            child: label(
                              contact.name,
                              weight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          Glyph(
                            Icons.videocam_off_outlined,
                            'Toggle camera preview',
                            () => setState(() => cameraOff = !cameraOff),
                            color: Colors.white,
                          ),
                          Glyph(
                            Icons.info_outline,
                            'Details',
                            () => context.open(Screen.details),
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                    Positioned(
                      top: 76,
                      right: 24,
                      child: photoTile('camera', height: 160, width: 120),
                    ),
                  ],
                  if (widget.catalog)
                    Positioned(
                      right: 20,
                      bottom: 170,
                      child: Column(
                        children: [
                          _callButton(
                            Icons.auto_awesome,
                            'Effects',
                            () => setState(() => backdrop = null),
                          ),
                          _callButton(
                            Icons.mic_none,
                            'Mute microphone preview',
                            () => setState(() => mutedMic = !mutedMic),
                          ),
                          _callButton(
                            Icons.cameraswitch_outlined,
                            'Switch preview',
                            () => setState(() => cameraOff = !cameraOff),
                          ),
                        ],
                      ),
                    ),
                  Positioned(
                    left: 24,
                    right: 24,
                    bottom: 21,
                    child: widget.catalog
                        ? SizedBox(
                            height: 48,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: gallery.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(width: 10),
                              itemBuilder: (_, index) => photoTile(
                                gallery[index],
                                width: 44,
                                onTap: () => setState(() {
                                  backdrop = gallery[index];
                                  cameraOff = false;
                                }),
                              ),
                            ),
                          )
                        : Container(
                            padding: const EdgeInsets.only(left: 6, right: 6),
                            decoration: BoxDecoration(
                              color: Colors.white24,
                              borderRadius: BorderRadius.circular(26),
                            ),
                            child: Row(
                              children: [
                                _callButton(
                                  Icons.photo_camera_outlined,
                                  'Preview effects',
                                  () => context.open(Screen.callVideoConnected),
                                ),
                                Expanded(
                                  child: label(
                                    'Write ….',
                                    size: 14,
                                    color: Colors.white70,
                                  ),
                                ),
                                _callButton(
                                  mutedMic
                                      ? Icons.mic_off_outlined
                                      : Icons.mic_none,
                                  'Toggle microphone preview',
                                  () => setState(() => mutedMic = !mutedMic),
                                ),
                                _callButton(
                                  Icons.call_end,
                                  'End call preview',
                                  () => context.back(Screen.chat),
                                ),
                              ],
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _callButton(IconData icon, String tooltip, VoidCallback onPressed) =>
      Glyph(icon, tooltip, onPressed, color: Colors.white, size: 21);
}
