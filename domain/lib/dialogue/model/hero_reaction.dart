enum HeroReaction {
  lakePolluted(line: 'What have I done... The water is turning dark, and this is the only lake around.'),
  trashDumped(line: 'More trash rotting in the open... The air already smells worse.'),
  plasticBurned(line: "Cough... That black smoke can't be good. Wood would have been enough."),
  clothBurned(line: 'Cough... Burning cloth was a bad idea.'),
  tooManyFires(line: 'So much smoke today... I should save the fire for what really matters.'),
  dirtyAir(line: "It's harder to breathe... The air gets heavier every day."),
  darkSky(line: 'The sky is getting darker... Is that because of me?'),
  pollutedWaterDrunk(line: "Ugh... It tastes like plastic. I shouldn't have thrown it in."),
  survivorsNote(line: 'Other people made it this far... I hope they found something to eat.'),
  level2Intro(
    line: "The cattail is gone and the dump is picked clean... If I want to eat, I'll have to grow my own food.",
  ),
  cardboardBurned(line: "That cardboard could have grown mushrooms... and now it's just smoke."),
  seedsEaten(line: "I shouldn't have... Those seeds could have fed me for days."),
  soilPolluted(line: 'The ground is turning grey... Nothing good will grow here now.'),
  oilBurned(line: 'That oil was meant for soap... Now the air stinks of it.'),
  chlorineInWater(line: 'Clean water, yes... but that chlorine was meant for the lamps.'),
  electronicsBurned(line: 'That smoke was poison... I should never burn wires.'),
  electronicsDismantled(line: 'My hands sting... There was something toxic inside.'),
  soapMade(line: 'Real soap... Whoever comes here will be able to stay clean.'),
  soapWashed(line: 'Clean at last... I feel like a person again.'),
  level3Intro(
    line: "I'm not the only one left... Whoever wrote that note will need shelter. I can build it from what others threw away.",
  ),
  filterClogged(
    line: 'The water comes out murky... The filter is full of dirt. Fresh sand and charcoal should fix it.',
  );

  final String line;

  const HeroReaction({required this.line});
}
