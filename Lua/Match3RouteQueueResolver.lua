local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3RouteGraph = require(Match3ModulePath .. "Core/Match3RouteGraph")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3RouteQueueResolver = {}

local function Routes(Level, Catalog)
  local Result = {}
  local Index = Match3RouteGraph.BuildIndex(Level, Catalog)
  for _, Route in pairs(Index.routes) do
    if Catalog.Get("Mechanisms", Route.kind).routeQueue then
      Result[#Result + 1] = Route
    end
  end
  table.sort(Result, function(Left, Right)
    return Left.id < Right.id
  end)
  return Result, Index
end

function Match3RouteQueueResolver.CheckLevel(Level, Catalog)
  local Ordered, Index = Routes(Level, Catalog)
  local Counts = {}
  for FlatIndex, Cell in pairs(Level.cells or {}) do
    local Entity = Cell.content
    if Entity and Catalog.Get("Entities", Entity.type).routeActor then
      Catalog.Get("Entities", Entity.type).Validate(Entity)
      local Route = Index.routes[Entity.routeId]
      if not Route then
        return Match3Failure.Reject("\232\156\151\231\137\155\229\188\149\231\148\168\230\156\170\231\159\165\232\183\175\231\186\191")
      end
      local Queue = Catalog.Get("Mechanisms", Route.kind).routeQueue
      local Position = Route.nodes[Entity.nodeIndex]
      if not Queue or Queue.actorType ~= Entity.type or not Position then
        return Match3Failure.Reject("\232\156\151\231\137\155\230\156\186\229\136\182/\232\138\130\231\130\185\228\184\141\229\140\185\233\133\141")
      end
      if (Position.r - 1) * Level.cols + Position.c ~= FlatIndex then
        return Match3Failure.Reject("\232\156\151\231\137\155\229\136\157\231\155\152\228\189\141\231\189\174\228\184\142\232\138\130\231\130\185\228\184\141\229\140\185\233\133\141")
      end
      Counts[Route.id] = (Counts[Route.id] or 0) + 1
    end
  end
  for _, Route in ipairs(Ordered) do
    if Route.producer then
      local Queue = Catalog.Get("Mechanisms", Route.kind).routeQueue
      if Route.producer.type ~= Queue.producerType then
        return Match3Failure.Reject("\232\183\175\231\186\191\231\148\159\228\186\167\229\143\163\231\177\187\229\158\139\233\148\153\232\175\175")
      end
      require(Match3ModulePath .. "Core/Match3EntitySpecValidator").Check(Route.producer, "routeProducer", Catalog)
      local Start = Route.nodes[1]
      local StartCell = (Level.cells or {})[(Start.r - 1) * Level.cols + Start.c] or {}
      if 0 ~= Route.producer.initialCount and not not StartCell.content then
        return Match3Failure.Reject("\229\136\157\229\167\139\232\156\151\231\137\155\231\148\159\228\186\167\228\184\141\232\131\189\232\166\134\231\155\150\229\183\178\230\156\137\229\134\133\229\174\185\231\137\169")
      end
      if not ((Counts[Route.id] or 0) + Route.producer.initialCount <= Route.producer.aliveMax) then
        return Match3Failure.Reject("\229\136\157\231\155\152\232\156\151\231\137\155\232\182\133\229\135\186\229\173\152\233\135\143\228\184\138\233\153\144")
      end
      if (Level.producers or {})[Start.r .. "," .. Start.c] then
        return Match3Failure.Reject("\228\184\147\229\177\158\232\156\151\231\137\155\229\133\165\229\143\163\228\184\141\232\131\189\229\144\140\230\151\182\233\133\141\231\189\174\230\153\174\233\128\154\231\148\159\228\186\167\233\152\159\229\136\151")
      end
    end
  end
end

function Match3RouteQueueResolver.Initialize(Board, Catalog)
  local Ordered, Index = Routes(Board.level, Catalog)
  if 0 == #Ordered then
    return
  end
  Board.routeStates = {}
  for _, Route in ipairs(Ordered) do
    local Definition = Catalog.Get("Mechanisms", Route.kind).routeQueue
    local State = {
      nodes = {}
    }
    Board.routeStates[Route.id] = State
    local Lights = {}
    for _, NodeIndex in ipairs(Route.initialLights or {}) do
      Lights[NodeIndex] = true
    end
    for NodeIndex, Position in ipairs(Route.nodes) do
      local Members = Match3RouteGraph.GetMemberships(Index, Position.r, Position.c, Route.kind)
      local LaneIndex
      for MemberIndex, Member in ipairs(Members) do
        if Member.routeId == Route.id then
          LaneIndex = MemberIndex
        end
      end
      State.nodes[NodeIndex] = Match3BoardModel.Entity(Board, {
        type = Definition.pathType,
        routeId = Route.id,
        nodeIndex = NodeIndex,
        lit = true == Lights[NodeIndex],
        laneIndex = LaneIndex,
        laneCount = #Members
      })
    end
    if Route.producer then
      State.producer = Match3BoardModel.Entity(Board, Route.producer)
      local Producer = State.producer
      Producer.routeId, Producer.elapsedSwaps, Producer.pending, Producer.produced = Route.id, 0, 0, 0
      if Producer.initialCount > 0 then
        local Cell = Match3BoardModel.Get(Board, Route.nodes[1].r, Route.nodes[1].c)
        if Cell.content then
          return Match3Failure.Reject("\229\136\157\229\167\139\229\140\150\231\148\159\228\186\167\229\133\165\229\143\163\228\184\141\228\184\186\231\169\186")
        end
        if Match3Playfield.IsActive(Board, Cell) then
          Cell.content = Match3BoardModel.Entity(Board, {
            type = Definition.actorType,
            routeId = Route.id,
            nodeIndex = 1
          })
          Producer.produced = 1
        else
          Producer.initialPending = true
        end
      end
    end
  end
end

function Match3RouteQueueResolver.States(Board, bActiveOnly)
  local Result, Ids = {}, {}
  for RouteId in pairs(Board.routeStates or {}) do
    Ids[#Ids + 1] = RouteId
  end
  table.sort(Ids)
  local RoutesById = {}
  for _, Route in ipairs(Board.level.routes or {}) do
    RoutesById[Route.id] = Route
  end
  for _, RouteId in ipairs(Ids) do
    local Route, State = RoutesById[RouteId], Board.routeStates[RouteId]
    if not Route then
      return Match3Failure.Reject("\232\183\175\231\186\191\232\191\144\232\161\140\230\128\129\231\188\186\229\176\145\229\174\154\228\185\137\239\188\154" .. RouteId)
    end
    for NodeIndex, Entity in ipairs(State.nodes) do
      local Position = Route.nodes[NodeIndex]
      if not bActiveOnly or Match3Playfield.IsActive(Board, Position) then
        Result[#Result + 1] = {
          Entity = Entity,
          Row = Position.r,
          Column = Position.c,
          Slot = "routeNode"
        }
      end
    end
    if State.producer and (not bActiveOnly or Match3Playfield.IsActive(Board, Route.nodes[1])) then
      Result[#Result + 1] = {
        Entity = State.producer,
        Row = Route.nodes[1].r,
        Column = Route.nodes[1].c,
        Slot = "routeProducer"
      }
    end
  end
  return Result
end

function Match3RouteQueueResolver.LightCell(Board, Catalog, Event)
  if not Board.routeStates or not Match3Playfield.IsActive(Board, Event) then
    return
  end
  local bChanged = false
  for _, Route in ipairs(Routes(Board.level, Catalog)) do
    for NodeIndex, Position in ipairs(Route.nodes) do
      local Entity = Board.routeStates[Route.id].nodes[NodeIndex]
      if Position.r == Event.r and Position.c == Event.c and not Entity.lit then
        Match3ResolveTrace.Record(Board, "entityFeedback", {
          AttackId = Event.attack,
          Source = Event.source,
          FeedbackKind = "StateChange",
          State = {
            Entity = Entity,
            Row = Position.r,
            Column = Position.c,
            Slot = "routeNode"
          }
        })
        Entity.lit = true
        Match3GoalTracker.Emit(Board, Catalog, {
          kind = "routeLit",
          routeId = Route.id,
          nodeIndex = NodeIndex,
          id = Entity.id,
          r = Position.r,
          c = Position.c
        })
        bChanged = true
      end
    end
  end
  if bChanged then
    Match3ResolveTrace.Capture(Board, "pathLight", {
      AttackId = Event.attack,
      Source = Event.source
    })
  end
end

function Match3RouteQueueResolver.BlocksGeneration(Board, Cell)
  for _, Route in ipairs(Board.level.routes or {}) do
    if Route.producer and (Board.routeStates or {})[Route.id] and Route.nodes[1].r == Cell.r and Route.nodes[1].c == Cell.c then
      return true
    end
  end
  return false
end

local function Actors(Board, Catalog)
  local Ordered, Index = Routes(Board.level, Catalog)
  local Result = {}
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.content
    if Entity and Catalog.Get("Entities", Entity.type).routeActor then
      local Route = Index.routes[Entity.routeId]
      if not Route then
        return Match3Failure.Reject("\232\191\144\232\161\140\232\156\151\231\137\155\232\183\175\231\186\191\228\184\162\229\164\177")
      end
      local Distance = Route.collectorIndex - Entity.nodeIndex
      if Route.bLoop then
        Distance = Distance % #Route.nodes
      end
      Result[#Result + 1] = {
        cell = Cell,
        entity = Entity,
        route = Route,
        distance = Distance
      }
    end
  end
  table.sort(Result, function(Left, Right)
    if Left.route.id ~= Right.route.id then
      return Left.route.id < Right.route.id
    end
    if Left.distance ~= Right.distance then
      return Left.distance < Right.distance
    end
    return Left.entity.id < Right.entity.id
  end)
  return Result, Ordered
end

local function CoverAllows(Board, Cell, Catalog)
  return not Cell.cover or Match3BoardModel.QuerySlot(Board, Cell, "cover", "acceptsContent", Catalog)
end

local function NextStep(Board, Catalog, Actor)
  if not Match3Playfield.IsActive(Board, Actor.cell) or not CoverAllows(Board, Actor.cell, Catalog) then
    return nil
  end
  if Actor.entity.nodeIndex == Actor.route.collectorIndex then
    local Step = {collect = true}
    return Step
  end
  local NextIndex = Actor.entity.nodeIndex + 1
  if NextIndex > #Actor.route.nodes then
    NextIndex = Actor.route.bLoop and 1 or nil
  end
  local Position = NextIndex and Actor.route.nodes[NextIndex]
  if not Position or not Board.routeStates[Actor.route.id].nodes[NextIndex].lit then
    return nil
  end
  local Target = Match3BoardModel.GetPlayable(Board, Position.r, Position.c)
  if not Target or not CoverAllows(Board, Target, Catalog) then
    return nil
  end
  if Target.content and (not Catalog.Get("Entities", Target.content.type).routeDisplaceable or not Match3BoardModel.Query(Board, Target, "swappable", Catalog)) then
    return nil
  end
  if Catalog.Get("Mechanisms", "Rope").Blocks(Board.level, Actor.cell.r, Actor.cell.c, Target.r, Target.c) or require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").Blocks(Board, Catalog, Actor.cell.r, Actor.cell.c, Target.r, Target.c, "blocksFall") then
    return nil
  end
  local Step = {target = Target, nodeIndex = NextIndex}
  return Step
end

local function AliveCount(Board, RouteId, Catalog)
  local Count = 0
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.content
    if Entity and Entity.routeId == RouteId and Catalog.Get("Entities", Entity.type).routeActor then
      Count = Count + 1
    end
  end
  return Count
end

local function CanSpawn(Board, Route, Catalog)
  local Producer = Board.routeStates[Route.id].producer
  if not (Producer and (0 ~= Producer.pending or Producer.initialPending)) or Producer.produced >= Producer.totalMax then
    return false
  end
  local Cell = Match3BoardModel.GetPlayable(Board, Route.nodes[1].r, Route.nodes[1].c)
  return nil ~= Cell and Board.status == "playing" and not Cell.content and CoverAllows(Board, Cell, Catalog) and AliveCount(Board, Route.id, Catalog) < Producer.aliveMax and not require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").BlocksGeneration(Board, Catalog, Cell)
end

function Match3RouteQueueResolver.CanSettle(Board, Catalog)
  if not Board.routeStates then
    return false
  end
  local Queue, Ordered = Actors(Board, Catalog)
  for _, Actor in ipairs(Queue) do
    if NextStep(Board, Catalog, Actor) then
      return true
    end
  end
  for _, Route in ipairs(Ordered) do
    if CanSpawn(Board, Route, Catalog) then
      return true
    end
  end
  return false
end

function Match3RouteQueueResolver.Settle(Board, Catalog)
  if not Board.routeStates then
    return
  end
  for Iteration = 1, Board.rows * Board.cols * 16 + 32 do
    local Queue, Ordered = Actors(Board, Catalog)
    local bChanged = false
    for _, Actor in ipairs(Queue) do
      local Step = NextStep(Board, Catalog, Actor)
      if Step then
        local Entity, Cell = Actor.entity, Actor.cell
        local GroupId = "RouteQueue:" .. Actor.route.id
        if Step.collect then
          local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
            FeedbackKind = "Collect",
            MotionGroupId = GroupId,
            State = {
              Entity = Entity,
              Row = Cell.r,
              Column = Cell.c,
              Slot = "content"
            }
          })
          Cell.content = nil
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "collected",
            id = Entity.id,
            type = Entity.type,
            routeId = Actor.route.id,
            r = Cell.r,
            c = Cell.c,
            source = "route"
          })
          Match3GoalTracker.AddScore(Board, Catalog, 100)
          Match3ResolveTrace.Capture(Board, "collect", {
            MotionGroupId = GroupId,
            EntityId = Entity.id,
            FeedbackSequence = FeedbackSequence
          })
        else
          local Target = Step.target
          local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
            FeedbackKind = "Move",
            MotionGroupId = GroupId,
            State = {
              Entity = Entity,
              Row = Cell.r,
              Column = Cell.c,
              Slot = "content"
            }
          })
          Cell.content, Target.content = Target.content, Entity
          Entity.nodeIndex = Step.nodeIndex
          Board.routeStates[Actor.route.id].nodes[Step.nodeIndex].lit = false
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "routeAdvanced",
            id = Entity.id,
            type = Entity.type,
            routeId = Actor.route.id,
            nodeIndex = Step.nodeIndex,
            r = Cell.r,
            c = Cell.c,
            tr = Target.r,
            tc = Target.c
          })
          Match3ResolveTrace.Capture(Board, "routeQueueMove", {MotionGroupId = GroupId, FeedbackSequence = FeedbackSequence})
        end
        bChanged = true
        break
      end
    end
    if not bChanged then
      for _, Route in ipairs(Ordered) do
        if CanSpawn(Board, Route, Catalog) then
          local Producer = Board.routeStates[Route.id].producer
          local Cell = Match3BoardModel.Get(Board, Route.nodes[1].r, Route.nodes[1].c)
          local Definition = Catalog.Get("Mechanisms", Route.kind).routeQueue
          Cell.content = Match3BoardModel.Entity(Board, {
            type = Definition.actorType,
            routeId = Route.id,
            nodeIndex = 1
          })
          if Producer.initialPending then
            Producer.initialPending = nil
          else
            Producer.pending = Producer.pending - 1
          end
          Producer.produced = Producer.produced + 1
          local Sequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
            FeedbackKind = "Spawn",
            State = {
              Entity = Producer,
              Row = Cell.r,
              Column = Cell.c,
              Slot = "routeProducer"
            }
          })
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "spawned",
            id = Cell.content.id,
            type = Cell.content.type,
            routeId = Route.id,
            r = Cell.r,
            c = Cell.c
          })
          Match3ResolveTrace.Capture(Board, "produce", {
            FeedbackSequence = Sequence,
            SourceEntityId = Producer.id
          })
          bChanged = true
          break
        end
      end
    end
    if not bChanged then
      return
    end
  end
  return Match3Failure.Reject("\232\183\175\231\186\191\233\152\159\229\136\151\231\168\179\229\174\154\232\191\135\231\168\139\232\182\133\233\153\144")
end

function Match3RouteQueueResolver.AdvanceProduction(Board, Catalog, DamageRuntime)
  if not Board.routeStates or Board.status ~= "playing" or DamageRuntime.bRouteProductionAdvanced then
    return
  end
  DamageRuntime.bRouteProductionAdvanced = true
  for _, Route in ipairs(Routes(Board.level, Catalog)) do
    local Producer = Board.routeStates[Route.id].producer
    if Producer and not Producer.initialPending and Match3Playfield.IsActive(Board, Route.nodes[1]) and Producer.produced < Producer.totalMax then
      Producer.elapsedSwaps = Producer.elapsedSwaps + 1
      if Producer.elapsedSwaps >= Producer.swapInterval then
        Producer.elapsedSwaps, Producer.pending = 0, 1
      end
      Match3GoalTracker.Emit(Board, Catalog, {
        kind = "routeProductionAdvanced",
        id = Producer.id,
        routeId = Route.id,
        elapsedSwaps = Producer.elapsedSwaps,
        pending = Producer.pending
      })
    end
  end
end

function Match3RouteQueueResolver.CheckBoard(Board, Catalog, Ids)
  local Ordered, Index = Routes(Board.level, Catalog)
  local Expected = {}
  for _, Route in ipairs(Ordered) do
    Expected[Route.id] = true
    local State = (Board.routeStates or {})[Route.id]
    if not State then
      return Match3Failure.Reject("\232\183\175\231\186\191\232\191\144\232\161\140\230\128\129\231\188\186\229\164\177")
    end
    for Field in pairs(State) do
      if "nodes" ~= Field and "producer" ~= Field then
        return Match3Failure.Reject("\230\156\170\231\159\165\232\183\175\231\186\191\232\191\144\232\161\140\229\173\151\230\174\181")
      end
    end
    require(Match3ModulePath .. "Core/Match3EntitySpecValidator").CheckArray(State.nodes, #Route.nodes, #Route.nodes, "routeStates." .. Route.id .. ".nodes")
    local Definition = Catalog.Get("Mechanisms", Route.kind).routeQueue
    for NodeIndex, Entity in ipairs(State.nodes) do
      Catalog.Get("Entities", Entity.type).Validate(Entity)
      if Entity.type ~= Definition.pathType or Entity.routeId ~= Route.id or Entity.nodeIndex ~= NodeIndex then
        return Match3Failure.Reject("\232\183\175\229\190\132\232\186\171\228\187\189/\229\189\146\229\177\158\232\162\171\228\191\174\230\148\185")
      end
      local Position = Route.nodes[NodeIndex]
      local Members = Match3RouteGraph.GetMemberships(Index, Position.r, Position.c, Route.kind)
      if Entity.laneCount ~= #Members or Members[Entity.laneIndex].routeId ~= Route.id then
        return Match3Failure.Reject("\229\133\177\228\186\171\232\183\175\229\190\132\230\152\190\231\164\186\229\189\146\229\177\158\232\162\171\228\191\174\230\148\185")
      end
    end
    if State.producer ~= nil ~= (Route.producer ~= nil) then
      return Match3Failure.Reject("\232\183\175\231\186\191\231\148\159\228\186\167\231\138\182\230\128\129\231\188\186\229\164\177/\228\188\170\229\162\158")
    end
    if State.producer then
      local Producer = State.producer
      Catalog.Get("Entities", Producer.type).Validate(Producer)
      if Producer.type ~= Definition.producerType or Producer.routeId ~= Route.id then
        return Match3Failure.Reject("\231\148\159\228\186\167\229\143\163\229\189\146\229\177\158\233\148\153\232\175\175")
      end
      if nil == Producer.elapsedSwaps or nil == Producer.pending or nil == Producer.produced then
        return Match3Failure.Reject("\231\148\159\228\186\167\229\143\163\231\188\186\229\164\177\232\191\144\232\161\140\232\174\161\230\149\176")
      end
      if not Producer.initialPending and not (Producer.produced >= Producer.initialCount) then
        return Match3Failure.Reject("\231\180\175\232\174\161\231\148\159\228\186\167\229\176\145\228\186\142\229\136\157\229\167\139\231\148\159\228\186\167")
      end
      if not (Producer.produced < Producer.totalMax) and 0 ~= Producer.pending then
        return Match3Failure.Reject("\231\148\168\229\176\189\230\128\187\233\135\143\228\187\141\230\174\139\231\149\153\231\148\159\228\186\167\233\162\157\229\186\166")
      end
      if not (AliveCount(Board, Route.id, Catalog) <= Producer.aliveMax) then
        return Match3Failure.Reject("\232\156\151\231\137\155\232\191\144\232\161\140\229\173\152\233\135\143\232\182\133\233\153\144")
      end
      for Field, Value in pairs(Route.producer) do
        if Producer[Field] ~= Value then
          return Match3Failure.Reject("\231\148\159\228\186\167\229\143\163\233\133\141\231\189\174\232\162\171\228\191\174\230\148\185\239\188\154" .. Field)
        end
      end
    end
  end
  for RouteId in pairs(Board.routeStates or {}) do
    if not Expected[RouteId] then
      return Match3Failure.Reject("\233\162\157\229\164\150\230\156\170\231\159\165\232\183\175\231\186\191\232\191\144\232\161\140\230\128\129")
    end
  end
  for _, State in ipairs(Match3RouteQueueResolver.States(Board)) do
    local Entity = State.Entity
    if not (type(Entity.id) == "number" and 0 == Entity.id % 1 and Entity.id > 0 and Entity.id < Board.nextId) or not not Ids[Entity.id] then
      return Match3Failure.Reject("\232\183\175\229\190\132/\231\148\159\228\186\167\229\143\163\232\186\171\228\187\189\233\135\141\229\164\141\230\136\150\233\157\158\230\179\149")
    end
    Ids[Entity.id] = true
  end
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.content
    if Entity and Catalog.Get("Entities", Entity.type).routeActor then
      Catalog.Get("Entities", Entity.type).Validate(Entity)
      local Route = Index.routes[Entity.routeId]
      if not Route then
        return Match3Failure.Reject("\232\156\151\231\137\155\232\183\175\231\186\191\228\184\162\229\164\177")
      end
      local Queue = Catalog.Get("Mechanisms", Route.kind).routeQueue
      local Position = Route.nodes[Entity.nodeIndex]
      if not (Queue and Queue.actorType == Entity.type and Position) or Position.r ~= Cell.r or Position.c ~= Cell.c then
        return Match3Failure.Reject("\232\156\151\231\137\155\232\191\144\232\161\140\228\189\141\231\189\174/\229\189\146\229\177\158\233\157\158\230\179\149")
      end
    end
  end
end

return Match3Failure.Expose(Match3RouteQueueResolver)
