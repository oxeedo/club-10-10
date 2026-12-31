import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';
import 'outbox_item_screen.dart';
import 'outbox_receipt_screen.dart';

enum _OutboxFilter { queued, failed, drafts }

class OutboxScreen extends StatefulWidget {
  const OutboxScreen({super.key});

  @override
  State<OutboxScreen> createState() => _OutboxScreenState();
}

class _OutboxScreenState extends State<OutboxScreen> {
  static const _background = Color(0xFFFFF8EE);
  static const _wine = Color(0xFF8F292C);
  static const _muted = Color(0xFF76594D);
  static const _border = Color(0xFFE7CDB8);

  _OutboxFilter _filter = _OutboxFilter.queued;
  String? _selectedItem;

  List<_OutboxItem> get _items {
    switch (_filter) {
      case _OutboxFilter.queued:
        return const [
          _OutboxItem('Attendance check-in', 'Queued · Not received'),
        ];
      case _OutboxFilter.failed:
        return const [_OutboxItem('Field report', 'Failed · View reason')];
      case _OutboxFilter.drafts:
        return const [_OutboxItem('Meeting report', 'Draft · Not sent')];
    }
  }

  void _openQueuedItem() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OutboxItemScreen()),
    );
  }

  void _openReceivedItems() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OutboxReceiptScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _items;
    final selected = visibleItems.where((item) => item.title == _selectedItem);
    final itemToOpen = selected.isNotEmpty
        ? selected.first
        : visibleItems.isNotEmpty
        ? visibleItems.first
        : null;

    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 24, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: Image.asset(
                      'assets/img/logo-icon.png',
                      width: 30,
                      height: 30,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Text(
                    'Club 10:10',
                    style: TextStyle(
                      color: AppTheme.primary,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const Text(
                'Outbox',
                style: TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Drafts and submissions waiting to sync.',
                style: TextStyle(color: _muted, fontSize: 11),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 5,
                children: [
                  _OutboxFilterChip(
                    label: 'Queued',
                    selected: _filter == _OutboxFilter.queued,
                    onTap: () => setState(() {
                      _filter = _OutboxFilter.queued;
                      _selectedItem = null;
                    }),
                  ),
                  _OutboxFilterChip(
                    label: 'Failed',
                    selected: _filter == _OutboxFilter.failed,
                    onTap: () => setState(() {
                      _filter = _OutboxFilter.failed;
                      _selectedItem = null;
                    }),
                  ),
                  _OutboxFilterChip(
                    label: 'Drafts',
                    selected: _filter == _OutboxFilter.drafts,
                    onTap: () => setState(() {
                      _filter = _OutboxFilter.drafts;
                      _selectedItem = null;
                    }),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              ...visibleItems.map((item) {
                final isSelected = item.title == itemToOpen?.title;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: _OutboxEntryCard(
                    title: item.title,
                    subtitle: item.subtitle,
                    selected: isSelected,
                    onTap: () => setState(() => _selectedItem = item.title),
                  ),
                );
              }),
              _OutboxInfoRow(label: 'Last sync', value: 'Today, 09:42'),
              const Spacer(),
              _OutboxButton(
                label: 'Open queued item',
                filled: true,
                onPressed: itemToOpen == null ? null : _openQueuedItem,
              ),
              const SizedBox(height: 6),
              _OutboxButton(
                label: 'View received items',
                onPressed: _openReceivedItems,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutboxItem {
  const _OutboxItem(this.title, this.subtitle);

  final String title;
  final String subtitle;
}

class _OutboxFilterChip extends StatelessWidget {
  const _OutboxFilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF4E4D3),
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
          child: Text(
            label,
            style: TextStyle(
              color: selected
                  ? const Color(0xFF8F292C)
                  : const Color(0xFF76594D),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      ),
    );
  }
}

class _OutboxEntryCard extends StatelessWidget {
  const _OutboxEntryCard({
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 46,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            border: Border.all(
              color: selected
                  ? const Color(0xFF8F292C)
                  : const Color(0xFFE7CDB8),
            ),
            borderRadius: BorderRadius.circular(10),
          ),
          alignment: Alignment.centerLeft,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF3B211E),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: const TextStyle(color: Color(0xFF76594D), fontSize: 11),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OutboxInfoRow extends StatelessWidget {
  const _OutboxInfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 7),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFE7CDB8))),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF3B211E),
                fontSize: 12,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Color(0xFF76594D), fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

class _OutboxButton extends StatelessWidget {
  const _OutboxButton({
    required this.label,
    required this.onPressed,
    this.filled = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 48,
      child: filled
          ? ElevatedButton(
              style: ElevatedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                backgroundColor: const Color(0xFF8F292C),
                foregroundColor: Colors.white,
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            )
          : OutlinedButton(
              style: OutlinedButton.styleFrom(
                textStyle: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
                foregroundColor: const Color(0xFF8F292C),
                alignment: Alignment.centerLeft,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                side: const BorderSide(color: Color(0xFFE7CDB8)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(9),
                ),
              ),
              onPressed: onPressed,
              child: Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
    );
  }
}
