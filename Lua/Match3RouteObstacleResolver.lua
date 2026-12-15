local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3RouteObstacleResolver = {}

local function Check(State, Catalog, bInitial)
  local Level = bInitial and State or State.level
  local Index = Match3RouteGraph.BuildIndex(Level, Catalog)
  local Owners = {}
  for _, Cell in pairs(State.cells or {}) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      local Definition = Entity and Catalog.Get("Entities", Entity.type)
      if Definition and Definition.routeObstacle then
        Definition.Validate(Entity)
        local Route = Index.routes[Entity.routeId]
        if not Route then
          return Match3Failure.Reject("\229\173\164\231\171\139\232\183\175\231\186\191\232\138\130\231\130\185\239\188\154" .. Entity.routeId)
        end
        local Position = Route.nodes[Entity.nodeIndex]
        local FlatIndex = Position and (Position.r - 1) * Level.cols + Position.c
        if Route.kind ~= Definition.routeObstacle.mechanism or Slot ~= Definition.routeObstacle.slot then
          return Match3Failure.Reject("\232\183\175\231\186\191\232\138\130\231\130\185\230\156\186\229\136\182/\229\177\130\230\167\189\233\148\153\232\175\175")
        end
        if not Position or State.cells[FlatIndex] ~= Cell then
          return Match3Failure.Reject("\232\183\175\231\186\191\232\138\130\231\130\185\228\189\141\231\189\174/\229\186\143\229\143\183\228\184\141\229\140\185\233\133\141\239\188\154" .. Entity.routeId)
        end
        Owners[Entity.routeId] = Owners[Entity.routeId] or {}
        if Owners[Entity.routeId][Entity.nodeIndex] then
          return Match3Failure.Reject("\232\183\175\231\186\191\232\138\130\231\130\185\233\135\141\229\164\141\229\189\146\229\177\158")
        end
        Owners[Entity.routeId][Entity.nodeIndex] = true
      end
    end
  end
  for RouteId, Route in pairs(Index.routes) do
    local Definition = Catalog.Get("Mechanisms", Route.kind)
    if Definition.routeObstacleType then
      local bMissing = false
      for NodeIndex, Position in ipairs(Route.nodes) do
        local Entity = (State.cells[(Position.r - 1) * Level.cols + Position.c] or {}).content
        local bOwned = Owners[RouteId] and true == Owners[RouteId][NodeIndex]
        if bOwned and (bMissing or Entity.type ~= Definition.routeObstacleType) then
          return Match3Failure.Reject("\232\183\175\231\186\191\229\173\152\230\180\187\232\138\130\231\130\185\229\191\133\233\161\187\230\152\175\229\144\140\231\177\187\232\191\158\231\187\173\229\137\141\231\188\128\239\188\154" .. RouteId)
        end
        if bInitial and not bOwned then
          return Match3Failure.Reject("\229\136\157\231\155\152\232\183\175\231\186\191\232\138\130\231\130\185\231\188\186\229\164\177\239\188\154" .. RouteId)
        end
        bMissing = bMissing or not bOwned
      end
    end
  end
  return Index
end

function Match3RouteObstacleResolver.CheckLevel(Level, Catalog)
  Check(Level, Catalog, true)
end

function Match3RouteObstacleResolver.CheckBoard(Board, Catalog)
  Check(Board, Catalog, false)
end

function Match3RouteObstacleResolver.Hit(Board, Catalog, RuleContext, Cell, Slot, HitRequest, DamageRuntime)
  local Entity = Cell[Slot]
  local Definition = Catalog.Get("Entities", Entity.type)
  local Index = Check(Board, Catalog, false)
  local Route = Index.routes[Entity.routeId]
  if not require(Match3ModulePath .. "Core/Match3RoutePlayfield").IsFullyActive(Board, Route) then
    return true, false
  end
  local HeadCell = Match3BoardModel.Get(Board, Route.nodes[1].r, Route.nodes[1].c)
  local Head = HeadCell[Slot]
  if not Head then
    return Match3Failure.Reject("\232\183\175\231\186\191\231\155\146\228\189\147\228\184\162\229\164\177")
  end
  local HitKey = HitRequest.attack .. ":" .. Head.id
  if DamageRuntime.hits[HitKey] then
    return true, false
  end
  local Outcome = Definition.Hit(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell), HitRequest)
  if Outcome.retractRoute ~= true or true ~= Outcome.blocks then
    return Match3Failure.Reject("\232\183\175\231\186\191\233\154\156\231\162\141\229\191\133\233\161\187\232\191\148\229\155\158\230\152\142\231\161\174\230\148\182\231\188\169\230\132\143\229\155\190")
  end
  DamageRuntime.hits[HitKey] = true
  local TailIndex = 1
  for NodeIndex, Position in ipairs(Route.nodes) do
    local Candidate = Match3BoardModel.Get(Board, Position.r, Position.c)[Slot]
    if not Candidate or Candidate.routeId ~= Route.id then
      break
    end
    TailIndex = NodeIndex
    DamageRuntime.blockedContents[HitRequest.attack .. ":" .. Position.r .. ":" .. Position.c] = true
  end
  local TailPosition = Route.nodes[TailIndex]
  local TailCell = Match3BoardModel.Get(Board, TailPosition.r, TailPosition.c)
  local Tail = TailCell[Slot]
  local bCollected = 1 == TailIndex
  Match3ResolveTrace.Record(Board, "entityFeedback", {
    AttackId = HitRequest.attack,
    Source = HitRequest.source,
    MotionGroupId = "RouteObstacle:" .. Route.id,
    FeedbackKind = bCollected and "Collect" or "Clear",
    State = {
      Entity = Tail,
      Row = TailCell.r,
      Column = TailCell.c,
      Slot = Slot
    }
  })
  TailCell[Slot] = nil
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = bCollected and "removed" or "routeRetracted",
    type = Tail.type,
    id = Tail.id,
    routeId = Route.id,
    nodeIndex = TailIndex,
    r = TailCell.r,
    c = TailCell.c,
    attack = HitRequest.attack,
    source = HitRequest.source
  })
  Match3GoalTracker.AddScore(Board, Catalog, 10 * DamageRuntime.multiplier)
  Match3ResolveTrace.Capture(Board, bCollected and "collect" or "retractRoute", {
    AttackId = HitRequest.attack,
    Source = HitRequest.source,
    RouteId = Route.id,
    MotionGroupId = "RouteObstacle:" .. Route.id,
    ExitTarget = not bCollected and Route.nodes[TailIndex - 1] or nil
  })
  return true, true
end

return Match3Failure.Expose(Match3RouteObstacleResolver)
