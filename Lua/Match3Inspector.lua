local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Inspector = {}

function Match3Inspector.Describe(Board, RowIndex, ColumnIndex, Catalog)
  local Cell = Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
  if not Cell then
    return "\232\182\138\231\149\140"
  end
  local Results = {
    "\230\160\188(" .. RowIndex .. "," .. ColumnIndex .. ") revision=" .. Board.revision .. " phase=" .. tostring(Board.phase)
  }
  if Board.digState then
    local State = Board.digState
    local bActive = require(Match3ModulePath .. "Core/Match3Playfield").IsActive(Board, Cell)
    Results[#Results + 1] = string.format("\230\140\150\229\156\176\233\152\182\230\174\181=%d\239\188\140\233\128\187\232\190\145\232\167\134\231\170\151=%d\226\128\148%d\239\188\140\230\156\172\230\160\188=%s\239\188\155\229\189\147\229\137\141\233\149\156\229\164\180\229\143\166\232\167\129\229\142\159\231\148\159scrollRows", State.stage, State.topRow, State.revealedBottomRow, bActive and "\229\143\175\231\142\169" or Cell.r < State.topRow and "\229\183\178\233\128\128\229\156\186\239\188\136\229\134\187\231\187\147\239\188\137" or "\230\156\170\230\143\173\231\164\186\239\188\136\229\134\187\231\187\147\239\188\137")
    local NextStage = Board.level.digMode.stages[State.stage + 1]
    if Board.level.digMode.directionalCoverPolicy and NextStage then
      local Blocker = require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver").FindRetirementBlocker(Board, Catalog, NextStage.topRow)
      if Blocker then
        Results[#Results + 1] = string.format("\228\184\139\228\184\128\230\172\161\230\187\154\229\177\143\233\161\187\229\133\136\230\148\182\229\155\158\230\180\187\229\174\154\229\144\145\232\166\134\231\155\150\233\147\190\239\188\154%s id=%d \229\164\180\233\131\168(%d,%d) \233\149\191\229\186\166=%d", Blocker.type, Blocker.id, Blocker.r, Blocker.c, Blocker.length)
      end
    end
    if Board.level.digMode.edgePolicy and NextStage then
      local Blocker = require(Match3ModulePath .. "Core/Match3EdgePlayfield").FindRetirementBlocker(Board, NextStage.topRow)
      if Blocker then
        Results[#Results + 1] = string.format("\228\184\139\228\184\128\230\172\161\230\187\154\229\177\143\233\161\187\229\133\136\230\184\133\233\153\164\229\173\152\230\180\187\232\190\185\231\188\152\231\155\174\230\160\135\239\188\154%s id=%d edge=%s", Blocker.type, Blocker.id, Blocker.key)
      end
    end
    if Board.level.digMode.footprintPolicy and NextStage then
      local Blocker = require(Match3ModulePath .. "Core/Match3Footprint").FindRetirementBlocker(Board, Catalog, NextStage.topRow)
      if Blocker then
        Results[#Results + 1] = string.format("\228\184\139\228\184\128\230\172\161\230\187\154\229\177\143\233\161\187\229\133\136\230\184\133\233\153\164\229\173\152\230\180\187\229\164\154\230\160\188\239\188\154%s id=%d \229\164\180\233\131\168(%d,%d)/%s", Blocker.type, Blocker.id, Blocker.r, Blocker.c, Blocker.slot)
      end
    end
    if Board.level.digMode.routePolicy and NextStage then
      local Blocker = require(Match3ModulePath .. "Core/Match3RoutePlayfield").FindRetirementBlocker(Board, Catalog, NextStage.topRow)
      if Blocker then
        Results[#Results + 1] = string.format("\228\184\139\228\184\128\230\172\161\230\187\154\229\177\143\233\161\187\229\133\136\229\164\132\231\144\134\229\173\152\230\180\187\232\183\175\231\186\191\231\155\174\230\160\135\239\188\154%s id=%d (%d,%d) route=%s", Blocker.type, Blocker.id, Blocker.r, Blocker.c, Blocker.routeId)
      end
    end
  end
  if Board.collectionQuotas then
    Results[#Results + 1] = "\229\133\168\229\133\179\229\133\177\228\186\171\230\148\182\233\155\134\233\162\157\229\186\166\239\188\136remaining\229\137\169\228\189\153/collected\229\183\178\230\148\182\239\188\137: " .. Match3Util.Encode(Board.collectionQuotas)
  end
  local PositionKey = RowIndex .. "," .. ColumnIndex
  for _, Field in ipairs({
    "producers",
    "collectors",
    "restrictions"
  }) do
    local Definition = (Board.level[Field] or {})[PositionKey]
    if Definition then
      Results[#Results + 1] = "\229\155\186\229\174\154\230\156\186\229\136\182 " .. Field .. ": " .. Match3Util.Encode(Definition)
    end
  end
  if (Board.production or {})[PositionKey] then
    Results[#Results + 1] = "\231\148\159\228\186\167\232\191\144\232\161\140\232\174\161\230\149\176: " .. Match3Util.Encode(Board.production[PositionKey])
  end
  local Producer = (Board.level.producers or {})[PositionKey]
  if Producer and Producer.sharedGroup then
    local Configuration, State = Board.level.sharedProduction, Board.sharedProductionState
    local Resolver = require(Match3ModulePath .. "Core/Match3SharedProductionResolver")
    local Rule = Catalog.Get("Mechanisms", "SharedProduction")
    Results[#Results + 1] = "\229\133\177\228\186\171\231\148\159\228\186\167 " .. Producer.sharedGroup .. " \230\156\137\230\149\136\228\186\164\230\141\162=" .. State.elapsedSwaps .. "\239\188\155\228\187\165\228\184\139\228\184\186\231\187\132\229\128\153\233\128\137\232\181\132\230\160\188\239\188\140\230\156\137\233\153\144\229\137\141\231\188\128\230\156\170\232\128\151\229\176\189\230\151\182\228\187\141\228\188\152\229\133\136\231\173\137\229\190\133/\230\182\136\232\180\185\229\137\141\231\188\128"
    for _, RuleId in ipairs(Rule.Order(Configuration, Producer.sharedGroup)) do
      local Definition, Progress = Configuration.rules[RuleId], State.rules[RuleId]
      local Alive = Resolver.CountAlive(Board, Definition)
      Results[#Results + 1] = string.format("%s \229\173\152\233\135\143=%d \231\180\175\232\174\161=%d \230\156\172\229\145\189\228\187\164=%d \230\156\128\232\191\145\231\148\159\228\186\167\228\186\164\230\141\162=%s \232\181\132\230\160\188=%s", RuleId, Alive, Progress.produced, Progress.commandProduced, tostring(Progress.lastSpawnSwap), tostring(Rule.Allows(Definition, Progress, State.elapsedSwaps, Alive)))
      Results[#Results + 1] = "\229\133\177\228\186\171\232\167\132\229\136\153\233\133\141\231\189\174: " .. Match3Util.Encode(Definition)
    end
    Results[#Results + 1] = Match3ModulePath .. "Core/Match3SharedProductionResolver.lua"
  end
  local PortalKeys = {}
  for Key in pairs(Board.level.portals or {}) do
    PortalKeys[#PortalKeys + 1] = Key
  end
  table.sort(PortalKeys)
  for _, Key in ipairs(PortalKeys) do
    local Target = Board.level.portals[Key]
    if Key == PositionKey or Target.r == RowIndex and Target.c == ColumnIndex then
      Results[#Results + 1] = "\228\188\160\233\128\129\232\191\158\230\142\165 " .. Key .. " -> " .. Target.r .. "," .. Target.c
    end
  end
  local RopeKeys = {}
  for Key in pairs(Board.level.ropes or {}) do
    local FirstKey, SecondKey = Key:match("^([^:]+):([^:]+)$")
    if FirstKey == PositionKey or SecondKey == PositionKey then
      RopeKeys[#RopeKeys + 1] = Key
    end
  end
  table.sort(RopeKeys)
  for _, Key in ipairs(RopeKeys) do
    Results[#Results + 1] = "\231\187\179\232\190\185 " .. Key .. "\239\188\136\233\152\187\228\186\164\230\141\162/\230\142\137\232\144\189\239\188\140\228\184\141\233\152\187\229\140\185\233\133\141\239\188\137"
  end
  for _, Initialization in ipairs(Board.initializationResults or {}) do
    Results[#Results + 1] = "\229\188\128\229\177\128\231\148\159\230\136\144 " .. Initialization.id .. " (" .. Initialization.kind .. ") \229\164\180\233\131\168=" .. Initialization.count
  end
  for _, InitialHost in ipairs(Board.initialHostResults or {}) do
    if InitialHost.r == RowIndex and InitialHost.c == ColumnIndex then
      Results[#Results + 1] = string.format("\229\136\157\229\167\139\232\166\134\231\155\150\229\174\191\228\184\187\229\142\134\229\143\178\239\188\154id=%d coverId=%d color=%d\239\188\136\229\142\159\232\186\171\228\187\189\230\152\190\233\156\178\239\188\140\228\184\141\230\152\175\230\142\137\232\144\189\230\148\190\232\161\140\239\188\137", InitialHost.id, InitialHost.coverId, InitialHost.color)
      Results[#Results + 1] = Match3ModulePath .. "Core/Match3InitialHostResolver.lua"
    end
  end
  for _, InitialSpecial in ipairs(Board.initialSpecialResults or {}) do
    if InitialSpecial.r == RowIndex and InitialSpecial.c == ColumnIndex then
      Results[#Results + 1] = string.format("\229\136\157\231\155\152\233\154\143\230\156\186\231\137\185\230\174\138\229\142\134\229\143\178\239\188\154id=%d %s color=%d\239\188\136\228\184\128\230\172\161\233\128\137\232\137\178\239\188\140\228\184\141\230\152\175\229\190\170\231\142\175\231\148\159\228\186\167\233\133\141\230\150\185\239\188\137", InitialSpecial.id, InitialSpecial.special, InitialSpecial.color)
      Results[#Results + 1] = Match3ModulePath .. "Core/Match3InitialSpecialResolver.lua"
    end
  end
  for _, Slot in ipairs({
    "content",
    "cover",
    "ground",
    "underlay"
  }) do
    local Entity = Cell[Slot]
    if Entity then
      Results[#Results + 1] = Slot .. ": " .. Match3Util.Encode(Entity)
      local Definition = Catalog.Get("Entities", Entity.type)
      if Definition.footprints then
        local Parts, Shape = require(Match3ModulePath .. "Core/Match3Footprint").Parts(Board, RowIndex, ColumnIndex, Slot, Catalog)
        Results[#Results + 1] = "footprint=" .. Shape.cols .. "x" .. Shape.rows .. " parts=" .. #Parts
      elseif Definition.isFootprintBody then
        Results[#Results + 1] = "\229\189\146\229\177\158\229\164\180\233\131\168=" .. Entity.headItemType .. "(" .. Entity.headPos.r .. "," .. Entity.headPos.c .. ")\239\188\140\233\157\158\231\139\172\231\171\139\231\155\174\230\160\135"
      end
      Results[#Results + 1] = "traits: " .. table.concat(Definition.traits or {}, ",")
      Results[#Results + 1] = Match3ModulePath .. "Rules/Entities/Match3" .. Entity.type .. "EntityRule.lua"
      Results[#Results + 1] = Match3ModulePath .. "Tests/Entities/Match3" .. Entity.type .. "EntityRuleTests.lua"
    end
  end
  for _, Query in ipairs({
    "movable",
    "matchable",
    "lineStop",
    "collectible"
  }) do
    local Value, Reason = Match3BoardModel.Query(Board, Cell, Query, Catalog)
    Results[#Results + 1] = Query .. "=" .. tostring(Value) .. " (" .. Reason .. ")"
  end
  local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
  local RouteIndex = Match3RouteGraph.BuildIndex(Board.level, Catalog)
  for _, Membership in ipairs(Match3RouteGraph.GetMemberships(RouteIndex, RowIndex, ColumnIndex)) do
    local Route = RouteIndex.routes[Membership.routeId]
    local Entity = Cell.content
    local bOwned = Entity and Entity.routeId == Route.id and Entity.nodeIndex == Membership.nodeIndex
    Results[#Results + 1] = "\232\183\175\231\186\191 " .. Route.id .. " (" .. Route.kind .. ") \232\138\130\231\130\185=" .. Membership.nodeIndex .. "/" .. #Route.nodes .. " \229\189\146\229\177\158\229\134\133\229\174\185\229\173\152\230\180\187=" .. tostring(true == bOwned)
    if Route.retractPolicy then
      Results[#Results + 1] = "\230\148\182\231\188\169\231\173\150\231\149\165=" .. Route.retractPolicy .. "\239\188\140\230\156\128\231\187\136\231\155\146\228\189\147\230\137\141\232\174\161\231\155\174\230\160\135"
    end
    local QueueState = (Board.routeStates or {})[Route.id]
    if QueueState then
      Results[#Results + 1] = "\232\183\175\229\190\132\232\138\130\231\130\185: " .. Match3Util.Encode(QueueState.nodes[Membership.nodeIndex])
      Results[#Results + 1] = "\233\152\159\229\136\151\231\173\150\231\149\165=" .. Route.movementPolicy .. "\239\188\140\230\148\182\233\155\134\232\138\130\231\130\185=" .. Route.collectorIndex
      if QueueState.producer then
        Results[#Results + 1] = "\231\148\159\228\186\167\229\143\163: " .. Match3Util.Encode(QueueState.producer)
      end
      Results[#Results + 1] = Match3ModulePath .. "Core/Match3RouteQueueResolver.lua"
    end
  end
  local EdgeKeys = {}
  for Key, Edge in pairs(Board.edgeObstacles or {}) do
    if Edge.a.r == RowIndex and Edge.a.c == ColumnIndex or Edge.b.r == RowIndex and Edge.b.c == ColumnIndex then
      EdgeKeys[#EdgeKeys + 1] = Key
    end
  end
  table.sort(EdgeKeys)
  for _, Key in ipairs(EdgeKeys) do
    local Edge = Board.edgeObstacles[Key]
    local Definition = Catalog.Get("Entities", Edge.entity.type)
    Results[#Results + 1] = "\232\190\185 " .. Key .. ": " .. Match3Util.Encode(Edge.entity)
    Results[#Results + 1] = "blocksSwap=" .. tostring(true == Definition.blocksSwap) .. " blocksFall=" .. tostring(true == Definition.blocksFall) .. " blocksLine=" .. tostring(true == Definition.blocksLine) .. " blocksCover=" .. tostring(true == Definition.blocksCover) .. " blockGenerationA/B=" .. tostring(Edge.blockGenerationA) .. "/" .. tostring(Edge.blockGenerationB)
    Results[#Results + 1] = Match3ModulePath .. "Rules/Entities/Match3" .. Edge.entity.type .. "EntityRule.lua"
    Results[#Results + 1] = Match3ModulePath .. "Tests/Entities/Match3" .. Edge.entity.type .. "EntityRuleTests.lua"
  end
  for Index = math.max(1, #Board.events - 5), #Board.events do
    Results[#Results + 1] = Match3Util.Encode(Board.events[Index])
  end
  return table.concat(Results, "\n")
end

function Match3Inspector.Append(History, Event)
  History[#History + 1] = Event
  while #History > 12 do
    table.remove(History, 1)
  end
end

return Match3Failure.Expose(Match3Inspector)
