import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/sadaka.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/sadaka_section.dart';

class SadakaPage extends StatelessWidget {
  const SadakaPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarContentCubit<Sadaka>(AzkarDI.repo.getSadaka)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('صدقة جارية')),
        body: const SadakaSection(),
      ),
    );
  }
}
