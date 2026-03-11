import 'package:freezed_annotation/freezed_annotation.dart';

part 'site_visit_model.freezed.dart';
part 'site_visit_model.g.dart';

@freezed
class SiteVisitModel with _$SiteVisitModel {
  const factory SiteVisitModel({
    required String id,
    required String title,
    required String projectId,
    required DateTime createdAt,
  }) = _SiteVisitModel;

  factory SiteVisitModel.fromJson(Map<String, dynamic> json) =>
      _$SiteVisitModelFromJson(json);
}
