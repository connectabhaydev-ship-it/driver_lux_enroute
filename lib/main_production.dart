import 'app/bootstrap.dart';
import 'config/env/app_environment.dart';
import 'config/env/env_production.dart';

Future<void> main() =>
    bootstrap(AppEnvironment.production, const EnvProduction());
