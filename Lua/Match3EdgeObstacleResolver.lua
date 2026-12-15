local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3EntitySpecValidator = require(Match3ModulePath .. "Core/Match3EntitySpecValidator")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3EdgePlayfield = require(Match3ModulePath .. "Core/Match3EdgePlayfield")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3EdgeObstacleResolver = {}

local function Keys(Values)
  local Result = {}
  for Key in pairs(Values or {}) do
    if type(Key) ~= "string" then
      return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\233\148\174\229\191\133\233\161\187\228\184\186\229\173\151\231\172\166\228\184\178")
    end
    Result[#Result + 1] = Key
  end
  table.sort(Result)
  return Result
end

local function Endpoints(Key)
  if type(Key) ~= "string" then
    return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\233\148\174\229\191\133\233\161\187\228\184\186\229\173\151\231\172\166\228\184\178")
  end
  local RowA, ColumnA, RowB, ColumnB = Key:match("^(%d+),(%d+):(%d+),(%d+)$")
  if not RowA then
    return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\233\148\174\230\160\188\229\188\143\233\148\153\232\175\175\239\188\154" .. Key)
  end
  local EndpointA = {
    r = tonumber(RowA),
    c = tonumber(ColumnA)
  }
  local EndpointB = {
    r = tonumber(RowB),
    c = tonumber(ColumnB)
  }
  return EndpointA, EndpointB
end

function Match3EdgeObstacleResolver.CheckLevel(Level, Catalog)
  if Level.edgeObstacles ~= nil and type(Level.edgeObstacles) ~= "table" then
    return Match3Failure.Reject("edgeObstacles\229\191\133\233\161\187\228\184\186\229\173\151\229\133\184")
  end
  for Key, Spec in pairs(Level.edgeObstacles or {}) do
    local EndpointA, EndpointB = Endpoints(Key)
    if 1 ~= math.abs(EndpointA.r - EndpointB.r) + math.abs(EndpointA.c - EndpointB.c) or Match3BoardModel.Edge(EndpointA.r, EndpointA.c, EndpointB.r, EndpointB.c) ~= Key then
      return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\229\191\133\233\161\187\230\152\175\232\167\132\232\140\131\231\155\184\233\130\187\232\190\185\239\188\154" .. Key)
    end
    local bUsable = false
    for _, Position in ipairs({EndpointA, EndpointB}) do
      if not (Position.r <= Level.rows + 1) or not (Position.c <= Level.cols + 1) then
        return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\232\182\138\231\149\140\239\188\154" .. Key)
      end
      local bInside = Position.r >= 1 and Position.r <= Level.rows and Position.c >= 1 and Position.c <= Level.cols
      bUsable = bUsable or bInside and not (Level.cells or {})[(Position.r - 1) * Level.cols + Position.c] or {}.hole
    end
    if not bUsable then
      return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\232\135\179\229\176\145\232\191\158\230\142\165\228\184\128\228\184\170\229\143\175\231\148\168\230\160\188\239\188\154" .. Key)
    end
    if type(Spec) ~= "table" then
      return Match3Failure.Reject("\232\190\185\231\188\152\233\154\156\231\162\141\232\167\132\230\160\188\229\191\133\233\161\187\228\184\186\232\161\168")
    end
    for Field, Value in pairs(Spec) do
      if "entity" ~= Field and "blockGenerationA" ~= Field and "blockGenerationB" ~= Field then
        return Match3Failure.Reject("\230\156\170\231\159\165\232\190\185\231\188\152\229\173\151\230\174\181\239\188\154" .. tostring(Field))
      end
      if "entity" ~= Field and type(Value) ~= "boolean" then
        return Match3Failure.Reject("\232\190\185\231\188\152\231\148\159\230\136\144\233\152\187\230\140\161\229\191\133\233\161\187\228\184\186\229\184\131\229\176\148")
      end
    end
    Match3EntitySpecValidator.Check(Spec.entity, "edge", Catalog)
  end
end

function Match3EdgeObstacleResolver.Initialize(Board)
  if not next(Board.level.edgeObstacles or {}) then
    return
  end
  Board.edgeObstacles = {}
  for _, Key in ipairs(Keys(Board.level.edgeObstacles)) do
    local Spec = Board.level.edgeObstacles[Key]
    local EndpointA, EndpointB = Endpoints(Key)
    local Entity = Match3BoardModel.Entity(Board, Spec.entity)
    Entity.edgeAxis = EndpointA.r == EndpointB.r and "V" or "H"
    Board.edgeObstacles[Key] = {
      a = EndpointA,
      b = EndpointB,
      entity = Entity,
      blockGenerationA = Spec.blockGenerationA == true,
      blockGenerationB = true == Spec.blockGenerationB
    }
  end
end

function Match3EdgeObstacleResolver.Blocks(Board, Catalog, RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex, Property)
  local Edge = (Board.edgeObstacles or {})[Match3BoardModel.Edge(RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex)]
  return nil ~= Edge and Catalog.Get("Entities", Edge.entity.type)[Property] == true
end

function Match3EdgeObstacleResolver.BlocksGeneration(Board, Catalog, Cell)
  if Match3EdgeObstacleResolver.Blocks(Board, Catalog, Cell.r - 1, Cell.c, Cell.r, Cell.c, "blocksFall") then
    return true
  end
  return Match3EdgeObstacleResolver.BlocksEntry(Board, Cell)
end

function Match3EdgeObstacleResolver.BlocksEntry(Board, Cell)
  for _, Edge in pairs(Board.edgeObstacles or {}) do
    if Edge.blockGenerationA and Edge.a.r == Cell.r and Edge.a.c == Cell.c or Edge.blockGenerationB and Edge.b.r == Cell.r and Edge.b.c == Cell.c then
      return true
    end
  end
  return false
end

function Match3EdgeObstacleResolver.HasTarget(Board, Cell)
  if not Cell or Cell.hole or not Match3Playfield.IsActive(Board, Cell) then
    return false
  end
  for _, Edge in pairs(Board.edgeObstacles or {}) do
    if Edge.a.r == Cell.r and Edge.a.c == Cell.c or Edge.b.r == Cell.r and Edge.b.c == Cell.c then
      return true
    end
  end
  return false
end

function Match3EdgeObstacleResolver.States(Board, bActiveOnly)
  local States = {}
  for _, Key in ipairs(Keys(Board.edgeObstacles)) do
    local Edge = Board.edgeObstacles[Key]
    if not bActiveOnly or Match3EdgePlayfield.IsActive(Board, Edge) then
      States[#States + 1] = {
        Entity = Match3Util.Copy(Edge.entity),
        Row = (Edge.a.r + Edge.b.r) * 0.5,
        Column = (Edge.a.c + Edge.b.c) * 0.5,
        Slot = "edge"
      }
    end
  end
  return States
end

function Match3EdgeObstacleResolver.HitCell(Board, Catalog, RuleContext, Cell, HitRequest, DamageRuntime)
  if not (Match3Playfield.IsActive(Board, Cell) and not Cell.hole and Board.edgeObstacles) or not next(Board.edgeObstacles) then
    return
  end
  local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
  for _, Key in ipairs(Keys(Board.edgeObstacles)) do
    local Edge = Board.edgeObstacles[Key]
    if Edge.a.r == Cell.r and Edge.a.c == Cell.c or Edge.b.r == Cell.r and Edge.b.c == Cell.c then
      local Entity = Edge.entity
      local HitKey = HitRequest.attack .. ":" .. Entity.id
      if not DamageRuntime.hits[HitKey] and HitRequest.excludedEntityId ~= Entity.id then
        local Outcome = Catalog.Get("Entities", Entity.type).Hit(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell), HitRequest)
        if Outcome.loss then
          if not (1 == Outcome.loss and Outcome.patch) or Outcome.patch.hp ~= Entity.hp - 1 or Outcome.remove ~= (1 == Entity.hp) then
            return Match3Failure.Reject("\232\190\185\231\188\152\229\136\134\229\177\130\229\143\151\229\135\187\231\187\147\230\158\156\233\157\158\230\179\149")
          end
          DamageRuntime.hits[HitKey] = true
          local State = {
            Entity = Entity,
            Row = (Edge.a.r + Edge.b.r) * 0.5,
            Column = (Edge.a.c + Edge.b.c) * 0.5,
            Slot = "edge"
          }
          Match3ResolveTrace.Record(Board, "entityFeedback", {
            AttackId = HitRequest.attack,
            Source = HitRequest.source,
            FeedbackKind = Outcome.remove and "Clear" or "Hit",
            Loss = Outcome.loss,
            State = State
          })
          Match3GoalTracker.Emit(Board, Catalog, {
            kind = "damaged",
            id = Entity.id,
            type = Entity.type,
            amount = 1,
            r = Cell.r,
            c = Cell.c,
            attack = HitRequest.attack,
            source = HitRequest.source
          })
          Match3GoalTracker.AddScore(Board, Catalog, 10 * DamageRuntime.multiplier)
          if Outcome.remove then
            Board.edgeObstacles[Key] = nil
            Match3GoalTracker.Emit(Board, Catalog, {
              kind = "removed",
              id = Entity.id,
              type = Entity.type,
              r = Cell.r,
              c = Cell.c,
              attack = HitRequest.attack,
              source = HitRequest.source
            })
          else
            Entity.hp = Outcome.patch.hp
          end
        end
      end
    end
  end
end

function Match3EdgeObstacleResolver.CheckBoard(Board, Catalog, Ids)
  for Key, Edge in pairs(Board.edgeObstacles or {}) do
    local EndpointA, EndpointB = Endpoints(Key)
    if not Match3Util.Equal(EndpointA, Edge.a) or not Match3Util.Equal(EndpointB, Edge.b) then
      return Match3Failure.Reject("\232\190\185\231\188\152\231\171\175\231\130\185\232\162\171\230\148\185\229\134\153")
    end
    local Entity = Edge.entity
    if not (Entity and type(Entity.id) == "number" and 0 == Entity.id % 1 and Entity.id > 0 and Entity.id < Board.nextId) or not not Ids[Entity.id] then
      return Match3Failure.Reject("\232\190\185\231\188\152\232\186\171\228\187\189\228\184\162\229\164\177\230\136\150\233\135\141\229\164\141")
    end
    local Definition = Catalog.Get("Entities", Entity.type)
    if Definition.slot ~= "edge" then
      return Match3Failure.Reject("\233\157\158\232\190\185\231\188\152\229\174\158\228\189\147\232\191\155\229\133\165\232\190\185\233\155\134\229\144\136")
    end
    if not ("number" == type(Entity.hp) and 0 == Entity.hp % 1 and Entity.hp > 0) or not (Entity.hp <= Definition.maxHp) then
      return Match3Failure.Reject("\232\190\185\231\188\152\232\128\144\228\185\133\230\151\160\230\149\136")
    end
    local Original = (Board.level.edgeObstacles or {})[Key]
    if not Original or Original.entity.type ~= Entity.type then
      return Match3Failure.Reject("\232\190\185\231\188\152\228\184\141\229\177\158\228\186\142\229\136\157\229\167\139\229\174\154\228\185\137")
    end
    if Edge.blockGenerationA ~= (Original.blockGenerationA == true) or Edge.blockGenerationB ~= (true == Original.blockGenerationB) then
      return Match3Failure.Reject("\232\190\185\231\188\152\231\148\159\230\136\144\228\190\167\230\160\135\232\174\176\232\162\171\230\148\185\229\134\153")
    end
    if Entity.edgeAxis ~= (EndpointA.r == EndpointB.r and "V" or "H") then
      return Match3Failure.Reject("\232\190\185\231\188\152\230\150\185\229\144\145\232\162\171\230\148\185\229\134\153")
    end
    Ids[Entity.id] = true
  end
end

return Match3Failure.Expose(Match3EdgeObstacleResolver)
