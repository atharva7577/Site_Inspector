import 'package:freezed_annotation/freezed_annotation.dart';

part 'pin_model.freezed.dart';
part 'pin_model.g.dart';

@freezed
class PinModel with _$PinModel {
  const factory PinModel({
    required String id,
    required double x,
    required double y,
    @Default(0.0) double angle,
    required String title,
    required String trade,
    required String observationType,
    @Default('Open') String status,
    String? assignedTo,
    String? notes,
    required String siteVisitId,
    @Default([]) List<PinPhoto> photos,
  }) = _PinModel;

  factory PinModel.fromJson(Map<String, dynamic> json) =>
      _$PinModelFromJson(json);
}

@freezed
class PinPhoto with _$PinPhoto {
  const factory PinPhoto({
    required String id,
    required String imageUrl,
    required String pinId,
  }) = _PinPhoto;

  factory PinPhoto.fromJson(Map<String, dynamic> json) =>
      _$PinPhotoFromJson(json);
}
