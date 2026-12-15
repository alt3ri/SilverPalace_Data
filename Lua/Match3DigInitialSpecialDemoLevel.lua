local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigInitialSpecialDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3DigInitialSpecialDemoLevel.id = "DigInitialSpecialDemo"
Match3DigInitialSpecialDemoLevel.name = "\230\140\150\229\156\176\239\188\154\233\154\143\230\156\186\231\137\185\230\174\138\229\136\157\231\155\152\239\188\143\233\154\144\232\151\143\229\134\187\231\187\147\239\188\143\230\143\173\231\164\186\230\191\128\230\180\187"
Match3DigInitialSpecialDemoLevel.allowDeadlock = nil
Match3DigInitialSpecialDemoLevel.digMode.randomSpecialPolicy = "SeedInitialSpecialsV1"
local Placements = {
  {
    r = 2,
    c = 2,
    special = "Bomb",
    cage = true
  },
  {
    r = 2,
    c = 3,
    special = "LineH"
  },
  {
    r = 2,
    c = 7,
    special = "LineH"
  },
  {
    r = 2,
    c = 8,
    special = "Bomb"
  },
  {
    r = 10,
    c = 4,
    special = "LineV",
    cage = true
  },
  {
    r = 12,
    c = 2,
    special = "Bomb"
  },
  {
    r = 12,
    c = 8,
    special = "Bomb"
  },
  {
    r = 16,
    c = 4,
    special = "Bird",
    cage = true
  }
}
for _, Placement in ipairs(Placements) do
  local Definition = {
    randomAnimal = true,
    randomSpecial = Placement.special,
    cover = Placement.cage and {type = "Cage", hp = 1} or nil
  }
  Match3DigInitialSpecialDemoLevel.cells[(Placement.r - 1) * 9 + Placement.c] = Definition
end
Match3DigInitialSpecialDemoLevel.producers = {
  ["12,8"] = {
    queue = {
      {
        entity = {type = "Animal", color = 3},
        totalMax = 2
      }
    }
  }
}
Match3DigInitialSpecialDemoLevel.source = {
  kind = "syntheticWithSourcePositions",
  levelNo = 156,
  adaptations = {
    "\229\143\170\228\191\157\231\149\153156\229\133\179\229\133\173\228\184\170\230\151\160\232\137\178\231\137\185\230\174\138Animal\231\154\132\229\142\159\229\167\139\229\157\144\230\160\135/\231\167\141\231\177\187\239\188\155\229\133\182\229\174\131\229\184\131\229\177\128\227\128\129\233\151\168\230\167\155\227\128\129\231\155\174\230\160\135\227\128\129\231\148\159\228\186\167\229\146\140\233\162\156\232\137\178\231\174\151\230\179\149\228\184\186\233\161\185\231\155\174\230\138\128\230\156\175\230\188\148\231\164\186\227\128\130",
    "\230\150\176\229\162\158\231\171\150\231\186\191/\233\173\148\229\138\155\233\184\159\227\128\129\231\137\162\231\172\188\229\143\138\230\153\174\233\128\154\231\148\159\228\186\167\229\143\163\239\188\140\228\187\165\232\166\134\231\155\150\231\156\159\229\174\158\229\174\191\228\184\187/\231\148\159\228\186\167\229\143\160\229\138\160\239\188\155\228\184\141\229\163\176\231\167\176156\229\133\179\229\175\188\229\133\165\230\136\150\229\142\159\231\137\136\233\154\190\229\186\166\228\184\128\232\135\180\227\128\130"
  }
}
return Match3DigInitialSpecialDemoLevel
