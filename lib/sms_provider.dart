
import 'package:flutter/material.dart';
import 'package:another_telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';
import 'transaction_model.dart';

class SmsProvider with ChangeNotifier {
  List<Transaction> _transactions = [];
  bool _isLoading = false;
  String? _error;

  List<Transaction> get transactions => _transactions;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchSms() async {
    if (await Permission.sms.request().isGranted) {
      _isLoading = true;
      _error = null;
      notifyListeners();

      try {
        final telephony = Telephony.instance;
        final messages = await telephony.getInboxSms(
          columns: [SmsColumn.ADDRESS, SmsColumn.BODY, SmsColumn.DATE],
          sortOrder: [OrderBy(SmsColumn.DATE, sort: Sort.DESC)],
        );

        _transactions = messages.map((sms) {
          final amount = _extractPriceFromSms(sms.body ?? '');
          if (amount != null) {
            return Transaction(
              sender: sms.address ?? 'Unknown Sender',
              body: sms.body ?? '',
              amount: amount,
              date: DateTime.fromMillisecondsSinceEpoch(sms.date ?? 0),
            );
          } else {
            return null;
          }
        }).where((transaction) => transaction != null).cast<Transaction>().toList();

      } catch (e) {
        _error = "Failed to fetch SMS: $e";
      } finally {
        _isLoading = false;
        notifyListeners();
      }
    } else {
      _error = "SMS permission not granted";
      notifyListeners();
    }
  }

  double? _extractPriceFromSms(String messageBody) {
    // Regex to find patterns like "Rs. 500", "INR 500.00", "₹500"
    final regex = RegExp(
      r'(?:Rs\.?|INR|₹)\s*(\d+(?:\.\d{1,2})?)',
      caseSensitive: false, // Ignore if it's "rs" or "Rs"
    );

    final match = regex.firstMatch(messageBody);

    if (match != null) {
      // The first captured group is our number
      final amountString = match.group(1);
      if (amountString != null) {
        // Convert the extracted text '550.75' into a number
        return double.tryParse(amountString);
      }
    }

    // If no pattern was matched, return null
    return null;
  }
}
