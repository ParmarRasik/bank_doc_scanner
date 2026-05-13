class CardDetails {
  const CardDetails({
    this.cardNumber,
    this.expiryDate,
    this.cardHolderName,
  });

  final String? cardNumber;
  final String? expiryDate;
  final String? cardHolderName;

  bool get hasData =>
      cardNumber != null || expiryDate != null || cardHolderName != null;

  String? get maskedCardNumber {
    final value = cardNumber;
    if (value == null || value.length < 4) {
      return null;
    }
    return 'XXXX XXXX XXXX ${value.substring(value.length - 4)}';
  }
}

class BankDetails {
  const BankDetails({
    this.accountHolderName,
    this.accountNumber,
    this.ifscCode,
  });

  final String? accountHolderName;
  final String? accountNumber;
  final String? ifscCode;

  bool get hasData =>
      accountHolderName != null || accountNumber != null || ifscCode != null;
}

class DocumentScanResult {
  const DocumentScanResult({
    required this.rawText,
    this.cardDetails,
    this.bankDetails,
    this.errorMessage,
    this.isDuplicate = false,
  });

  final String rawText;
  final CardDetails? cardDetails;
  final BankDetails? bankDetails;
  final String? errorMessage;
  final bool isDuplicate;
}
