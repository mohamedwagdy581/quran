import 'package:equatable/equatable.dart';

import '../../../../core/utils/load_status.dart';

class AzkarContentState<T> extends Equatable {
  const AzkarContentState({
    this.status = LoadStatus.initial,
    this.data,
    this.error,
  });

  final LoadStatus status;
  final T? data;
  final String? error;

  AzkarContentState<T> copyWith({LoadStatus? status, T? data, String? error}) {
    return AzkarContentState<T>(
      status: status ?? this.status,
      data: data ?? this.data,
      error: error,
    );
  }

  @override
  List<Object?> get props => [status, data, error];
}
