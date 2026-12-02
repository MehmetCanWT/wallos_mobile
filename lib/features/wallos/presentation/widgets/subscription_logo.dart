import 'package:material_ui/material_ui.dart';
import 'package:wallos_mobile/core/theme/wallos_theme.dart';

class SubscriptionLogo extends StatelessWidget {
  const SubscriptionLogo({
    required this.name,
    this.logoUrl,
    this.size = 44,
    this.square = false,
    super.key,
  });

  final String name;
  final String? logoUrl;
  final double size;
  final bool square;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final radius = square ? 8.0 : 12.0;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: w.surfaceHover,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: w.boxBorder),
      ),
      clipBehavior: Clip.antiAlias,
      child: logoUrl != null && logoUrl!.isNotEmpty
          ? Padding(
              padding: const EdgeInsets.all(5),
              child: Image.network(
                logoUrl!,
                fit: BoxFit.contain,
                filterQuality: FilterQuality.high,
                errorBuilder:
                    (BuildContext ctx, Object error, StackTrace? stack) =>
                        _Initials(name: name),
              ),
            )
          : _Initials(name: name),
    );
  }
}

class _Initials extends StatelessWidget {
  const _Initials({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final w = context.wallos;
    final words = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String s) => s.isNotEmpty)
        .toList();
    final letters = words.isEmpty
        ? '?'
        : (words.length == 1
              ? words.first.characters.take(2).toString().toUpperCase()
              : '${words[0].characters.first}${words[1].characters.first}'
                    .toUpperCase());

    return Center(
      child: Text(
        letters,
        style: TextStyle(
          color: w.main,
          fontWeight: FontWeight.w800,
          fontSize: 14,
        ),
      ),
    );
  }
}
