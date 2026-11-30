import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/goal/repository/goal_count_repository.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/shelter/model/shelter.dart';
import 'package:domain/shelter/repository/shelter_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';

final class BuildShelterUseCase {
  final FeedbackRepository _feedbackRepository;
  final GoalCountRepository _goalCountRepository;
  final InventoryRepository _inventoryRepository;
  final SelectionRepository _selectionRepository;
  final ShelterRepository _shelterRepository;
  final SoundRepository _soundRepository;

  const BuildShelterUseCase({
    required this._feedbackRepository,
    required this._goalCountRepository,
    required this._inventoryRepository,
    required this._selectionRepository,
    required this._shelterRepository,
    required this._soundRepository,
  });

  void call(int site) {
    final shelter = _shelterRepository.shelters.elementAtOrNull(site);
    final part = shelter?.nextPart;
    if (shelter == null || part == null) {
      _show(const FeedbackMessage(text: 'This shelter is ready'));
      return;
    }
    final selection = _selectionRepository.selection;
    final slot = selection.slot;
    final stack = slot == null || selection.material != null ? null : _inventoryRepository.stacks.elementAtOrNull(slot);
    if (slot == null || stack?.item != part) {
      _show(FeedbackMessage(text: _need(shelter)));
      return;
    }
    final isLastOfStack = stack?.count == 1;
    _inventoryRepository.takeAt(slot);
    _shelterRepository.addPart(site);
    switch (_shelterRepository.shelters[site]) {
      case Shelter(isBuilt: true):
        _goalCountRepository.add(.lamp);
      case Shelter(hasRoof: true):
        _goalCountRepository.add(.shelter);
      case _:
        break;
    }
    if (isLastOfStack) {
      _selectionRepository.reset();
    }
    _soundRepository.play(.pickUp);
    _show(
      FeedbackMessage(
        text: _built(_shelterRepository.shelters[site]),
        mood: .happy,
      ),
    );
  }

  void _show(FeedbackMessage message) => _feedbackRepository.show(message);

  static String _need(Shelter shelter) {
    final progress = '(${shelter.layerParts}/${shelter.layerPartsNeeded})';
    return switch (shelter.nextPart) {
      InventoryItem.ecoBrick => 'Put an eco-brick here $progress',
      InventoryItem.myceliumBlock => 'Put a mycelium block here $progress',
      _ => 'Put a Moser lamp here',
    };
  }

  static String _built(Shelter shelter) => switch (shelter) {
    Shelter(isBuilt: true) => 'The Moser lamp lights up the shelter',
    Shelter(hasRoof: true, layerParts: 0) => 'The shelter is built Now hang a Moser lamp',
    Shelter(hasWalls: true, layerParts: 0) => 'The eco-brick walls are up Now a mycelium roof',
    Shelter(hasWalls: true) => 'You put a mycelium block ${shelter.layerParts}/${shelter.layerPartsNeeded}',
    _ => 'You put an eco-brick ${shelter.layerParts}/${shelter.layerPartsNeeded}',
  };
}
