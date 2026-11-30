part of 'workbench_bloc.dart';

final class WorkbenchState extends Equatable {
  static const emptySlots = <WorkbenchItem?>[null, null, null, null];

  final GameLevel level;
  final List<WorkbenchItem?> slots;
  final bool hasNewRecord;

  const WorkbenchState({
    this.level = .level1,
    this.slots = emptySlots,
    this.hasNewRecord = false,
  });

  WorkbenchState copyWith({
    GameLevel? level,
    List<WorkbenchItem?>? slots,
    bool? hasNewRecord,
  }) => WorkbenchState(
    level: level ?? this.level,
    slots: slots ?? this.slots,
    hasNewRecord: hasNewRecord ?? this.hasNewRecord,
  );

  @override
  List<Object?> get props => [level, slots, hasNewRecord];
}
