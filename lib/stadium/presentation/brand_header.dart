import 'package:material_ui/material_ui.dart';

class BrandHeader extends StatelessWidget {
  const BrandHeader({
    super.key,
    required this.actions,
    required this.onOpenIntro,
    required this.anchor,
    required this.visible,
  });

  static const lockupKey = Key('brand-lockup');
  final Widget actions;
  final VoidCallback onOpenIntro;
  final GlobalKey anchor;
  final bool visible;

  @override
  Widget build(BuildContext context) => SafeArea(
    bottom: false,
    child: Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 12, 5),
      child: Row(
        children: [
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: Tooltip(
                message: 'Mở giới thiệu sân vận động',
                child: InkWell(
                  key: lockupKey,
                  onTap: onOpenIntro,
                  borderRadius: BorderRadius.circular(8),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 44),
                    child: BrandLockup(anchor: anchor, visible: visible),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          actions,
        ],
      ),
    ),
  );
}

class BrandLockup extends StatelessWidget {
  const BrandLockup({
    super.key,
    this.featured = false,
    this.anchor,
    this.visible = true,
  });

  final bool featured;
  final GlobalKey? anchor;
  final bool visible;
  static const _artworkWidth = 262.0;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Opacity(
      opacity: visible ? 1 : 0,
      alwaysIncludeSemantics: true,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: featured ? _artworkWidth : 208),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: SizedBox(
            key: anchor,
            width: _artworkWidth,
            child: Row(
              spacing: 10,
              children: [
                const _BrandEmblem(),
                Container(width: 1, height: 29, color: colors.outlineVariant),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Image.asset(
                        'assets/branding/wordmark.png',
                        width: 155,
                        fit: BoxFit.scaleDown,
                        alignment: AlignmentDirectional.centerStart,
                        filterQuality: FilterQuality.high,
                        semanticLabel: 'PADBooking',
                      ),
                      FittedBox(
                        alignment: AlignmentDirectional.centerStart,
                        fit: BoxFit.scaleDown,
                        child: Text(
                          'Position Allocation & Digital Booking',
                          maxLines: 1,
                          softWrap: false,
                          style: TextStyle(
                            color: colors.onSurfaceVariant,
                            fontSize: 10,
                            fontWeight: FontWeight.w600,
                            height: 1.18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _BrandEmblem extends StatelessWidget {
  const _BrandEmblem();

  @override
  Widget build(BuildContext context) {
    final emblem = Image.asset(
      'assets/branding/emblem.png',
      width: 49,
      height: 49,
      filterQuality: FilterQuality.high,
      excludeFromSemantics: true,
    );
    if (Theme.of(context).brightness == Brightness.dark) return emblem;
    return ColorFiltered(
      colorFilter: const ColorFilter.mode(
        Color(0xFFB5A690),
        BlendMode.modulate,
      ),
      child: emblem,
    );
  }
}
