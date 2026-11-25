import 'package:material_ui/material_ui.dart';

import '../rendering/stadium_palette.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.compact, required this.inline});

  final bool compact;
  final bool inline;

  @override
  Widget build(BuildContext context) {
    final wordmark = Image.asset(
      'assets/branding/wordmark.png',
      width: inline ? 134 : 166,
      fit: BoxFit.contain,
      alignment: Alignment.centerLeft,
      semanticLabel: 'PADBooking',
    );
    const tagline = Text(
      'Position Allocation & Digital Booking',
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        color: StadiumPalette.mutedOnDark,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );

    return DecoratedBox(
      decoration: const BoxDecoration(
        color: StadiumPalette.dark,
        border: Border(bottom: BorderSide(color: StadiumPalette.roofEdge)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            16,
            compact ? 5 : 10,
            16,
            compact ? 7 : 11,
          ),
          child: Row(
            children: [
              Image.asset(
                'assets/branding/emblem.png',
                width: inline
                    ? 34
                    : compact
                    ? 39
                    : 49,
                excludeFromSemantics: true,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: inline
                    ? Row(
                        children: [
                          wordmark,
                          const SizedBox(width: 14),
                          const Flexible(child: tagline),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          wordmark,
                          const SizedBox(height: 4),
                          tagline,
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
