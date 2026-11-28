class PaymentQuote {
  const PaymentQuote({required this.policy, required this.amountPoisha});

  /// "standard" or "follow_up"
  final String policy;

  /// Integer poisha (1 taka = 100 poisha).
  final int amountPoisha;

  factory PaymentQuote.fromJson(Map<String, dynamic> json) => PaymentQuote(
        policy: json['policy'] as String,
        amountPoisha: json['amountPoisha'] as int,
      );
}

class PaymentReceipt {
  const PaymentReceipt(
      {required this.status, required this.amountPoisha, required this.method, this.reference});

  /// "paid" or "pending" (cash at the chamber)
  final String status;
  final int amountPoisha;
  final String method;
  final String? reference;

  factory PaymentReceipt.fromJson(Map<String, dynamic> json) => PaymentReceipt(
        status: json['status'] as String,
        amountPoisha: json['amountPoisha'] as int,
        method: json['method'] as String,
        reference: json['reference'] as String?,
      );
}
