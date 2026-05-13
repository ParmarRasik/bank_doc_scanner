import '../models/scanner_models.dart';

CardDetails parseCard(String rawText) {
  final normalizedText = _normalizeOcrText(rawText);
  final cardNumber = _extractCardNumber(normalizedText);
  final expiryDate = _extractExpiryDate(normalizedText);
  final holderName = _extractCardHolderName(normalizedText);

  return CardDetails(
    cardNumber: cardNumber,
    expiryDate: expiryDate,
    cardHolderName: holderName,
  );
}

BankDetails parsePassbook(String rawText) {
  final normalizedText = _normalizeOcrText(rawText);
  final ifscCode = _extractIfscCode(normalizedText);
  final accountNumber = _extractAccountNumber(normalizedText);
  final accountHolderName = _extractAccountHolderName(normalizedText);

  return BankDetails(
    accountHolderName: accountHolderName,
    accountNumber: accountNumber,
    ifscCode: ifscCode,
  );
}

bool isValidCard(String cardNumber) {
  final digits = cardNumber.replaceAll(RegExp(r'\D'), '');
  if (digits.length < 13 || digits.length > 19) {
    return false;
  }

  var sum = 0;
  var shouldDouble = false;
  for (var index = digits.length - 1; index >= 0; index--) {
    var digit = int.parse(digits[index]);
    if (shouldDouble) {
      digit *= 2;
      if (digit > 9) {
        digit -= 9;
      }
    }
    sum += digit;
    shouldDouble = !shouldDouble;
  }

  return sum % 10 == 0;
}

String _normalizeOcrText(String rawText) {
  return rawText
      .replaceAll('\r', '\n')
      .replaceAll(RegExp(r'[|]'), 'I')
      .replaceAll(RegExp(r'[ ]{2,}'), ' ')
      .trim();
}

String? _extractCardNumber(String text) {
  final candidates = <String>{};
  final candidatePattern = RegExp(
    r'(?:^|[^\d])((?:[0-9OIlSB][\s\-\.]*){13,23})(?=$|[^\d])',
    caseSensitive: false,
  );

  for (final match in candidatePattern.allMatches(text)) {
    final normalized = _normalizeNumberCandidate(match.group(1)!);
    if (normalized.length >= 13 &&
        normalized.length <= 19 &&
        isValidCard(normalized)) {
      candidates.add(normalized);
    }
  }

  if (candidates.isEmpty) {
    return null;
  }

  final sorted = candidates.toList()
    ..sort((a, b) => b.length.compareTo(a.length));
  return sorted.first;
}

String? _extractExpiryDate(String text) {
  final separatedPattern = RegExp(
    r'\b(0?[1-9]|1[0-2])\s*[\/\-\.]\s*(\d{2}|\d{4})\b',
  );
  final separated = separatedPattern.firstMatch(text);
  if (separated != null) {
    return _formatExpiry(separated.group(1)!, separated.group(2)!);
  }

  final compactPattern = RegExp(r'\b(0[1-9]|1[0-2])\s*(\d{2})\b');
  for (final match in compactPattern.allMatches(text)) {
    final before = text.substring(0, match.start).trimRight();
    final after = text.substring(match.end).trimLeft();
    if (_looksEmbeddedInLongNumber(before, after)) {
      continue;
    }
    return _formatExpiry(match.group(1)!, match.group(2)!);
  }

  return null;
}

String _formatExpiry(String month, String year) {
  final parsedMonth = int.parse(month);
  final twoDigitYear = year.length == 4 ? year.substring(2) : year;
  return '${parsedMonth.toString().padLeft(2, '0')}/$twoDigitYear';
}

bool _looksEmbeddedInLongNumber(String before, String after) {
  final previous = before.isNotEmpty ? before[before.length - 1] : '';
  final next = after.isNotEmpty ? after[0] : '';
  return RegExp(r'\d').hasMatch(previous) || RegExp(r'\d').hasMatch(next);
}

String? _extractCardHolderName(String text) {
  final lines = _cleanLines(text);
  final labelPattern = RegExp(
    r'(?:card\s*holder|name)\s*[:\-]?\s*([A-Z][A-Z\s\.]{2,})',
    caseSensitive: false,
  );

  for (final line in lines) {
    final match = labelPattern.firstMatch(line);
    if (match != null) {
      return _normalizeName(match.group(1)!);
    }
  }

  final ignoredWords = RegExp(
    r'\b(?:visa|mastercard|rupay|debit|credit|valid|thru|expires|bank|card|platinum|signature|classic)\b',
    caseSensitive: false,
  );
  for (final line in lines.reversed) {
    if (line.length < 3 ||
        RegExp(r'\d').hasMatch(line) ||
        ignoredWords.hasMatch(line)) {
      continue;
    }
    final upperWordsOnly = RegExp(r'^[A-Z][A-Z\s\.]{2,}$').hasMatch(line);
    if (upperWordsOnly) {
      return _normalizeName(line);
    }
  }

  return null;
}

String? _extractIfscCode(String text) {
  final normalized = text
      .toUpperCase()
      .replaceAll(' ', '')
      .replaceAll('-', '');
  final match = RegExp(r'\b[A-Z]{4}[0O][A-Z0-9]{6}\b').firstMatch(normalized);
  final value = match?.group(0);
  if (value == null) {
    return null;
  }
  return '${value.substring(0, 4)}0${value.substring(5)}';
}

String? _extractAccountNumber(String text) {
  final lines = _cleanLines(text);
  final candidates = <_NumberCandidate>[];

  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    final nearby = [
      if (index > 0) lines[index - 1],
      line,
      if (index + 1 < lines.length) lines[index + 1],
    ].join(' ');
    final hasAccountLabel = RegExp(
      r'\b(?:account|acct|a/c|acc|sb\s*a/c|savings)\b',
      caseSensitive: false,
    ).hasMatch(nearby);

    final matches = RegExp(r'(?:^|[^\d])((?:[0-9OIlSB][\s\-]*){8,22})(?=$|[^\d])')
        .allMatches(line);
    for (final match in matches) {
      final number = _normalizeNumberCandidate(match.group(1)!);
      if (number.length < 9 || number.length > 18) {
        continue;
      }
      if (_isLikelyDateOrPhone(nearby, number)) {
        continue;
      }
      candidates.add(
        _NumberCandidate(
          value: number,
          score: _accountScore(nearby, number, hasAccountLabel),
        ),
      );
    }
  }

  if (candidates.isEmpty) {
    return null;
  }

  candidates.sort((a, b) => b.score.compareTo(a.score));
  return candidates.first.value;
}

int _accountScore(String context, String number, bool hasAccountLabel) {
  var score = number.length;
  if (hasAccountLabel) {
    score += 50;
  }
  if (RegExp(r'\b(?:customer|cust|cif|branch|phone|mobile|pin|date)\b',
          caseSensitive: false)
      .hasMatch(context)) {
    score -= 20;
  }
  if (isValidCard(number)) {
    score -= 30;
  }
  return score;
}

bool _isLikelyDateOrPhone(String context, String number) {
  if (RegExp(r'\b(?:phone|mobile|tel|date|dob|pin|pincode)\b',
          caseSensitive: false)
      .hasMatch(context)) {
    return true;
  }
  if (number.length == 10 && RegExp(r'^[6-9]').hasMatch(number)) {
    return true;
  }
  return false;
}

String? _extractAccountHolderName(String text) {
  final lines = _cleanLines(text);
  final labelPattern = RegExp(
    r'(?:account\s*holder|a\/c\s*holder|customer\s*name|name)\s*[:\-]?\s*([A-Z][A-Z\s\.]{2,})',
    caseSensitive: false,
  );

  for (final line in lines) {
    final match = labelPattern.firstMatch(line);
    if (match != null) {
      final name = _normalizeName(match.group(1)!);
      if (_isUsableName(name)) {
        return name;
      }
    }
  }

  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    if (!RegExp(r'\b(?:name|holder)\b', caseSensitive: false).hasMatch(line)) {
      continue;
    }
    for (final offset in [1, -1]) {
      final candidateIndex = index + offset;
      if (candidateIndex < 0 || candidateIndex >= lines.length) {
        continue;
      }
      final name = _normalizeName(lines[candidateIndex]);
      if (_isUsableName(name)) {
        return name;
      }
    }
  }

  return null;
}

List<String> _cleanLines(String text) {
  return text
      .split('\n')
      .map((line) => line.trim().replaceAll(RegExp(r'\s+'), ' '))
      .where((line) => line.isNotEmpty)
      .toList();
}

String _normalizeNumberCandidate(String value) {
  return value
      .toUpperCase()
      .replaceAll('O', '0')
      .replaceAll('I', '1')
      .replaceAll('L', '1')
      .replaceAll('S', '5')
      .replaceAll('B', '8')
      .replaceAll(RegExp(r'\D'), '');
}

String _normalizeName(String value) {
  final words = value
      .replaceAll(RegExp(r'[^A-Za-z\s\.]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .split(' ')
      .where((word) => word.isNotEmpty)
      .map((word) {
    if (word == '.') {
      return word;
    }
    final lower = word.toLowerCase();
    return '${lower[0].toUpperCase()}${lower.substring(1)}';
  }).toList();

  return words.join(' ');
}

bool _isUsableName(String value) {
  if (value.length < 3 || RegExp(r'\d').hasMatch(value)) {
    return false;
  }
  return !RegExp(
    r'\b(?:bank|branch|ifsc|account|passbook|address|phone|mobile|customer|number|no)\b',
    caseSensitive: false,
  ).hasMatch(value);
}

class _NumberCandidate {
  const _NumberCandidate({
    required this.value,
    required this.score,
  });

  final String value;
  final int score;
}
