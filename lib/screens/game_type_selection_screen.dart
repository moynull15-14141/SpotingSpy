import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/live_score_provider.dart';
import '../models/game_type_model.dart';

class GameTypeSelectionScreen extends StatefulWidget {
  const GameTypeSelectionScreen({super.key});

  @override
  State<GameTypeSelectionScreen> createState() =>
      _GameTypeSelectionScreenState();
}

class _GameTypeSelectionScreenState extends State<GameTypeSelectionScreen> {
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        context.read<LiveScoreProvider>().fetchGameTypes();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            // Text(
            //   'Select Sport',
            //   style: Theme.of(context).textTheme.headlineSmall?.copyWith(
            //         fontWeight: FontWeight.bold,
            //         fontFamily: 'Poppins',
            //       ),
            // ),
            // const SizedBox(height: 8),
            // Text(
            //   'Choose a sport to view live scores',
            //   style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            //         color: Theme.of(context).colorScheme.outline,
            //       ),
            // ),

            // Game Types Grid
            Consumer<LiveScoreProvider>(
              builder: (context, liveScoreProvider, _) {
                // Show loading state
                if (liveScoreProvider.isLoadingGameTypes) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: CircularProgressIndicator(
                        color: Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  );
                }

                final gameTypes = liveScoreProvider.gameTypes;

                if (gameTypes.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          Icon(
                            Icons.sports_outlined,
                            size: 64,
                            color: Theme.of(context).colorScheme.outline,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No sports available',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.0,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: gameTypes.length,
                  itemBuilder: (context, index) {
                    final gameType = gameTypes[index];
                    return _buildGameTypeCard(
                        context, gameType, liveScoreProvider);
                  },
                );
              },
            ),

            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildGameTypeCard(
    BuildContext context,
    GameType gameType,
    LiveScoreProvider provider,
  ) {
    return GestureDetector(
      // onTap: () {
      //   provider.selectSport(gameType.id);
      // },
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(
            color: Theme.of(context).colorScheme.outlineVariant,
            width: 0.5,
          ),
        ),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                Color(int.parse(gameType.color.replaceFirst('#', '0xFF'))),
                Color(int.parse(gameType.color.replaceFirst('#', '0xFF')))
                    .withValues(alpha: 0.7),
              ],
            ),
          ),
          child: Stack(
            children: [
              // Background gradient overlay
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withValues(alpha: 0.2),
                      ],
                    ),
                  ),
                ),
              ),

              // Content
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Emoji Icon
                    Text(
                      gameType.emoji,
                      style: const TextStyle(fontSize: 48),
                    ),
                    const SizedBox(height: 12),

                    // Sport Name
                    Text(
                      gameType.name,
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w700,
                            fontFamily: 'Poppins',
                          ),
                    ),
                    const SizedBox(height: 8),

                    // Match Count Badge
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.25),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${gameType.totalMatches} matches',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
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
