import 'package:flutter/material.dart';

class CustomContentRenderer extends StatelessWidget {
  final String title;
  final String content;
  final List<SessionData> sessions;
  final BuildContext buildContext;

  const CustomContentRenderer({
    super.key,
    required this.title,
    required this.content,
    required this.sessions,
    required this.buildContext,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Main Content Section
        _buildContentSection(context),

        // Schedule Section if sessions exist
        if (sessions.isNotEmpty) ...[
          const SizedBox(height: 32),
          _buildScheduleSection(context),
        ],
      ],
    );
  }

  Widget _buildContentSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Main descriptive content
          SelectableText(
            content,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  fontFamily: 'Roboto',
                  fontSize: 16,
                  height: 1.8,
                  color: Theme.of(context).textTheme.bodyMedium?.color,
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleSection(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section Title
          Text(
            'Tournament Schedule',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  fontFamily: 'Poppins',
                ),
          ),
          const SizedBox(height: 20),

          // Sessions grouped by category
          ..._buildSessionGroups(context),
        ],
      ),
    );
  }

  List<Widget> _buildSessionGroups(BuildContext context) {
    final grouped = <String, List<SessionData>>{};

    for (var session in sessions) {
      grouped.putIfAbsent(session.category, () => []).add(session);
    }

    return grouped.entries.map((entry) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category Heading
          Padding(
            padding: const EdgeInsets.only(bottom: 12, top: 16),
            child: Text(
              entry.key,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    fontFamily: 'Poppins',
                    color: Theme.of(context).colorScheme.primary,
                  ),
            ),
          ),

          // Sessions in this category
          ...entry.value.map((session) => SessionCard(session: session)),

          const SizedBox(height: 8),
        ],
      );
    }).toList();
  }
}

// Session Card Widget
class SessionCard extends StatelessWidget {
  final SessionData session;

  const SessionCard({
    super.key,
    required this.session,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Session Number in Circle
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Theme.of(context).colorScheme.primary,
              ),
              child: Center(
                child: Text(
                  session.sessionNumber,
                  style: Theme.of(context).textTheme.labelLarge?.copyWith(
                        color: Theme.of(context).colorScheme.onPrimary,
                        fontWeight: FontWeight.w700,
                        fontFamily: 'Poppins',
                      ),
                ),
              ),
            ),
            const SizedBox(width: 16),

            // Event Details
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    session.eventName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                          fontFamily: 'Poppins',
                          fontSize: 15,
                        ),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    session.details,
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.outline,
                          fontFamily: 'Roboto',
                        ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),

            // Time/Date Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .primary
                    .withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.3),
                  width: 1,
                ),
              ),
              child: Text(
                session.timeDate,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Roboto',
                      fontSize: 12,
                    ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Data Model for Sessions
class SessionData {
  final String sessionNumber;
  final String eventName;
  final String details;
  final String timeDate;
  final String category;

  SessionData({
    required this.sessionNumber,
    required this.eventName,
    required this.details,
    required this.timeDate,
    required this.category,
  });
}
