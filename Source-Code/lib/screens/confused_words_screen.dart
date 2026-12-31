import 'package:material_ui/material_ui.dart';

import '../models/confused_pair.dart';
import '../providers/wordwise_controller.dart';
import '../widgets/confused_pair_card.dart';
import '../widgets/empty_state.dart';

class ConfusedWordsScreen extends StatefulWidget {
  const ConfusedWordsScreen({super.key, required this.controller});

  final WordWiseController controller;

  @override
  State<ConfusedWordsScreen> createState() => _ConfusedWordsScreenState();
}

class _ConfusedWordsScreenState extends State<ConfusedWordsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  bool _savedOnly = false;
  bool _unmasteredOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<ConfusedPair> get _filteredPairs {
    final q = _query.trim().toLowerCase();
    return widget.controller.pairs.where((pair) {
      if (_savedOnly && !widget.controller.isPairBookmarked(pair.id)) return false;
      if (_unmasteredOnly && widget.controller.isPairMastered(pair.id)) return false;
      if (q.isEmpty) return true;
      return pair.title.toLowerCase().contains(q) ||
          pair.category.toLowerCase().contains(q) ||
          pair.memoryTrick.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final pairs = _filteredPairs;
    final masteredCount = widget.controller.progress.masteredPairIds.length;
    final totalCount = widget.controller.pairs.length;

    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Confused Words',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                ),
                Text(
                  '$masteredCount of $totalCount pairs mastered',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value),
                  decoration: InputDecoration(
                    hintText: 'Search pairs (e.g. affect, principal)...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                            icon: const Icon(Icons.close_rounded),
                          ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    FilterChip(
                      label: const Text('Saved'),
                      selected: _savedOnly,
                      avatar: const Icon(Icons.bookmark_rounded, size: 16),
                      onSelected: (v) => setState(() => _savedOnly = v),
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: const Text('To learn'),
                      selected: _unmasteredOnly,
                      onSelected: (v) => setState(() => _unmasteredOnly = v),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: pairs.isEmpty
                ? EmptyState(
                    icon: Icons.compare_arrows_rounded,
                    title: 'No pairs found',
                    message: 'Try clearing your search or filter selections.',
                    actionLabel: 'Show all pairs',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _savedOnly = false;
                        _unmasteredOnly = false;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 110),
                    itemCount: pairs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final pair = pairs[index];
                      return ConfusedPairCard(
                        pair: pair,
                        isMastered: widget.controller.isPairMastered(pair.id),
                        isBookmarked: widget.controller.isPairBookmarked(pair.id),
                        onToggleMastered: () => widget.controller.togglePairMastered(pair.id),
                        onToggleBookmark: () => widget.controller.togglePairBookmark(pair.id),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
