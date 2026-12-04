import 'package:equatable/equatable.dart';

class DateModel extends Equatable {
  final String date;
  final String dayName;
  final int dayNum;

  const DateModel({
    required this.date,
    required this.dayName,
    required this.dayNum,
  });

  factory DateModel.fromJson(Map<String, dynamic> json) {
    return DateModel(
      date: json['date'] ?? '',
      dayName: json['dayName'] ?? '',
      dayNum: json['dayNum'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {"date": date, "dayName": dayName, "dayNum": dayNum};
  }

  DateModel copyWith({String? date, String? dayName, int? dayNum}) {
    return DateModel(
      date: date ?? this.date,
      dayName: dayName ?? this.dayName,
      dayNum: dayNum ?? this.dayNum,
    );
  }

  factory DateModel.object() {
    return const DateModel(date: '', dayName: '', dayNum: 0);
  }

  @override
  List<Object?> get props => [date, dayName, dayNum];
}
