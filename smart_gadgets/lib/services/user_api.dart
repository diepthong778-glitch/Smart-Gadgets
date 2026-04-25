import '../core/config/api_endpoints.dart';
import '../core/network/api_client.dart';
import '../models/user.dart';

class UserApi {
  final ApiClient _client;

  UserApi(this._client);

  Future<User> me() async {
    final data = await _client.get(ApiEndpoints.userMe);
    return User.fromJson((data as Map).cast<String, dynamic>());
  }
}
