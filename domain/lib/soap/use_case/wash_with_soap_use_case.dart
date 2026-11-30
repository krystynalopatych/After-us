import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/inventory/model/inventory_item.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/player/repository/player_repository.dart';
import 'package:domain/selection/repository/selection_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';

final class WashWithSoapUseCase {
  static const _soapHealth = 15.0;

  final FeedbackRepository _feedbackRepository;
  final InventoryRepository _inventoryRepository;
  final PlayerRepository _playerRepository;
  final SelectionRepository _selectionRepository;
  final SoundRepository _soundRepository;

  const WashWithSoapUseCase({
    required this._feedbackRepository,
    required this._inventoryRepository,
    required this._playerRepository,
    required this._selectionRepository,
    required this._soundRepository,
  });

  bool call(int slot) {
    if (_inventoryRepository.stacks.elementAtOrNull(slot)?.item != InventoryItem.soap ||
        _inventoryRepository.takeAt(slot) == null) {
      return false;
    }
    final stats = _playerRepository.stats;
    _playerRepository.setStats(
      stats.copyWith(
        health: (stats.health + _soapHealth).clamp(
          0.0,
          stats.healthCeiling,
        ),
      ),
    );
    _selectionRepository.selectSlot(null);
    _soundRepository.play(.pickUp);
    _feedbackRepository.show(
      const FeedbackMessage(
        text: 'You washed with soap +15 health',
        heroLine: 'Clean at last... I feel like a person again.',
        mood: .happy,
      ),
    );
    return true;
  }
}
