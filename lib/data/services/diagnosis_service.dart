import 'package:dio/dio.dart';
import 'package:auto_assist/data/models/diagnosis_result_model.dart';
import 'package:auto_assist/core/constants/app_constants.dart';

class DiagnosisService {
  final Dio _dio = Dio(
    BaseOptions(
      baseUrl: AppConstants.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      headers: {
        'ngrok-skip-browser-warning': 'true',
        'Content-Type': 'application/json',
        'User-Agent': 'AutoAssist/1.0',
      },
    ),
  );

  Future<DiagnosisResultModel> diagnose(String problemText) async {
    try {
      final response = await _dio.post(
        '/diagnose',
        data: {'text': problemText},
      );
      return DiagnosisResultModel.fromJson(
        response.data as Map<String, dynamic>,
        problemText,
      );
    } on DioException catch (e) {
      throw Exception('Connection failed: ${e.message}');
    }
  }
}