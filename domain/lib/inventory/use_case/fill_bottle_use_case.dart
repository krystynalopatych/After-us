import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/dialogue/repository/dialogue_repository.dart';
import 'package:domain/dialogue/repository/hero_reaction_repository.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/inventory/model/water_bottle.dart';
import 'package:domain/inventory/model/water_kind.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/material/repository/material_repository.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';
import 'package:domain/water_filter/repository/water_filter_repository.dart';

final class FillBottleUseCase {
  static const _bottlePlastic = 1;
  static const _bottlesPerFilter = 3;

  final DialogueRepository _dialogueRepository;
  final FeedbackRepository _feedbackRepository;
  final HeroReactionRepository _heroReactionRepository;
  final InventoryRepository _inventoryRepository;
  final MaterialRepository _materialRepository;
  final SelectionRepository _selectionRepository;
  final SoundRepository _soundRepository;
  final WaterFilterRepository _waterFilterRepository;

  const FillBottleUseCase({
    required this._dialogueRepository,
    required this._feedbackRepository,
    required this._heroReactionRepository,
    required this._inventoryRepository,
    required this._materialRepository,
    required this._selectionRepository,
    required this._soundRepository,
    required this._waterFilterRepository,
  });

  bool call(
    WaterBottle bottle,
    WaterKind water,
    GameLevel level,
  ) {
    final filled = InventoryItem.filledWith(
      water,
      bottle,
    );
    final hasBottle = switch (bottle) {
      .sodis => _inventoryRepository.count(.sodisBottle) > 0,
      .plastic => _materialRepository.count(.plastic) > 0,
    };
    if (!hasBottle) {
      _feedbackRepository.show(FeedbackMessage(text: _missingText(bottle)));
      return false;
    }
    final selection = _selectionRepository.selection;
    final isThroughCloggedFilter =
        water == .lake &&
        switch (selection.slot) {
          final slot? => _inventoryRepository.stacks.elementAtOrNull(slot)?.item == InventoryItem.cloggedWaterFilter,
          null => false,
        };
    final isStored = switch (bottle) {
      .sodis => _inventoryRepository.replace(
        .sodisBottle,
        [filled],
      ),
      .plastic => _inventoryRepository.add(filled),
    };
    if (!isStored) {
      _feedbackRepository.show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    if (bottle == .plastic) {
      _materialRepository.remove(
        .plastic,
        _bottlePlastic,
      );
    }
    final isClogged = _useFilter(
      water,
      level,
    );
    if (selection.slot != null || (selection.material != null && _materialRepository.count(.plastic) == 0)) {
      _selectionRepository.reset();
    }
    _soundRepository.play(.pickUp);
    final text = 'You filled a ${_bottleName(bottle)} with ${_waterName(water)}';
    _feedbackRepository.show(
      isThroughCloggedFilter || isClogged
          ? FeedbackMessage(
              text: [
                text,
                if (isThroughCloggedFilter) 'The clogged filter lets dirty water through',
                if (isClogged) 'Your water filter is clogged',
              ].join('\n'),
              mood: .sad,
            )
          : FeedbackMessage(text: text),
    );
    if (isClogged && _heroReactionRepository.hear(.filterClogged)) {
      _dialogueRepository.say(HeroReaction.filterClogged.line);
    }
    return true;
  }

  bool _useFilter(
    WaterKind water,
    GameLevel level,
  ) {
    if (water != .filtered || !level.hasCloggingFilter) {
      return false;
    }
    _waterFilterRepository.addBottle();
    if (_waterFilterRepository.bottles < _bottlesPerFilter) {
      return false;
    }
    _inventoryRepository.replace(
      .waterFilter,
      const [InventoryItem.cloggedWaterFilter],
    );
    _waterFilterRepository.reset();
    return true;
  }

  static String _missingText(WaterBottle bottle) => switch (bottle) {
    .sodis => 'You have no empty SODIS bottle',
    .plastic => 'You have no plastic bottle',
  };

  static String _bottleName(WaterBottle bottle) => switch (bottle) {
    .sodis => 'SODIS bottle',
    .plastic => 'plastic bottle',
  };

  static String _waterName(WaterKind water) => switch (water) {
    .lake => 'lake water',
    .strained => 'strained water',
    .filtered => 'filtered water',
    .disinfected || .boiled => 'clean water',
  };
}
