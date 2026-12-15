import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/mobashar.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/mobashar_detail_section.dart';

class MobasharDetailPage extends StatelessWidget {
  const MobasharDetailPage({super.key, required this.index});

  final int index;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AzkarContentCubit<List<Mobashar>>(AzkarDI.repo.getMobasharon)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('العشرة المبشرون بالجنة')),
        body: MobasharDetailSection(index: index),
      ),
    );
  }
}
