import 'app/bootstrap.dart';
import 'config/env/app_environment.dart';
import 'config/env/env_development.dart';

Future<void> main() =>
    bootstrap(AppEnvironment.development, const EnvDevelopment());
