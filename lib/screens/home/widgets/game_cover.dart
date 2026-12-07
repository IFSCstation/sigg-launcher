import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sigg_launcher/screens/home/widgets/mock_games.dart';

/// Shared visual values for every portrait cover card (home row, library,
/// "Ver todos"), so hover/focus animations cannot drift between screens.
class CoverStyle {
  const CoverStyle._();

  static const double focusScale = 1.04;
  static const Duration duration = Duration(milliseconds: 150);
  static const Curve curve = Curves.easeOut;
  static const double radius = 14;
  static const double borderWidth = 3;
  static const double selectedGlowAlpha = 0.7;
  static const double selectedGlowBlur = 20;
  static const double selectedGlowSpread = 2;
  static const double hoverGlowAlpha = 0.5;
  static const double hoverGlowBlur = 14;
  static const double hoverGlowSpread = 1;
}

/// Portrait cover used by the home games row and the library grid.
///
/// Hover drives the zoom; [selected] drives the ring/glow. [showGenre] adds
/// the library's genre line under the title.
class GameCover extends StatefulWidget {
  const GameCover({
    super.key,
    required this.game,
    required this.width,
    this.selected = false,
    this.showGenre = false,
    this.onTap,
  });

  final GameEntry game;
  final double width;
  final bool selected;
  final bool showGenre;
  final VoidCallback? onTap;

  @override
  State<GameCover> createState() => _GameCoverState();
}

class _GameCoverState extends State<GameCover> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final color = widget.game.color;
    final devicePixelRatio = MediaQuery.devicePixelRatioOf(context);
    // Cache at the maximum scale (hover/focus) to avoid any upscaling during animation
    final maxScale = CoverStyle.focusScale;
    final cacheWidth = math.max(1, (widget.width * maxScale * devicePixelRatio).round());
    final cacheHeight = math.max(
      1,
      ((widget.width / coverAspectRatio) * maxScale * devicePixelRatio).round(),
    );

    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedScale(
          scale: _hovered ? CoverStyle.focusScale : 1.0,
          duration: CoverStyle.duration,
          curve: CoverStyle.curve,
          child: SizedBox(
            width: widget.width,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AspectRatio(
                  aspectRatio: coverAspectRatio,
                  child: AnimatedContainer(
                    duration: CoverStyle.duration,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(CoverStyle.radius),
                      border: widget.selected
                          ? Border.all(
                              color: color,
                              width: CoverStyle.borderWidth,
                            )
                          : null,
                      boxShadow: [
                        if (widget.selected)
                          BoxShadow(
                            color: color.withValues(
                              alpha: CoverStyle.selectedGlowAlpha,
                            ),
                            blurRadius: CoverStyle.selectedGlowBlur,
                            spreadRadius: CoverStyle.selectedGlowSpread,
                          ),
                        if (_hovered)
                          BoxShadow(
                            color: color.withValues(
                              alpha: CoverStyle.hoverGlowAlpha,
                            ),
                            blurRadius: CoverStyle.hoverGlowBlur,
                            spreadRadius: CoverStyle.hoverGlowSpread,
                          ),
                      ],
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(CoverStyle.radius),
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  color,
                                  Color.lerp(color, Colors.black, 0.55)!,
                                ],
                              ),
                            ),
                          ),
                          if (widget.game.coverPath != null)
                            Image.file(
                              File(widget.game.coverPath!),
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              cacheWidth: cacheWidth,
                              cacheHeight: cacheHeight,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            )
                          else if (widget.game.imageAsset != null)
                            Image.asset(
                              widget.game.imageAsset!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              cacheWidth: cacheWidth,
                              cacheHeight: cacheHeight,
                              filterQuality: FilterQuality.medium,
                            )
                          else if (widget.game.imageUrl != null)
                            Image.network(
                              widget.game.imageUrl!,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                              cacheWidth: cacheWidth,
                              cacheHeight: cacheHeight,
                              filterQuality: FilterQuality.medium,
                              errorBuilder: (context, error, stackTrace) =>
                                  const SizedBox.shrink(),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.game.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.showGenre)
                  Text(
                    widget.game.genre,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.38),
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
