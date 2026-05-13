# Bank Doc Scanner

I built this Flutter application to scan physical credit/debit cards and bank passbook documents, run OCR on the selected image, and convert noisy OCR text into structured data using custom parsing logic.

## Steps to Run the Project

1. Make sure Flutter is installed and available in the terminal.

2. Clone or open this project folder.

3. Install dependencies:

```bash
flutter pub get
```

4. Run the app on a connected Android/iOS device or emulator:

```bash
flutter run
```

5. Run tests:

```bash
flutter test
```

## Libraries Used

- `get`: I used GetX for routing, bindings, and controller-based state management.
- `image_picker`: I used this for camera capture and gallery image upload.
- `google_mlkit_text_recognition`: I used ML Kit OCR to extract text from scanned card/passbook images.
- `google_fonts`: I used this for Poppins text styling.
- `flutter_test`: I used this for parser and algorithm tests.

## Main Features Implemented

- Card image scan from camera or upload from gallery.
- Bank passbook/document image scan from camera or upload from gallery.
- OCR text extraction using ML Kit.
- Manual card parser:
  - extracts card number
  - validates card number with Luhn algorithm
  - extracts expiry date in formats like `12/25`, `12-25`, and `1225`
  - extracts card holder name when available
  - masks card number in the UI
- Manual passbook parser:
  - extracts account holder name
  - extracts account number from multiple possible numbers
  - extracts IFSC code
- Error states for missing or unreadable data.
- Duplicate scan detection.
- Tests for:
  - card parser
  - passbook parser
  - Luhn validation

## Assumptions Made

- I assumed card numbers are between 13 and 19 digits and must pass Luhn validation.
- I assumed passbook account numbers are usually 9 to 18 digits.
- I assumed IFSC codes follow the Indian IFSC format: four letters, `0`, then six alphanumeric characters.
- I assumed OCR may confuse characters such as `O` and `0`, `I/l` and `1`, `S` and `5`, so I added normalization in the parser.
- I assumed card holder names and account holder names are usually uppercase or near labels like `Name`, `Customer Name`, `Account Holder`, or `A/C Holder`.
- I kept parsing logic manual as required and did not use any parsing library.

## What Was Skipped and Why

- I did not add real-time camera frame scanning because image capture/upload is enough to demonstrate camera access, OCR integration, parsing, and edge-case handling within the assignment scope.
- I did not add document cropping or perspective correction because that would require extra image-processing work and the main focus here is OCR plus manual parsing.
- I did not store scan history locally because the assignment only asks to display the extracted structured data.
- I did not add backend/API integration because all OCR and parsing are handled on-device.
- I did not add advanced ML-based name/account classification because the requirement specifically asks for custom parsing logic.

