import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'persian_digits.dart';

class CollectibleCard {
  const CollectibleCard(this.id, this.name, this.price);
  final String id;
  final String name;
  final int price;
  String asset(bool back) =>
      'assets/collectibles/${id}_${back ? 'back' : 'front'}.png';
}

const collectibleCards = [
  CollectibleCard('owl', 'جغد دانا', 10),
  CollectibleCard('dolphin', 'دلفین باهوش', 30),
  CollectibleCard('turtle', 'لاک‌پشت دریایی', 60),
  CollectibleCard('fox', 'روباه قرمز', 100),
  CollectibleCard('shark', 'کوسه سفید', 150),
  CollectibleCard('dragon', 'اژدهای سه‌سر', 210),
  CollectibleCard('trex', 'تیرکس', 280),
  CollectibleCard('eagle', 'عقاب طلایی', 360),
  CollectibleCard('panda', 'پاندا', 450),
  CollectibleCard('wolf', 'گرگ نقره‌ای', 550),
];

Set<String> ownedCards(SharedPreferences prefs) =>
    (prefs.getStringList('owned_collectible_cards') ?? const <String>[])
        .toSet();

// Cards purchased before prices were updated retain their original cost.
const _legacyPrices = {'owl': 10, 'dolphin': 15, 'turtle': 20, 'fox': 25};

Map<String, dynamic> _paidPrices(SharedPreferences prefs) {
  final raw = prefs.getString('collectible_paid_prices');
  if (raw == null) return {};
  try {
    return jsonDecode(raw) as Map<String, dynamic>;
  } on FormatException {
    return {};
  } on TypeError {
    return {};
  }
}

int coinBalance(SharedPreferences prefs) {
  final owned = ownedCards(prefs);
  final paid = _paidPrices(prefs);
  final earned = prefs.getStringList('earned_coins')?.length ?? 0;
  final spent = collectibleCards
      .where((card) => owned.contains(card.id))
      .fold<int>(
        0,
        (sum, card) =>
            sum +
            (paid[card.id] as int? ?? _legacyPrices[card.id] ?? card.price),
      );
  return earned - spent;
}

const _muted = ColorFilter.matrix(<double>[
  .2126,
  .7152,
  .0722,
  0,
  0,
  .2126,
  .7152,
  .0722,
  0,
  0,
  .2126,
  .7152,
  .0722,
  0,
  0,
  0,
  0,
  0,
  1,
  0,
]);

class CollectibleCollection extends StatefulWidget {
  const CollectibleCollection({
    required this.prefs,
    required this.onChanged,
    super.key,
  });
  final SharedPreferences prefs;
  final VoidCallback onChanged;

  @override
  State<CollectibleCollection> createState() => _CollectibleCollectionState();
}

class _CollectibleCollectionState extends State<CollectibleCollection> {
  @override
  Widget build(BuildContext context) {
    final owned = ownedCards(widget.prefs);
    final count = collectibleCards
        .where((card) => owned.contains(card.id))
        .length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'کارت‌های من',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF17324D),
                ),
              ),
            ),
            Text(
              '${persianDigits(count.toString())} از ${persianDigits(collectibleCards.length.toString())}',
              style: const TextStyle(fontSize: 14, color: Color(0xFF526879)),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'یادگارهای مسیر یادگیری‌ات',
          style: TextStyle(fontSize: 13, color: Color(0xFF526879)),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) => Wrap(
            spacing: 12,
            runSpacing: 16,
            children: [
              for (final card in collectibleCards)
                SizedBox(
                  width: (constraints.maxWidth - 12) / 2,
                  child: _tile(card, owned.contains(card.id)),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _tile(CollectibleCard card, bool owned) => InkWell(
    borderRadius: BorderRadius.circular(16),
    onTap: () async {
      await showDialog<void>(
        context: context,
        builder: (context) => _CardDialog(card: card, prefs: widget.prefs),
      );
      if (mounted) {
        setState(() {});
        widget.onChanged();
      }
    },
    child: Column(
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: AspectRatio(
                aspectRatio: .70,
                child: ColorFiltered(
                  colorFilter: owned
                      ? const ColorFilter.mode(
                          Colors.transparent,
                          BlendMode.dst,
                        )
                      : _muted,
                  child: Image.asset(
                    card.asset(false),
                    fit: BoxFit.fill,
                    semanticLabel: card.name,
                  ),
                ),
              ),
            ),
            if (!owned)
              const CircleAvatar(
                radius: 20,
                backgroundColor: Color(0xDD17324D),
                child: Icon(
                  Icons.lock_outline_rounded,
                  color: Colors.white,
                  size: 22,
                ),
              ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          card.name,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
        ),
        Text(
          owned ? 'خریداری شد' : '${persianDigits(card.price.toString())} سکه',
          style: const TextStyle(fontSize: 13, color: Color(0xFF526879)),
        ),
      ],
    ),
  );
}

class _CardDialog extends StatefulWidget {
  const _CardDialog({required this.card, required this.prefs});
  final CollectibleCard card;
  final SharedPreferences prefs;

  @override
  State<_CardDialog> createState() => _CardDialogState();
}

class _CardDialogState extends State<_CardDialog> {
  bool back = false;
  bool buying = false;
  String? error;

  Future<void> _buy() async {
    final owned = ownedCards(widget.prefs);
    if (buying ||
        owned.contains(widget.card.id) ||
        coinBalance(widget.prefs) < widget.card.price)
      return;
    setState(() {
      buying = true;
      error = null;
    });
    owned.add(widget.card.id);
    try {
      final paid = _paidPrices(widget.prefs)
        ..[widget.card.id] = widget.card.price;
      final savedPrice = await widget.prefs.setString(
        'collectible_paid_prices',
        jsonEncode(paid),
      );
      if (!savedPrice) throw StateError('Could not save price');
      final saved = await widget.prefs.setStringList(
        'owned_collectible_cards',
        owned.toList(),
      );
      if (!saved) throw StateError('Could not save card');
    } catch (_) {
      if (mounted) setState(() => error = 'ذخیره انجام نشد. دوباره تلاش کن.');
    }
    if (mounted)
      setState(() {
        buying = false;
      });
  }

  @override
  Widget build(BuildContext context) {
    final owned = ownedCards(widget.prefs).contains(widget.card.id);
    final balance = coinBalance(widget.prefs);
    return AlertDialog(
      content: SizedBox(
        width: 320,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                button: true,
                label: back ? 'نمایش روی کارت' : 'نمایش پشت کارت',
                child: GestureDetector(
                  key: const ValueKey('flip-card'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => setState(() => back = !back),
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: back ? math.pi : 0),
                    duration: const Duration(milliseconds: 400),
                    curve: Curves.easeInOut,
                    builder: (context, angle, child) {
                      final showBack = angle >= math.pi / 2;
                      return Transform(
                        alignment: Alignment.center,
                        transform: Matrix4.identity()
                          ..setEntry(3, 2, .001)
                          ..rotateY(angle - (showBack ? math.pi : 0)),
                        child: SizedBox(
                          width: math.min(
                            300.0,
                            MediaQuery.sizeOf(context).height * .46 * .70,
                          ),
                          height: math.min(
                            300.0 / .70,
                            MediaQuery.sizeOf(context).height * .46,
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: ColorFiltered(
                              colorFilter: owned
                                  ? const ColorFilter.mode(
                                      Colors.transparent,
                                      BlendMode.dst,
                                    )
                                  : _muted,
                              child: Image.asset(
                                widget.card.asset(showBack),
                                fit: BoxFit.fill,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextButton.icon(
                onPressed: () => setState(() => back = !back),
                icon: const Icon(Icons.flip_rounded),
                label: Text(back ? 'روی کارت' : 'پشت کارت'),
              ),
              if (!owned) ...[
                Text(
                  'قیمت: ${persianDigits(widget.card.price.toString())} سکه',
                ),
                if (balance < widget.card.price)
                  const Text(
                    'سکه کافی نیست',
                    style: TextStyle(color: Color(0xFF8A4A15)),
                  ),
              ] else
                const Text('کارت برای توست'),
              if (error != null) Text(error!),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('بستن'),
        ),
        if (!owned)
          FilledButton(
            onPressed: buying || balance < widget.card.price ? null : _buy,
            child: const Text('خرید کارت'),
          ),
      ],
    );
  }
}
