import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';


class ApiClient {
final Dio dio;
final FlutterSecureStorage secureStorage;


ApiClient(this.secureStorage)
: dio = Dio(BaseOptions(baseUrl: 'https://api.escuelajs.co')) {
dio.interceptors.add(InterceptorsWrapper(
onRequest: (options, handler) async {
final token = await secureStorage.read(key: 'access_token');
if (token != null) {
options.headers['Authorization'] = 'Bearer \$token';
}
return handler.next(options);
},
onError: (e, handler) async {
final resp = e.response;
if (resp != null && resp.statusCode == 401) {
// attempt refresh
final refresh = await secureStorage.read(key: 'refresh_token');
if (refresh != null) {
try {
final r = await Dio().post('https://api.escuelajs.co/api/v1/auth/refresh-token', data: {'refreshToken': refresh});
final newAccess = r.data['accessToken'] ?? r.data['access_token'] ?? r.data['token'];
final newRefresh = r.data['refreshToken'] ?? r.data['refresh_token'];
if (newAccess != null) {
await secureStorage.write(key: 'access_token', value: newAccess);
if (newRefresh != null) await secureStorage.write(key: 'refresh_token', value: newRefresh);
// clone request
final options = e.requestOptions;
final cloneReq = await dio.request(options.path,
data: options.data, queryParameters: options.queryParameters, options: Options(method: options.method, headers: options.headers));
return handler.resolve(cloneReq);
}
} catch (err) {
// Refresh failed - fallthrough
}
}
}
return handler.next(e);
},
));
}
}