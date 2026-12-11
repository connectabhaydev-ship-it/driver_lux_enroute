import 'package:equatable/equatable.dart';
import 'package:flutter/foundation.dart';

import '../../../../core/network/network.dart';
import '../../domain/entities/static_page_entity.dart';

@immutable
class StaticPageState extends Equatable {
  const StaticPageState({this.page, this.apiStatus = ApiStatus.initial});

  /// Null until loaded.
  final StaticPageEntity? page;
  final ApiStatus apiStatus;

  @override
  List<Object?> get props => [page, apiStatus];
}
