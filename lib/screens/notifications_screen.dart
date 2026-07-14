import 'package:flutter/material.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).primaryColor;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: isDark ? Colors.white : Colors.black87),
        title: Text(
          'Notifications',
          style: TextStyle(
            color: isDark ? Colors.white : Colors.black87,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(20),
        itemCount: 4, // Dummy count
        itemBuilder: (context, index) {
          final isUnread = index < 2;
          return Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: isUnread ? Theme.of(context).cardColor : (isDark ? Colors.grey.shade900 : Colors.grey.shade100),
              borderRadius: BorderRadius.circular(16),
              border: isUnread ? Border.all(color: primary.withValues(alpha: 0.3), width: 1) : null,
              boxShadow: isUnread && !isDark ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                )
              ] : null,
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              leading: CircleAvatar(
                backgroundColor: primary.withValues(alpha: 0.1),
                child: Icon(
                  index % 2 == 0 ? Icons.check_circle_outline : Icons.work_outline,
                  color: primary,
                ),
              ),
              title: Text(
                index % 2 == 0 ? 'Application Viewed' : 'New Job Match',
                style: TextStyle(
                  fontWeight: isUnread ? FontWeight.bold : FontWeight.normal,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  index % 2 == 0 
                      ? 'Tech Corp has viewed your application for Senior Developer.' 
                      : 'We found a new job that matches your profile: Flutter Engineer at Startup Inc.',
                  style: TextStyle(fontSize: 13, color: isDark ? Colors.grey.shade400 : Colors.grey.shade700),
                ),
              ),
              trailing: isUnread 
                  ? Container(width: 10, height: 10, decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle))
                  : null,
            ),
          );
        },
      ),
    );
  }
}
