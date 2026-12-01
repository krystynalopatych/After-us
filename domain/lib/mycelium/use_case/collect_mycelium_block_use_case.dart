import 'package:domain/feedback/model/feedback_message.dart';
import 'package:domain/feedback/repository/feedback_repository.dart';
import 'package:domain/inventory/repository/inventory_repository.dart';
import 'package:domain/mycelium/repository/mycelium_repository.dart';
import 'package:domain/sound/repository/sound_repository.dart';

final class CollectMyceliumBlockUseCase {
  final FeedbackRepository _feedbackRepository;
  final InventoryRepository _inventoryRepository;
  final MyceliumRepository _myceliumRepository;
  final SoundRepository _soundRepository;

  const CollectMyceliumBlockUseCase({
    required this._feedbackRepository,
    required this._inventoryRepository,
    required this._myceliumRepository,
    required this._soundRepository,
  });

  void call(int spot) {
    final block = _myceliumRepository.patch.blocks.elementAtOrNull(spot);
    if (block == null) {
      return;
    }
    if (!block.isReady) {
      _feedbackRepository.show(const FeedbackMessage(text: 'The mycelium block is not ready yet'));
      return;
    }
    if (!_inventoryRepository.add(.myceliumBlock)) {
      _feedbackRepository.show(const FeedbackMessage(text: 'Your inventory is full'));
      return;
    }
    _myceliumRepository.collect(spot);
    _soundRepository.play(.pickUp);
    _feedbackRepository.show(
      const FeedbackMessage(
        text: 'You took a mycelium block +1 mycelium block',
        mood: .happy,
      ),
    );
  }
}
