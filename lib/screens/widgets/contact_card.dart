import 'package:flutter/material.dart';

import '../models/contact_model.dart';
import '../services/storage_info_services.dart';

class ContactCard extends StatelessWidget {
  final ComexVisitor visitor;

  const ContactCard({super.key, required this.visitor});

  @override
  Widget build(BuildContext context) {

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.blueGrey.withOpacity(0.08),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(color: Colors.blue.shade50, width: 1),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    visitor.visitorName ?? '',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1976D2),
                    ),
                    maxLines: 1,
                  ),
                ),
                visitor.registeredDate == null
                    ? SizedBox()
                    : Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.calendar_today,
                              size: 13,
                              color: Colors.blue.shade700,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              _formatDate(visitor.registeredDate!),
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: Colors.blue.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
              ],
            ),

            const SizedBox(height: 10),

            Row(
              children: [
                Icon(
                  Icons.business_center,
                  size: 16,
                  color: Colors.blue.shade700,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    visitor.companyName ?? '',
                    style: TextStyle(
                      fontSize: 15,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
                if (visitor.interestDesc != null)
                  Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xFF0F9D58).withOpacity(0.1),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(visitor.interestDesc ?? '',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F9D58),
                          ),
                        ),
                      ),
              ],
            ),

            const SizedBox(height: 12),
            Divider(height: 1, color: Colors.grey.shade200),
            const SizedBox(height: 8),

            if (visitor.email != null)
              _buildInfoRow(Icons.email_outlined, visitor.email ?? ''),
            if (visitor.phoneNumber != null && visitor.phoneNumber!.isNotEmpty)
              _buildInfoRow(
                Icons.phone_iphone_outlined,
                visitor.phoneNumber ?? '',
              ),
            if (visitor.addressofAttendee != null &&
                visitor.addressofAttendee!.isNotEmpty)
              _buildInfoRow(
                Icons.location_on_outlined,
                visitor.addressofAttendee!,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String text) {
    final iconColor = _getIconColor(icon);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 15, color: iconColor),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 14,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);

    // Show relative time for recent dates
    if (difference.inDays == 0) {
      return 'Today';
    } else if (difference.inDays == 1) {
      return 'Yesterday';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}d ago';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  Color _getIconColor(IconData icon) {
    switch (icon) {
      case Icons.email_outlined:
        return const Color(0xFFEA4335); // Gmail Red
      case Icons.phone_iphone_outlined:
        return const Color(0xFF34A853); // Google Green
      case Icons.location_on_outlined:
        return const Color(0xFFFBBC05); // Google Yellow
      case Icons.comment_outlined:
        return const Color(0xFF673AB7); // Deep Purple
      default:
        return const Color(0xFF1976D2); // Material Blue
    }
  }
}
