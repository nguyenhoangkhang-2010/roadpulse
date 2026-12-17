import 'package:flutter/material.dart';

import '../design/colors.dart';
import '../design/components.dart';
import '../design/glass.dart';
import '../design/tokens.dart';

class GlassTab {
  const GlassTab({required this.label, required this.icon, required this.selectedIcon});

  final String label;
  final IconData icon;
  final IconData selectedIcon;
}

/// Floating capsule tab bar. The selection lens slides between tabs.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    super.key,
    required this.tabs,
    required this.index,
    required this.onChanged,
    this.tone = GlassTone.adaptive,
  });

  final List<GlassTab> tabs;
  final int index;
  final ValueChanged<int> onChanged;
  final GlassTone tone;

  static const double _itemWidth = 96;
  static const double _itemHeight = 52;
  static const double _inset = 6;

  @override
  Widget build(BuildContext context) {
    final c = tone == GlassTone.dark ? RPColors.dark : context.rp;
    final duration = Motion.of(context, Motion.standard);
    final lens = tone == GlassTone.dark
        ? Colors.white.withValues(alpha: 0.16)
        : c.accent.withValues(alpha: 0.13);

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Glass(
        tone: tone,
        padding: const EdgeInsets.all(_inset),
        child: SizedBox(
          width: _itemWidth * tabs.length,
          height: _itemHeight,
          child: Stack(
            children: [
              AnimatedPositioned(
                duration: duration,
                curve: Motion.curve,
                left: _itemWidth * index,
                top: 0,
                bottom: 0,
                width: _itemWidth,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: lens,
                    borderRadius: BorderRadius.circular(Radii.capsule),
                  ),
                ),
              ),
              Row(
                children: [
                  for (var i = 0; i < tabs.length; i++)
                    _TabItem(
                      tab: tabs[i],
                      selected: i == index,
                      width: _itemWidth,
                      activeColor: tone == GlassTone.dark ? Colors.white : c.accent,
                      idleColor: c.labelSecondary,
                      onTap: () {
                        if (i == index) return;
                        selectionHaptic();
                        onChanged(i);
                      },
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.tab,
    required this.selected,
    required this.width,
    required this.activeColor,
    required this.idleColor,
    required this.onTap,
  });

  final GlassTab tab;
  final bool selected;
  final double width;
  final Color activeColor;
  final Color idleColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected ? activeColor : idleColor;
    final duration = Motion.of(context, Motion.quick);
    return Semantics(
      selected: selected,
      label: tab.label,
      button: true,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: width,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AnimatedSwitcher(
                duration: duration,
                child: Icon(
                  selected ? tab.selectedIcon : tab.icon,
                  key: ValueKey(selected),
                  size: 23,
                  color: color,
                ),
              ),
              const SizedBox(height: 3),
              AnimatedDefaultTextStyle(
                duration: duration,
                style: RPText.tabLabel.copyWith(color: color),
                child: Text(tab.label),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
