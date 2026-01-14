// FILE: lib/widgets/item_card.dart

import 'package:flutter/material.dart';
import 'dart:io';
import '../models/item_model.dart';

class ItemCard extends StatelessWidget {
  final Item item;
  final VoidCallback onTap;

  const ItemCard({super.key, required this.item, required this.onTap});

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Electronics':
        return Icons.laptop;
      case 'Office':
        return Icons.print;
      case 'Accessories':
        return Icons.mouse;
      case 'Supplies':
        return Icons.inventory_2;
      default:
        return Icons.inventory_2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Row(
            children: [
              // FOTO atau ICON
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: Color(0xFFE8EEF7),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: item.imagePath != null && item.imagePath!.isNotEmpty
                      ? Image.file(
                          File(item.imagePath!),
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Icon(
                              _getCategoryIcon(item.category),
                              color: Color(0xFF5B7FC7),
                            );
                          },
                        )
                      : Icon(
                          _getCategoryIcon(item.category),
                          color: Color(0xFF5B7FC7),
                        ),
                ),
              ),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    SizedBox(height: 4),
                    Row(
                      children: [
                        Text(
                          '${item.quantity} pcs',
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        Text(' • ', style: TextStyle(color: Colors.grey)),
                        Text(
                          item.location,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                        Text(' • ', style: TextStyle(color: Colors.grey)),
                        Text(
                          item.category,
                          style: TextStyle(color: Colors.grey[600], fontSize: 13),
                        ),
                      ],
                    ),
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