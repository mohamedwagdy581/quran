import '../../core/di/app_di.dart';
import 'data/repos/sebha_repo_impl.dart';
import 'domain/repos/sebha_repo.dart';

abstract final class SebhaDI {
  static final SebhaRepo repo = SebhaRepoImpl(AppDI.storage);
}
