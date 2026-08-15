import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/app_colors.dart';

class AlphabetScrollbar extends StatefulWidget {
  const AlphabetScrollbar({
    required this.alphabet,
    required this.onLetterSelected,
    super.key,
  });

  final List<String> alphabet;
  final ValueChanged<String> onLetterSelected;

  @override
  State<AlphabetScrollbar> createState() => _AlphabetScrollbarState();
}

class _AlphabetScrollbarState extends State<AlphabetScrollbar> {
  String? _selectedLetter;
  Offset _bubbleOffset = Offset.zero;

  void _updateSelection(Offset globalPosition, BoxConstraints constraints) {
    final RenderBox? renderBox = context.findRenderObject() as RenderBox?;
    if (renderBox == null) return;

    final localPosition = renderBox.globalToLocal(globalPosition);
    final itemHeight = renderBox.size.height / widget.alphabet.length;

    int index = (localPosition.dy / itemHeight).floor();
    index = index.clamp(0, widget.alphabet.length - 1);

    final newLetter = widget.alphabet[index];

    if (_selectedLetter != newLetter) {
      HapticFeedback.selectionClick();
      setState(() {
        _selectedLetter = newLetter;
        _bubbleOffset = Offset(localPosition.dx, localPosition.dy);
      });
      widget.onLetterSelected(newLetter);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.alphabet.isEmpty) return const SizedBox.shrink();

    return LayoutBuilder(
      builder: (context, constraints) {
        return GestureDetector(
          onVerticalDragStart: (details) =>
              _updateSelection(details.globalPosition, constraints),
          onVerticalDragUpdate: (details) =>
              _updateSelection(details.globalPosition, constraints),
          onVerticalDragEnd: (_) {
            setState(() {
              _selectedLetter = null;
            });
          },
          onTapDown: (details) =>
              _updateSelection(details.globalPosition, constraints),
          onTapUp: (_) {
            Future.delayed(const Duration(milliseconds: 150), () {
              if (mounted) {
                setState(() {
                  _selectedLetter = null;
                });
              }
            });
          },
          behavior: HitTestBehavior.opaque,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // 🔤 Vertical Alphabet List Bar
              Container(
                width: 28,
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: widget.alphabet.map((letter) {
                    final isSelected = letter == _selectedLetter;
                    return Text(
                      letter,
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.text.withValues(alpha: 0.35),
                        fontSize: isSelected ? 13 : 10,
                        fontWeight:
                        isSelected ? FontWeight.bold : FontWeight.w500,
                      ),
                    );
                  }).toList(),
                ),
              ),

              // 🎈 Floating Magnifier Letter Bubble (Premium Feel)
              if (_selectedLetter != null)
                Positioned(
                  top: (_bubbleOffset.dy - 24).clamp(0, constraints.maxHeight - 48),
                  right: 40,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 100),
                    curve: Curves.easeOut,
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.4),
                          blurRadius: 12,
                          spreadRadius: 2,
                        ),
                      ],
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      _selectedLetter!,
                      style: const TextStyle(
                        color: Colors.black,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}