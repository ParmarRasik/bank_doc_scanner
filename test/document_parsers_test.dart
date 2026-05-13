import 'package:bank_doc_scanner/services/document_parsers.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isValidCard', () {
    test('validates card numbers with Luhn algorithm', () {
      expect(isValidCard('4111 1111 1111 1111'), isTrue);
      expect(isValidCard('4111 1111 1111 1112'), isFalse);
    });
  });

  group('parseCard', () {
    test('extracts card details from noisy OCR text', () {
      final details = parseCard('''
        BANK CLASSIC DEBIT
        411I 1111 1111 1111
        VALID THRU 12-25
        RAVI KUMAR
      ''');

      expect(details.cardNumber, '4111111111111111');
      expect(details.expiryDate, '12/25');
      expect(details.cardHolderName, 'Ravi Kumar');
      expect(details.maskedCardNumber, 'XXXX XXXX XXXX 1111');
    });
  });

  group('parsePassbook', () {
    test('extracts the account number among multiple numbers', () {
      final details = parsePassbook('''
        STATE BANK PASSBOOK
        Branch code 12345
        Customer Name: MEERA SHAH
        Mobile 9876543210
        Account No: 352901234567
        IFSC: SBINO001234
      ''');

      expect(details.accountHolderName, 'Meera Shah');
      expect(details.accountNumber, '352901234567');
      expect(details.ifscCode, 'SBIN0001234');
    });
  });
}
