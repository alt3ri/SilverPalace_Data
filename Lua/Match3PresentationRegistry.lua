local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/Presentation/"
local Match3PresentationRegistry = {
  Entities = {},
  Specials = {},
  Combos = {},
  Mechanisms = {},
  MechanismOrder = {
    "Transmission",
    "Rope",
    "Portal",
    "Producer",
    "Collector",
    "SpawnLimit",
    "ThrowRestriction",
    "AttackRestriction"
  }
}
for _, MechanismId in ipairs(Match3PresentationRegistry.MechanismOrder) do
  Match3PresentationRegistry.Mechanisms[MechanismId] = require(Match3ModulePath .. "Mechanisms/Match3" .. MechanismId .. "MechanismPresentation")
end
for _, EntityType in ipairs({
  "Animal",
  "Snow",
  "Icicle",
  "MusicBox",
  "Snail",
  "SnailPath",
  "CustomProducer",
  "Ice",
  "Cage",
  "Coin",
  "Venom",
  "Roost",
  "Pod",
  "GemCloud",
  "DigCloud",
  "SuperBlocker",
  "SugarJar",
  "Honey",
  "Octopus",
  "Missile",
  "GlowFlower",
  "Balloon",
  "SingleTurnTile",
  "Gift",
  "SpecialBox",
  "HoneyBottle",
  "GreyCuteBall",
  "BrownCuteBall",
  "SeaBear",
  "SeaPenguin",
  "SeaSeal",
  "Body",
  "SunFlask",
  "Cupboard",
  "MagicStone",
  "BigEyeMonster",
  "Mimosa",
  "MimosaVine",
  "SnowMonster"
}) do
  Match3PresentationRegistry.Entities[EntityType] = require(Match3ModulePath .. "Entities/Match3" .. EntityType .. "EntityPresentation")
end
for _, SpecialId in ipairs({
  "LineH",
  "LineV",
  "Bomb",
  "Bird"
}) do
  Match3PresentationRegistry.Specials[SpecialId] = require(Match3ModulePath .. "Specials/Match3" .. SpecialId .. "SpecialPresentation")
end
for _, ComboId in ipairs({
  "BirdAnimal",
  "BirdLine",
  "BirdBomb"
}) do
  Match3PresentationRegistry.Combos[ComboId] = require(Match3ModulePath .. "Combos/Match3" .. ComboId .. "ComboPresentation")
end
return Match3PresentationRegistry
