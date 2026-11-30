import 'package:domain/book/model/book_record.dart';
import 'package:domain/book/repository/book_repository.dart';
import 'package:domain/construction/repository/construction_repository.dart';
import 'package:domain/dialogue/model/hero_reaction.dart';
import 'package:domain/dialogue/repository/dialogue_repository.dart';
import 'package:domain/dialogue/repository/hero_reaction_repository.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/material/repository/material_repository.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';
import 'package:domain/player/repository/player_repository.dart';
import 'package:domain/progress/model/game_level.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';
import 'package:domain/station/model/workbench_recipe.dart';
import 'package:domain/station/repository/workbench_repository.dart';

final class CraftUseCase {
  static const _algaePerWater = 2;
  static const _cardboardPerWater = 2;
  static const _dismantleHealthPenalty = 10.0;
  static const _lyeIngredients = {GameMaterial.ash: 1};
  static const _chlorineIngredients = {GameMaterial.chlorine: 1};
  static const _chlorinatedWater = 3;
  static const _myceliumIngredients = {GameMaterial.cardboard: 1};
  static const _filterCleaningIngredients = {
    GameMaterial.sand: 1,
    GameMaterial.charcoal: 1,
  };
  static const _moserLampIngredients = {
    GameMaterial.plastic: 1,
    GameMaterial.chlorine: 1,
  };

  final BookRepository _bookRepository;
  final ConstructionRepository _constructionRepository;
  final DialogueRepository _dialogueRepository;
  final FeedbackRepository _feedbackRepository;
  final HeroReactionRepository _heroReactionRepository;
  final InventoryRepository _inventoryRepository;
  final MaterialRepository _materialRepository;
  final MyceliumRepository _myceliumRepository;
  final PlayerRepository _playerRepository;
  final SelectionRepository _selectionRepository;
  final SoundRepository _soundRepository;
  final WorkbenchRepository _workbenchRepository;

  const CraftUseCase({
    required this._bookRepository,
    required this._constructionRepository,
    required this._dialogueRepository,
    required this._feedbackRepository,
    required this._heroReactionRepository,
    required this._inventoryRepository,
    required this._materialRepository,
    required this._myceliumRepository,
    required this._playerRepository,
    required this._selectionRepository,
    required this._soundRepository,
    required this._workbenchRepository,
  });

  bool call(GameLevel level) {
    final placed = _workbenchRepository.slots.nonNulls;
    final materials = <GameMaterial, int>{};
    for (final material in placed.map((slot) => slot.material).nonNulls) {
      materials.update(
        material,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }
    final items = placed.map((slot) => slot.item).nonNulls.toList();
    final isCrafted = switch (items) {
      [] => _craft(
        materials,
        level,
      ),
      [InventoryItem.electronics] when materials.isEmpty => _dismantleElectronics(),
      [InventoryItem.mushrooms]
          when level == .level3 &&
              _isExactly(
                materials,
                _myceliumIngredients,
              ) =>
        _plantMycelium(),
      [InventoryItem.cloggedWaterFilter]
          when _isExactly(
            materials,
            _filterCleaningIngredients,
          ) =>
        _cleanFilter(),
      _ when materials.keys.length == 1 && materials.keys.single == GameMaterial.cardboard => _soakCardboard(
        materials[GameMaterial.cardboard] ?? 0,
        items,
      ),
      [final water]
          when _isExactly(
                materials,
                _lyeIngredients,
              ) &&
              water.water == .lake =>
        _withWater(
          water,
          result: .lye,
          record: .lye,
          text: 'You soaked ash in lake water +1 lye',
        ),
      [final water]
          when _isExactly(
                materials,
                _chlorineIngredients,
              ) &&
              water.water == .lake =>
        _chlorinateWater(water),
      [final water]
          when _isExactly(
                materials,
                _moserLampIngredients,
              ) &&
              (water.water?.isClean ?? false) =>
        _withWater(
          water,
          result: .moserLamp,
          record: .moserLamp,
          text: 'You made a Moser lamp',
        ),
      _ => _soakAlgae(
        materials,
        items,
      ),
    };
    if (isCrafted) {
      _workbenchRepository.reset();
      _selectionRepository.reset();
      _soundRepository.play(.pickUp);
    }
    return isCrafted;
  }

  bool _craft(
    Map<GameMaterial, int> materials,
    GameLevel level,
  ) {
    final recipe = WorkbenchRecipe.fromMaterials(
      materials,
      level,
    );
    if (recipe == null) {
      _show(const FeedbackMessage(text: 'Nothing can be crafted from this'));
      return false;
    }
    if (!_inventoryRepository.add(recipe.result)) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    if (recipe.construction case final construction?) {
      _constructionRepository.build(construction);
    }
    _bookRepository.write(recipe.record);
    _show(
      FeedbackMessage(
        text: _text(recipe),
        mood: .happy,
      ),
    );
    return true;
  }

  bool _soakAlgae(
    Map<GameMaterial, int> materials,
    List<InventoryItem> items,
  ) {
    final algae = items.where((item) => item == .algae).length;
    final waters = items.where((item) => item.water?.isClean ?? false).toList();
    if (materials.isNotEmpty ||
        waters.length != 1 ||
        algae == 0 ||
        algae > _algaePerWater ||
        algae + 1 != items.length) {
      _show(const FeedbackMessage(text: 'Nothing can be crafted from this'));
      return false;
    }
    final water = waters.single;
    if (!_inventoryRepository.exchange(
      const [],
      [
        ...List.filled(
          algae,
          InventoryItem.algaeSoaked,
        ),
        ?water.emptyBottle,
      ],
    )) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    if (water.container case final container?) {
      _materialRepository.add(container);
    }
    _bookRepository.write(BookRecord.soakedAlgae);
    _show(
      FeedbackMessage(
        text: 'You soaked the algae +$algae soaked algae',
        mood: .happy,
      ),
    );
    return true;
  }

  bool _soakCardboard(
    int cardboard,
    List<InventoryItem> items,
  ) {
    final water = items.singleOrNull;
    if (water == null || water.water == null || cardboard > _cardboardPerWater) {
      _show(const FeedbackMessage(text: 'Nothing can be crafted from this'));
      return false;
    }
    if (!_inventoryRepository.exchange(
      const [],
      [
        ...List.filled(
          cardboard,
          InventoryItem.wetCardboard,
        ),
        ?water.emptyBottle,
      ],
    )) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    if (water.container case final container?) {
      _materialRepository.add(container);
    }
    _bookRepository.write(BookRecord.wetCardboard);
    _show(
      FeedbackMessage(
        text: 'You soaked the cardboard +$cardboard wet cardboard',
        mood: .happy,
      ),
    );
    return true;
  }

  bool _plantMycelium() {
    if (!_myceliumRepository.plant()) {
      _show(const FeedbackMessage(text: 'All mycelium spots are taken'));
      return false;
    }
    _bookRepository.write(.myceliumBlock);
    _show(
      const FeedbackMessage(
        text: 'A mycelium block started to grow near the house',
        mood: .happy,
      ),
    );
    return true;
  }

  bool _cleanFilter() {
    if (!_inventoryRepository.add(.waterFilter)) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    _bookRepository.write(.filterCleaning);
    _show(
      const FeedbackMessage(
        text: 'You cleaned the water filter with fresh sand and charcoal',
        mood: .happy,
      ),
    );
    return true;
  }

  bool _dismantleElectronics() {
    _materialRepository.add(.metal);
    final stats = _playerRepository.stats;
    _playerRepository.setStats(
      stats.copyWith(
        health: (stats.health - _dismantleHealthPenalty).clamp(
          0.0,
          stats.healthCeiling,
        ),
      ),
    );
    _show(
      const FeedbackMessage(
        text: 'You took the electronics apart +1 metal −10 health',
        mood: .sad,
      ),
    );
    _react(.electronicsDismantled);
    return true;
  }

  bool _chlorinateWater(InventoryItem water) {
    if (!_inventoryRepository.exchange(
      const [],
      [
        ...List.filled(
          _chlorinatedWater,
          InventoryItem.cleanWater,
        ),
        ?water.emptyBottle,
      ],
    )) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    if (water.container case final container?) {
      _materialRepository.add(container);
    }
    _show(
      const FeedbackMessage(
        text: 'You poured chlorine into the water +$_chlorinatedWater clean water',
        mood: .sad,
      ),
    );
    _react(.chlorineInWater);
    return true;
  }

  void _react(HeroReaction reaction) {
    if (_heroReactionRepository.hear(reaction)) {
      _dialogueRepository.say(reaction.line);
    }
  }

  bool _withWater(
    InventoryItem water, {
    required InventoryItem result,
    required BookRecord record,
    required String text,
  }) {
    if (!_inventoryRepository.exchange(
      const [],
      [
        result,
        ?water.emptyBottle,
      ],
    )) {
      _show(const FeedbackMessage(text: 'Your inventory is full'));
      return false;
    }
    final container = water.container;
    if (container != null) {
      _materialRepository.add(container);
    }
    _bookRepository.write(record);
    _show(
      FeedbackMessage(
        text: container != null ? '$text +1 ${container.name}' : text,
        mood: .happy,
      ),
    );
    return true;
  }

  void _show(FeedbackMessage message) => _feedbackRepository.show(message);

  static bool _isExactly(
    Map<GameMaterial, int> materials,
    Map<GameMaterial, int> ingredients,
  ) =>
      materials.length == ingredients.length &&
      ingredients.entries.every((entry) => materials[entry.key] == entry.value);

  static String _text(WorkbenchRecipe recipe) => switch (recipe) {
    .sodisBottle => 'You crafted a SODIS bottle',
    .prefilter => 'You crafted a cloth prefilter',
    .cookingPot => 'You crafted a cooking pot',
    .rocketStove => 'You built a rocket stove',
    .waterFilter => 'You built a water filter',
    .clayFridge => 'You built a clay fridge',
    .gardenBed => 'You made a garden bed',
    .greenhouse => 'You made a greenhouse',
    .ecoBrick => 'You made an eco-brick',
  };
}
