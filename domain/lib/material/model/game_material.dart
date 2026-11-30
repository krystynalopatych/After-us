enum GameMaterial {
  plastic(
    airPoints: 3,
    pollutesWater: true,
  ),
  cloth(
    airPoints: 2,
    pollutesWater: true,
  ),
  sand,
  wood,
  metal(pollutesWater: true),
  organics(airPoints: 0),
  cardboard,
  seeds,
  clay,
  oil(
    airPoints: 3,
    pollutesWater: true,
    pollutesSoil: true,
    isLiquid: true,
  ),
  chlorine(
    pollutesWater: true,
    pollutesSoil: true,
    isLiquid: true,
  ),
  charcoal,
  compost(airPoints: 0),
  clayPot,
  ash;

  final int airPoints;
  final bool pollutesWater;
  final bool pollutesSoil;
  final bool isLiquid;

  const GameMaterial({
    this.airPoints = 1,
    this.pollutesWater = false,
    this.pollutesSoil = false,
    this.isLiquid = false,
  });
}
