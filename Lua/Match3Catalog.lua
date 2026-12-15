local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Entries = {
  {"Traits", "Layered"},
  {
    "Traits",
    "AdjacentHit"
  },
  {"Traits", "LineStop"},
  {
    "Traits",
    "ContentLock"
  },
  {
    "Traits",
    "AttackImmune"
  },
  {
    "Traits",
    "ChargedRelease"
  },
  {"Traits", "TimedCover"},
  {
    "Traits",
    "TimedFreeze"
  },
  {
    "Traits",
    "MobileCover"
  },
  {
    "Traits",
    "FootprintOwner"
  },
  {
    "Traits",
    "IndependentPart"
  },
  {
    "Traits",
    "ExplodeOnClear"
  },
  {"Abilities", "Line"},
  {"Abilities", "Area"},
  {
    "Abilities",
    "DirectionalPattern"
  },
  {
    "Abilities",
    "ColorAttack"
  },
  {
    "Abilities",
    "ColorConvert"
  },
  {
    "Abilities",
    "SameColorLine"
  },
  {"Abilities", "Spread"},
  {
    "Abilities",
    "ThrowPriority"
  },
  {"Abilities", "Throw"},
  {"Abilities", "VenomTurn"},
  {
    "Abilities",
    "TargetAttack"
  },
  {
    "Abilities",
    "InventoryReward"
  },
  {
    "Abilities",
    "CollectionQuota"
  },
  {
    "Abilities",
    "WeightedSpawn"
  },
  {
    "Abilities",
    "CoverScatter"
  },
  {
    "Abilities",
    "NeighborCoverHop"
  },
  {"Abilities", "CoverSplit"},
  {
    "Abilities",
    "DirectionalCover"
  },
  {"Abilities", "AreaVolley"},
  {
    "Abilities",
    "FullBoardAttack"
  },
  {
    "Abilities",
    "UncoverRescue"
  },
  {"Entities", "Animal"},
  {"Entities", "Snow"},
  {"Entities", "Icicle"},
  {"Entities", "MusicBox"},
  {"Entities", "Snail"},
  {"Entities", "SnailPath"},
  {
    "Entities",
    "CustomProducer"
  },
  {"Entities", "Ice"},
  {"Entities", "Cage"},
  {"Entities", "Coin"},
  {"Entities", "Venom"},
  {"Entities", "Roost"},
  {"Entities", "Pod"},
  {"Entities", "GemCloud"},
  {"Entities", "DigCloud"},
  {
    "Entities",
    "SuperBlocker"
  },
  {"Entities", "SugarJar"},
  {"Entities", "Honey"},
  {"Entities", "Octopus"},
  {"Entities", "Missile"},
  {"Entities", "GlowFlower"},
  {"Entities", "Balloon"},
  {
    "Entities",
    "SingleTurnTile"
  },
  {"Entities", "Gift"},
  {"Entities", "SpecialBox"},
  {
    "Entities",
    "HoneyBottle"
  },
  {
    "Entities",
    "GreyCuteBall"
  },
  {
    "Entities",
    "BrownCuteBall"
  },
  {"Entities", "SeaBear"},
  {"Entities", "SeaPenguin"},
  {"Entities", "SeaSeal"},
  {"Entities", "Body"},
  {"Entities", "SunFlask"},
  {"Entities", "Cupboard"},
  {"Entities", "MagicStone"},
  {
    "Entities",
    "BigEyeMonster"
  },
  {"Entities", "Mimosa"},
  {"Entities", "MimosaVine"},
  {
    "Entities",
    "SnowMonster"
  },
  {"Specials", "LineH"},
  {"Specials", "LineV"},
  {"Specials", "Bomb"},
  {"Specials", "Bird"},
  {"Combos", "LineLine"},
  {"Combos", "LineBomb"},
  {"Combos", "BombBomb"},
  {"Combos", "BirdLine"},
  {"Combos", "BirdBomb"},
  {"Combos", "BirdBird"},
  {"Items", "Shuffle"},
  {"Items", "Hammer"},
  {"Items", "ForceSwap"},
  {"Items", "Wand"},
  {"Items", "RocketH"},
  {"Items", "RocketV"},
  {"Mechanisms", "Rope"},
  {"Mechanisms", "Portal"},
  {"Mechanisms", "Collector"},
  {"Mechanisms", "SpawnLimit"},
  {"Mechanisms", "Producer"},
  {
    "Mechanisms",
    "SharedProduction"
  },
  {
    "Mechanisms",
    "ThrowRestriction"
  },
  {
    "Mechanisms",
    "AttackRestriction"
  },
  {
    "Mechanisms",
    "Transmission"
  },
  {"Mechanisms", "MusicBox"},
  {"Mechanisms", "SnailPath"},
  {"Mechanisms", "SeaFlag"},
  {"Mechanisms", "DigWindow"},
  {
    "Goals",
    "AnimalCollect"
  },
  {
    "Goals",
    "EntityClear"
  },
  {"Goals", "LayerClear"},
  {
    "Goals",
    "QuotaCollect"
  },
  {
    "Goals",
    "ExitCollect"
  },
  {"Goals", "Score"},
  {"Goals", "Rescue"},
  {"Goals", "DigDepth"}
}
local Match3Catalog = {
  entries = {},
  loaded = {},
  MechanismQueries = {},
  MechanismAttackQueries = {},
  MechanismRules = {}
}
local MechanismPresenters = {
  Transmission = true,
  Rope = true,
  Portal = true,
  Producer = true,
  Collector = true,
  SpawnLimit = true,
  ThrowRestriction = true,
  AttackRestriction = true
}
local CategoryNames = {
  Traits = "Trait",
  Abilities = "Ability",
  Entities = "Entity",
  Specials = "Special",
  Combos = "Combo",
  Items = "Item",
  Mechanisms = "Mechanism",
  Goals = "Goal"
}
for _, Row in ipairs(Entries) do
  local Category, Id = Row[1], Row[2]
  local Key = Category .. "/" .. Id
  if Match3Catalog.loaded[Key] then
    return Match3Failure.Reject("\233\135\141\229\164\141\229\138\159\232\131\189ID\239\188\154" .. Key)
  end
  local FeatureName = "Match3" .. Id .. CategoryNames[Category]
  local Rule = Match3ModulePath .. "Rules/" .. Category .. "/" .. FeatureName .. "Rule"
  Match3Catalog.loaded[Key] = require(Rule)
  if "Mechanisms" == Category and Match3Catalog.loaded[Key].Query then
    Match3Catalog.MechanismQueries[#Match3Catalog.MechanismQueries + 1] = Match3Catalog.loaded[Key]
  end
  if "Mechanisms" == Category and Match3Catalog.loaded[Key].QueryAttack then
    if Match3Catalog.loaded[Key].Id ~= Id then
      return Match3Failure.Reject("\230\148\187\229\135\187\230\159\165\232\175\162\230\156\186\229\136\182\229\191\133\233\161\187\229\163\176\230\152\142\229\144\140\229\144\141\231\168\179\229\174\154Id\239\188\154" .. Key)
    end
    Match3Catalog.MechanismAttackQueries[#Match3Catalog.MechanismAttackQueries + 1] = Match3Catalog.loaded[Key]
  end
  if "Mechanisms" == Category then
    Match3Catalog.MechanismRules[#Match3Catalog.MechanismRules + 1] = Match3Catalog.loaded[Key]
  end
  Match3Catalog.entries[#Match3Catalog.entries + 1] = {
    id = Id,
    category = Category,
    rule = Rule,
    test = Match3ModulePath .. "Tests/" .. Category .. "/" .. FeatureName .. "RuleTests",
    sample = Key,
    doc = "Docs/Match3\229\138\159\232\131\189\231\180\162\229\188\149.md#" .. Id,
    presenter = ("Entities" == Category or "Specials" == Category or "Mechanisms" == Category and MechanismPresenters[Id]) and Match3ModulePath .. "Presentation/" .. Category .. "/" .. FeatureName .. "Presentation" or nil
  }
end

function Match3Catalog.Get(Category, Id)
  local ValidatedReturnValue = Match3Catalog.loaded[Category .. "/" .. tostring(Id)]
  if not ValidatedReturnValue then
    return Match3Failure.Reject("\230\156\170\230\179\168\229\134\140\229\138\159\232\131\189\239\188\154" .. Category .. "/" .. tostring(Id))
  end
  return ValidatedReturnValue
end

function Match3Catalog.List()
  return require(Match3ModulePath .. "Core/Match3Util").Copy(Match3Catalog.entries)
end

function Match3Catalog.Validate(IncludeTests)
  for _, Entry in ipairs(Match3Catalog.entries) do
    if type(Match3Catalog.Get(Entry.category, Entry.id)) ~= "table" then
      return Match3Failure.Reject("\232\167\132\229\136\153\230\156\170\232\191\148\229\155\158\229\174\154\228\185\137\232\161\168")
    end
    if Entry.presenter and "table" ~= type(require(Entry.presenter)) then
      return Match3Failure.Reject("Catalog/Match3Catalog.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if IncludeTests and type(require(Entry.test)) ~= "function" then
      return Match3Failure.Reject("\231\188\186\229\164\177\232\161\140\228\184\186\230\181\139\232\175\149\239\188\154" .. Entry.test)
    end
  end
end

return Match3Failure.Expose(Match3Catalog)
