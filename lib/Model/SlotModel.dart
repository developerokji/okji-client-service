import 'package:equatable/equatable.dart';

class AvailableSlotModel extends Equatable {
  final String workTime;
  final String label;
  final bool disabled;

  const AvailableSlotModel({
    required this.workTime,
    required this.label,
    required this.disabled,
  });

  factory AvailableSlotModel.fromJson(Map<String, dynamic> json) {
    return AvailableSlotModel(
      workTime: json['workTime'] ?? '',
      label: json['label'] ?? '',
      disabled: json['disabled'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'workTime': workTime, 'label': label, 'disabled': disabled};
  }

  AvailableSlotModel copyWith({
    String? workTime,
    String? label,
    bool? disabled,
  }) {
    return AvailableSlotModel(
      workTime: workTime ?? this.workTime,
      label: label ?? this.label,
      disabled: disabled ?? this.disabled,
    );
  }

  @override
  List<Object?> get props => [workTime, label, disabled];
}
