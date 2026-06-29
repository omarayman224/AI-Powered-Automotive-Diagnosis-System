import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:auto_assist/data/services/diagnosis_service.dart';
import 'package:auto_assist/data/repositories/history_repository.dart';
import 'package:auto_assist/data/models/diagnosis_result_model.dart';
import 'package:auto_assist/core/constants/app_constants.dart';

// ────────────────────────────────────────────
// Services & Repositories
// ────────────────────────────────────────────

final diagnosisServiceProvider = Provider<DiagnosisService>((ref) {
  return DiagnosisService();
});

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  return HistoryRepository();
});

// ────────────────────────────────────────────
// Dark Mode
// ────────────────────────────────────────────

final darkModeProvider = StateNotifierProvider<DarkModeNotifier, bool>((ref) {
  return DarkModeNotifier();
});

class DarkModeNotifier extends StateNotifier<bool> {
  DarkModeNotifier() : super(false) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    state = prefs.getBool(AppConstants.themeKey) ?? false;
  }

  Future<void> toggle() async {
    state = !state;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.themeKey, state);
  }
}

// ────────────────────────────────────────────
// Diagnosis State
// ────────────────────────────────────────────

enum DiagnosisStatus { idle, loading, success, error }

class DiagnosisState {
  final DiagnosisStatus status;
  final DiagnosisResultModel? result;
  final String? errorMessage;

  const DiagnosisState({
    this.status = DiagnosisStatus.idle,
    this.result,
    this.errorMessage,
  });

  DiagnosisState copyWith({
    DiagnosisStatus? status,
    DiagnosisResultModel? result,
    String? errorMessage,
  }) {
    return DiagnosisState(
      status: status ?? this.status,
      result: result ?? this.result,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}

class DiagnosisNotifier extends StateNotifier<DiagnosisState> {
  final DiagnosisService _service;
  final HistoryRepository _historyRepo;

  DiagnosisNotifier(this._service, this._historyRepo)
      : super(const DiagnosisState());

  Future<DiagnosisResultModel?> diagnose(String text) async {
    state = state.copyWith(status: DiagnosisStatus.loading);
    try {
      final result = await _service.diagnose(text);
      await _historyRepo.saveResult(result);
      state = state.copyWith(
        status: DiagnosisStatus.success,
        result: result,
      );
      return result;
    } catch (e) {
      state = state.copyWith(
        status: DiagnosisStatus.error,
        errorMessage: e.toString().replaceAll('Exception: ', ''),
      );
      return null;
    }
  }

  void setLoading() {
  state = state.copyWith(status: DiagnosisStatus.loading);
  }

  void reset() {
  state = const DiagnosisState();
  }
}

final diagnosisProvider =
    StateNotifierProvider<DiagnosisNotifier, DiagnosisState>((ref) {
  return DiagnosisNotifier(
    ref.read(diagnosisServiceProvider),
    ref.read(historyRepositoryProvider),
  );
});

// ────────────────────────────────────────────
// History
// ────────────────────────────────────────────

final historyProvider =
    FutureProvider<List<DiagnosisResultModel>>((ref) async {
  return ref.read(historyRepositoryProvider).getHistory();
});
