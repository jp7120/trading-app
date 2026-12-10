import 'package:flutter/material.dart';

import '../../core/constants/instruments.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/live_quote_widgets.dart';
import '../../data/models/watchlist.dart';
import '../../data/repositories/trading_repository.dart';
import '../orders/order_ticket_screen.dart';

class WatchlistsScreen extends StatefulWidget {
  const WatchlistsScreen({super.key, required this.store});
  final TradingRepository store;

  @override
  State<WatchlistsScreen> createState() => _WatchlistsScreenState();
}

class _WatchlistsScreenState extends State<WatchlistsScreen> {
  String? _selectedId;

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.store,
    builder: (context, _) {
      final lists = widget.store.watchlists;
      if (lists.isEmpty) {
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'No watchlists yet',
                style: TextStyle(color: appMuted),
              ),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: () => _create(context),
                icon: const Icon(Icons.add),
                label: const Text('Create watchlist'),
              ),
            ],
          ),
        );
      }
      final selected = lists.firstWhere(
        (list) => list.id == _selectedId,
        orElse: () => lists.first,
      );
      if (selected.id != _selectedId) _selectedId = selected.id;
      return Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 20, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('YOUR WATCHLISTS', style: eyebrowTextStyle),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButton<String>(
                            value: selected.id,
                            isExpanded: true,
                            items: [
                              for (final list in lists)
                                DropdownMenuItem(
                                  value: list.id,
                                  child: Text(
                                    list.name,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                            ],
                            onChanged: (id) => setState(() => _selectedId = id),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconAction(
                      icon: Icons.edit_outlined,
                      label: 'Rename',
                      onPressed: () => _editName(context, selected),
                    ),
                    const SizedBox(width: 6),
                    IconAction(
                      icon: Icons.delete_outline,
                      label: 'Delete',
                      onPressed: () => _confirmDelete(context, selected),
                    ),
                    const SizedBox(width: 6),
                    IconAction(
                      icon: Icons.add,
                      label: 'Create',
                      filled: true,
                      onPressed: () => _create(context),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Text(
                      '${selected.symbols.length} STOCKS',
                      style: eyebrowTextStyle,
                    ),
                    const Spacer(),
                    TextButton.icon(
                      onPressed: () => _addStock(context, selected),
                      icon: const Icon(Icons.add, size: 17),
                      label: const Text('Add stocks'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: selected.symbols.isEmpty
                ? const EmptyState(
                    icon: Icons.bookmark_add_outlined,
                    title: 'A watchlist starts here',
                    message: 'Add stocks to keep their live prices close.',
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 20),
                    itemCount: selected.symbols.length,
                    onReorderItem: (oldIndex, newIndex) => runAction(
                      context,
                      widget.store.reorderWatchlist(
                        selected.id,
                        oldIndex,
                        newIndex,
                      ),
                    ),
                    itemBuilder: (context, index) {
                      final symbol = selected.symbols[index];
                      return Card(
                        key: ValueKey(symbol),
                        child: InstrumentRow(
                          store: widget.store,
                          symbol: symbol,
                          onTap: () =>
                              openTicket(context, widget.store, symbol),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Remove $symbol',
                                onPressed: () => runAction(
                                  context,
                                  widget.store.removeFromWatchlist(
                                    selected.id,
                                    symbol,
                                  ),
                                ),
                                icon: const Icon(
                                  Icons.close,
                                  size: 19,
                                  color: appMuted,
                                ),
                              ),
                              const Icon(Icons.drag_handle, color: appMuted),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      );
    },
  );

  Future<void> _create(BuildContext context) async {
    final name = await nameDialog(context, title: 'New watchlist');
    if (name == null || !context.mounted) return;
    await runAction(context, widget.store.createWatchlist(name));
    if (mounted && widget.store.watchlists.isNotEmpty) {
      setState(() => _selectedId = widget.store.watchlists.last.id);
    }
  }

  Future<void> _editName(BuildContext context, Watchlist list) async {
    final name = await nameDialog(
      context,
      title: 'Rename watchlist',
      initial: list.name,
    );
    if (name != null && context.mounted) {
      await runAction(context, widget.store.renameWatchlist(list.id, name));
    }
  }

  Future<void> _confirmDelete(BuildContext context, Watchlist list) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete watchlist?'),
        content: Text('“${list.name}” and its stock order will be removed.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await runAction(context, widget.store.deleteWatchlist(list.id));
    }
  }

  Future<void> _addStock(BuildContext context, Watchlist list) async {
    final available = instruments
        .where((instrument) => !list.symbols.contains(instrument.symbol))
        .toList();
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('All available stocks are already in this watchlist.'),
        ),
      );
      return;
    }
    final symbol = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 4, 20, 12),
              child: Text(
                'Add a stock',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
              ),
            ),
            for (final instrument in available)
              ListTile(
                title: Text(
                  instrument.symbol,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(instrument.name),
                trailing: const Icon(Icons.add_circle_outline),
                onTap: () => Navigator.pop(context, instrument.symbol),
              ),
          ],
        ),
      ),
    );
    if (symbol != null && context.mounted) {
      await runAction(context, widget.store.addToWatchlist(list.id, symbol));
    }
  }
}
