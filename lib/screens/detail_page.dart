import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../models/coffee_review.dart';
import '../models/menu_item.dart';
import '../providers.dart';
import '../utils/app_colors.dart';

class DetailPage extends ConsumerStatefulWidget {
  const DetailPage({super.key, required this.item});

  final MenuItem item;

  @override
  ConsumerState<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends ConsumerState<DetailPage> {
  int _qty = 1;
  String _selectedSize = 'Medium';

  static const _sizes = ['Medium', 'Large'];
  static const _sizeExtra = {'Medium': 0, 'Large': 150};

  int get _finalPrice =>
      (widget.item.priceValue + _sizeExtra[_selectedSize]!) * _qty;

  Future<void> _showReviewDialog() async {
    final reviewController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    var rating = 5;
    var isSubmitting = false;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: appBackground(context),
              title: const Text('Share review'),
              content: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TextFormField(
                      controller: reviewController,
                      minLines: 3,
                      maxLines: 5,
                      decoration: _fieldDecoration('Write a short review'),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Write a review first';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Text('Rating: $rating/5'),
                    Slider(
                      value: rating.toDouble(),
                      min: 1,
                      max: 5,
                      divisions: 4,
                      activeColor: kCaramel,
                      onChanged: (value) {
                        setDialogState(() {
                          rating = value.round();
                        });
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: isSubmitting
                      ? null
                      : () async {
                          if (!formKey.currentState!.validate()) {
                            return;
                          }

                          setDialogState(() {
                            isSubmitting = true;
                          });

                          final author =
                              ref.read(authProvider).currentUsername ?? 'Guest';
                          final error = await ref
                              .read(coffeeReviewRepositoryProvider)
                              .addReview(
                                coffee: widget.item,
                                authorName: author,
                                text: reviewController.text,
                                rating: rating,
                              );

                          if (!mounted) {
                            return;
                          }

                          if (error != null && dialogContext.mounted) {
                            setDialogState(() {
                              isSubmitting = false;
                            });
                          }

                          if (dialogContext.mounted && error == null) {
                            Navigator.of(dialogContext).pop();
                          }

                          ScaffoldMessenger.of(this.context).showSnackBar(
                            SnackBar(
                              content: Text(error ?? 'Review published.'),
                              backgroundColor:
                                  error == null ? kCaramel : Colors.redAccent,
                            ),
                          );
                        },
                  style: FilledButton.styleFrom(backgroundColor: kEspresso),
                  child: isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Post'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  InputDecoration _fieldDecoration(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: appCard(context),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kSand),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kSand),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: kCaramel),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reviewsAsync = ref.watch(coffeeReviewsProvider(widget.item.id));
    final firebaseStatus = ref.watch(firebaseBootstrapProvider);

    return Scaffold(
      backgroundColor: appBackground(context),
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            backgroundColor: kEspresso,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () {
                if (context.canPop()) {
                  context.pop();
                } else {
                  context.go('/');
                }
              },
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: Image.asset(
                widget.item.img,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: kSand,
                  child: const Icon(Icons.coffee, size: 80, color: kCaramel),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 130),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          widget.item.name,
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: appTextPrimary(context),
                          ),
                        ),
                      ),
                      Text(
                        '₸$_finalPrice',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: kCaramel,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    widget.item.category,
                    style: TextStyle(
                      fontSize: 15,
                      color: appTextSecondary(context),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'About',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: appTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.item.description,
                    style: TextStyle(
                      fontSize: 14,
                      color: appTextPrimary(context),
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Size',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: appTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: _sizes.map((size) {
                      final selected = _selectedSize == size;
                      return Expanded(
                        child: GestureDetector(
                          onTap: () => setState(() => _selectedSize = size),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            margin: const EdgeInsets.only(right: 8),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: selected ? kCaramel : kMilk,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                              color: selected ? kCaramel : appBorder(context),
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  size,
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: selected
                                        ? Colors.white
                                        : appTextPrimary(context),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 15,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  size == 'Large' ? '+₸150' : 'Base',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color:
                                        selected
                                            ? Colors.white70
                                            : appTextSecondary(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Details',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: appTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 10),
                  _detailRow(
                    Icons.local_cafe,
                    'Volume',
                    _selectedSize == 'Large' ? '400 ml' : '300 ml',
                  ),
                  _detailRow(Icons.timer, 'Prep time', '3 min'),
                  _detailRow(Icons.bolt, 'Calories', '~120 kcal'),
                  const SizedBox(height: 28),
                  Row(
                    children: [
                      Container(
                        decoration: BoxDecoration(
                          color: appSurface(context),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(color: appBorder(context)),
                        ),
                        child: Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 18),
                              color: kCaramel,
                              onPressed: _qty > 1
                                  ? () => setState(() => _qty--)
                                  : null,
                            ),
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 8),
                              child: Text(
                                '$_qty',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: appTextPrimary(context),
                                ),
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, size: 18),
                              color: kCaramel,
                              onPressed: () => setState(() => _qty++),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () async {
                            final messenger = ScaffoldMessenger.of(context);
                            final cart = ref.read(cartProvider.notifier);
                            for (var i = 0; i < _qty; i++) {
                              await cart.addToCart(widget.item);
                            }

                            if (!mounted) {
                              return;
                            }

                            messenger.showSnackBar(
                              SnackBar(
                                content:
                                    Text('${widget.item.name} added to cart!'),
                                backgroundColor: kCaramel,
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: kEspresso,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                          child: const Text(
                            'Add to Cart',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: appCard(context),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: appBorder(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Reviews',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: appTextPrimary(context),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            OutlinedButton(
                              onPressed: firebaseStatus.isInitialized
                                  ? _showReviewDialog
                                  : null,
                              style: OutlinedButton.styleFrom(
                                foregroundColor: kEspresso,
                                side: const BorderSide(color: kSand),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(18),
                                ),
                              ),
                              child: const Text('Write review'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        reviewsAsync.when(
                          loading: () => const Padding(
                            padding: EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: CircularProgressIndicator(color: kCaramel),
                            ),
                          ),
                          error: (_, __) => Text(
                            firebaseStatus.isInitialized
                                ? 'Unavailable'
                                : 'Offline',
                            style: const TextStyle(
                              color: Colors.redAccent,
                              height: 1.5,
                            ),
                          ),
                          data: (reviews) {
                            if (reviews.isEmpty) {
                              return Text(
                                firebaseStatus.isInitialized
                                    ? 'No reviews yet.'
                                    : 'Cloud reviews are unavailable.',
                                style: const TextStyle(
                                  color: kTextMid,
                                  height: 1.5,
                                ),
                              );
                            }

                            return Column(
                              children: [
                                for (final review in reviews)
                                  _MinimalReviewCard(review: review),
                              ],
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(icon, size: 18, color: kCaramel),
          const SizedBox(width: 10),
          Text('$label: ', style: const TextStyle(color: kTextMid)),
          Text(
            value,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: kTextDark,
            ),
          ),
        ],
      ),
    );
  }
}

class _MinimalReviewCard extends StatelessWidget {
  const _MinimalReviewCard({required this.review});

  final CoffeeReview review;

  @override
  Widget build(BuildContext context) {
    final formatter = DateFormat('dd MMM, HH:mm');

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.fromLTRB(0, 12, 0, 12),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(color: kSand),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  review.authorName,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: kTextDark,
                  ),
                ),
              ),
              Text(
                '${review.rating}/5',
                style: const TextStyle(
                  color: kCaramel,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            review.text,
            style: const TextStyle(
              color: kTextDark,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            formatter.format(review.createdAt),
            style: const TextStyle(
              color: kTextMid,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
