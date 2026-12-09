import 'package:bloc/bloc.dart';

import '../utils/logger.dart';

class AppBlocObserver extends BlocObserver {
  const AppBlocObserver();

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    AppLogger.d('${bloc.runtimeType} $change', tag: 'BLOC');
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.e('${bloc.runtimeType}', error: error, stackTrace: stackTrace, tag: 'BLOC');
    super.onError(bloc, error, stackTrace);
  }
}
