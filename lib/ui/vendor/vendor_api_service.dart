import '../../services/api_client.dart';

class VendorApiService {
  static Map<String, dynamic> asMap(dynamic value) =>
      value is Map ? Map<String, dynamic>.from(value) : <String, dynamic>{};

  static List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    if (value is Map) {
      final data =
          value['items'] ??
          value['results'] ??
          value['records'] ??
          value['data'];
      if (data is List) return data;
      if (data is Map) return asList(data);
    }
    return const [];
  }

  static Future<Map<String, dynamic>> register({
    required String email,
    required String password,
    required String name,
    required String store_name,
    required String city,
    required String address,
    required String phone,
  }) async => asMap(
    await ApiClient.post(
      '/vendors/register',
      body: {
        'name': name,
        'email': email,
        'password': password,
        'storeName': store_name,
        'city': city,
        'address': address,
        'phone': phone,
      },
    ),
  );

  static Future<Map<String, dynamic>> dashboard() async =>
      asMap(await ApiClient.get('/vendors/me/dashboard'));

  static Future<Map<String, dynamic>> profile() async =>
      asMap(await ApiClient.get('/vendors/me'));

  static Future<Map<String, dynamic>> updateProfile(
    Map<String, dynamic> body,
  ) async => asMap(await ApiClient.patch('/vendors/me', body: body));

  static Future<List<dynamic>> serviceItems() async =>
      asList(await ApiClient.get('/vendors/me/service-items?page=1&limit=100'));

  static Future<List<dynamic>> categories() async =>
      asList(await ApiClient.get('/service-categories'));

  static Future<Map<String, dynamic>> createService(
    Map<String, dynamic> body,
  ) async =>
      asMap(await ApiClient.post('/vendors/me/service-items', body: body));

  static Future<Map<String, dynamic>> updateService(
    String id,
    Map<String, dynamic> body,
  ) async =>
      asMap(await ApiClient.patch('/vendors/me/service-items/$id', body: body));

  static Future<void> deleteService(String id) async {
    await ApiClient.delete('/vendors/me/service-items/$id');
  }

  static Future<List<dynamic>> packages() async =>
      asList(await ApiClient.get('/vendors/me/packages?page=1&limit=100'));

  static Future<Map<String, dynamic>> createPackage(
    Map<String, dynamic> body,
  ) async => asMap(await ApiClient.post('/vendors/me/packages', body: body));

  static Future<Map<String, dynamic>> updatePackage(
    String id,
    Map<String, dynamic> body,
  ) async =>
      asMap(await ApiClient.patch('/vendors/me/packages/$id', body: body));

  static Future<void> deletePackage(String id) async {
    await ApiClient.delete('/vendors/me/packages/$id');
  }

  static Future<List<dynamic>> availability(String month) async =>
      asList(await ApiClient.get('/vendors/me/availability?month=$month'));

  static Future<Map<String, dynamic>> blockDate(
    String date, {
    String? reason,
  }) async => asMap(
    await ApiClient.post(
      '/vendors/me/availability/blocked',
      body: {
        'date': date,
        if (reason != null && reason.isNotEmpty) 'reason': reason,
      },
    ),
  );

  static Future<void> unblockDate(String date) async {
    await ApiClient.delete('/vendors/me/availability/blocked/$date');
  }
}
