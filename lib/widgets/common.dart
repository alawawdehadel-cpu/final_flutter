import 'package:flutter/material.dart';

import '../logic/recommendation_engine.dart';

// Opens a new screen.
void openScreen(BuildContext context, Widget screen) {
  Navigator.push(context, MaterialPageRoute(builder: (context) => screen));
}

// Shows a short message at the bottom of the screen.
void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context).hideCurrentSnackBar();
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
}

// Asks "Are you sure?" before deleting. Returns true if the user said yes.
Future<bool> confirmDelete(BuildContext context, String title, String message) async {
  bool? answer = await showDialog<bool>(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      );
    },
  );
  return answer == true;
}

// The title of a section, with an optional button on the right.
class SectionTitle extends StatelessWidget {
  final String title;
  final String? buttonText;
  final VoidCallback? onPressed;

  const SectionTitle({super.key, required this.title, this.buttonText, this.onPressed});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
          ),
          if (buttonText != null) TextButton(onPressed: onPressed, child: Text(buttonText!)),
        ],
      ),
    );
  }
}

// A small colored box with an icon and a message (for info, warnings and errors).
class InfoBox extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color color;
  final Widget? button;

  const InfoBox({super.key, required this.icon, required this.text, required this.color, this.button});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(color: color))),
          if (button != null) button!,
        ],
      ),
    );
  }
}

// Shown when a list is empty (or when something went wrong).
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onPressed;

  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    required this.message,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          Text(title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(message, textAlign: TextAlign.center, style: const TextStyle(color: Colors.grey)),
          if (buttonText != null) const SizedBox(height: 16),
          if (buttonText != null) FilledButton(onPressed: onPressed, child: Text(buttonText!)),
        ],
      ),
    );
  }
}

// A recommendation card: colored title + explanation.
class RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;

  const RecommendationCard({super.key, required this.recommendation});

  @override
  Widget build(BuildContext context) {
    Color color = statusColor(recommendation.title);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(statusIcon(recommendation.title), color: color, size: 20),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    recommendation.title,
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(recommendation.text),
          ],
        ),
      ),
    );
  }
}
