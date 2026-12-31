import 'package:flutter/material.dart';
import '../../models/earning_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/earnings_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';

class WithdrawalsScreen extends StatefulWidget {
  const WithdrawalsScreen({super.key});

  @override
  State<WithdrawalsScreen> createState() => _WithdrawalsScreenState();
}

class _WithdrawalsScreenState extends State<WithdrawalsScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EarningsProvider>().fetchWithdrawals(refresh: true);
    });
    _scroll.addListener(() {
      final p = context.read<EarningsProvider>();
      if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200 &&
          p.withdrawalsHasMore && !p.withdrawalsLoadingMore) {
        p.fetchWithdrawals();
      }
    });
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _showRequestPayoutSheet() {
    final provider = context.read<EarningsProvider>();
    final summary = provider.withdrawalSummary;
    if (summary == null) return;
    final balance = summary.availableBalance;
    final min = summary.minimumWithdrawal;
    final settings = context.read<SettingsProvider>();

    final amountCtrl = TextEditingController(text: balance.toStringAsFixed(2));
    final detailsCtrl = TextEditingController();
    final notesCtrl = TextEditingController();
    String selectedMethod = 'bank_transfer';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(ctx).viewInsets.bottom),
          child: Container(
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            padding: const EdgeInsets.all(24),
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppTheme.getTextColor(context).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text('Request Payout',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: AppTheme.getTextColor(context))),
                  const SizedBox(height: 4),
                  Text('Available: ${settings.formatPrice(balance)}',
                      style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 13)),
                  const SizedBox(height: 20),

                  // Method selector
                  Text('Payout Method',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.getTextColor(context))),
                  const SizedBox(height: 8),
                  Container(
                    decoration: BoxDecoration(
                      color: AppTheme.getBackgroundColor(context),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        _methodTile(setModalState, 'bank_transfer', 'Bank Transfer',
                            HugeIcons.strokeRoundedBank, selectedMethod,
                            (v) => selectedMethod = v),
                        _methodTile(setModalState, 'paypal', 'PayPal',
                            HugeIcons.strokeRoundedPaypal, selectedMethod,
                            (v) => selectedMethod = v),
                        _methodTile(setModalState, 'stripe', 'Stripe',
                            HugeIcons.strokeRoundedCreditCard, selectedMethod,
                            (v) => selectedMethod = v),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Amount
                  const Text('Amount',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: amountCtrl,
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    decoration: InputDecoration(
                      prefixText: '${settings.currencySymbol} ',
                      hintText: 'Min: ${settings.formatPrice(min)}',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Method details
                  const Text('Account / Details',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: detailsCtrl,
                    decoration: InputDecoration(
                      hintText: 'e.g. Bank account number, PayPal email...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Notes
                  const Text('Notes (optional)',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: notesCtrl,
                    maxLines: 2,
                    decoration: InputDecoration(
                      hintText: 'Any additional information...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    ),
                  ),
                  const SizedBox(height: 24),

                  Consumer<EarningsProvider>(
                    builder: (context2, p, child2) => SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: p.submitting
                            ? null
                            : () async {
                                final amount = double.tryParse(amountCtrl.text) ?? 0;
                                if (amount < min) {
                                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                                    content: Text(
                                        'Minimum withdrawal is ${settings.formatPrice(min)}'),
                                  ));
                                  return;
                                }
                                if (amount > balance) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Amount exceeds available balance')),
                                  );
                                  return;
                                }
                                final scaffoldMsg =
                                    ScaffoldMessenger.of(context);
                                final result = await p.submitWithdrawal(
                                  method: selectedMethod,
                                  amount: amount,
                                  methodDetails: detailsCtrl.text.trim(),
                                  notes: notesCtrl.text.trim(),
                                );
                                if (ctx.mounted) {
                                  Navigator.pop(ctx);
                                  scaffoldMsg.showSnackBar(
                                    SnackBar(
                                      content: Text(result['message']),
                                      backgroundColor:
                                          result['success'] == true ? Colors.black : Colors.red,
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF000000),
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14)),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: p.submitting
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                    color: Colors.white, strokeWidth: 2))
                            : const Text('Submit Request',
                                style: TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 16)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _methodTile(
    StateSetter setModalState,
    String value,
    String label,
    List<List<dynamic>> icon,
    String selected,
    Function(String) onSelect,
  ) {
    final isSelected = value == selected;
    return InkWell(
      onTap: () => setModalState(() => onSelect(value)),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            HugeIcon(
              icon: icon,
              color: isSelected ? const Color(0xFF000000) : AppTheme.getTextColor(context).withValues(alpha: 0.3),
              size: 20,
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: TextStyle(
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                color: isSelected ? AppTheme.primary : AppTheme.getTextColor(context).withValues(alpha: 0.8),
              ),
            ),
            const Spacer(),
            if (isSelected)
              Icon(Icons.check_circle, color: AppTheme.primary, size: 20),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Payouts', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        elevation: 0,
        actions: [
          IconButton(
            icon: HugeIcon(
                icon: HugeIcons.strokeRoundedAdd01,
                color: AppTheme.primary,
                size: 22),
            tooltip: 'Request Payout',
            onPressed: _showRequestPayoutSheet,
          ),
        ],
      ),
      floatingActionButton: Consumer<EarningsProvider>(
        builder: (context3, p, child3) {
          final summary = p.withdrawalSummary;
          if (summary == null) return const SizedBox.shrink();
          final available = summary.availableBalance;
          final min = summary.minimumWithdrawal;
          if (available < min) return const SizedBox.shrink();
          return FloatingActionButton.extended(
            onPressed: _showRequestPayoutSheet,
            backgroundColor: const Color(0xFF000000),
            icon: const HugeIcon(
                icon: HugeIcons.strokeRoundedMoneyBag01,
                color: Colors.white,
                size: 20),
            label: const Text('Request Payout',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          );
        },
      ),
      body: Consumer<EarningsProvider>(
        builder: (context, provider, _) {
          if (provider.withdrawalsLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.withdrawalsError != null && provider.withdrawals.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const HugeIcon(
                      icon: HugeIcons.strokeRoundedAlertCircle,
                      color: Colors.red,
                      size: 48),
                  const SizedBox(height: 12),
                  Text(provider.withdrawalsError ?? 'Error'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => provider.fetchWithdrawals(refresh: true),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final summary = provider.withdrawalSummary;
          final settings = context.watch<SettingsProvider>();

          return RefreshIndicator(
            onRefresh: () => provider.fetchWithdrawals(refresh: true),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Available',
                        settings.formatPrice(summary?.availableBalance ?? 0.0),
                        Colors.black,
                        HugeIcons.strokeRoundedWallet01,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        'Pending',
                        settings.formatPrice(summary?.pendingBalance ?? 0.0),
                        Colors.orange,
                        HugeIcons.strokeRoundedClock01,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _summaryCard(
                        'Completed',
                        '${summary?.completedCount ?? 0} payouts',
                        Colors.blue,
                        HugeIcons.strokeRoundedCheckmarkCircle01,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _summaryCard(
                        'In Progress',
                        '${summary?.pendingCount ?? 0} requests',
                        Colors.purple,
                        HugeIcons.strokeRoundedLoading01,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Text('Payout History',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context))),
                    const Spacer(),
                    Text('${provider.withdrawals.length} records',
                         style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 12)),
                  ],
                ),
                const SizedBox(height: 12),
                if (provider.withdrawals.isEmpty)
                  _buildEmptyWithdrawals()
                else
                  ...provider.withdrawals.map((w) => _buildWithdrawalCard(w, settings)),
                if (provider.withdrawalsLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                const SizedBox(height: 80),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _summaryCard(
      String label, String value, Color color, List<List<dynamic>> icon) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: HugeIcon(icon: icon, color: color, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value,
                    style: TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 13, color: color),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis),
                Text(label,
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6), fontSize: 11)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWithdrawalCard(WithdrawalModel w, SettingsProvider settings) {
    final status = w.status;
    final amount = w.amount;
    final method = w.method.replaceAll('_', ' ');

    Color statusColor;
    List<List<dynamic>> statusIcon;
    switch (status) {
      case 'completed':
        statusColor = Colors.black;
        statusIcon = HugeIcons.strokeRoundedCheckmarkCircle01;
        break;
      case 'processing':
        statusColor = Colors.blue;
        statusIcon = HugeIcons.strokeRoundedLoading01;
        break;
      case 'rejected':
        statusColor = Colors.red;
        statusIcon = HugeIcons.strokeRoundedCancelCircle;
        break;
      default:
        statusColor = Colors.orange;
        statusIcon = HugeIcons.strokeRoundedClock01;
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
              color: Theme.of(context).shadowColor.withValues(alpha: 0.03),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: HugeIcon(icon: statusIcon, color: statusColor, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      method.isEmpty ? 'Withdrawal' : 'Via ${_capitalize(method)}',
                      style: TextStyle(fontWeight: FontWeight.w600, fontSize: 14, color: AppTheme.getTextColor(context)),
                    ),
                    if (w.reference != null)
                      Text(w.reference!,
                          style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11)),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    settings.formatPrice(amount),
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 15, color: Colors.red),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      status.toUpperCase(),
                      style: TextStyle(
                          color: statusColor, fontSize: 9, fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ],
          ),
          if (w.requestedAt != null || w.createdAt.isNotEmpty) ...[
            const SizedBox(height: 8),
            const Divider(height: 1),
            const SizedBox(height: 8),
            Row(
              children: [
                HugeIcon(
                    icon: HugeIcons.strokeRoundedCalendar01,
                    color: AppTheme.getTextColor(context).withValues(alpha: 0.3),
                    size: 13),
                const SizedBox(width: 4),
                Text(
                  'Requested: ${_formatDate(w.requestedAt ?? w.createdAt)}',
                  style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11),
                ),
                if (w.processedAt != null) ...[
                  const SizedBox(width: 12),
                  HugeIcon(
                      icon: HugeIcons.strokeRoundedCheckmarkCircle01,
                      color: AppTheme.getTextColor(context).withValues(alpha: 0.3),
                      size: 13),
                  const SizedBox(width: 4),
                  Text(
                    'Processed: ${_formatDate(w.processedAt)}',
                    style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11),
                  ),
                ],
              ],
            ),
          ],
          if (w.adminNotes != null && w.adminNotes!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: AppTheme.getBackgroundColor(context),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  HugeIcon(
                      icon: HugeIcons.strokeRoundedInformationCircle,
                      color: AppTheme.getTextColor(context).withValues(alpha: 0.3),
                      size: 13),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(w.adminNotes!,
                        style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11)),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyWithdrawals() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            HugeIcon(
                icon: HugeIcons.strokeRoundedMoneyBag01, color: AppTheme.getTextColor(context).withValues(alpha: 0.2), size: 48),
            SizedBox(height: 12),
            Text('No payout requests yet', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 15)),
            SizedBox(height: 4),
            Text('Tap the button below to request your first payout',
                style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 12),
                textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }


  String _formatDate(dynamic dateStr) {
    if (dateStr == null) return '';
    try {
      final d = DateTime.parse(dateStr.toString());
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return dateStr.toString();
    }
  }

  String _capitalize(String s) =>
      s.isEmpty ? s : s[0].toUpperCase() + s.substring(1);
}
