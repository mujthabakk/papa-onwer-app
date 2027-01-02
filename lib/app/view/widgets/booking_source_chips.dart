import 'package:flutter/material.dart';

/// Small labels that say where a booking came from (Papa Bear app,
/// Phone booking, Walk-in) and who it is for (Gents, Ladies, Kids, Family).
class BookingSourceChips extends StatelessWidget {
  const BookingSourceChips({
    super.key,
    required this.isCrm,
    required this.sourceLabel,
    this.bookingForLabel,
  });

  final bool isCrm;
  final String sourceLabel;
  final String? bookingForLabel;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 6,
      runSpacing: 4,
      children: [
        _chip(
          sourceLabel,
          isCrm ? Icons.storefront_outlined : Icons.phone_iphone,
          isCrm ? Colors.deepPurple : Colors.teal,
        ),
        if (bookingForLabel != null)
          _chip(bookingForLabel!, Icons.people_outline, Colors.blueGrey),
      ],
    );
  }

  Widget _chip(String text, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(fontFamily: 'medium', fontSize: 11, color: color),
          ),
        ],
      ),
    );
  }
}
