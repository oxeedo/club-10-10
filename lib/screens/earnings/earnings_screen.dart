import 'package:flutter/material.dart';
import '../../models/earning_model.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:provider/provider.dart';
import '../../providers/earnings_provider.dart';
import '../../providers/settings_provider.dart';
import '../../theme/app_theme.dart';
import 'withdrawals_screen.dart';

class EarningsScreen extends StatefulWidget {
  const EarningsScreen({super.key});

  @override
  State<EarningsScreen> createState() => _EarningsScreenState();
}

class _EarningsScreenState extends State<EarningsScreen> {
  final ScrollController _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<EarningsProvider>().fetchEarnings(refresh: true);
    });
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scroll.position.pixels >= _scroll.position.maxScrollExtent - 200) {
      final p = context.read<EarningsProvider>();
      if (p.hasMore && !p.isLoadingMore) p.fetchEarnings();
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.getBackgroundColor(context),
      appBar: AppBar(
        title: Text('Earnings', style: TextStyle(fontWeight: FontWeight.bold, color: AppTheme.getTextColor(context))),
        backgroundColor: Theme.of(context).cardColor,
        iconTheme: IconThemeData(color: AppTheme.getTextColor(context)),
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const WithdrawalsScreen()),
            ),
            icon: const HugeIcon(
              icon: HugeIcons.strokeRoundedMoneyBag01,
              color: Color(0xFF000000),
              size: 18,
            ),
            label: const Text('Payouts', style: TextStyle(color: Color(0xFF000000), fontWeight: FontWeight.w600)),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Consumer<EarningsProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          if (provider.error != null && provider.stats == null) {
            return _buildError(provider);
          }
          return RefreshIndicator(
            onRefresh: () => provider.fetchEarnings(refresh: true),
            child: ListView(
              controller: _scroll,
              padding: const EdgeInsets.all(16),
              children: [
                _buildBalanceCard(provider.stats),
                _buildStatsGrid(provider.stats),
                _buildChartCard(provider.monthlyChart),
                const SizedBox(height: 10),
                _buildTransactionsHeader(provider),
                const SizedBox(height: 2),
                ...provider.transactions.map((t) => _buildTransactionTile(t)),
                if (provider.isLoadingMore)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                if (!provider.hasMore && provider.transactions.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    child: Center(
                      child: Text('No more transactions', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5))),
                    ),
                  ),
                if (provider.transactions.isEmpty && !provider.isLoading)
                  _buildEmptyTransactions(),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildBalanceCard(EarningStats? stats) {
    final settings = context.watch<SettingsProvider>();
    final balance = stats?.availableBalance ?? 0.0;
    final pending = stats?.pendingBalance ?? 0.0;
    final minW = stats?.minimumWithdrawal ?? 10.0;
    final canWithdraw = balance >= minW;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF000000), Color(0xFF353535)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF000000).withValues(alpha: 0.3),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const HugeIcon(icon: HugeIcons.strokeRoundedWallet01, color: Colors.white70, size: 18),
              const SizedBox(width: 8),
              const Text('Available Balance', style: TextStyle(color: Colors.white70, fontSize: 13)),
              const Spacer(),
              if (pending > 0)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Pending ${settings.formatPrice(pending)}',
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: Colors.white),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            settings.formatPrice(balance),
            style: const TextStyle(color: Colors.white, fontSize: 32, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: canWithdraw
                  ? () => Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const WithdrawalsScreen()),
                      )
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF000000),
                disabledBackgroundColor: Colors.white38,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 12),
              ),
              icon: const HugeIcon(icon: HugeIcons.strokeRoundedMoneyBag01, color: Color(0xFF000000), size: 18),
              label: Text(
                canWithdraw ? 'Request Payout' : 'Min: ${settings.formatPrice(minW)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(EarningStats? stats) {
    final settings = context.watch<SettingsProvider>();

    final items = [
      _statItem('Total Earnings', settings.formatPrice(stats?.totalEarnings ?? 0), HugeIcons.strokeRoundedCoins01, Colors.blue),
      _statItem('This Month', settings.formatPrice(stats?.thisMonthEarnings ?? 0), HugeIcons.strokeRoundedCalendar01, Colors.purple),
      _statItem('Last Month', settings.formatPrice(stats?.lastMonthEarnings ?? 0), HugeIcons.strokeRoundedCalendar03, Colors.orange),
      _statItem('This Year', settings.formatPrice(stats?.thisYearEarnings ?? 0), HugeIcons.strokeRoundedChart, Colors.teal),
      _statItem('Withdrawn', settings.formatPrice(stats?.withdrawnTotal ?? 0), HugeIcons.strokeRoundedArrowUpRight01, Colors.red),
      _statItem('Pending', settings.formatPrice(stats?.pendingBalance ?? 0), HugeIcons.strokeRoundedClock01, Colors.amber),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      padding: EdgeInsets.zero,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.6,
      children: items,
    );
  }

  Widget _statItem(String label, String value, List<List<dynamic>> icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: HugeIcon(icon: icon, color: color, size: 16),
          ),
          const SizedBox(height: 8),
          Text(value, style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: color)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildChartCard(List<ChartData> monthly) {
    if (monthly.isEmpty) return const SizedBox.shrink();

    final maxEarnings = monthly
        .map((e) => e.earnings)
        .reduce((a, b) => a > b ? a : b);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.04), blurRadius: 8, offset: const Offset(0, 2)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Monthly Earnings', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: AppTheme.getTextColor(context))),
          Text('Last 12 months', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.6), fontSize: 12)),
          const SizedBox(height: 16),
          SizedBox(
            height: 100,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: monthly.map((m) {
                final earnings = m.earnings;
                final ratio = maxEarnings > 0 ? earnings / maxEarnings : 0.0;
                final isLast = m == monthly.last;
                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: 70 * ratio + (ratio > 0 ? 4 : 0),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: isLast
                                  ? [const Color(0xFF000000), const Color(0xFF353535)]
                                  : [Colors.blue.shade200, Colors.blue.shade300],
                              begin: Alignment.bottomCenter,
                              end: Alignment.topCenter,
                            ),
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          m.label.substring(0, 1),
                          style: TextStyle(
                            fontSize: 8,
                            color: isLast ? AppTheme.primary : AppTheme.getTextColor(context).withValues(alpha: 0.5),
                            fontWeight: isLast ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsHeader(EarningsProvider provider) {
    return Row(
      children: [
        Text('Transactions', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: AppTheme.getTextColor(context))),
        const Spacer(),
        Text(
          '${provider.totalTransactions} total',
          style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildTransactionTile(TransactionModel tx) {
    final isSale = tx.type == 'sale';
    final amount = tx.amount;
    final status = tx.status;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(color: Theme.of(context).shadowColor.withValues(alpha: 0.03), blurRadius: 6, offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: isSale
                  ? Colors.black.withValues(alpha: 0.1)
                  : Colors.red.withValues(alpha: 0.1),
              shape: BoxShape.circle,
            ),
            child: HugeIcon(
              icon: isSale ? HugeIcons.strokeRoundedCoins01 : HugeIcons.strokeRoundedArrowUpRight01,
              color: isSale ? Colors.black : Colors.red,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tx.description,
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: AppTheme.getTextColor(context)),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (tx.studentName != null)
                  Text(tx.studentName!, style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 11)),
                const SizedBox(height: 2),
                Row(
                  children: [
                    _buildStatusBadge(status),
                    const SizedBox(width: 8),
                    Text(_formatDate(tx.date), style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.4), fontSize: 10)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            '${isSale ? '+' : ''}${context.read<SettingsProvider>().formatPrice(amount.abs())}',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: isSale ? Colors.black : Colors.red,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status) {
      case 'completed':
        color = Colors.black;
        break;
      case 'pending':
        color = Colors.orange;
        break;
      case 'processing':
        color = Colors.blue;
        break;
      case 'rejected':
        color = Colors.red;
        break;
      default:
        color = AppTheme.getTextColor(context).withValues(alpha: 0.4);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(color: color, fontSize: 9, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildEmptyTransactions() {
    return Padding(
      padding: const EdgeInsets.all(40),
      child: Center(
        child: Column(
          children: [
            HugeIcon(icon: HugeIcons.strokeRoundedCoins01, color: AppTheme.getTextColor(context).withValues(alpha: 0.3), size: 48),
            SizedBox(height: 12),
            Text('No transactions yet', style: TextStyle(color: AppTheme.getTextColor(context).withValues(alpha: 0.5), fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _buildError(EarningsProvider provider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const HugeIcon(icon: HugeIcons.strokeRoundedAlertCircle, color: Colors.red, size: 48),
          const SizedBox(height: 12),
          Text(provider.error ?? 'Error', textAlign: TextAlign.center),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => provider.fetchEarnings(refresh: true),
            child: const Text('Retry'),
          ),
        ],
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
}
