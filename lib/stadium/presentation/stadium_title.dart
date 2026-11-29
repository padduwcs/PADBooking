import 'package:material_ui/material_ui.dart';

class StadiumTitle extends StatelessWidget {
  const StadiumTitle({
    super.key,
    required this.nameSize,
    this.anchor,
    this.visible = true,
  });

  final double nameSize;
  final GlobalKey? anchor;
  final bool visible;

  static const _script = TextStyle(
    fontFamily: 'Cormorant Garamond',
    fontStyle: FontStyle.italic,
  );

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    Widget rule(bool leading) => Container(
      width: nameSize * .57,
      height: 1,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: leading ? Alignment.centerLeft : Alignment.centerRight,
          end: leading ? Alignment.centerRight : Alignment.centerLeft,
          colors: [
            colors.outline.withValues(alpha: 0),
            colors.secondary.withValues(alpha: .64),
          ],
        ),
      ),
    );

    return Semantics(
      header: true,
      label: 'Sân vận động Trống Đồng',
      excludeSemantics: true,
      child: Opacity(
        opacity: visible ? 1 : 0,
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Column(
            key: anchor,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 10,
                children: [
                  rule(true),
                  Text(
                    'Sân vận động',
                    style: _script.copyWith(
                      fontSize: nameSize * .46,
                      fontVariations: const [FontVariation.weight(500)],
                      height: 1,
                      color: Color.lerp(
                        colors.onSurfaceVariant,
                        colors.onSurface,
                        .72,
                      ),
                    ),
                  ),
                  rule(false),
                ],
              ),
              Text(
                'Trống Đồng',
                style: _script.copyWith(
                  fontSize: nameSize,
                  fontVariations: const [FontVariation.weight(600)],
                  height: 1.04,
                  color: colors.onSurface,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
