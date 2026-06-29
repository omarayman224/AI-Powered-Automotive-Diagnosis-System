import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:auto_assist/core/constants/app_constants.dart';
import 'package:auto_assist/data/models/diagnosis_result_model.dart';

class HistoryRepository {
  Future<List<DiagnosisResultModel>> getHistory() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(AppConstants.historyKey) ?? [];
    return jsonList
        .map((json) =>
            DiagnosisResultModel.fromStorageJson(jsonDecode(json)))
        .toList()
        .reversed
        .toList();
  }

  Future<void> saveResult(DiagnosisResultModel result) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = prefs.getStringList(AppConstants.historyKey) ?? [];
    jsonList.add(jsonEncode(result.toJson()));
    await prefs.setStringList(AppConstants.historyKey, jsonList);
  }

  Future<void> clearHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(AppConstants.historyKey);
  }

  Future<int> getCount() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(AppConstants.historyKey) ?? []).length;
  }
}
