import '../../core/di/app_di.dart';
import 'data/repos/azkar_repo_impl.dart';
import 'domain/repos/azkar_repo.dart';

abstract final class AzkarDI {
  static final AzkarRepo repo = AzkarRepoImpl(AppDI.storage);
}
