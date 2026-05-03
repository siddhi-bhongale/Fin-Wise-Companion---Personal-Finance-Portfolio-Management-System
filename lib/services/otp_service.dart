import 'dart:math';
import 'package:http/http.dart' as http;
import 'dart:convert';

String generateOTP() {
  return (100000 + Random().nextInt(900000)).toString();
}

Future<void> sendOtpToEmail(String email, String otp) async {
  final url = Uri.parse("https://api.emailjs.com/api/v1.0/email/send");

  print("Sending OTP to: $email");
  print("OTP: $otp");

  final response = await http.post(
    url,
    headers: {
      "origin": "http://localhost",
      "Content-Type": "application/json",
    },
    body: json.encode({
      "service_id": "service_abcd123",
      "template_id": "azihzt7",
      "user_id": "vvAt5yjik7xy8WeYZ",
      "template_params": {
        "user_email": email,
        "otp": otp,
      }
    }),
  );

  print("STATUS CODE: ${response.statusCode}");
  print("RESPONSE BODY: ${response.body}");
}