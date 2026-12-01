import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../core/result/result.dart';
import '../../../domain/usecases/get_gym_details.dart';
import 'gym_state.dart';

export 'gym_state.dart';

/// Starea paginii cu detaliile sălii (GET /feed/details).
/// Datele se cer o singură dată; la următoarele deschideri ale paginii
/// sunt luate din starea deja încărcată.
class GymCubit extends Cubit<GymState> {
  GymCubit(this._getGymDetails) : super(const GymState());

  final GetGymDetails _getGymDetails;

  Future<void> load({bool force = false}) async {
    if (state.status == GymStatus.loading) return;
    if (!force && state.status == GymStatus.success) return;

    emit(GymState(status: GymStatus.loading, gym: state.gym));

    final result = await _getGymDetails();
    if (isClosed) return;

    switch (result) {
      case Success(:final data):
        emit(GymState(status: GymStatus.success, gym: data));
      case Failed(:final failure):
        emit(GymState(
          status: GymStatus.error,
          gym: state.gym,
          errorMessage: failure.message,
        ));
    }
  }
}
