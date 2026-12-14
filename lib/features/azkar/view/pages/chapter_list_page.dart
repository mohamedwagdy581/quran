import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../azkar_di.dart';
import '../../domain/models/azkar_collection.dart';
import '../cubit/chapter_list_cubit.dart';
import '../sections/chapter_list_section.dart';

/// Lists the categories of a collection; each opens in the counter reader.
class ChapterListPage extends StatelessWidget {
  const ChapterListPage({super.key, required this.collection});

  final AzkarCollection collection;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => ChapterListCubit(AzkarDI.repo, collection)..load(),
      child: Scaffold(
        appBar: AppBar(title: Text(collection.title)),
        body: const ChapterListSection(),
      ),
    );
  }
}
