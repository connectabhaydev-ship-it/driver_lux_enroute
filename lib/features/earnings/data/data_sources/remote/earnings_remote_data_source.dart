import '../../../../../core/enums/enums.dart';
import '../../../../../core/localization/app_l10n.dart';
import '../../../../../core/network/network.dart';
import '../../models/earnings_week_details_model.dart';
import '../../models/earnings_week_model.dart';

abstract class EarningsRemoteDataSource {
  Future<List<EarningsWeekModel>> getWeeklySummary({
    DriverPayoutStatus? status,
  });

  Future<EarningsWeekDetailsModel> getWeekDetails(
    String weekString, {
    DriverPayoutStatus? status,
  });
}

class EarningsRemoteDataSourceImpl implements EarningsRemoteDataSource {
  EarningsRemoteDataSourceImpl(this._api);

  final ApiService _api;

  /// `GET /api/driver/payment/weekly/summary` → `data.driverWeeklyPaymentList`.
  /// Without [status]: every week, paid or pending.
  @override
  Future<List<EarningsWeekModel>> getWeeklySummary({
    DriverPayoutStatus? status,
  }) async {
    final data = _data(
      await _api.getApiService(
        url: ApiEndpoints.driverWeeklySummary,
        queryParams: {'status': ?status?.name},
      ),
    );
    return EarningsWeekModel.listFromJson(data['driverWeeklyPaymentList']);
  }

  /// `GET /api/driver/payment/weekly/details?weekString=` →
  /// `data.{ totalDriverAmount, bookingList }`.
  @override
  Future<EarningsWeekDetailsModel> getWeekDetails(
    String weekString, {
    DriverPayoutStatus? status,
  }) async {
    final data = _data(
      await _api.getApiService(
        url: ApiEndpoints.driverWeeklyDetails,
        queryParams: {'weekString': weekString, 'status': ?status?.name},
      ),
    );
    return EarningsWeekDetailsModel.fromJson(data, weekString: weekString);
  }

  static Map<String, dynamic> _data(Object? json) {
    final data = json is Map<String, dynamic> ? json['data'] : null;
    if (data is! Map<String, dynamic>) {
      throw DataFormatException(appL10n.kSomethingWentWrong);
    }
    return data;
  }
}
