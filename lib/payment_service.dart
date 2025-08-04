import 'dart:convert';
import 'package:http/http.dart' as http;

Future<String> makePayment(
    String number, double amount, String description) async {
  final url = Uri.parse('https://api.waafipay.net/asm');
  final merchantUid = "M0910291";
  final apiUserId = "1000416";
  final apiKey = "API-675418888AHX";

  final requestPayLoad = {
    "schemaVersion": "1.0",
    "requestId": DateTime.now().millisecondsSinceEpoch.toString(),
    "timestamp": DateTime.now().toIso8601String(),
    "channelName": "WEB",
    "serviceName": "API_PURCHASE",
    "serviceParams": {
      "merchantUid": merchantUid,
      "apiUserId": apiUserId,
      "apiKey": apiKey,
      "paymentMethod": "MWALLET_ACCOUNT",
      "payerInfo": {
        "accountNo": number,
      },
      "transactionInfo": {
        "referenceId": DateTime.now().millisecondsSinceEpoch.toString(),
        "invoiceId": "154",
        "amount": amount,
        "currency": "USD",
        "description": description,
      }
    }
  };

  print("Request Payload: ${json.encode(requestPayLoad)}");

  try {
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: json.encode(requestPayLoad),
    );

    print("Response Status: ${response.statusCode}");
    print("Response Body: ${response.body}");

    if (response.statusCode == 200) {
      final responseData = json.decode(response.body);
      final responseMsg = responseData['responseMsg'];
      return responseMsg;
    } else {
      throw Exception('Payment failed with status: ${response.statusCode}');
    }
  } catch (error) {
    print("Error: $error");
    throw Exception('Payment failed: $error');
  }
}
