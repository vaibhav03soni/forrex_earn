// import 'dart:convert';
// import 'package:http/http.dart' as http;

// class MarketApiService {
//   Future<List<dynamic>> getCrypto() async {
//     final res = await http.get(Uri.parse(
//         "https://api.coingecko.com/api/v3/coins/markets?vs_currency=inr"));
//     return jsonDecode(res.body);
//   }

//   Future<List<dynamic>> getStocks(List<String> symbols) async {
//     final apiKey = "M0IXX4GLA19BTN2F"; // For Twelve Data or FMP
//     final query = symbols.join(",");
//     final res = await http.get(Uri.parse(
//         "https://financialmodelingprep.com/api/v3/quote/$query?apikey=$apiKey"));
//     return jsonDecode(res.body);
//   }

//   Future<List<dynamic>> getForex(List<String> pairs) async {
//     final apiKey = "YOUR_API_KEY";
//     final res = await http.get(Uri.parse(
//         "https://financialmodelingprep.com/api/v3/forex?apikey=$apiKey"));
//     return jsonDecode(res.body);
//   }
// }
import 'dart:convert';
import 'package:http/http.dart' as http;

 class MarketApiService {
  Future<List<dynamic>> getCrypto() async {
    final res = await http.get(
     Uri.parse(
         'https://api.coingecko.com/api/v3/coins/markets?vs_currency=inr',
       ),
    );
     return jsonDecode(res.body);
  }
 }
