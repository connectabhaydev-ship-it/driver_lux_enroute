import 'package:dartz/dartz.dart' hide State;
import 'package:dio/dio.dart';
import 'package:driver_lux_enroute/core/design_system/design_system.dart';
import 'package:driver_lux_enroute/core/enums/enums.dart';
import 'package:driver_lux_enroute/core/localization/l10n/app_localizations.dart';
import 'package:driver_lux_enroute/core/network/network.dart';
import 'package:driver_lux_enroute/core/widget_keys/widget_keys.dart';
import 'package:driver_lux_enroute/core/widgets/widgets.dart';
import 'package:driver_lux_enroute/features/static_pages/data/data_sources/remote/static_page_remote_data_source.dart';
import 'package:driver_lux_enroute/features/static_pages/data/models/static_page_model.dart';
import 'package:driver_lux_enroute/features/static_pages/domain/entities/static_page_entity.dart';
import 'package:driver_lux_enroute/features/static_pages/domain/repositories/static_page_repository.dart';
import 'package:driver_lux_enroute/features/static_pages/domain/use_cases/static_page_use_case.dart';
import 'package:driver_lux_enroute/features/static_pages/presentation/bloc/static_page_cubit.dart';
import 'package:driver_lux_enroute/features/static_pages/presentation/screens/static_page_screen.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../support/in_memory_hydrated_storage.dart';

const _json = {
  'url': 's3.us-east-1.amazonaws.com/luxenroute/terms.pdf',
  'docType': 'pdf',
  'status': 'termsNConditions',
  'webviewId': '63be79a1b3f23354fc925e87',
};
const _page = StaticPageModel(
  url: 'https://s3.test/terms.pdf',
  page: StaticPage.termsAndConditions,
  docType: StaticPageDocType.pdf,
);

class _FakeApiService implements ApiService {
  _FakeApiService(this.data);

  final List<Object?> data;
  String? url;
  Map<String, dynamic>? query;

  @override
  Future<dynamic> getApiService({
    required String url,
    Map<String, dynamic>? headers,
    Map<String, dynamic>? queryParams,
    CancelToken? cancelToken,
  }) async {
    this.url = url;
    query = queryParams;
    return {'statusCode': 200, 'message': 'Success', 'data': data};
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeRepository implements StaticPageRepository {
  Either<Exception, StaticPageEntity?> result = const Right(_page);
  int calls = 0;

  @override
  Future<Either<Exception, StaticPageEntity?>> getPage(StaticPage page) async {
    calls++;
    return result;
  }
}

void main() {
  late _FakeRepository repo;

  setUp(() {
    HydratedBloc.storage = InMemoryHydratedStorage();
    repo = _FakeRepository();
  });

  StaticPageCubit cubit([StaticPage page = StaticPage.termsAndConditions]) =>
      StaticPageCubit(page: page, staticPageUseCase: StaticPageUseCase(repo));

  test('every page has the API status value', () {
    expect(StaticPage.values.map((p) => p.apiValue), [
      'termsNConditions',
      'privacyPolicy',
      'copyRight',
      'help',
      'refundPolicy',
      'disclaimer',
    ]);
  });

  test('model parses every field, adds a missing scheme, round-trips', () {
    final model = StaticPageModel.fromJson(_json)!;
    expect(model.id, '63be79a1b3f23354fc925e87');
    expect(model.page, StaticPage.termsAndConditions);
    expect(model.docType, StaticPageDocType.pdf);
    expect(
      model.url,
      'https://s3.us-east-1.amazonaws.com/luxenroute/terms.pdf',
    );
    expect(StaticPageModel.fromJson(model.toJson()), model);
    expect(StaticPageModel.fromJson(const {'url': ''}), isNull);
  });

  test('getPage filters by status and picks that page', () async {
    final api = _FakeApiService([
      {..._json, 'status': 'help'},
      _json,
    ]);
    final page = await StaticPageRemoteDataSourceImpl(api)
        .getPage(StaticPage.termsAndConditions);
    expect(api.url, '/api/v1/webview');
    expect(api.query, {'status': 'termsNConditions'});
    expect(page?.page, StaticPage.termsAndConditions);
  });

  test('getPage is null for an empty list', () async {
    final page = await StaticPageRemoteDataSourceImpl(_FakeApiService(const []))
        .getPage(StaticPage.help);
    expect(page, isNull);
  });

  test('the page is cached per page and survives a failed refresh', () async {
    final first = cubit();
    await first.load();
    expect(first.state.apiStatus, ApiStatus.success);
    await first.close();

    repo.result = Left(Exception('offline'));
    final reopened = cubit();
    expect(reopened.state.page, _page);
    expect(reopened.state.apiStatus, ApiStatus.initial);
    await reopened.load();
    expect(reopened.state.page, _page);
    expect(reopened.state.apiStatus, ApiStatus.error);

    expect(cubit(StaticPage.help).state.page, isNull);
  });

  testWidgets('loader, then the error with Retry when no page is set', (
    tester,
  ) async {
    repo.result = const Right(null);
    final bloc = cubit();
    addTearDown(bloc.close);
    await tester.pumpWidget(
      MaterialApp(
        theme: AppLightTheme.theme,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: BlocProvider.value(
          value: bloc,
          child: const StaticPageScreen(page: StaticPage.termsAndConditions),
        ),
      ),
    );
    await tester.pump();
    expect(find.byKey(CommonWidgetKeys.webPagePage), findsOneWidget);
    expect(find.byType(AppLoadingIndicator), findsOneWidget);

    await bloc.load();
    await tester.pump();
    expect(find.byKey(CommonWidgetKeys.webPageErrorState), findsOneWidget);

    await tester.tap(find.byKey(CommonWidgetKeys.webPageRetryButton));
    await tester.pump();
    expect(repo.calls, 2);
  });
}
