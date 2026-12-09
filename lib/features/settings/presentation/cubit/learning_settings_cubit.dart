import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/error/failures.dart';
import '../../domain/learning_settings.dart';

sealed class LearningSettingsState {
  const LearningSettingsState();
}

final class LearningSettingsLoading extends LearningSettingsState {
  const LearningSettingsLoading();
}

final class LearningSettingsLoaded extends LearningSettingsState {
  const LearningSettingsLoaded(this.settings, {this.failure});

  final LearningSettings settings;

  /// Lỗi của lần lưu gần nhất (giá trị cũ được giữ nguyên).
  final Failure? failure;
}

final class LearningSettingsError extends LearningSettingsState {
  const LearningSettingsError(this.failure);

  final Failure failure;
}

class LearningSettingsCubit extends Cubit<LearningSettingsState> {
  LearningSettingsCubit(this._repository) : super(const LearningSettingsLoading());

  final LearningSettingsRepository _repository;

  Future<void> load() async {
    emit(const LearningSettingsLoading());
    final result = await _repository.get();
    if (!isClosed) emit(result.fold(LearningSettingsError.new, LearningSettingsLoaded.new));
  }

  Future<void> update(LearningSettings Function(LearningSettings current) change) async {
    final current = state;
    if (current is! LearningSettingsLoaded) return;

    final updated = change(current.settings);
    emit(LearningSettingsLoaded(updated));
    final result = await _repository.update(updated);
    if (isClosed) return;
    emit(
      result.fold(
        (f) => LearningSettingsLoaded(current.settings, failure: f),
        LearningSettingsLoaded.new,
      ),
    );
  }
}
