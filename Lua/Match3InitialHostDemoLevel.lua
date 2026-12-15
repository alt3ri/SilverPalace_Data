local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3InitialHostDemoLevel = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3DigWindowDemoLevel"))
Match3InitialHostDemoLevel.id = "InitialHostDemo"
Match3InitialHostDemoLevel.name = "\229\136\157\231\155\152\232\166\134\231\155\150\229\174\191\228\184\187\239\188\154\233\128\137\232\137\178\239\188\143\229\134\187\231\187\147\239\188\143\230\152\190\233\156\178\239\188\143\231\160\180\231\172\188\228\184\142\230\175\155\231\144\131"
Match3InitialHostDemoLevel.allowDeadlock = nil
local Placements = {
  {
    r = 2,
    c = 2,
    cover = {type = "Cage", hp = 1}
  },
  {
    r = 10,
    c = 4,
    cover = {type = "Honey", hp = 1}
  },
  {
    r = 12,
    c = 8,
    cover = {
      type = "BrownCuteBall"
    }
  },
  {
    r = 15,
    c = 2,
    cover = {type = "Cage", hp = 1}
  },
  {
    r = 16,
    c = 4,
    cover = {
      type = "GreyCuteBall",
      hp = 1
    }
  }
}
for _, Placement in ipairs(Placements) do
  Match3InitialHostDemoLevel.cells[(Placement.r - 1) * 9 + Placement.c] = {
    randomAnimal = true,
    cover = Placement.cover
  }
end
Match3InitialHostDemoLevel.source = {
  kind = "syntheticWithSourcePositions",
  adaptations = {
    "\229\128\159\231\148\168435\229\133\179(15,2)\231\137\162\231\172\188\227\128\129172\229\133\179(16,4)\231\129\176\231\144\131\231\154\132\230\153\174\233\128\154\230\151\160\232\137\178Animal\229\143\160\229\177\130\239\188\155\229\142\159\229\167\139\232\174\176\229\189\149\232\167\129\231\139\172\231\171\139\230\157\165\230\186\144\229\174\161\232\174\161\227\128\130",
    "\233\166\150\229\177\143\231\137\162\231\172\188\227\128\129\232\156\130\232\156\156\227\128\129\232\164\144\231\144\131\227\128\129\228\184\137\230\174\181\233\151\168\230\167\155\227\128\129\231\155\174\230\160\135\227\128\129\231\167\141\229\173\144\229\146\140\229\186\147\229\173\152\228\184\186\233\161\185\231\155\174\230\160\183\228\190\139\239\188\155\228\184\141\229\163\176\231\167\176\230\157\165\230\186\144\229\133\179\229\133\188\229\174\185\230\136\150\233\154\190\229\186\166\228\184\128\232\135\180\227\128\130"
  }
}
return Match3InitialHostDemoLevel
