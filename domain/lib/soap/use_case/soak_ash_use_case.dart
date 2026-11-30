import 'package:domain/book/repository/book_repository.dart';
import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/material/model/game_material.dart';
import 'package:domain/material/repository/material_repository.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';

final class SoakAshUseCase {
  final BookRepository _bookRepository;
  final FeedbackRepository _feedbackRepository;
  final InventoryRepository _inventoryRepository;
  final MaterialRepository _materialRepository;
  final SelectionRepository _selectionRepository;
  final SoundRepository _soundRepository;

  const SoakAshUseCase({
    required this._bookRepository,
    required this._feedbackRepository,
    required this._inventoryRepository,
    required this._materialRepository,
    required this._selectionRepository,
    required this._soundRepository,
  });

  bool call() {
    if (_selectionRepository.selection.material != GameMaterial.ash || _materialRepository.count(.ash) == 0) {
      return false;
    }
    if (!_inventoryRepository.add(.lye)) {
      _feedbackRepository.show(const FeedbackMessage(text: 'Your inventory is full'));
      return true;
    }
    _materialRepository.remove(
      .ash,
      1,
    );
    _bookRepository.write(.lye);
    if (_materialRepository.count(.ash) == 0) {
      _selectionRepository.reset();
    }
    _soundRepository.play(.pickUp);
    _feedbackRepository.show(
      const FeedbackMessage(
        text: 'You soaked ash in the lake +1 lye',
        mood: .happy,
      ),
    );
    return true;
  }
}
