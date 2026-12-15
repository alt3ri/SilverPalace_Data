local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3Playfield = require(Match3ModulePath .. "Core/Match3Playfield")
local Match3Context = {}

function Match3Context.New(Board, Catalog)
  local RuleContext = {}
  local Attack = 0
  local PresentationBinding, AttackCause
  
  function RuleContext:WithPresentationBinding(BindingKind, BindingId, BuildEffects)
    local PreviousBinding = PresentationBinding
    PresentationBinding = {Kind = BindingKind, Id = BindingId}
    local Effects = BuildEffects()
    PresentationBinding = PreviousBinding
    for _, Effect in ipairs(Effects) do
      if Effect.kind == "transform" or Effect.kind == "swap" or Effect.kind == "shuffle" or Effect.kind == "scatterCovers" then
        Effect.presentationBindingKind = BindingKind
        Effect.presentationBindingId = BindingId
      end
    end
    return Effects
  end
  
  function RuleContext:WithAttackCause(ParentAttackId, EntityId, Origin, BuildEffects)
    local PreviousCause = AttackCause
    AttackCause = {
      ParentAttackId = ParentAttackId,
      EntityId = EntityId,
      Origin = Origin
    }
    local Effects = BuildEffects()
    AttackCause = PreviousCause
    return Effects
  end
  
  function RuleContext:Get(RowIndex, ColumnIndex)
    return Match3Util.Copy(Match3BoardModel.GetPlayable(Board, RowIndex, ColumnIndex))
  end
  
  function RuleContext:Cells()
    return Match3Util.Copy(Match3Playfield.Cells(Board))
  end
  
  function RuleContext:HasEdgeTarget(RowIndex, ColumnIndex)
    return require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").HasTarget(Board, Match3BoardModel.GetPlayable(Board, RowIndex, ColumnIndex))
  end
  
  function RuleContext:NeedsRouteQueueSettlement()
    return require(Match3ModulePath .. "Core/Match3RouteQueueResolver").CanSettle(Board, Catalog)
  end
  
  function RuleContext:Footprint(RowIndex, ColumnIndex, Slot)
    local Parts = require(Match3ModulePath .. "Core/Match3Footprint").Parts(Board, RowIndex, ColumnIndex, Slot, Catalog)
    return Match3Util.Copy(Parts)
  end
  
  function RuleContext:Query(RowIndex, ColumnIndex, Property)
    return Match3BoardModel.Query(Board, Match3BoardModel.Get(Board, RowIndex, ColumnIndex), Property, Catalog)
  end
  
  function RuleContext:GetThrowPriority(RowIndex, ColumnIndex, SourceType)
    if not Catalog.Get("Entities", SourceType).throwPrioritySource then
      return Match3Failure.Reject("\230\157\165\230\186\144\230\156\170\229\163\176\230\152\142\228\189\142\228\188\152\229\133\136\230\138\149\230\148\190\232\131\189\229\138\155\239\188\154" .. SourceType)
    end
    if not Match3BoardModel.Get(Board, RowIndex, ColumnIndex) then
      return Match3Failure.Reject("\230\138\149\230\148\190\228\188\152\229\133\136\231\186\167\229\157\144\230\160\135\232\182\138\231\149\140")
    end
    return Catalog.Get("Mechanisms", "ThrowRestriction").GetPriority(Board.level, RowIndex, ColumnIndex, SourceType)
  end
  
  function RuleContext:CanReceiveAttack(RowIndex, ColumnIndex, HitRequest)
    local Cell = Match3BoardModel.GetPlayable(Board, RowIndex, ColumnIndex)
    if not Cell or Cell.hole then
      return false
    end
    local Restrictions = (Board.level.restrictions or {})[RowIndex .. "," .. ColumnIndex] or {}
    for _, Mechanism in ipairs(Catalog.MechanismAttackQueries or {}) do
      local Override, Reason = Mechanism.QueryAttack(Match3Util.Copy(Restrictions), Match3Util.Copy(HitRequest))
      if false == Override then
        return false, Mechanism.Id, Reason
      end
    end
    return true
  end
  
  function RuleContext:QuerySlot(RowIndex, ColumnIndex, Slot, Property)
    return Match3BoardModel.QuerySlot(Board, Match3BoardModel.Get(Board, RowIndex, ColumnIndex), Slot, Property, Catalog)
  end
  
  function RuleContext:Neighbors(RowIndex, ColumnIndex)
    local Result = {}
    for _, Offset in ipairs({
      {-1, 0},
      {0, -1},
      {0, 1},
      {1, 0}
    }) do
      local Cell = Match3BoardModel.Get(Board, RowIndex + Offset[1], ColumnIndex + Offset[2])
      if Match3Playfield.IsActive(Board, Cell) and not Cell.hole then
        Result[#Result + 1] = {
          r = Cell.r,
          c = Cell.c
        }
      end
    end
    return Result
  end
  
  function RuleContext:Attack(Cells, Source, AttackMetadata)
    local ExcludedEntityId = AttackMetadata and AttackMetadata.ExcludedEntityId
    local AttackClass = AttackMetadata and AttackMetadata.AttackClass
    local LayerPolicy = AttackMetadata and AttackMetadata.LayerPolicy
    if nil ~= AttackClass and "Line" ~= AttackClass and "Crush" ~= AttackClass then
      return Match3Failure.Reject("\230\156\170\229\163\176\230\152\142\231\154\132\230\148\187\229\135\187\231\177\187\229\136\171\239\188\154" .. tostring(AttackClass))
    end
    if "Crush" == AttackClass and "special" ~= Source then
      return Match3Failure.Reject("Crush\228\187\133\229\133\129\232\174\184\231\155\180\230\142\165\231\137\185\230\149\136\232\175\183\230\177\130")
    end
    if nil ~= LayerPolicy and "CoverAndContentV1" ~= LayerPolicy then
      return Match3Failure.Reject("\230\156\170\229\163\176\230\152\142\231\154\132\229\136\134\229\177\130\230\148\187\229\135\187\231\173\150\231\149\165\239\188\154" .. tostring(LayerPolicy))
    end
    if nil ~= LayerPolicy and "special" ~= Source then
      return Match3Failure.Reject("\229\136\134\229\177\130\230\148\187\229\135\187\231\173\150\231\149\165\228\187\133\229\133\129\232\174\184\231\155\180\230\142\165\231\137\185\230\149\136\232\175\183\230\177\130")
    end
    if nil ~= ExcludedEntityId and (type(ExcludedEntityId) ~= "number" or 0 ~= ExcludedEntityId % 1 or not (ExcludedEntityId > 0)) then
      return Match3Failure.Reject("\230\148\187\229\135\187\230\142\146\233\153\164\232\186\171\228\187\189\229\191\133\233\161\187\228\184\186\230\173\163\230\149\180\230\149\176")
    end
    Attack = Attack + 1
    if Board.digState then
      local ActiveCells = {}
      for _, Cell in ipairs(Cells) do
        if Match3Playfield.IsActive(Board, Match3BoardModel.Get(Board, Cell.r, Cell.c)) then
          ActiveCells[#ActiveCells + 1] = Cell
        end
      end
      Cells = ActiveCells
    end
    local Footprint = {}
    for _, Cell in ipairs(Cells) do
      Footprint[#Footprint + 1] = {
        r = Cell.r,
        c = Cell.c
      }
    end
    Match3ResolveTrace.Record(Board, "attack", {
      AttackId = Attack,
      Source = Source,
      AttackClass = AttackClass,
      LayerPolicy = LayerPolicy,
      Cells = Footprint,
      BindingKind = PresentationBinding and PresentationBinding.Kind,
      BindingId = PresentationBinding and PresentationBinding.Id,
      Origin = (not AttackMetadata or not AttackMetadata.Origin) and AttackCause and AttackCause.Origin,
      EntityId = (not AttackMetadata or not AttackMetadata.EntityId) and AttackCause and AttackCause.EntityId,
      ParentAttackId = AttackCause and AttackCause.ParentAttackId
    })
    local Results = {}
    for _, Cell in ipairs(Cells) do
      Results[#Results + 1] = {
        kind = "hit",
        r = Cell.r,
        c = Cell.c,
        source = Source,
        attackClass = AttackClass,
        layerPolicy = LayerPolicy,
        attack = Attack,
        excludedEntityId = ExcludedEntityId
      }
    end
    return Results
  end
  
  function RuleContext:First(TypeId)
    for _, Cell in ipairs(Match3Playfield.Cells(Board)) do
      if Cell.content and Cell.content.type == TypeId then
        return Cell.content.id
      end
    end
  end
  
  function RuleContext:HasEvent(Kind, TypeId)
    for _, Entity in ipairs(Board.events) do
      if Entity.kind == Kind and Entity.type == TypeId then
        return true
      end
    end
    return false
  end
  
  function RuleContext:HasEntityEvent(Kind, EntityId, ReactionId)
    for _, Event in ipairs(Board.events) do
      if Event.kind == Kind and Event.id == EntityId and (nil == ReactionId or Event.ability == ReactionId) then
        return true
      end
    end
    return false
  end
  
  function RuleContext:CountEntityEvents(Kind, EntityId)
    local Count = 0
    for _, Event in ipairs(Board.events) do
      if Event.kind == Kind and Event.id == EntityId then
        Count = Count + 1
      end
    end
    return Count
  end
  
  function RuleContext:Status()
    return Board.status
  end
  
  function RuleContext:MostColor()
    local Counts = {
      0,
      0,
      0,
      0,
      0,
      0
    }
    for _, Cell in ipairs(Board.cells) do
      if Cell.content and Cell.content.color and Match3BoardModel.Query(Board, Cell, "colorAttackTarget", Catalog) then
        local Color = Cell.content.color
        Counts[Color] = Counts[Color] + 1
      end
    end
    local Best = 1
    for Color = 2, 6 do
      if Counts[Color] > Counts[Best] then
        Best = Color
      end
    end
    return Best
  end
  
  function RuleContext:BlocksEdge(RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex, Property)
    return require(Match3ModulePath .. "Core/Match3EdgeObstacleResolver").Blocks(Board, Catalog, RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex, Property)
  end
  
  function RuleContext:CanSwap(Command, AnimalsOnly)
    local SourceCell, TargetCell = Match3BoardModel.Get(Board, Command.r, Command.c), Match3BoardModel.Get(Board, Command.tr, Command.tc)
    if not (SourceCell and TargetCell) or 1 ~= math.abs(SourceCell.r - TargetCell.r) + math.abs(SourceCell.c - TargetCell.c) then
      return false, "\228\186\164\230\141\162\229\191\133\233\161\187\231\155\184\233\130\187"
    end
    if not Match3BoardModel.Query(Board, SourceCell, "swappable", Catalog) or not Match3BoardModel.Query(Board, TargetCell, "swappable", Catalog) then
      return false, "\228\186\164\230\141\162\229\175\185\232\177\161\228\184\141\229\143\175\231\167\187\229\138\168"
    end
    if Catalog.Get("Mechanisms", "Rope").Blocks(Board.level, SourceCell.r, SourceCell.c, TargetCell.r, TargetCell.c) then
      return false, "\231\187\179\232\190\185\233\152\187\230\173\162\228\186\164\230\141\162"
    end
    if self:BlocksEdge(SourceCell.r, SourceCell.c, TargetCell.r, TargetCell.c, "blocksSwap") then
      return false, "\232\190\185\231\188\152\233\154\156\231\162\141\233\152\187\230\173\162\228\186\164\230\141\162"
    end
    if AnimalsOnly and (not Catalog.Get("Entities", SourceCell.content.type).matchable or not Catalog.Get("Entities", TargetCell.content.type).matchable) then
      return false, "\228\187\133\229\143\175\228\186\164\230\141\162\229\138\168\231\137\169"
    end
    return true
  end
  
  function RuleContext:RequireSwap(Command, AnimalsOnly)
    local bAllowed, Reason = self:CanSwap(Command, AnimalsOnly)
    if not bAllowed then
      return Match3Failure.Reject(Reason)
    end
    return true
  end
  
  return Match3Failure.Expose(RuleContext)
end

return Match3Failure.Expose(Match3Context)
