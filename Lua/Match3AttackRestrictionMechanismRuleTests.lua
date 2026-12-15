local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")

local function Match3AttackRestrictionMechanismRuleTests(Catalog)
  local Board = Match3Harness.Board(1, 3, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = Match3Harness.Animal(2),
      cover = {type = "Cage"},
      ground = {type = "Ice", hp = 2}
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  Board.level.restrictions = {
    ["1,2"] = {
      prohibitAttack = {Line = true}
    }
  }
  local Before = Match3Util.Copy(Board.cells[2])
  local RuleContext = Match3Harness.Context(Board, Catalog)
  local DamageRuntime = Match3DamageResolver.NewRuntime()
  Match3ResolveTrace.Begin(Board, {kind = "test"})
  local Effects = Catalog.Get("Specials", "LineH").Activate(RuleContext, Board.cells[1].content, Board.cells[1])
  if 3 ~= #Effects or 3 ~= Effects[3].c or "Line" ~= Effects[1].attackClass then
    return Match3Failure.Reject("\228\191\157\230\138\164\228\184\141\231\188\169\231\159\173\231\155\180\231\186\191\228\188\160\230\146\173")
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, Effects, DamageRuntime)
  Match3Harness.Eq(Board.cells[2], Before, "\233\153\144\229\136\182\229\191\133\233\161\187\229\156\168\228\187\187\228\189\149\232\166\134\231\155\150/\229\134\133\229\174\185/\229\156\176\233\157\162\229\134\153\229\133\165\229\137\141\231\148\159\230\149\136")
  if 1 ~= Board.cells[3].content.hp then
    return Match3Failure.Reject("\229\143\151\228\191\157\230\138\164\230\160\188\229\144\142\228\187\141\229\143\151\231\155\180\231\186\191\229\145\189\228\184\173")
  end
  local Trace = Match3ResolveTrace.Finish(Board, true)
  local BlockedCount = 0
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "mechanismFeedback" then
      BlockedCount = BlockedCount + 1
    end
  end
  if 1 ~= BlockedCount then
    return Match3Failure.Reject("\229\144\140\230\148\187\229\135\187\231\154\132\231\155\180\230\142\165\229\146\140\230\151\129\230\182\136\229\143\170\229\143\141\233\166\136\228\184\128\230\172\161\239\188\140\228\184\141\228\186\167\231\148\159\229\164\154\228\187\189\231\155\190")
  end
  Match3DamageResolver.Apply(Board, Catalog, RuleContext, {
    {
      kind = "hit",
      r = 1,
      c = 2,
      source = "item",
      attack = Effects[1].attack
    }
  }, DamageRuntime)
  if not (not Board.cells[2].cover and Board.cells[2].content) or 2 ~= Board.cells[2].ground.hp then
    return Match3Failure.Reject("Tests/Mechanisms/Match3AttackRestrictionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Source in ipairs({
    "match",
    "item",
    "special"
  }) do
    local Ordinary = Match3Harness.Board(1, 1, {
      {
        content = {type = "Snow", hp = 2}
      }
    })
    Ordinary.level.restrictions = {
      ["1,1"] = {
        prohibitAttack = {Line = true}
      }
    }
    Match3Harness.Hit(Ordinary, Catalog, function(Context)
      return Context:Attack({
        {r = 1, c = 1}
      }, Source)
    end)
    if 1 ~= Ordinary.cells[1].content.hp then
      return Match3Failure.Reject("\228\184\141\228\187\142source=special\232\175\175\229\136\164\228\184\186Line\239\188\154" .. Source)
    end
  end
  local Adjacent = Match3Harness.Board(2, 1, {
    {
      content = Match3Harness.Animal(1)
    },
    {
      content = {type = "Snow", hp = 2}
    }
  })
  Adjacent.level.restrictions = {
    ["2,1"] = {
      prohibitAttack = {Line = true}
    }
  }
  Match3Harness.Hit(Adjacent, Catalog, function(Context)
    return Context:Attack({
      {r = 1, c = 1}
    }, "special", {AttackClass = "Line"})
  end)
  if 2 ~= Adjacent.cells[2].content.hp then
    return Match3Failure.Reject("\230\151\129\230\182\136\228\184\141\232\131\189\229\128\159\231\155\184\233\130\187\230\184\133\233\153\164\231\187\149\232\191\135\233\153\144\229\136\182")
  end
  local ComboContext = Match3Harness.Context(Board, Catalog)
  for _, ComboId in ipairs({"LineLine", "LineBomb"}) do
    local Requests = Catalog.Get("Combos", ComboId).Build(ComboContext, Board.cells[1], Board.cells[2])
    if not (#Requests > 0) or Requests[1].attackClass ~= "Line" then
      return Match3Failure.Reject("Tests/Mechanisms/Match3AttackRestrictionMechanismRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, ItemId in ipairs({"RocketH", "RocketV"}) do
    local Requests = Catalog.Get("Items", ItemId).Build(ComboContext, {r = 1, c = 2})
    if not (#Requests > 0) or Requests[1].attackClass ~= nil then
      return Match3Failure.Reject("\231\129\171\231\174\173\228\184\142\229\138\168\231\137\169\231\155\180\231\186\191\231\139\172\231\171\139")
    end
  end
  local ProtectedSpecial = Match3Harness.Board(1, 1, {
    {
      content = Match3Harness.Animal(1, "Bomb")
    }
  })
  ProtectedSpecial.level.restrictions = {
    ["1,1"] = {
      prohibitAttack = {Line = true}
    }
  }
  Match3Harness.Hit(ProtectedSpecial, Catalog, function(Context)
    return Context:Attack({
      {r = 1, c = 1}
    }, "special", {AttackClass = "Line"})
  end)
  if "Bomb" ~= ProtectedSpecial.cells[1].content.special or 0 ~= #ProtectedSpecial.events then
    return Match3Failure.Reject("\231\166\129\230\173\162\230\148\187\229\135\187\228\184\141\232\131\189\230\191\128\230\180\187\229\143\151\228\191\157\230\138\164\231\137\185\230\149\136\239\188\140\228\185\159\228\184\141\232\131\189\229\190\151\229\136\134\230\136\150\228\186\167\231\155\174\230\160\135\228\186\139\228\187\182")
  end
end

return Match3AttackRestrictionMechanismRuleTests
