import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/ruqyah.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/ruqyah_section.dart';

class RuqyahPage extends StatelessWidget {
  const RuqyahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AzkarContentCubit<Ruqyah>(AzkarDI.repo.getRuqyah)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('الرقية الشرعية')),
        body: const RuqyahSection(),
      ),
    );
  }
}
