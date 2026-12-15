import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/asmaa_allah.dart';
import '../cubit/azkar_content_cubit.dart';
import '../sections/asmaa_allah_section.dart';

class AsmaaAllahPage extends StatelessWidget {
  const AsmaaAllahPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AzkarContentCubit<AsmaaAllah>(AzkarDI.repo.getAsmaaAllah)..load(),
      child: Scaffold(
        appBar: AppBar(title: const Text('أسماء الله الحسنى')),
        body: const AsmaaAllahSection(),
      ),
    );
  }
}
