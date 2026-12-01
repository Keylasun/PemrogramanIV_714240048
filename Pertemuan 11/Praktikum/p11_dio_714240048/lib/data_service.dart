import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'user.dart';

class DataService {
  String? lastError;

  final Dio dio = Dio(
    BaseOptions(
      baseUrl: 'https://reqres.in/api',
      headers: {
        'Accept': 'application/json',
        'Content-Type': 'application/json',
        // API key ReqRes pribadi
        'x-api-key': 'free_user_3MsLpSLySkrXPGRaIEadRObxRWj',
      },
    ),
  );

  Future<dynamic> getUsers() async {
    lastError = null;
    try {
      final res = await dio.get('/users');

      debugPrint('STATUS: ${res.statusCode}');
      debugPrint('DATA  : ${res.data}');
      return res.data;
    } on DioException catch (e) {
      lastError = 'HTTP ${e.response?.statusCode ?? e.message}';
      debugPrint('DIO ERROR STATUS: ${e.response?.statusCode}');
      debugPrint('DIO ERROR DATA  : ${e.response?.data}');
      return null;
    } catch (e) {
      lastError = '$e';
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<UserCreate?> postUser(UserCreate user) async {
    lastError = null;
    try {
      final response = await dio.post(
        '/users',
        data: user.toMap(),
      );

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      // ReqRes mengembalikan 201 (Created) untuk POST create user
      if (response.statusCode == 201) {
        return UserCreate.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      lastError = 'HTTP ${e.response?.statusCode ?? e.message}';
      debugPrint('DIO ERROR STATUS: ${e.response?.statusCode}');
      debugPrint('DIO ERROR DATA  : ${e.response?.data}');
      return null;
    } catch (e) {
      lastError = '$e';
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<UserUpdate?> putUser(String idUser, UserUpdate user) async {
    lastError = null;
    try {
      final response = await dio.put(
        '/users/$idUser',
        data: user.toMap(),
      );

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      // ReqRes mengembalikan 200 (OK) untuk PUT update user
      if (response.statusCode == 200) {
        return UserUpdate.fromJson(response.data);
      }

      return null;
    } on DioException catch (e) {
      lastError = 'HTTP ${e.response?.statusCode ?? e.message}';
      debugPrint('DIO ERROR STATUS: ${e.response?.statusCode}');
      debugPrint('DIO ERROR DATA  : ${e.response?.data}');
      return null;
    } catch (e) {
      lastError = '$e';
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<dynamic> deleteUser(String idUser) async {
    lastError = null;
    try {
      final response = await dio.delete('/users/$idUser');

      debugPrint('STATUS: ${response.statusCode}');
      debugPrint('DATA  : ${response.data}');

      // ReqRes mengembalikan 204 (No Content) untuk DELETE
      if (response.statusCode == 204) {
        return 'Delete user success';
      }

      return null;
    } on DioException catch (e) {
      lastError = 'HTTP ${e.response?.statusCode ?? e.message}';
      debugPrint('DIO ERROR STATUS: ${e.response?.statusCode}');
      debugPrint('DIO ERROR DATA  : ${e.response?.data}');
      return null;
    } catch (e) {
      lastError = '$e';
      debugPrint('ERROR: $e');
      return null;
    }
  }

  Future<Iterable<User>?> getUserModel() async {
    lastError = null;
    try {
      final response = await dio.get('/users');

      if (response.statusCode == 200) {
        final users = (response.data['data'] as List)
            .map((user) => User.fromJson(user))
            .toList();

        return users;
      }

      return null;
    } on DioException catch (e) {
      lastError = 'HTTP ${e.response?.statusCode ?? e.message}';
      debugPrint('DIO ERROR STATUS: ${e.response?.statusCode}');
      debugPrint('DIO ERROR DATA  : ${e.response?.data}');
      return null;
    } catch (e) {
      lastError = '$e';
      debugPrint('ERROR: $e');
      return null;
    }
  }
}
