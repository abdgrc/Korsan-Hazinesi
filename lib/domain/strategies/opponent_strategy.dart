import '../models/move_choice.dart';

/// Bilgisayar rakibinin sol/sağ sandık seçim stratejisi için ortak sözleşme.
abstract interface class OpponentStrategy {
  /// Kalan [chests] dizisinden alınacak ucu ve altın değerini seçer.
  ///
  /// [chests] boş ise [ArgumentError] fırlatır.
  MoveChoice chooseMove(List<int> chests);
}
