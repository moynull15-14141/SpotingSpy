import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/live_score_provider.dart';

class ScoreDetailScreen extends StatefulWidget {
  final String matchId;

  const ScoreDetailScreen({
    super.key,
    required this.matchId,
  });

  @override
  State<ScoreDetailScreen> createState() => _ScoreDetailScreenState();
}

class _ScoreDetailScreenState extends State<ScoreDetailScreen> {
  late LiveScoreProvider _liveScoreProvider;
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _liveScoreProvider = context.read<LiveScoreProvider>();
    if (!_hasInitialized) {
      _hasInitialized = true;
      _liveScoreProvider.fetchMatchDetail(widget.matchId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Match Details'),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Consumer<LiveScoreProvider>(
        builder: (context, liveScoreProvider, _) {
          // Show loading state
          if (liveScoreProvider.isLoadingDetails) {
            return _buildLoadingState();
          }

          // Show error state
          if (liveScoreProvider.error != null &&
              liveScoreProvider.selectedMatchDetail == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Theme.of(context).colorScheme.error,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Failed to load match details',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    liveScoreProvider.error ?? 'Unknown error',
                    style: Theme.of(context).textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      liveScoreProvider.fetchMatchDetail(widget.matchId);
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final matchDetail = liveScoreProvider.selectedMatchDetail;
          if (matchDetail == null) {
            return const Center(
              child: Text('No data available'),
            );
          }

          final match = matchDetail.match;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),

                  // Match Header with Score
                  _buildMatchHeader(context, match),

                  const SizedBox(height: 24),

                  // Match Info Section
                  _buildMatchInfoSection(context, matchDetail),

                  const SizedBox(height: 24),

                  // Ball-by-Ball or Events Section
                  if (match.sport.toLowerCase().contains('cricket') &&
                      matchDetail.ballUpdates.isNotEmpty)
                    _buildBallByBallSection(context, matchDetail)
                  else if (matchDetail.ballUpdates.isNotEmpty)
                    _buildEventTimeline(context, matchDetail),

                  const SizedBox(height: 24),

                  // Team Lineups Section
                  if (matchDetail.team1Lineup != null)
                    _buildLineupSection(
                        context, 'Team 1', matchDetail.team1Lineup!),

                  if (matchDetail.team2Lineup != null) ...[
                    const SizedBox(height: 24),
                    _buildLineupSection(
                        context, 'Team 2', matchDetail.team2Lineup!),
                  ],

                  const SizedBox(height: 24),

                  // Venue & Conditions Section
                  _buildVenueSection(context, matchDetail),

                  const SizedBox(height: 24),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoadingState() {
    return ListView(
      children: [
        const SizedBox(height: 24),
        _buildShimmerBox(300, 150),
        const SizedBox(height: 24),
        _buildShimmerBox(350, 100),
        const SizedBox(height: 24),
        _buildShimmerBox(350, 200),
      ],
    );
  }

  Widget _buildShimmerBox(double width, double height) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: Colors.grey[300],
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget _buildMatchHeader(BuildContext context, var match) {
    if (match == null) {
      return const Center(child: Text('No match data available'));
    }
    final isLive = match.statusShort == 'Live';

    // Defensive: fallback for missing fields
    final team1 = match.team1 ?? 'Team 1';
    final team2 = match.team2 ?? 'Team 2';
    final score1 = match.score1 ?? '-';
    final score2 = match.score2 ?? '-';
    final team1Logo = match.team1Logo ?? '';
    final team2Logo = match.team2Logo ?? '';
    final matchType = match.matchType ?? '';
    final league = match.league ?? '';
    final statusShort = match.statusShort ?? '';

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isLive
                ? [
                    Colors.red.withValues(alpha: 0.1),
                    Colors.orange.withValues(alpha: 0.05),
                  ]
                : [
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.1),
                    Theme.of(context)
                        .colorScheme
                        .primary
                        .withValues(alpha: 0.05),
                  ],
          ),
        ),
        child: Column(
          children: [
            // Match Type & Status
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '$matchType • $league',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Roboto',
                        fontWeight: FontWeight.w500,
                      ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: isLive
                        ? Colors.red
                        : statusShort == 'Upcoming'
                            ? Colors.orange
                            : Colors.green,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (isLive)
                        Container(
                          width: 6,
                          height: 6,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                          ),
                          margin: const EdgeInsets.only(right: 4),
                        ),
                      Text(
                        statusShort,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Score
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Team 1
                Column(
                  children: [
                    Text(
                      team1Logo,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      team1,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      score1,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w800,
                            color: isLive
                                ? Colors.red
                                : Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),

                // VS
                Text(
                  'vs',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),

                // Team 2
                Column(
                  children: [
                    Text(
                      team2Logo,
                      style: const TextStyle(fontSize: 28),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      team2,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      score2,
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w800,
                            color: isLive
                                ? Colors.red
                                : Theme.of(context).colorScheme.primary,
                          ),
                    ),
                  ],
                ),
              ],
            ),

            if (match.overs != null && match.overs != '') ...[
              const SizedBox(height: 16),
              Text(
                'Overs: ${match.overs}',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMatchInfoSection(BuildContext context, var matchDetail) {
    final venue = matchDetail.venue;
    final toss = matchDetail.tossInfo;

    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Match Information',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            if (venue != null) ...[
              _buildInfoRow(
                context,
                'Venue',
                venue,
              ),
              const SizedBox(height: 12),
            ],
            if (toss != null) ...[
              _buildInfoRow(
                context,
                'Toss',
                toss,
              ),
              const SizedBox(height: 12),
            ],
            if (matchDetail.condition != null)
              _buildInfoRow(
                context,
                'Conditions',
                matchDetail.condition ?? 'N/A',
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
                fontFamily: 'Roboto',
              ),
        ),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.end,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  fontFamily: 'Poppins',
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildBallByBallSection(BuildContext context, var matchDetail) {
    final ballUpdates = matchDetail.ballUpdates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Ball-by-Ball Updates',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: ballUpdates.length,
          itemBuilder: (context, index) {
            final update = ballUpdates[index];
            return _buildBallUpdateCard(context, update, index);
          },
        ),
      ],
    );
  }

  Widget _buildBallUpdateCard(BuildContext context, var update, int index) {
    final isWicket = update.isWicket;

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      color: isWicket
          ? Colors.red.withValues(alpha: 0.1)
          : Colors.green.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Over ${update.over}.${update.ball}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '${update.runs} run${update.runs != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              '${update.bowler} to ${update.batter}',
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'Roboto',
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            if (update.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                update.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
            if (isWicket) ...[
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  'WICKET: ${update.wicketType}',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildEventTimeline(BuildContext context, var matchDetail) {
    final events = matchDetail.ballUpdates;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Match Events',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 16),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: events.length,
          itemBuilder: (context, index) {
            final event = events[index];
            return _buildEventCard(context, event, index);
          },
        ),
      ],
    );
  }

  Widget _buildEventCard(BuildContext context, var event, int index) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Minute ${event.ball}",
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Text(
                  '${event.runs} goal${event.runs != 1 ? 's' : ''}',
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        fontFamily: 'Poppins',
                        fontWeight: FontWeight.w600,
                        color: Colors.green,
                      ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              event.bowler,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    fontFamily: 'Roboto',
                    color: Theme.of(context).colorScheme.outline,
                  ),
            ),
            if (event.description.isNotEmpty) ...[
              const SizedBox(height: 8),
              Text(
                event.description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      fontFamily: 'Roboto',
                      fontWeight: FontWeight.w500,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildLineupSection(
      BuildContext context, String teamLabel, var lineUp) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$teamLabel Lineup',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
        ),
        const SizedBox(height: 12),
        Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(
              color: Theme.of(context).colorScheme.outlineVariant,
              width: 0.5,
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (lineUp.captain != null)
                  _buildPlayerRow(context, lineUp.captain!, 'C', Colors.blue),
                if (lineUp.wicketkeeper != null) ...[
                  const Divider(),
                  _buildPlayerRow(
                      context, lineUp.wicketkeeper!, 'WK', Colors.orange),
                ],
                if (lineUp.players.isNotEmpty) ...[
                  const Divider(),
                  Text(
                    'Squad',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Theme.of(context).colorScheme.outline,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: lineUp.players
                        .map((player) => Chip(
                              label: Text(player),
                              backgroundColor: Theme.of(context)
                                  .colorScheme
                                  .primary
                                  .withValues(alpha: 0.1),
                            ))
                        .toList(),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPlayerRow(
    BuildContext context,
    String playerName,
    String role,
    Color roleColor,
  ) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: roleColor,
            borderRadius: BorderRadius.circular(4),
          ),
          child: Text(
            role,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          playerName,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                fontFamily: 'Poppins',
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }

  Widget _buildVenueSection(BuildContext context, var matchDetail) {
    return Card(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 0.5,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Venue Details',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFamily: 'Poppins',
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  color: Theme.of(context).colorScheme.primary,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    matchDetail.venue ?? 'N/A',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          fontFamily: 'Poppins',
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
            if (matchDetail.condition != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(
                    Icons.cloud_outlined,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      matchDetail.condition!,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            fontFamily: 'Poppins',
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
