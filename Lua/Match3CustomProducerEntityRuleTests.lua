local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3RouteQueueResolver = require(Match3ModulePath .. "Core/Match3RouteQueueResolver")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")

local function Match3CustomProducerEntityRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3SnailDemoLevel"))
  local Board = Match3BoardModel.New(Level)
  local Producer = Board.routeStates["Snail.A"].producer
  if 1 ~= Producer.produced or 0 ~= Producer.pending or 0 ~= Producer.elapsedSwaps then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Runtime = Match3DamageResolver.NewRuntime()
  Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Runtime)
  Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Runtime)
  if 1 ~= Producer.elapsedSwaps or 0 ~= Producer.pending then
    return Match3Failure.Reject("\229\144\140\229\145\189\228\187\164\229\164\154\230\172\161\229\155\158\232\176\131\228\184\141\229\190\151\229\138\160\228\184\164\230\172\161\233\162\157\229\186\166")
  end
  for Iteration = 1, 9 do
    Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Match3DamageResolver.NewRuntime())
  end
  if 1 ~= Producer.pending or 1 ~= Producer.produced then
    return Match3Failure.Reject("\229\133\165\229\143\163\229\160\181\229\161\158\229\143\170\228\191\157\231\149\1531\233\162\157\229\186\166\239\188\140\228\184\141\230\151\160\233\153\144\229\160\134\231\167\175")
  end
  local OriginalAnimal = Board.cells[22].content.id
  Board.routeStates["Snail.A"].nodes[2].lit = true
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if Board.cells[21].content.id ~= OriginalAnimal or 1 ~= Producer.pending then
    return Match3Failure.Reject("\230\141\162\229\155\158\229\133\165\229\143\163\231\154\132\229\138\168\231\137\169\228\184\141\232\131\189\232\162\171\231\148\159\228\186\167\229\144\158\230\142\137")
  end
  Board.cells[21].content = nil
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if 2 ~= Producer.produced or 0 ~= Producer.pending or Board.cells[21].content.type ~= "Snail" then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3RouteQueueResolver.BlocksGeneration(Board, Board.cells[21]) then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Match3DamageResolver.NewRuntime())
  Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Match3DamageResolver.NewRuntime())
  if 1 ~= Producer.pending or not not Match3RouteQueueResolver.CanSettle(Board, Catalog) then
    return Match3Failure.Reject("\229\173\152\233\135\143\230\187\161\228\184\148\233\152\159\233\166\150\231\188\186\229\133\137\230\151\182\229\191\133\233\161\187\231\173\137\229\190\133")
  end
  Board.cells[21].content = nil
  Producer.aliveMax = 1
  if Match3RouteQueueResolver.CanSettle(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Producer.aliveMax = 2
  Match3RouteQueueResolver.Settle(Board, Catalog)
  if 3 ~= Producer.produced or 0 ~= Producer.pending then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Board.cells[21].content = nil
  for Iteration = 1, 4 do
    Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, Match3DamageResolver.NewRuntime())
  end
  if Match3RouteQueueResolver.CanSettle(Board, Catalog) or 0 ~= Producer.pending then
    return Match3Failure.Reject("\230\128\187\233\135\143\231\148\168\229\176\189\228\184\141\229\134\141\231\148\159\230\136\144")
  end
  if not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local NoInitial = Match3Util.Copy(Level)
  NoInitial.routes[1].producer.initialCount = 0
  if Match3BoardModel.New(NoInitial).cells[21].content then
    return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Mutation in ipairs({
    function(Value)
      Value.routes[1].producer.ruleRef = 1
    end,
    function(Value)
      Value.routes[1].producer.swapInterval = 0
    end,
    function(Value)
      Value.routes[1].producer.initialCount = 2
    end,
    function(Value)
      Value.cells[21].content = {type = "Animal", color = 1}
    end,
    function(Value)
      Value.routes[1].producer.totalMax = 0
    end
  }) do
    local Invalid = Match3Util.Copy(Level)
    Mutation(Invalid)
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3CustomProducerEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  for _, Mutation in ipairs({
    function(Value)
      Value.routeStates["Snail.A"].producer.elapsedSwaps = nil
    end,
    function(Value)
      Value.routeStates["Snail.A"].producer.pending = 2
    end,
    function(Value)
      Value.routeStates["Snail.A"].producer.produced = -1
    end
  }) do
    local Broken = Match3Util.Copy(Board)
    Mutation(Broken)
    if Match3Failure.Try(Match3BoardModel.Check, Broken, Catalog) then
      return Match3Failure.Reject("\231\148\159\228\186\167\232\191\144\232\161\140\232\174\161\230\149\176\230\141\159\229\157\143\228\184\141\232\131\189\230\143\144\228\186\164")
    end
  end
end

return Match3CustomProducerEntityRuleTests
