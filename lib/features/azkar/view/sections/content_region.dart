import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/ui/app_data_state.dart';
import '../../../../core/utils/load_status.dart';
import '../cubit/azkar_content_cubit.dart';
import '../cubit/azkar_content_state.dart';

/// Loading/error handling around the data of an [AzkarContentCubit].
class ContentRegion<T> extends StatelessWidget {
  const ContentRegion({super.key, required this.builder});

  final Widget Function(BuildContext context, T data) builder;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AzkarContentCubit<T>, AzkarContentState<T>>(
      builder: (context, state) {
        final data = state.data;
        return AppDataRegion(
          loading:
              state.status == LoadStatus.loading ||
              state.status == LoadStatus.initial,
          error: state.error,
          onRetry: context.read<AzkarContentCubit<T>>().load,
          child: data == null
              ? const SizedBox.shrink()
              : builder(context, data),
        );
      },
    );
  }
}
