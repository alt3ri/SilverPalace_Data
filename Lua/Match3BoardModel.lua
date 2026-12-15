local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3Random = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Random")
local Match3Playfield = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Playfield")
local Match3BoardModel = {}

function Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
  if type(RowIndex) ~= "number" or type(ColumnIndex) ~= "number" or 0 ~= RowIndex % 1 or 0 ~= ColumnIndex % 1 or RowIndex < 1 or RowIndex > Board.rows or ColumnIndex < 1 or ColumnIndex > Board.cols then
    return nil
  end
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

function Match3BoardModel.GetPlayable(Board, RowIndex, ColumnIndex)
  local Cell = Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
  return Match3Playfield.IsActive(Board, Cell) and Cell or nil
end

function Match3BoardModel.Entity(Board, Spec)
  local Entity = Match3Util.Copy(Spec)
  Entity.id = Board.nextId
  Board.nextId = Board.nextId + 1
  return Entity
end

function Match3BoardModel.New(Level)
  local Board = {
    rows = Level.rows,
    cols = Level.cols,
    cells = {},
    moves = Level.moves,
    score = 0,
    revision = 0,
    nextId = 1,
    rng = Match3Random.New(Level.seed or 1),
    goals = {},
    items = Match3Util.Copy(Level.items or {}),
    status = "playing",
    level = Match3Util.Copy(Level),
    events = {},
    commands = {},
    rulesVersion = 1
  }
  for RowIndex = 1, Board.rows do
    for ColumnIndex = 1, Board.cols do
      local Source = (Level.cells or {})[(RowIndex - 1) * Board.cols + ColumnIndex] or {}
      local Cell = {
        r = RowIndex,
        c = ColumnIndex,
        hole = Source.hole == true
      }
      for _, Slot in ipairs({
        "content",
        "cover",
        "ground",
        "underlay"
      }) do
        if Source[Slot] then
          Cell[Slot] = Match3BoardModel.Entity(Board, Source[Slot])
        end
      end
      Board.cells[#Board.cells + 1] = Cell
    end
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3EdgeObstacleResolver").Initialize(Board)
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3CollectionQuotaResolver").Initialize(Board)
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3SharedProductionResolver").Initialize(Board)
  for _, Goal in ipairs(Level.goals) do
    Board.goals[#Board.goals + 1] = {
      definition = Match3Util.Copy(Goal),
      progress = 0
    }
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3DigModeResolver").Initialize(Board)
  if #(Level.routes or {}) > 0 then
    local Match3Catalog = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Catalog/Match3Catalog")
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RouteQueueResolver").Initialize(Board, Match3Catalog)
  end
  return Board
end

function Match3BoardModel.Query(Board, Cell, Property, Catalog)
  if Cell and not Match3Playfield.IsActive(Board, Cell) then
    return false, "\230\156\170\230\143\173\231\164\186\230\136\150\229\183\178\233\128\128\229\156\186\239\188\140\228\184\141\229\143\130\228\184\142\229\189\147\229\137\141\231\142\169\230\179\149\232\167\134\231\170\151"
  end
  if not Cell or Cell.hole then
    return false, "\231\169\186\230\180\158\230\136\150\232\182\138\231\149\140"
  end
  if not Cell.content then
    return false, "\230\178\161\230\156\137\229\134\133\229\174\185\231\137\169"
  end
  local Definition = Catalog.Get("Entities", Cell.content.type)
  local Result = true == Definition[Property]
  if "swappable" == Property and Definition.swappable == nil then
    Result = Match3BoardModel.Query(Board, Cell, "movable", Catalog)
  elseif "colorAttackTarget" == Property and nil == Definition.colorAttackTarget then
    Result = true == Definition.matchable
  end
  if Definition.Query then
    local Value = Definition.Query(Property, Cell.content)
    if nil ~= Value then
      Result = Value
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
      for _, Name in ipairs(Catalog.Get("Entities", Entity.type).traits or {}) do
        local Trait = Catalog.Get("Traits", Name)
        if Trait.Query then
          local Override = Trait.Query(Property, Entity, Slot)
          if nil ~= Override then
            Result = Override
          end
        end
      end
    end
  end
  for _, Mechanism in ipairs(Catalog.MechanismQueries or {}) do
    local Value = Mechanism.Query(Board.level, Cell, Property)
    if nil ~= Value then
      Result = Value
    end
  end
  if "matchable" == Property and not Cell.content.color then
    return false, "\230\178\161\230\156\137\229\143\175\229\140\185\233\133\141\233\162\156\232\137\178"
  end
  return Result, Result and "\229\133\129\232\174\184" or "\229\174\158\228\189\147/\231\137\185\230\128\167\228\184\141\229\133\129\232\174\184"
end

function Match3BoardModel.QuerySlot(Board, Cell, Slot, Property, Catalog)
  if not Match3Playfield.IsActive(Board, Cell) or Cell.hole or not Cell[Slot] then
    return false
  end
  local Entity = Cell[Slot]
  local Definition = Catalog.Get("Entities", Entity.type)
  if Definition.isFootprintBody then
    local Footprint = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint")
    local Owner = Footprint.Owner(Board, Cell.r, Cell.c, Slot, Catalog)
    local OwnerDefinition = Catalog.Get("Entities", Owner.entity.type)
    if OwnerDefinition.sharedFootprintDamage then
      Entity, Definition = Owner.entity, OwnerDefinition
    elseif OwnerDefinition.segmentedFootprintDamage then
      Definition = OwnerDefinition
    end
  end
  local Result = true == Definition[Property]
  if Definition.Query then
    local Override = Definition.Query(Property, Entity)
    if nil ~= Override then
      Result = Override
    end
  end
  for _, TraitId in ipairs(Definition.traits or {}) do
    local Trait = Catalog.Get("Traits", TraitId)
    if Trait.Query then
      local Override = Trait.Query(Property, Entity, Slot)
      if nil ~= Override then
        Result = Override
      end
    end
  end
  return Result
end

function Match3BoardModel.CanReceiveContent(Board, Cell, Catalog)
  return Match3Playfield.IsActive(Board, Cell) and not Cell.hole and Cell.content == nil and (not Cell.cover or Match3BoardModel.QuerySlot(Board, Cell, "cover", "acceptsContent", Catalog))
end

function Match3BoardModel.CanMoveContent(Board, SourceCell, TargetCell, Catalog)
  if not (SourceCell and Match3BoardModel.Query(Board, SourceCell, "movable", Catalog)) or not Match3BoardModel.CanReceiveContent(Board, TargetCell, Catalog) then
    return false
  end
  return not Match3BoardModel.QuerySlot(Board, SourceCell, "cover", "followsContent", Catalog) or TargetCell.cover == nil
end

function Match3BoardModel.MoveContent(Board, SourceCell, TargetCell, Catalog)
  if not Match3BoardModel.CanMoveContent(Board, SourceCell, TargetCell, Catalog) then
    return Match3Failure.Reject("\229\134\133\229\174\185/\232\183\159\233\154\143\232\166\134\231\155\150\231\155\174\230\160\135\228\184\141\229\143\175\232\191\155\229\133\165")
  end
  local FollowingCover = Match3BoardModel.QuerySlot(Board, SourceCell, "cover", "followsContent", Catalog) and SourceCell.cover or nil
  TargetCell.content, SourceCell.content = SourceCell.content, nil
  if FollowingCover then
    TargetCell.cover, SourceCell.cover = FollowingCover, nil
  end
  return FollowingCover
end

function Match3BoardModel.Edge(RowIndex, ColumnIndex, TargetRowIndex, TargetColumnIndex)
  local SourceCell, Board = RowIndex .. "," .. ColumnIndex, TargetRowIndex .. "," .. TargetColumnIndex
  if SourceCell > Board then
    SourceCell, Board = Board, SourceCell
  end
  return SourceCell .. ":" .. Board
end

function Match3BoardModel.Check(Board, Catalog)
  local function PositiveInteger(Value)
    return type(Value) == "number" and Value > 0 and Value < math.huge and 0 == Value % 1
  end
  
  if not (type(Board) == "table" and PositiveInteger(Board.rows) and PositiveInteger(Board.cols)) or "table" ~= type(Board.level) or Board.rows ~= Board.level.rows or Board.cols ~= Board.level.cols then
    return Match3Failure.Reject("\230\163\139\231\155\152\229\176\186\229\175\184\228\184\142\229\133\179\229\141\161\228\184\141\228\184\128\232\135\180\230\136\150\233\157\158\230\179\149")
  end
  if not PositiveInteger(Board.nextId) then
    return Match3Failure.Reject("\229\174\158\228\189\147\229\136\134\233\133\141\230\184\184\230\160\135\229\191\133\233\161\187\228\184\186\230\173\163\230\149\180\230\149\176")
  end
  if "table" ~= type(Board.cells) then
    return Match3Failure.Reject("\230\163\139\231\155\152\230\160\188\229\191\133\233\161\187\228\184\186\229\155\186\229\174\154\233\149\191\229\186\166\230\149\176\231\187\132")
  end
  local CellCount = Board.rows * Board.cols
  for Index in pairs(Board.cells) do
    if not PositiveInteger(Index) or not (Index <= CellCount) then
      return Match3Failure.Reject("\230\163\139\231\155\152\230\160\188\230\149\176\231\187\132\229\144\171\233\162\157\229\164\150\230\136\150\233\157\158\230\179\149\233\148\174")
    end
  end
  local Ids = {}
  for Index = 1, CellCount do
    local Cell = Board.cells[Index]
    if type(Cell) ~= "table" or Cell.r ~= math.floor((Index - 1) / Board.cols) + 1 or Cell.c ~= (Index - 1) % Board.cols + 1 or type(Cell.hole) ~= "boolean" then
      return Match3Failure.Reject("\230\163\139\231\155\152\231\188\186\230\160\188\230\136\150\230\160\188\229\157\144\230\160\135/\231\169\186\230\180\158\230\160\135\232\174\176\233\157\158\230\179\149")
    end
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      local Entity = Cell[Slot]
      if nil ~= Entity then
        if not (type(Entity) == "table" and PositiveInteger(Entity.id) and Entity.id < Board.nextId) or Cell.hole or not not Ids[Entity.id] then
          return Match3Failure.Reject("\231\169\186\230\180\158\229\144\171\229\174\158\228\189\147\230\136\150\229\174\158\228\189\147\232\186\171\228\187\189\233\157\158\230\179\149/\233\135\141\229\164\141/\232\182\138\232\191\135\229\136\134\233\133\141\230\184\184\230\160\135")
        end
        if nil ~= Entity.hp and not PositiveInteger(Entity.hp) then
          return Match3Failure.Reject("\230\174\139\231\149\153\233\157\158\230\179\149\229\177\130\230\149\176\229\174\158\228\189\147")
        end
        Ids[Entity.id] = true
      end
    end
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3SharedProductionResolver").Check(Board)
  for ProducerKey, State in pairs(Board.production or {}) do
    local Producer = (Board.level.producers or {})[ProducerKey]
    if not Producer then
      return Match3Failure.Reject("\231\148\159\228\186\167\231\138\182\230\128\129\231\188\186\229\176\145\231\148\159\228\186\167\229\143\163\233\133\141\231\189\174")
    end
    if Producer.queuePolicy == "FiniteSequenceV1" then
      require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Rules/Mechanisms/Match3FiniteSequenceProducerRule").Check(Producer, State)
    end
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3DigModeResolver").Check(Board, Catalog)
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3InitialSpecialResolver").Check(Board)
  if Catalog then
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3InitialHostResolver").Check(Board, Catalog)
  end
  require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3CollectionQuotaResolver").Check(Board)
  if Catalog then
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RouteObstacleResolver").CheckBoard(Board, Catalog)
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RouteQueueResolver").CheckBoard(Board, Catalog, Ids)
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3EdgeObstacleResolver").CheckBoard(Board, Catalog, Ids)
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Footprint").Check(Board, Catalog)
    require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3DirectionalCoverResolver").Check(Board, Catalog)
  end
  if not (type(Board.moves) == "number" and Board.moves >= 0 and Board.moves < math.huge and "number" == type(Board.score) and Board.score >= 0) or not (Board.score < math.huge) then
    return Match3Failure.Reject("\233\157\158\230\179\149\230\173\165\230\149\176/\229\136\134\230\149\176")
  end
  return true
end

return Match3Failure.Expose(Match3BoardModel)
