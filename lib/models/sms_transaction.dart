class SmsTransaction {
  final int? id;
  final String sender;
  final String body;
  final double? amount;
  final DateTime date;
  final bool isProcessed;
  final String? detectedMerchant;
  final String? accountNumber;

  SmsTransaction({
    this.id,
    required this.sender,
    required this.body,
    this.amount,
    required this.date,
    this.isProcessed = false,
    this.detectedMerchant,
    this.accountNumber,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'sender': sender,
      'body': body,
      'amount': amount,
      'date': date.toIso8601String(),
      'isProcessed': isProcessed ? 1 : 0,
      'detectedMerchant': detectedMerchant,
      'accountNumber': accountNumber,
    };
  }

  factory SmsTransaction.fromMap(Map<String, dynamic> map) {
    return SmsTransaction(
      id: map['id'] as int?,
      sender: map['sender'] as String,
      body: map['body'] as String,
      amount: map['amount'] as double?,
      date: DateTime.parse(map['date'] as String),
      isProcessed: map['isProcessed'] == 1,
      detectedMerchant: map['detectedMerchant'] as String?,
      accountNumber: map['accountNumber'] as String?,
    );
  }

  SmsTransaction copyWith({
    int? id,
    String? sender,
    String? body,
    double? amount,
    DateTime? date,
    bool? isProcessed,
    String? detectedMerchant,
    String? accountNumber,
  }) {
    return SmsTransaction(
      id: id ?? this.id,
      sender: sender ?? this.sender,
      body: body ?? this.body,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      isProcessed: isProcessed ?? this.isProcessed,
      detectedMerchant: detectedMerchant ?? this.detectedMerchant,
      accountNumber: accountNumber ?? this.accountNumber,
    );
  }
}
