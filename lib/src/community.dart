import 'package:flutter/material.dart';

import 'app.dart';
import 'catalog.dart';
import 'ui.dart';

const _caption =
    'A meaningful vacation, I love this. Hopefully in the future you will be able to travel more with relatives and friends…';
const _bio =
    "I am a UI/UX designer for Website & Mobile with pixel perfect designs that augment a product's appeal.";
const _commentText = [
  "Oh it's a pretty nice place, I hope you can go more places.",
  'So beautiful, next time when you travel, please invite me.',
  'The scene is so beautiful, I will come to enjoy that beauty.',
  "Oh it's a pretty nice place, I hope you can go more places.",
];
const invitation =
    'Are you free on weekends, are we going to have coffee and chat?';

class CommunityPage extends StatelessWidget {
  const CommunityPage(this.screen, {super.key});
  final Screen screen;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final Widget content = switch (screen) {
      Screen.home => _home(context, social),
      Screen.profile || Screen.profileExpanded => _profile(context, social),
      Screen.explore => _explore(context, social),
      Screen.comments => _comments(context, social),
      Screen.notifications => _notifications(context),
      Screen.archive => _archive(context),
      Screen.discover => const _Discover(),
      _ => _saved(context, social),
    };
    return ScreenScaffold(
      bottom: screen.tab < 0 ? null : TabBarControl(screen.tab),
      child: content,
    );
  }

  Widget _home(BuildContext context, SocialState social) => ListView(
    padding: const EdgeInsets.only(bottom: 24),
    children: [
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Glyph(Icons.segment, 'Menu', () => _menu(context)),
            Glyph(Icons.search, 'Search', () => context.open(Screen.search)),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 9, 24, 22),
        child: Row(
          children: [
            Expanded(
              child: label(
                'Hello, ${social.name}',
                size: 32,
                weight: FontWeight.w900,
                maxLines: 1,
              ),
            ),
            InkWell(
              onTap: () => context.open(Screen.profileExpanded),
              child: avatar(jasmine),
            ),
          ],
        ),
      ),
      const _Stories(),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 22, 24, 0),
        child: Column(
          children: [
            for (final post in social.posts.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: _Post(
                  image: post.image,
                  caption: post.caption,
                  person: jasmine,
                ),
              ),
            const _Post(image: 'venice'),
          ],
        ),
      ),
    ],
  );

  Widget _profile(BuildContext context, SocialState social) {
    final expanded = screen == Screen.profileExpanded;
    return ListView(
      padding: const EdgeInsets.only(bottom: 20),
      children: [
        PageBar(
          '',
          trailing: Glyph(
            Icons.more_horiz,
            'Profile menu',
            () => _menu(context),
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 18),
          child: Row(
            children: [
              Expanded(
                child: label(
                  'Neeshaan El Pasha',
                  size: 32,
                  weight: FontWeight.w900,
                ),
              ),
              SizedBox(
                width: 126,
                child: GoldButton(
                  expanded
                      ? 'Edit'
                      : social.followed.contains('Neeshaan')
                      ? 'Following'
                      : 'Follow',
                  expanded
                      ? () => _edit(context)
                      : () => social.toggle(social.followed, 'Neeshaan'),
                ),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 270,
          child: Row(
            children: [
              Expanded(
                flex: 3,
                child: photoTile(
                  expanded ? 'profile_expanded' : 'profile',
                  height: 270,
                  radius: 16,
                  onTap: () => context.open(Screen.story),
                ),
              ),
              Expanded(
                flex: 2,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _metric(
                      'Post',
                      '${26 + social.posts.length}',
                      () => context.open(Screen.archive),
                    ),
                    _metric(
                      'Followers',
                      '58',
                      () => context.open(Screen.saved),
                    ),
                    _metric(
                      'Following',
                      '${369 + social.followed.length}',
                      () => context.open(Screen.discover),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 18, 24, 18),
          child: label(_bio, color: bodyInk),
        ),
        if (expanded) const _Stories(),
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 12),
          child: label('Photos', size: 20, weight: FontWeight.w800),
        ),
        SizedBox(
          height: 124,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 24),
            itemCount: 3,
            separatorBuilder: (_, _) => const SizedBox(width: 16),
            itemBuilder: (_, index) {
              final image = (expanded
                  ? ['coast', 'night', 'water']
                  : ['palms', 'travel', 'venice'])[index];
              return photoTile(
                image,
                width: 124,
                height: 124,
                onTap: () => openPost(context, image),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _metric(String title, String value, VoidCallback tap) => InkWell(
    onTap: tap,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 12),
      child: Column(
        children: [
          label(title, size: 13, color: pale),
          label(value, size: 22, weight: FontWeight.w900),
        ],
      ),
    ),
  );

  Widget _explore(BuildContext context, SocialState social) => Column(
    children: [
      const PageBar('Explore'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            _Post(image: social.previewImage),
            const SizedBox(height: 8),
            for (var index = 0; index < 3; index++)
              _CommentRow(
                people[index],
                _commentText[index],
                onReply: () => context.open(Screen.comments),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _comments(BuildContext context, SocialState social) => Column(
    children: [
      const PageBar('Comments'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          children: [
            for (var index = 0; index < people.length; index++)
              _CommentRow(
                people[index],
                _commentText[index],
                likes: [3, 1, 21, 16][index],
              ),
            for (final comment in social.comments)
              _CommentRow(jasmine, comment, likes: 0),
          ],
        ),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 12),
        child: ComposeField(
          onSend: (text) => social.update(() => social.comments.add(text)),
        ),
      ),
    ],
  );

  Widget _notifications(BuildContext context) => Column(
    children: [
      const PageBar('Notifications'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 10, 24, 24),
          children: [
            for (final person in [sofia, emill, anita])
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: PersonRow(
                  person,
                  subtitle: invitation,
                  trailing: label('20/11/2020', size: 11, color: pale),
                  onTap: () => openChat(context, person),
                ),
              ),
          ],
        ),
      ),
    ],
  );

  Widget _archive(BuildContext context) {
    const categories = [
      'Music',
      'Foods',
      'Travels',
      'Sports',
      'Beauty',
      'Art',
      'Young',
      'Nature',
    ];
    return Column(
      children: [
        const PageBar('Archive'),
        Expanded(
          child: GridView.builder(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 16,
              crossAxisSpacing: 16,
              childAspectRatio: .95,
            ),
            itemCount: categories.length,
            itemBuilder: (_, index) => InkWell(
              onTap: () => openPost(context, 'archive_$index'),
              child: CardPanel(
                padding: const EdgeInsets.only(bottom: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: SizedBox(
                        width: double.infinity,
                        child: photoTile('archive_$index'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(12, 8, 8, 0),
                      child: label(categories[index], weight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _saved(BuildContext context, SocialState social) => Column(
    children: [
      const PageBar('Sannie'),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
          children: [
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 14,
              children: [
                GoldButton(
                  '999 Followers',
                  () => context.open(Screen.discover),
                  small: true,
                  outline: true,
                ),
                OutlinedButton(
                  onPressed: () => context.open(Screen.profileExpanded),
                  child: const Text('675 Followers'),
                ),
              ],
            ),
            const SizedBox(height: 15),
            SearchInput(onTap: () => context.open(Screen.searchSuggestions)),
            const SizedBox(height: 22),
            label('Categories', size: 18, weight: FontWeight.w800),
            const SizedBox(height: 12),
            ...[sofia, lily].map(
              (person) => Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: CardPanel(
                  child: Column(
                    children: [
                      PersonRow(
                        person,
                        subtitle: person == sofia
                            ? 'like 10 posts'
                            : 'like 2 posts',
                        flat: true,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          for (final image
                              in (person == sofia
                                  ? gallery.take(4)
                                  : gallery.skip(1).take(2)))
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(3),
                                child: photoTile(
                                  image,
                                  height: 55,
                                  onTap: () => openPost(context, image),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (social.saved.isNotEmpty) ...[
              label('Saved posts', size: 18, weight: FontWeight.w800),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final image in social.saved)
                    photoTile(
                      image,
                      width: 72,
                      height: 72,
                      onTap: () => openPost(context, image),
                    ),
                ],
              ),
              const SizedBox(height: 18),
            ],
            label('All Followers', size: 18, weight: FontWeight.w800),
            const SizedBox(height: 10),
            for (final person in [emill, lily]) FollowRow(person),
          ],
        ),
      ),
    ],
  );

  void _menu(BuildContext context) => showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheet) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final entry in <(String, IconData, Screen)>[
            ('Direct', Icons.forum_outlined, Screen.directEmpty),
            ('Discover account', Icons.person_add_alt, Screen.discover),
            ('Archive', Icons.archive_outlined, Screen.archive),
            ('Saved', Icons.bookmark_border, Screen.saved),
            ('My profile', Icons.person_outline, Screen.profileExpanded),
            ('Log out', Icons.logout, Screen.login),
          ])
            ListTile(
              leading: Icon(entry.$2),
              title: Text(entry.$1),
              onTap: () {
                Navigator.pop(sheet);
                if (entry.$3 == Screen.login) {
                  context.enter(Screen.login);
                } else {
                  context.open(entry.$3);
                }
              },
            ),
        ],
      ),
    ),
  );

  void _edit(BuildContext context) {
    var name = context.social.name;
    showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: const Text('Edit profile'),
        content: Input(
          initialValue: name,
          hint: 'Name',
          onChanged: (value) => name = value,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              if (name.trim().isNotEmpty) {
                context.social.update(() => context.social.name = name.trim());
              }
              Navigator.pop(dialog);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

class _Stories extends StatelessWidget {
  const _Stories();

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 142,
    child: ListView.separated(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      itemCount: people.length,
      separatorBuilder: (_, _) => const SizedBox(width: 16),
      itemBuilder: (_, i) => InkWell(
        onTap: () => context.open(i.isEven ? Screen.story : Screen.storyMenu),
        child: SizedBox(
          width: 85,
          child: Column(
            children: [
              Container(
                width: 85,
                height: 120,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  border: Border.all(color: yellow),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: photoTile('story_${people[i].avatar}', radius: 12),
                    ),
                    Positioned(
                      right: 2,
                      bottom: 2,
                      child: DecoratedBox(
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: yellow,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(2),
                          child: avatar(people[i], size: 24, radius: 24),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              label(people[i].name, size: 12, color: bodyInk),
            ],
          ),
        ),
      ),
    ),
  );
}

class _Post extends StatefulWidget {
  const _Post({
    required this.image,
    this.caption = _caption,
    this.person = jennsy,
  });
  final String image, caption;
  final Person person;

  @override
  State<_Post> createState() => _PostState();
}

class _PostState extends State<_Post> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final image = widget.image;
    final liked = social.liked.contains(image);
    final saved = social.saved.contains(image);
    return CardPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              avatar(widget.person),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    label(
                      widget.person.name,
                      size: 18,
                      weight: FontWeight.w900,
                    ),
                    label('26 min ago', size: 13, color: pale),
                  ],
                ),
              ),
              Glyph(
                saved ? Icons.bookmark : Icons.bookmark_border,
                saved ? 'Unsave post' : 'Save post',
                () => social.toggle(social.saved, image),
                size: 20,
                color: saved ? orange : bodyInk,
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (widget.caption.isNotEmpty)
            InkWell(
              onTap: widget.caption == _caption
                  ? () => setState(() => expanded = !expanded)
                  : null,
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: widget.caption),
                    if (widget.caption == _caption)
                      TextSpan(
                        text: expanded ? '  See less' : '  See more',
                        style: const TextStyle(color: orange),
                      ),
                  ],
                ),
                style: const TextStyle(
                  color: bodyInk,
                  fontSize: 16,
                  height: 1.45,
                  letterSpacing: 0,
                ),
              ),
            ),
          if (widget.caption == _caption && expanded)
            label(
              'I saved my favorite photos from the trip here.',
              size: 15,
              color: bodyInk,
            ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: photoTile(
              image,
              height: 160,
              onTap: () {
                if (ModalRoute.of(context)?.settings.name == '/explore') {
                  context.open(Screen.comments);
                } else {
                  openPost(context, image);
                }
              },
            ),
          ),
          Row(
            children: [
              _PostAction(
                liked ? Icons.favorite : Icons.favorite_border,
                liked ? '173' : '172',
                () => social.toggle(social.liked, image),
                color: red,
                tooltip: liked ? 'Unlike post' : 'Like post',
              ),
              const SizedBox(width: 15),
              _PostAction(
                Icons.mode_comment_outlined,
                '${23 + social.comments.length}',
                () => context.open(Screen.comments),
                tooltip: 'Comments',
              ),
              const Spacer(),
              _PostAction(
                Icons.share_outlined,
                '15',
                () => showNotice(
                  context,
                  'Share preview: Catuss post by ${widget.person.name}',
                ),
                tooltip: 'Share post',
              ),
            ],
          ),
          Input(
            hint: 'Write …. ',
            outlined: true,
            readOnly: true,
            onTap: () => context.open(Screen.comments),
          ),
        ],
      ),
    );
  }
}

class _PostAction extends StatelessWidget {
  const _PostAction(
    this.icon,
    this.count,
    this.onTap, {
    required this.tooltip,
    this.color = bodyInk,
  });
  final IconData icon;
  final String count, tooltip;
  final VoidCallback onTap;
  final Color color;

  @override
  Widget build(BuildContext context) => Tooltip(
    message: tooltip,
    child: InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 42,
        child: Row(
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            label(count, size: 13, color: bodyInk),
          ],
        ),
      ),
    ),
  );
}

class _CommentRow extends StatefulWidget {
  const _CommentRow(this.person, this.text, {this.likes = 3, this.onReply});
  final Person person;
  final String text;
  final int likes;
  final VoidCallback? onReply;

  @override
  State<_CommentRow> createState() => _CommentRowState();
}

class _CommentRowState extends State<_CommentRow> {
  bool liked = false;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        avatar(widget.person),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CardPanel(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: label(
                            widget.person.name,
                            weight: FontWeight.w800,
                          ),
                        ),
                        label('26 min ago', size: 11, color: pale),
                      ],
                    ),
                    const SizedBox(height: 4),
                    label(widget.text, size: 14, color: bodyInk),
                  ],
                ),
              ),
              Row(
                children: [
                  _PostAction(
                    liked ? Icons.favorite : Icons.favorite_border,
                    '${widget.likes + (liked ? 1 : 0)}',
                    () => setState(() => liked = !liked),
                    tooltip: 'Like comment',
                    color: red,
                  ),
                  const SizedBox(width: 15),
                  TextButton.icon(
                    onPressed:
                        widget.onReply ??
                        () => showDialog<void>(
                          context: context,
                          builder: (dialog) => AlertDialog(
                            title: Text('Reply to ${widget.person.name}'),
                            content: ComposeField(
                              onSend: (text) {
                                context.social.update(
                                  () => context.social.comments.add(
                                    '@${widget.person.name} $text',
                                  ),
                                );
                                Navigator.pop(dialog);
                              },
                            ),
                          ),
                        ),
                    icon: const Icon(Icons.mode_comment_outlined, size: 15),
                    label: const Text('Reply'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    ),
  );
}

class PersonRow extends StatelessWidget {
  const PersonRow(
    this.person, {
    super.key,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.flat = false,
  });
  final Person person;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final bool flat;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: EdgeInsets.symmetric(
        vertical: flat ? 4 : 15,
        horizontal: flat ? 0 : 10,
      ),
      child: Row(
        children: [
          avatar(person, size: 40, radius: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label(person.name, weight: FontWeight.w800),
                const SizedBox(height: 3),
                label(subtitle, size: 13, color: bodyInk, maxLines: 2),
              ],
            ),
          ),
          if (trailing != null) ...[const SizedBox(width: 8), trailing!],
        ],
      ),
    );
    final content = flat
        ? row
        : CardPanel(padding: EdgeInsets.zero, child: row);
    return onTap == null
        ? content
        : InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(16),
            child: content,
          );
  }
}

class FollowRow extends StatelessWidget {
  const FollowRow(this.person, {super.key});
  final Person person;

  @override
  Widget build(BuildContext context) {
    final social = context.social;
    final followed = social.followed.contains(person.name);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: PersonRow(
        person,
        subtitle: '${person.name} James',
        trailing: GoldButton(
          followed ? 'Following' : 'Follow',
          () => social.toggle(social.followed, person.name),
          small: true,
          outline: followed,
        ),
        onTap: () => context.open(Screen.profile),
      ),
    );
  }
}

class ComposeField extends StatefulWidget {
  const ComposeField({
    required this.onSend,
    super.key,
    this.autofocus = false,
    this.prefix,
  });
  final ValueChanged<String> onSend;
  final bool autofocus;
  final Widget? prefix;

  @override
  State<ComposeField> createState() => _ComposeFieldState();
}

class _ComposeFieldState extends State<ComposeField> {
  final controller = TextEditingController();

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void send() {
    final text = controller.text.trim();
    if (text.isEmpty) return;
    widget.onSend(text);
    controller.clear();
  }

  @override
  Widget build(BuildContext context) => Input(
    controller: controller,
    autofocus: widget.autofocus,
    hint: 'Write ….',
    outlined: true,
    prefix: widget.prefix,
    action: TextInputAction.send,
    onSubmitted: (_) => send(),
    suffix: Glyph(Icons.send_outlined, 'Send', send, color: orange, size: 18),
  );
}

void openChat(BuildContext context, Person person) {
  context.social.update(() => context.social.contact = person);
  context.open(Screen.chat);
}

class _Discover extends StatefulWidget {
  const _Discover();

  @override
  State<_Discover> createState() => _DiscoverState();
}

class _DiscoverState extends State<_Discover> {
  int tab = 1;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const PageBar('Discover account'),
      TextTabs(
        ['Suggested', 'Facebook', 'Contacts'],
        tab,
        (value) => setState(() => tab = value),
      ),
      Expanded(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 30, 24, 18),
          children: tab == 1
              ? [
                  const SizedBox(height: 60),
                  picture('discover', height: 165, fit: BoxFit.contain),
                  const SizedBox(height: 14),
                  label(
                    'Find Facebook friends',
                    align: TextAlign.center,
                    weight: FontWeight.w800,
                  ),
                  const SizedBox(height: 10),
                  label(
                    'Photos and videos disappear after they are watched',
                    align: TextAlign.center,
                    color: muted,
                  ),
                  const SizedBox(height: 26),
                  GoldButton(
                    'Connect to Facebook',
                    () => setState(() => tab = 0),
                  ),
                ]
              : [for (final person in people) FollowRow(person)],
        ),
      ),
    ],
  );
}

class TextTabs extends StatelessWidget {
  const TextTabs(this.labels, this.selected, this.onTap, {super.key});
  final List<String> labels;
  final int selected;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) => Row(
    children: List.generate(
      labels.length,
      (index) => Expanded(
        child: InkWell(
          onTap: () => onTap(index),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: label(
                  labels[index],
                  size: 14,
                  weight: index == selected ? FontWeight.w800 : FontWeight.w400,
                  color: index == selected ? orange : pale,
                ),
              ),
              Container(
                width: 50,
                height: 2,
                color: index == selected ? yellow : Colors.transparent,
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

class SearchPage extends StatefulWidget {
  const SearchPage(this.screen, {super.key});
  final Screen screen;

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String query = '';
  late int tab = switch (widget.screen) {
    Screen.accounts => 1,
    Screen.tags => 2,
    Screen.places => 3,
    _ => 0,
  };
  bool get discovery => widget.screen == Screen.search;
  bool get nearby => widget.screen == Screen.nearby;

  static const places = [
    'Universal studio, Hollywood',
    'Universal City',
    'Los Angeles',
    'Hollywood Boulevard',
    'Griffith Observatory',
    'Santa Monica',
    'Venice Beach',
  ];
  static const tags = [
    'Lucky',
    'Universal studio, Hollywood',
    'Travel',
    'Photography',
    'Friends',
    'Design',
    'Food',
    'Weekend',
  ];

  @override
  Widget build(BuildContext context) => ScreenScaffold(
    child: discovery
        ? _gallery(context)
        : Column(
            children: [
              if (nearby) const PageBar('Nearby'),
              if (!nearby) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(24, 12, 14, 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: SearchInput(
                          autofocus: true,
                          onChanged: (value) => setState(() => query = value),
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.back(Screen.search),
                        child: const Text('Cancel'),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: TextTabs(
                    ['Top', 'Account', 'Tags', 'Places'],
                    tab,
                    (value) => setState(() => tab = value),
                  ),
                ),
              ],
              Expanded(
                child: ListView(
                  keyboardDismissBehavior:
                      ScrollViewKeyboardDismissBehavior.onDrag,
                  padding: const EdgeInsets.fromLTRB(24, 14, 24, 16),
                  children: nearby || tab > 1
                      ? _locations(context)
                      : _accounts(context),
                ),
              ),
            ],
          ),
  );

  Widget _gallery(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(24, 13, 24, 20),
    children: [
      SearchInput(onTap: () => context.open(Screen.searchSuggestions)),
      const SizedBox(height: 24),
      ...[false, true].map((reverse) {
        final items = reverse
            ? ['portrait', 'mountain', 'travel', 'night', 'landscape', 'water']
            : ['city', 'street', 'sunset', 'coast', 'architecture', 'palms'];
        final big = Expanded(flex: 20, child: _tile(context, items[0], 200));
        final small = Expanded(
          flex: 13,
          child: Column(
            children: [
              _tile(context, items[1], 92),
              const SizedBox(height: 16),
              _tile(context, items[2], 92),
            ],
          ),
        );
        return Column(
          children: [
            Row(
              children: [
                reverse ? small : big,
                const SizedBox(width: 16),
                reverse ? big : small,
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (var i = 3; i < items.length; i++) ...[
                  if (i > 3) const SizedBox(width: 16),
                  Expanded(child: _tile(context, items[i], 103)),
                ],
              ],
            ),
            const SizedBox(height: 16),
          ],
        );
      }),
    ],
  );

  Widget _tile(BuildContext context, String image, double height) => SizedBox(
    width: double.infinity,
    child: photoTile(
      image,
      height: height,
      onTap: () => openPost(context, image),
    ),
  );

  List<Widget> _accounts(BuildContext context) {
    final matches = people.where(
      (person) =>
          person.name.toLowerCase().contains(query.trim().toLowerCase()),
    );
    final suggested = widget.screen == Screen.searchSuggestions || tab == 1;
    final results = suggested ? matches : matches.take(2);
    return [
      label(
        widget.screen == Screen.searchSuggestions ? 'Suggested' : 'Suggestions',
        weight: FontWeight.w800,
      ),
      const SizedBox(height: 12),
      if (results.isEmpty) label('No matching accounts', color: muted),
      for (final person in results)
        if (suggested)
          FollowRow(person)
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: PersonRow(
              person,
              subtitle: invitation,
              onTap: () => openChat(context, person),
            ),
          ),
    ];
  }

  List<Widget> _locations(BuildContext context) {
    final location = nearby || tab == 3;
    final list = location ? places : tags;
    final matches = list.where(
      (item) => item.toLowerCase().contains(query.trim().toLowerCase()),
    );
    return [
      if (matches.isEmpty) label('No matching results', color: muted),
      for (final item in matches)
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          leading: Icon(
            location ? Icons.location_on_outlined : Icons.tag,
            size: 22,
          ),
          title: Text(item),
          subtitle: location
              ? const Text('100 Universal City Plz, California')
              : null,
          onTap: () {
            if (nearby) {
              context.social.update(() => context.social.location = item);
              context.back(Screen.newPost);
            } else {
              openPost(context, 'venice');
            }
          },
        ),
    ];
  }
}
