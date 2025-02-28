import 'package:newbms/util/cache_helper.dart';

import '../../shared/constants.dart';
import '../../util/dio_helper.dart';

class AuthRepo {
  static final DioHelper _dioHelper = DioHelper();

  static Future<bool> login(String email, String password) async {
    final response = await _dioHelper
        .postData(url: loginUrl, data: {"email": email, "password": password});

    if (response.statusCode == 200) {
      final data = response.data;

      CacheHelper.saveData(key: "accessToken", value: data['accessToken']);
      CacheHelper.saveData(key: "email", value: data['email']);
      CacheHelper.saveData(key: "user_name", value: data['user_name']);
      CacheHelper.saveData(key: "user_id", value: data['user_id'].toString());
      CacheHelper.saveData(key: "user_type", value: data['user_type']);
      CacheHelper.saveData(
          key: "building_id", value: data['building_id'].toString());
      //CacheHelper.saveData(key: "user_image", value: data['user_image']);

      return true;
    } else {
      return false;
    }
  }

  Future<void> register(String email, String password) async {
    // Register logic
  }

  Future<void> logout() async {
    // Logout logic
  }
}
