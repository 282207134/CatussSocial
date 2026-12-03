import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'app.dart';
import 'catalog.dart';

const ink = Color(0xff121526);
const bodyInk = Color(0xff414451);
const muted = Color(0xff777b88);
const pale = Color(0xffa9abb1);
const line = Color(0xffe9eaed);
const field = Color(0xfff0f1f3);
const yellow = Color(0xffffbc22);
const orange = Color(0xffe87217);
const red = Color(0xffe42222);
const gold = LinearGradient(colors: [Color(0xffffa517), Color(0xffffc721)]);

const shadow = [
  BoxShadow(color: Color(0x120d152b), blurRadius: 18, offset: Offset(2, 5)),
];

Widget picture(
  String name, {
  double? width,
  double? height,
  BoxFit fit = BoxFit.cover,
  Alignment alignment = Alignment.center,
}) => Image.asset(
  'assets/images/$name.webp',
  width: width,
  height: height,
  fit: fit,
  alignment: alignment,
  errorBuilder: (_, _, _) => ColoredBox(
    color: field,
    child: SizedBox(width: width, height: height),
  ),
);

Widget photoTile(
  String name, {
  double? width,
  double? height,
  double radius = 14,
  VoidCallback? onTap,
}) {
  final asset = ClipRRect(
    borderRadius: BorderRadius.circular(radius),
    child: picture(name, width: width, height: height),
  );
  return onTap == null ? asset : GestureDetector(onTap: onTap, child: asset);
}

Widget avatar(Person person, {double size = 44, double radius = 10}) =>
    photoTile(person.avatar, width: size, height: size, radius: radius);

Text label(
  String value, {
  double size = 16,
  FontWeight weight = FontWeight.w400,
  Color color = ink,
  TextAlign? align,
  int? maxLines,
}) => Text(
  value,
  textAlign: align,
  maxLines: maxLines,
  overflow: maxLines == null ? null : TextOverflow.ellipsis,
  style: TextStyle(
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: 1.35,
    letterSpacing: 0,
  ),
);

class Glyph extends StatelessWidget {
  const Glyph(
    this.icon,
    this.tooltip,
    this.onPressed, {
    super.key,
    this.color = ink,
    this.size = 24,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onPressed;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: tooltip,
    onPressed: onPressed,
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints.tightFor(width: 44, height: 44),
    icon: Icon(icon, color: color, size: size),
  );
}

class GoldButton extends StatelessWidget {
  const GoldButton(
    this.title,
    this.onPressed, {
    super.key,
    this.small = false,
    this.outline = false,
  });

  final String title;
  final VoidCallback? onPressed;
  final bool small;
  final bool outline;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: onPressed == null
          ? line
          : outline
          ? Colors.white
          : null,
      gradient: onPressed != null && !outline ? gold : null,
      borderRadius: BorderRadius.circular(28),
      border: outline ? Border.all(color: yellow) : null,
    ),
    child: TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        minimumSize: Size(small ? 0 : double.infinity, small ? 32 : 44),
        padding: EdgeInsets.symmetric(horizontal: small ? 14 : 20),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        foregroundColor: outline ? orange : Colors.white,
        disabledForegroundColor: pale,
        textStyle: TextStyle(
          fontFamily: 'Lato',
          fontSize: small ? 13 : 16,
          fontWeight: FontWeight.w700,
        ),
      ),
      child: Text(title),
    ),
  );
}

class PageBar extends StatelessWidget {
  const PageBar(
    this.title, {
    super.key,
    this.trailing,
    this.back,
    this.color = ink,
  });
  final String title;
  final Widget? trailing;
  final VoidCallback? back;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 56,
    width: double.infinity,
    child: Stack(
      alignment: Alignment.center,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 66),
          child: label(
            title,
            weight: FontWeight.w800,
            color: color,
            maxLines: 1,
          ),
        ),
        Positioned(
          left: 12,
          child: Glyph(
            Icons.chevron_left,
            'Back',
            back ?? () => context.back(),
            color: color,
          ),
        ),
        if (trailing != null) Positioned(right: 12, child: trailing!),
      ],
    ),
  );
}

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold({super.key, required this.child, this.bottom});
  final Widget child;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      minimum: const EdgeInsets.only(top: 40, bottom: 14),
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 540),
          child: Column(
            children: [
              Expanded(child: child),
              ?bottom,
            ],
          ),
        ),
      ),
    ),
  );
}

class TabBarControl extends StatelessWidget {
  const TabBarControl(this.selected, {super.key});
  final int selected;

  @override
  Widget build(BuildContext context) {
    const icons = [
      Icons.home_outlined,
      Icons.forum_outlined,
      Icons.add,
      Icons.notifications_none,
      Icons.person_outline,
    ];
    const tips = ['Home', 'Direct', 'Create', 'Notifications', 'Profile'];
    const destinations = [
      Screen.home,
      Screen.direct,
      Screen.capturePost,
      Screen.notifications,
      Screen.profile,
    ];
    return DecoratedBox(
      decoration: const BoxDecoration(color: Colors.white, boxShadow: shadow),
      child: SizedBox(
        height: 67,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(icons.length, (index) {
            final item = Glyph(
              icons[index],
              tips[index],
              () {
                if (selected != index) context.enter(destinations[index]);
              },
              color: index == 2
                  ? Colors.white
                  : index == selected
                  ? orange
                  : pale,
              size: index == 2 ? 26 : 22,
            );
            if (index != 2) return item;
            return DecoratedBox(
              decoration: BoxDecoration(
                gradient: gold,
                borderRadius: BorderRadius.circular(10),
              ),
              child: item,
            );
          }),
        ),
      ),
    );
  }
}

class CardPanel extends StatelessWidget {
  const CardPanel({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(16),
      boxShadow: shadow,
    ),
    child: Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      child: Padding(padding: padding, child: child),
    ),
  );
}

class Input extends StatelessWidget {
  const Input({
    super.key,
    this.controller,
    this.initialValue,
    this.hint,
    this.onChanged,
    this.onSubmitted,
    this.onTap,
    this.prefix,
    this.suffix,
    this.obscure = false,
    this.readOnly = false,
    this.outlined = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.keyboardType,
    this.action,
    this.inputFormatters,
  });

  final TextEditingController? controller;
  final String? initialValue;
  final String? hint;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final VoidCallback? onTap;
  final Widget? prefix;
  final Widget? suffix;
  final bool obscure, readOnly, outlined, autofocus;
  final int maxLines;
  final TextInputType? keyboardType;
  final TextInputAction? action;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(outlined ? 14 : 24),
      borderSide: outlined ? const BorderSide(color: line) : BorderSide.none,
    );
    return TextFormField(
      controller: controller,
      initialValue: initialValue,
      onTap: onTap,
      onChanged: onChanged,
      onFieldSubmitted: onSubmitted,
      autofocus: autofocus,
      readOnly: readOnly,
      showCursor: !readOnly,
      obscureText: obscure,
      maxLines: maxLines,
      keyboardType: keyboardType,
      textInputAction: action,
      inputFormatters: inputFormatters,
      cursorColor: orange,
      style: const TextStyle(fontSize: 16, color: ink),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: pale, fontSize: 15),
        prefixIcon: prefix,
        prefixIconConstraints: const BoxConstraints(minWidth: 42),
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints(minWidth: 40),
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 12,
        ),
        filled: true,
        fillColor: outlined ? Colors.white : field,
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: const BorderSide(color: yellow),
        ),
      ),
    );
  }
}

class SearchInput extends StatelessWidget {
  const SearchInput({
    super.key,
    this.onTap,
    this.onChanged,
    this.autofocus = false,
  });
  final VoidCallback? onTap;
  final ValueChanged<String>? onChanged;
  final bool autofocus;

  @override
  Widget build(BuildContext context) => Input(
    hint: 'Search',
    readOnly: onTap != null,
    onTap: onTap,
    onChanged: onChanged,
    autofocus: autofocus,
    action: TextInputAction.search,
    prefix: const Icon(Icons.search, color: bodyInk, size: 19),
    suffix: onTap == null
        ? null
        : const Icon(Icons.tune, color: bodyInk, size: 18),
  );
}

void showNotice(BuildContext context, String message) =>
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
    );

void openPost(BuildContext context, String image) {
  context.social.update(() => context.social.previewImage = image);
  context.open(Screen.explore);
}
