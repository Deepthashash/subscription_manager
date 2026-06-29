import 'package:permission_handler/permission_handler.dart';
import 'package:telephony/telephony.dart';
import '../models/sms_transaction.dart';

class SmsService {
  final Telephony _telephony = Telephony.instance;

  Future<bool> requestSmsPermission() async {
    final status = await Permission.sms.request();
    if (status.isGranted) {
      return true;
    }
    return false;
  }

  Future<bool> hasSmsPermission() async {
    return await Permission.sms.isGranted;
  }

  Future<List<SmsMessage>> getInboxMessages() async {
    if (!await hasSmsPermission()) {
      final granted = await requestSmsPermission();
      if (!granted) return [];
    }

    return await _telephony.getInboxSms(
      columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
    );
  }

  List<SmsTransaction> parseTransactions(List<SmsMessage> messages) {
    return messages.map((msg) => parseTransaction(msg)).toList();
  }

  SmsTransaction parseTransaction(SmsMessage msg) {
    final sender = msg.address ?? 'Unknown';
    final body = msg.body ?? '';
    final date = msg.date != null
        ? DateTime.fromMillisecondsSinceEpoch(msg.date!)
        : DateTime.now();

    final amount = _extractAmount(body);
    final merchant = _extractMerchant(body, sender);
    final account = _extractAccount(body);

    return SmsTransaction(
      sender: sender,
      body: body,
      amount: amount,
      date: date,
      detectedMerchant: merchant,
      accountNumber: account,
    );
  }

  double? _extractAmount(String body) {
    // Match common currency patterns: Rs. 1,234.56, INR 1234, $12.34, etc.
    final patterns = [
      RegExp(r'(?:Rs\.?|INR|USD|\$|EUR|€|GBP|£)\s*([0-9,]+(?:\.\d{2})?)',
          caseSensitive: false),
      RegExp(r'amount\s*(?:of\s*)?([0-9,]+(?:\.\d{2})?)', caseSensitive: false),
      RegExp(r'debited\s*(?:by|with|for)?\s*([0-9,]+(?:\.\d{2})?)',
          caseSensitive: false),
      RegExp(r'([0-9,]+(?:\.\d{2})?)\s*(?:debited|spent|paid|charged)',
          caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        final raw = match.group(1)?.replaceAll(',', '') ?? '';
        final value = double.tryParse(raw);
        if (value != null && value > 0) return value;
      }
    }
    return null;
  }

  String? _extractMerchant(String body, String sender) {
    // Try common merchant keywords
    final merchantPatterns = [
      RegExp(r'(?:at|to|from|merchant|vendor)\s+([A-Za-z0-9\s&\-]+?)(?:\.|\,|\s+on|\s+for|\s+via|\s+using|\s+with|\s+txn|\s+ref|\s+id|\s+status|\s*\d|\s*\Z)',
          caseSensitive: false),
    ];

    for (final pattern in merchantPatterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        final merchant = match.group(1)?.trim();
        if (merchant != null && merchant.length > 2) {
          return merchant;
        }
      }
    }

    // Fallback to sender if it looks like a service name
    if (sender.isNotEmpty &&
        !RegExp(r'^\+?\d+$').hasMatch(sender) &&
        sender.length > 3) {
      return sender;
    }

    return null;
  }

  String? _extractAccount(String body) {
    final patterns = [
      RegExp(r'(?:a/c|account|acct|card|x{1,4})(\s*no\.?\s*)?(\d{4,})',
          caseSensitive: false),
      RegExp(r'(?:ending|ending with|xxxx|xx)(\d{4})', caseSensitive: false),
    ];

    for (final pattern in patterns) {
      final match = pattern.firstMatch(body);
      if (match != null) {
        final account = match.group(2) ?? match.group(1);
        if (account != null && account.length >= 3) {
          return account;
        }
      }
    }
    return null;
  }

  bool isRecurringCandidate(SmsTransaction transaction) {
    final body = transaction.body.toLowerCase();
    final recurringKeywords = [
      'subscription',
      'renewed',
      'renewal',
      'recurring',
      'monthly',
      'auto-debit',
      'auto debit',
      'standing instruction',
      'si debit',
      'netflix',
      'spotify',
      'amazon prime',
      'youtube premium',
      'disney',
      'hotstar',
      'membership',
      'premium',
      'plan',
      'billing',
    ];

    return recurringKeywords.any((keyword) => body.contains(keyword));
  }

  void listenForIncomingSms({required Function(SmsMessage) onMessage}) {
    _telephony.listenIncomingSms(
      onNewMessage: onMessage,
      onBackgroundMessage: onMessage,
      listenInBackground: true,
    );
  }
}
