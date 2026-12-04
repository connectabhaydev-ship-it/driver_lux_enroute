import 'app/bootstrap.dart';
import 'config/env/app_environment.dart';
import 'config/env/env_staging.dart';

Future<void> main() => bootstrap(AppEnvironment.staging, const EnvStaging());
