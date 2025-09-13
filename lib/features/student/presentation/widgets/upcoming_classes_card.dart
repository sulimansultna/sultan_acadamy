import 'package:flutter/material.dart';

class UpcomingClassesCard extends StatelessWidget {
  const UpcomingClassesCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.schedule,
                  color: Theme.of(context).colorScheme.primary,
                  size: 24,
                ),
                const SizedBox(width: 8),
                Text(
                  'Upcoming Classes',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildClassItem(
              context,
              'Mathematics',
              'Today, 2:00 PM - 3:00 PM',
              'Room 101',
              Colors.blue,
            ),
            const Divider(),
            _buildClassItem(
              context,
              'Physics',
              'Tomorrow, 10:00 AM - 11:00 AM',
              'Lab 205',
              Colors.green,
            ),
            const Divider(),
            _buildClassItem(
              context,
              'Chemistry',
              'Friday, 1:00 PM - 2:00 PM',
              'Lab 301',
              Colors.orange,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildClassItem(
    BuildContext context,
    String subject,
    String time,
    String location,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  subject,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w500,
                      ),
                ),
                const SizedBox(height: 2),
                Text(
                  time,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
                Text(
                  location,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.grey[600],
                      ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.notifications_outlined,
            color: Colors.grey[400],
            size: 20,
          ),
        ],
      ),
    );
  }
}
