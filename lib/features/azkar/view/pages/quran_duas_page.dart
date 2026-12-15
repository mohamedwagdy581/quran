import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/quran_dua.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/quran_duas_section.dart';

class QuranDuasPage extends StatelessWidget {
  const QuranDuasPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AzkarContentCubit<List<QuranDua>>(AzkarDI.repo.getQuranDuas)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('أدعية قرآنية')),
        body: const QuranDuasSection(),
      ),
    );
  }
}
