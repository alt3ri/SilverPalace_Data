local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3RouteMotionResolver = {}

function Match3RouteMotionResolver.Advance(Board, Catalog, Effect, DamageRuntime)
  local RouteIndex = Match3RouteGraph.BuildIndex(Board.level, Catalog)
  local Route = RouteIndex.routes[Effect.routeId]
  if not Route then
    return Match3Failure.Reject("\231\167\187\229\138\168\232\175\183\230\177\130\229\188\149\231\148\168\230\156\170\231\159\165\232\183\175\231\186\191\239\188\154" .. tostring(Effect.routeId))
  end
  if Catalog.Get("Mechanisms", Route.kind).allowsSharedRouteCells then
    return Match3Failure.Reject("\229\133\177\228\186\171\230\160\188\232\183\175\231\186\191\228\184\141\232\131\189\228\189\191\231\148\168\229\134\133\229\174\185\231\137\169\230\144\172\232\191\144\230\143\144\228\186\164\229\153\168\239\188\154" .. Route.kind)
  end
  DamageRuntime.routes = DamageRuntime.routes or {}
  if DamageRuntime.routes[Route.id] then
    return 0
  end
  DamageRuntime.routes[Route.id] = true
  local Candidates = {}
  for Index, Position in ipairs(Route.nodes) do
    local TargetPosition = Route.nodes[Index + 1] or Route.bLoop and Route.nodes[1] or nil
    local Source = Match3BoardModel.GetPlayable(Board, Position.r, Position.c)
    local Target = TargetPosition and Match3BoardModel.GetPlayable(Board, TargetPosition.r, TargetPosition.c)
    local bFollowing = Source and Source.cover and Match3BoardModel.QuerySlot(Board, Source, "cover", "followsContent", Catalog)
    local bCarryCover = Route.carryPolicy == "ContentsWithFollowingCovers" and bFollowing
    if Source and Target and Match3BoardModel.Query(Board, Source, "movable", Catalog) and (not Source.cover or bCarryCover) then
      local Distance = math.abs(Source.r - Target.r) + math.abs(Source.c - Target.c)
      if not Catalog.Get("Mechanisms", "Rope").Blocks(Board.level, Source.r, Source.c, Target.r, Target.c) and not require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").Blocks(Board, Catalog, Source.r, Source.c, Target.r, Target.c, "blocksFall") then
        Candidates[Match3RouteGraph.Key(Position)] = {
          Source = Source,
          Target = Target,
          Entity = Source.content,
          Cover = bCarryCover and Source.cover or nil,
          bWrap = 1 ~= Distance
        }
      end
    end
  end
  local bChanged = true
  while bChanged do
    bChanged = false
    for _, Position in ipairs(Route.nodes) do
      local Key = Match3RouteGraph.Key(Position)
      local Move = Candidates[Key]
      if Move then
        local Outgoing = Candidates[Match3RouteGraph.Key(Move.Target)]
        local bTargetVacates = nil ~= Outgoing
        if not (not Move.Target.content or bTargetVacates) or Move.Target.cover and (not Outgoing or not Outgoing.Cover) then
          Candidates[Key] = nil
          bChanged = true
        end
      end
    end
  end
  local Moves, WrappedEntityIds = {}, {}
  for _, Position in ipairs(Route.nodes) do
    local Move = Candidates[Match3RouteGraph.Key(Position)]
    if Move then
      Moves[#Moves + 1] = Move
      Move.Source.content = nil
      if Move.Cover then
        Move.Source.cover = nil
      end
    end
  end
  for _, Move in ipairs(Moves) do
    if Move.Target.content or not not Move.Target.cover then
      return Match3Failure.Reject("\231\186\191\232\183\175\229\142\159\229\173\144\230\143\144\228\186\164\231\155\174\230\160\135\230\156\170\232\133\190\231\169\186")
    end
    Move.Target.content = Move.Entity
    Move.Target.cover = Move.Cover
    for _, Slot in ipairs({"content", "cover"}) do
      local Entity = Move.Target[Slot]
      if Entity then
        Match3GoalTracker.Emit(Board, Catalog, {
          kind = "routeMoved",
          id = Entity.id,
          type = Entity.type,
          slot = Slot,
          routeId = Route.id,
          r = Move.Source.r,
          c = Move.Source.c,
          tr = Move.Target.r,
          tc = Move.Target.c
        })
        if Move.bWrap then
          WrappedEntityIds[Entity.id] = true
        end
      end
    end
  end
  if #Moves > 0 then
    Match3ResolveTrace.Capture(Board, "routeMove", {
      RouteId = Route.id,
      MechanismId = Route.kind,
      WrappedEntityIds = WrappedEntityIds
    })
  end
  return #Moves
end

return Match3Failure.Expose(Match3RouteMotionResolver)
