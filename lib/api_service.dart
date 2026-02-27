// import 'package:dio/dio.dart';

// class ApiService {
//   final Dio _dio = Dio(
//     BaseOptions(
//       baseUrl: "https://your-api-domain.com/api", // Replace with your URL later
//       connectTimeout: const Duration(seconds: 15),
//       receiveTimeout: const Duration(seconds: 15),
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//     ),
//   );

//   // Future API Login Method
//   Future<Response> loginUser(String userId, String password) async {
//     return await _dio.post(
//       '/login', // Your API endpoint
//       data: {
//         'username': userId,
//         'password': password,
//       },
//     );
//   }
// }