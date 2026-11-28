class PaymentQuote {
  const PaymentQuote({required this.policy, required this.amount});

  /// "standard" or "follow_up"
  final String policy;

  /// Taka.
  final double amount;

  factory PaymentQuote.fromJson(Map<String, dynamic> json) => PaymentQuote(
        policy: json['policy'] as String,
        amount: (json['amount'] as num).toDouble(),
      );
}

class PaymentReceipt {
  const PaymentReceipt(
      {required this.status, required this.amount, required this.method, this.reference});

  /// "paid" or "pending" (cash at the chamber)
  final String status;
  final double amount;
  final String method;
  final String? reference;

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) => PaymentReceipt(
        status: json['status'] as String,
        amount: (json['amount'] as num).toDouble(),
        method: json['method'] as String,
        reference: json['reference'] as String?,
      );
}
