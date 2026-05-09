import 'package:flutter/material.dart';
import '../models/menu_item.dart';
import '../utils/app_colors.dart';

class MenuCard extends StatelessWidget {
  final MenuItem item;
  final VoidCallback onTap;
  final int? likesCount;
  final bool isFavourite;

  const MenuCard({
    super.key,
    required this.item,
    required this.onTap,
    this.likesCount,
    this.isFavourite = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 150,
        margin: const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: appSurface(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: appBorder(context)),
        ),
        clipBehavior: Clip.hardEdge,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.asset(
              item.img,
              width: double.infinity,
              height: 100,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 100,
                color: appBorder(context),
                child: const Center(child: Icon(Icons.coffee, color: kCaramel)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: appTextPrimary(context),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(item.price,
                      style: const TextStyle(fontSize: 12, color: kCaramel)),
                  if (likesCount != null) ...[
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Icon(
                          isFavourite
                              ? Icons.favorite_rounded
                              : Icons.favorite_border_rounded,
                          size: 14,
                          color: isFavourite ? Colors.redAccent : kTextMid,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '$likesCount likes',
                          style: TextStyle(
                            fontSize: 11,
                            color: appTextSecondary(context),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
