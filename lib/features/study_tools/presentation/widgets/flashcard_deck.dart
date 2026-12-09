import 'package:flutter/material.dart';

import '../../domain/entities/flashcard.dart';
import 'tool_card.dart';

/// Swipeable cards that flip on tap, with a counter and previous/next.
/// The page and flipped card are purely visual state.
class FlashcardDeck extends StatefulWidget {
  const FlashcardDeck({super.key, required this.cards});

  final List<Flashcard> cards;

  @override
  State<FlashcardDeck> createState() => _FlashcardDeckState();
}

class _FlashcardDeckState extends State<FlashcardDeck> {
  final _controller = PageController();
  int _index = 0;
  bool _flipped = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _goTo(int index) => _controller.animateToPage(
        index,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );

  @override
  Widget build(BuildContext context) {
    final count = widget.cards.length;
    final colors = Theme.of(context).colorScheme;
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: colors.primaryContainer,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  Icons.style_outlined,
                  color: colors.onPrimaryContainer,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Flashcards',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              const ToolChip('Tap to flip'),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            controller: _controller,
            itemCount: count,
            onPageChanged: (index) => setState(() {
              _index = index;
              _flipped = false;
            }),
            itemBuilder: (context, index) {
              final card = widget.cards[index];
              final showBack = index == _index && _flipped;
              return Padding(
                padding: const EdgeInsets.all(24),
                child: _CardFace(
                  text: showBack ? card.back : card.front,
                  isBack: showBack,
                  onTap: () => setState(() => _flipped = !_flipped),
                ),
              );
            },
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            IconButton.filledTonal(
              tooltip: 'Previous card',
              iconSize: 28,
              icon: const Icon(Icons.chevron_left),
              onPressed: _index > 0 ? () => _goTo(_index - 1) : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Text(
                '${_index + 1} / $count',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            IconButton.filled(
              tooltip: 'Next card',
              iconSize: 28,
              icon: const Icon(Icons.chevron_right),
              onPressed: _index < count - 1 ? () => _goTo(_index + 1) : null,
            ),
          ],
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

class _CardFace extends StatelessWidget {
  const _CardFace({
    required this.text,
    required this.isBack,
    required this.onTap,
  });

  final String text;
  final bool isBack;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Card(
      color: isBack ? colors.tertiaryContainer : colors.primaryContainer,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Center(
            key: ValueKey(isBack),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isBack ? 'ANSWER' : 'QUESTION',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          color: isBack
                              ? colors.onTertiaryContainer
                              : colors.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    text,
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: isBack
                              ? colors.onTertiaryContainer
                              : colors.onPrimaryContainer,
                        ),
                  ),
                  const SizedBox(height: 16),
                  Icon(
                    Icons.touch_app_rounded,
                    size: 20,
                    color: (isBack
                            ? colors.onTertiaryContainer
                            : colors.onPrimaryContainer)
                        .withValues(alpha: 0.6),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
