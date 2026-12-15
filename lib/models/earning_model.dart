class EarningStats {
  final double totalEarnings;
  final double availableBalance;
  final double pendingBalance;
  final double minimumWithdrawal;
  final String currency;
  final int completedCount;
  final int pendingCount;
  final double thisMonthEarnings;
  final double lastMonthEarnings;
  final double thisYearEarnings;
  final double withdrawnTotal;

  EarningStats({
    required this.totalEarnings,
    required this.availableBalance,
    required this.pendingBalance,
    required this.minimumWithdrawal,
    required this.currency,
    required this.completedCount,
    required this.pendingCount,
    this.thisMonthEarnings = 0.0,
    this.lastMonthEarnings = 0.0,
    this.thisYearEarnings = 0.0,
    this.withdrawnTotal = 0.0,
  });

  factory EarningStats.fromJson(Map<String, dynamic> json) {
    return EarningStats(
      totalEarnings: double.tryParse(json['total_earnings']?.toString() ?? '') ?? 0.0,
      availableBalance: double.tryParse(json['available_balance']?.toString() ?? '') ?? 0.0,
      pendingBalance: double.tryParse(json['pending_balance']?.toString() ?? '') ?? 0.0,
      minimumWithdrawal: double.tryParse(json['minimum_withdrawal']?.toString() ?? '') ?? 10.0,
      currency: json['currency'] ?? 'USD',
      completedCount: int.tryParse(json['completed_count']?.toString() ?? '') ?? 0,
      pendingCount: int.tryParse(json['pending_count']?.toString() ?? '') ?? 0,
      thisMonthEarnings: double.tryParse(json['this_month_earnings']?.toString() ?? '') ?? 0.0,
      lastMonthEarnings: double.tryParse(json['last_month_earnings']?.toString() ?? '') ?? 0.0,
      thisYearEarnings: double.tryParse(json['this_year_earnings']?.toString() ?? '') ?? 0.0,
      withdrawnTotal: double.tryParse(json['withdrawn_total']?.toString() ?? '') ?? 0.0,
    );
  }
}

class TransactionModel {
  final int id;
  final String type;
  final double amount;
  final String description;
  final String date;
  final String status;
  final String? studentName;

  TransactionModel({
    required this.id,
    required this.type,
    required this.amount,
    required this.description,
    required this.date,
    required this.status,
    this.studentName,
  });

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      type: json['type'] ?? 'sale',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      description: json['description'] ?? '',
      date: json['created_at'] ?? json['date'] ?? '',
      status: json['status'] ?? 'completed',
      studentName: json['student_name'],
    );
  }
}

class WithdrawalModel {
  final int id;
  final String method;
  final double amount;
  final String status;
  final String createdAt;
  final String? requestedAt;
  final String? processedAt;
  final String? notes;
  final String? adminNotes;
  final String? reference;

  WithdrawalModel({
    required this.id,
    required this.method,
    required this.amount,
    required this.status,
    required this.createdAt,
    this.requestedAt,
    this.processedAt,
    this.notes,
    this.adminNotes,
    this.reference,
  });

  factory WithdrawalModel.fromJson(Map<String, dynamic> json) {
    return WithdrawalModel(
      id: int.tryParse(json['id']?.toString() ?? '') ?? 0,
      method: json['method'] ?? '',
      amount: double.tryParse(json['amount']?.toString() ?? '') ?? 0.0,
      status: json['status'] ?? 'pending',
      createdAt: json['created_at'] ?? '',
      requestedAt: json['requested_at'],
      processedAt: json['processed_at'],
      notes: json['notes'],
      adminNotes: json['admin_notes'],
      reference: json['reference'],
    );
  }
}

class ChartData {
  final String label;
  final double earnings;

  ChartData({required this.label, required this.earnings});

  factory ChartData.fromJson(Map<String, dynamic> json) {
    return ChartData(
      label: json['label'] ?? json['month'] ?? '',
      earnings: double.tryParse((json['earnings'] ?? json['amount'] ?? '').toString()) ?? 0.0,
    );
  }
}
