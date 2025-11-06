import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ApiClient {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: 'http://103.174.10.244:8080/employee-management-api',
  ));

  static Dio getDio() {
    // Clear previous interceptors to avoid duplicates
    _dio.interceptors.clear();

    // Add token handling interceptor
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) async {
        SharedPreferences prefs = await SharedPreferences.getInstance();
        String? token = prefs.getString('token');
        if (token != null) {
          options.headers['Authorization'] = 'Bearer $token';
        }
        print('➡️ REQUEST[${options.method}] => PATH: ${options.path}');
        print('Headers: ${options.headers}');
        print('Query: ${options.queryParameters}');
        print('Data: ${options.data}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print(
            '✅ RESPONSE[${response.statusCode}] => PATH: ${response.requestOptions.path}');
        print('Data: ${response.data}');
        return handler.next(response);
      },
      onError: (DioException error, handler) async {
        print(
            '⛔ ERROR[${error.response?.statusCode}] => PATH: ${error.requestOptions.path}');
        print('Message: ${error.message}');
        if (error.response?.statusCode == 401) {
          // Token might be expired, attempt to refresh
          RequestOptions options = error.requestOptions;
          bool success = await _refreshToken();
          if (success) {
            // Retry the original request with the new token
            final newToken = await _getToken();
            options.headers['Authorization'] = 'Bearer $newToken';
            final cloneReq = await _dio.request(
              options.path,
              options: Options(
                method: options.method,
                headers: options.headers,
              ),
              data: options.data,
              queryParameters: options.queryParameters,
            );
            return handler.resolve(cloneReq);
          }
        }
        return handler.next(error);
      },
    ));

    // Add built-in log interceptor (pretty print)
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
      logPrint: (obj) => print(obj), // Use print for console
    ));

    return _dio;
  }

  static Future<bool> _refreshToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    String? refreshToken = prefs.getString('refreshToken');
    if (refreshToken == null) return false;

    try {
      final response = await _dio
          .post('/auth/refresh', data: {'refreshToken': refreshToken});
      if (response.statusCode == 200) {
        String newToken = response.data['token'];
        await prefs.setString('token', newToken);
        return true;
      }
    } catch (e) {
      // Handle refresh token failure
    }
    return false;
  }

  static Future<String?> _getToken() async {
    SharedPreferences prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }
}
