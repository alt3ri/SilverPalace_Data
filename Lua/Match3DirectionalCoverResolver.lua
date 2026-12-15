local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3DirectionalCoverResolver = {}
local DirectionOffsets = {
  [0] = {-1, 0},
  [10] = {0, 1},
  [20] = {1, 0},
  [30] = {0, -1}
}

local function Owners(Board, Catalog, bRequireHost)
  local Result = {}
  local StructuralBoard = Board.digState and {
    level = Board.level,
    cells = Board.cells
  } or Board
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.content
    if Entity and Catalog.Get("Entities", Entity.type).directionalCover then
      Result[Entity.id] = {
        entity = Entity,
        cell = Cell,
        members = {}
      }
    end
  end
  for _, Cell in ipairs(Board.cells) do
    local Entity = Cell.cover
    if Entity and Catalog.Get("Entities", Entity.type).directionalCoverMember then
      Catalog.Get("Entities", Entity.type).Validate(Entity)
      local Owner = Result[Entity.ownerId]
      if not Owner then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\229\173\152\229\156\168\229\173\164\231\171\139\233\131\168\228\187\182")
      end
      local Definition = Catalog.Get("Entities", Owner.entity.type).directionalCover
      local Offset = DirectionOffsets[Owner.entity.state]
      if not Offset then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\229\164\180\233\131\168\230\150\185\229\144\145\233\157\158\230\179\149")
      end
      if Entity.type ~= Definition.memberType or Entity.state ~= Owner.entity.state then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\233\131\168\228\187\182\231\177\187\229\158\139/\230\150\185\229\144\145\228\184\141\231\172\166")
      end
      if Cell.r ~= Owner.cell.r + Offset[1] * Entity.segmentIndex or Cell.c ~= Owner.cell.c + Offset[2] * Entity.segmentIndex then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\233\131\168\228\187\182\228\189\141\231\189\174\228\184\141\231\172\166")
      end
      if Owner.members[Entity.segmentIndex] then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\233\135\141\229\164\141\233\131\168\228\187\182\231\180\162\229\188\149")
      end
      if Cell.hole or false ~= bRequireHost and not Match3BoardModel.Query(StructuralBoard, Cell, "coverHost", Catalog) then
        return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\229\174\191\228\184\187\228\184\162\229\164\177")
      end
      Owner.members[Entity.segmentIndex] = Cell
    end
  end
  for _, Owner in pairs(Result) do
    local Count, Maximum = 0, 0
    for SegmentIndex in pairs(Owner.members) do
      Count, Maximum = Count + 1, math.max(Maximum, SegmentIndex)
    end
    if Count ~= Maximum then
      return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\233\131\168\228\187\182\228\184\141\232\191\158\231\187\173")
    end
    Owner.length = Count
    if Count > 0 then
      if not Match3Playfield.IsActive(Board, Owner.cell) then
        return Match3Failure.Reject("\230\180\187\229\174\154\229\144\145\232\166\134\231\155\150\229\164\180\233\131\168\228\184\141\232\131\189\233\154\144\232\151\143\230\136\150\233\128\128\229\156\186")
      end
      for _, MemberCell in pairs(Owner.members) do
        if not Match3Playfield.IsActive(Board, MemberCell) then
          return Match3Failure.Reject("\230\180\187\229\174\154\229\144\145\232\166\134\231\155\150\233\131\168\228\187\182\228\184\141\232\131\189\233\154\144\232\151\143\230\136\150\233\128\128\229\156\186")
        end
      end
    end
  end
  return Result
end

function Match3DirectionalCoverResolver.FindRetirementBlocker(Board, Catalog, NextTopRow)
  local Candidates = {}
  for _, Owner in pairs(Owners(Board, Catalog)) do
    if Owner.length > 0 then
      local bRetiring = NextTopRow > Owner.cell.r
      for _, MemberCell in pairs(Owner.members) do
        bRetiring = bRetiring or NextTopRow > MemberCell.r
      end
      if bRetiring then
        Candidates[#Candidates + 1] = {
          id = Owner.entity.id,
          type = Owner.entity.type,
          r = Owner.cell.r,
          c = Owner.cell.c,
          length = Owner.length
        }
      end
    end
  end
  table.sort(Candidates, function(First, Second)
    if First.r ~= Second.r then
      return First.r < Second.r
    end
    return First.c < Second.c
  end)
  return Candidates[1]
end

function Match3DirectionalCoverResolver.Check(Board, Catalog)
  Owners(Board, Catalog)
  return true
end

function Match3DirectionalCoverResolver.Apply(Board, Catalog, Effect)
  if Effect.operation ~= "grow" and Effect.operation ~= "retract" then
    return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\230\147\141\228\189\156\233\157\158\230\179\149")
  end
  if Effect.sourceSlot ~= "content" and Effect.sourceSlot ~= "cover" then
    return Match3Failure.Reject("\229\174\154\229\144\145\232\166\134\231\155\150\230\157\165\230\186\144\229\177\130\233\157\158\230\179\149")
  end
  local OwnerCell = Match3BoardModel.Get(Board, Effect.r, Effect.c)
  local Entity = OwnerCell and OwnerCell.content
  local SourceCell = Match3BoardModel.Get(Board, Effect.sourceRow, Effect.sourceColumn)
  local Source = SourceCell and SourceCell[Effect.sourceSlot]
  if not (Entity and Entity.id == Effect.id and Source and Source.id == Effect.sourceEntityId and Match3Playfield.IsActive(Board, OwnerCell)) or not Match3Playfield.IsActive(Board, SourceCell) then
    return false
  end
  local Owner = Owners(Board, Catalog, false)[Entity.id]
  if not Owner then
    return Match3Failure.Reject("\230\157\165\230\186\144\228\184\141\230\152\175\229\174\154\229\144\145\232\166\134\231\155\150\229\164\180\233\131\168")
  end
  local Definition = Catalog.Get("Entities", Entity.type).directionalCover
  if Effect.operation == "grow" then
    if Source.id ~= Entity.id then
      return Match3Failure.Reject("\229\143\170\230\156\137\229\164\180\233\131\168\232\131\189\230\143\144\228\186\164\231\148\159\233\149\191")
    end
    for _, Event in ipairs(Board.events) do
      if Event.kind == "coverRetracted" and Event.id == Entity.id then
        return false
      end
    end
    local Offset = DirectionOffsets[Entity.state]
    if not Offset then
      return Match3Failure.Reject("\231\148\159\233\149\191\230\150\185\229\144\145\233\157\158\230\179\149")
    end
    local Previous = Owner.members[Owner.length] or OwnerCell
    local bGrown = false
    for SegmentIndex = Owner.length + 1, Owner.length + Definition.maxGrowth do
      local Target = Match3BoardModel.Get(Board, OwnerCell.r + Offset[1] * SegmentIndex, OwnerCell.c + Offset[2] * SegmentIndex)
      if not (Target and not Target.hole and not Target.cover and Match3BoardModel.Query(Board, Target, "coverHost", Catalog)) or Catalog.Get("Mechanisms", "Rope").Blocks(Board.level, Previous.r, Previous.c, Target.r, Target.c) or require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").Blocks(Board, Catalog, Previous.r, Previous.c, Target.r, Target.c, "blocksCover") then
        break
      end
      local Spec = {
        type = Definition.memberType,
        ownerId = Entity.id,
        segmentIndex = SegmentIndex,
        state = Entity.state
      }
      Catalog.Get("Entities", Spec.type).Validate(Spec)
      Target.cover = Match3BoardModel.Entity(Board, Spec)
      Match3GoalTracker.Emit(Board, Catalog, {
        kind = "spawned",
        id = Target.cover.id,
        type = Target.cover.type,
        slot = "cover",
        r = Target.r,
        c = Target.c,
        sourceEntityId = Entity.id,
        source = "directionalCover"
      })
      local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
        FeedbackKind = "Spawn",
        Source = "directionalCover",
        SourceEntityId = Entity.id,
        State = {
          Entity = Target.cover,
          Row = Target.r,
          Column = Target.c,
          Slot = "cover"
        }
      })
      Match3ResolveTrace.Capture(Board, "produce", {
        EntityId = Target.cover.id,
        SourceEntityId = Entity.id,
        FeedbackSequence = FeedbackSequence
      })
      Previous, bGrown = Target, true
    end
    return bGrown
  end
  if not (type(Effect.fromIndex) == "number" and 0 == Effect.fromIndex % 1 and Effect.fromIndex >= 1) or not (Effect.fromIndex <= 29) then
    return Match3Failure.Reject("\230\136\170\229\176\190\231\180\162\229\188\149\233\157\158\230\179\149")
  end
  if Source.id ~= Entity.id and (Source.ownerId ~= Entity.id or 1 ~= Effect.fromIndex and Effect.fromIndex ~= Source.segmentIndex) then
    return Match3Failure.Reject("\230\148\182\229\155\158\230\157\165\230\186\144\229\189\146\229\177\158/\231\180\162\229\188\149\233\157\158\230\179\149")
  end
  if Source.id == Entity.id and 1 ~= Effect.fromIndex then
    return Match3Failure.Reject("\229\164\180\233\131\168\229\143\151\229\135\187\229\191\133\233\161\187\229\133\168\230\148\182\229\155\158")
  end
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "coverRetracted",
    id = Entity.id,
    type = Entity.type,
    amount = math.max(0, Owner.length - Effect.fromIndex + 1),
    r = OwnerCell.r,
    c = OwnerCell.c
  })
  for SegmentIndex = Owner.length, Effect.fromIndex, -1 do
    local Cell = Owner.members[SegmentIndex]
    local Member = Cell.cover
    local FeedbackSequence = Match3ResolveTrace.Record(Board, "entityFeedback", {
      FeedbackKind = "Clear",
      Source = "directionalCover",
      AttackId = Effect.attack,
      State = {
        Entity = Member,
        Row = Cell.r,
        Column = Cell.c,
        Slot = "cover"
      }
    })
    Cell.cover = nil
    Match3GoalTracker.Emit(Board, Catalog, {
      kind = "removed",
      id = Member.id,
      type = Member.type,
      r = Cell.r,
      c = Cell.c,
      source = "directionalCover"
    })
    Match3ResolveTrace.Capture(Board, "retract", {
      EntityId = Member.id,
      FeedbackSequence = FeedbackSequence,
      AttackId = Effect.attack
    })
  end
  return true
end

return Match3Failure.Expose(Match3DirectionalCoverResolver)
