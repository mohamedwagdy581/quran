import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/mobashar.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/mobasharon_section.dart';

class MobasharonPage extends StatelessWidget {
  const MobasharonPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AzkarContentCubit<List<Mobashar>>(AzkarDI.repo.getMobasharon)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('العشرة المبشرون بالجنة')),
        body: const MobasharonSection(),
      ),
    );
  }
}
