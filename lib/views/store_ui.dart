import 'package:flutter/material.dart';

const ink = Color(0xff102f2b);
const pine = Color(0xff07584c);
const leaf = Color(0xffd4f88a);
const mist = Color(0xffe4f3eb);
const paper = Color(0xfff6f7f3);
const soft = Color(0xff65736f);
const line = Color(0xffe1e7e3);

String money(num value) => '\$${value.toStringAsFixed(2)}';

String category(String name) =>
    const {
      "men's clothing": 'Erkek',
      "women's clothing": 'Kadın',
      'jewelery': 'Takı',
      'electronics': 'Elektronik',
    }[name] ??
    name;

TextStyle type(
  double size, {
  Color color = ink,
  FontWeight weight = FontWeight.w600,
  double? spacing,
}) => TextStyle(
  fontSize: size,
  color: color,
  fontWeight: weight,
  letterSpacing: spacing ?? (size >= 20 ? -.65 : 0),
  height: 1.22,
);

ThemeData shopTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: pine,
  ).copyWith(primary: pine, secondary: pine, surface: Colors.white);
  final border = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: BorderSide.none,
  );
  return ThemeData(
    splashFactory: InkRipple.splashFactory,
    colorScheme: scheme,
    scaffoldBackgroundColor: paper,
    dividerTheme: const DividerThemeData(color: line, thickness: 1),
    appBarTheme: const AppBarTheme(
      backgroundColor: paper,
      surfaceTintColor: Colors.transparent,
      foregroundColor: ink,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      border: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: pine, width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 15),
      hintStyle: type(14, color: soft, weight: FontWeight.w400),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: pine,
        foregroundColor: Colors.white,
        minimumSize: const Size(48, 52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        textStyle: type(16),
      ),
    ),
    snackBarTheme: const SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: ink,
    ),
  );
}

class Brand extends StatelessWidget {
  const Brand({super.key});
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          color: pine,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Icon(Icons.local_mall_outlined, color: leaf, size: 22),
      ),
      const SizedBox(width: 10),
      Text(
        'Al ve Götür',
        style: type(23, weight: FontWeight.w800, spacing: -1),
      ),
    ],
  );
}

class Panel extends StatelessWidget {
  const Panel({
    super.key,
    required this.child,
    this.color = Colors.white,
    this.padding = 16,
  });
  final Widget child;
  final Color color;
  final double padding;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: EdgeInsets.all(padding),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(21),
    ),
    child: child,
  );
}

class Heading extends StatelessWidget {
  const Heading(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 20),
    child: Row(
      children: [
        Expanded(child: Text(title, style: type(29, weight: FontWeight.w800))),
        if (trailing != null) trailing!,
      ],
    ),
  );
}

class Photo extends StatelessWidget {
  const Photo(this.url, {super.key, this.size = 72, this.bg = paper});
  final String url;
  final double size;
  final Color bg;
  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    padding: EdgeInsets.all(size * .1),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(14),
    ),
    child: Image.network(
      url,
      fit: BoxFit.contain,
      errorBuilder:
          (_, e, s) =>
              const Icon(Icons.image_not_supported_outlined, color: soft),
    ),
  );
}

class Notice extends StatelessWidget {
  const Notice(
    this.icon,
    this.message, {
    super.key,
    this.action,
    this.label = 'Tekrar dene',
  });
  final IconData icon;
  final String message, label;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 42, horizontal: 18),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          backgroundColor: mist,
          radius: 32,
          child: Icon(icon, color: pine, size: 30),
        ),
        const SizedBox(height: 14),
        Text(message, textAlign: TextAlign.center, style: type(16)),
        if (action != null) TextButton(onPressed: action, child: Text(label)),
      ],
    ),
  );
}

class AmountLine extends StatelessWidget {
  const AmountLine(
    this.label,
    this.amount, {
    super.key,
    this.bold = false,
    this.tint = false,
  });
  final String label, amount;
  final bool bold, tint;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 6),
    child: Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: type(
              bold ? 18 : 14,
              color: bold ? ink : soft,
              weight: bold ? FontWeight.w700 : FontWeight.w400,
            ),
          ),
        ),
        Text(
          amount,
          style: type(
            bold ? 21 : 15,
            color: tint ? pine : ink,
            weight: bold ? FontWeight.w800 : FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

class StepperControl extends StatelessWidget {
  const StepperControl(this.count, this.less, this.more, {super.key});
  final int count;
  final VoidCallback? less;
  final VoidCallback more;
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: paper,
      borderRadius: BorderRadius.circular(30),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          tooltip: 'Azalt',
          iconSize: 17,
          onPressed: less,
          icon: const Icon(Icons.remove),
        ),
        Text('$count', style: type(14)),
        IconButton(
          tooltip: 'Artır',
          iconSize: 17,
          onPressed: more,
          icon: const Icon(Icons.add),
        ),
      ],
    ),
  );
}

class ActionBar extends StatelessWidget {
  const ActionBar(this.label, this.total, this.action, {super.key});
  final String label;
  final num total;
  final VoidCallback? action;
  @override
  Widget build(BuildContext context) => ColoredBox(
    color: Colors.white,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Toplam', style: type(13, color: soft)),
                Text(money(total), style: type(23, weight: FontWeight.w800)),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: FilledButton.icon(
              onPressed: action,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward, size: 20),
              label: Text(label, textAlign: TextAlign.center),
            ),
          ),
        ],
      ),
    ),
  );
}
