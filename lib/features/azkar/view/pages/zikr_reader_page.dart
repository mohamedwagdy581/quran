import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../cubit/zikr_reader_cubit.dart';
import '../sections/zikr_reader_section.dart';

class ZikrReaderPage extends StatelessWidget {
  const ZikrReaderPage({super.key, required this.categoryId});

  final String categoryId;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ZikrReaderCubit(AzkarDI.repo, categoryId)..load(),
      child: Scaffold(
        appBar: AppBar(
          title: Builder(
            builder: (context) => Text(
              context.select(
                (ZikrReaderCubit c) => c.state.category?.title ?? '',
              ),
            ),
          ),
        ),
        body: const ZikrReaderSection(),
      ),
    );
  }
}
