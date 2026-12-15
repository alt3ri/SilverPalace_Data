local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3ResolveTrace = require(Match3ModulePath .. "Core/Match3ResolveTrace")
local Match3GoalTracker = require(Match3ModulePath .. "Core/Match3GoalTracker")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3DigModeResolver = {}

function Match3DigModeResolver.Initialize(Board)
  local Definition = Board.level.digMode
  if not Definition then
    return
  end
  if Board.digState then
    return Match3Failure.Reject("\230\140\150\229\156\176\228\188\154\232\175\157\228\184\141\232\131\189\233\135\141\229\164\141\229\136\157\229\167\139\229\140\150")
  end
  Board.digState = {
    stage = 1,
    topRow = 1,
    visibleRows = 9,
    revealedBottomRow = 9,
    gateEntityIds = {}
  }
  for StageIndex, Stage in ipairs(Definition.stages) do
    local Ids = {}
    for _, Gate in ipairs(Stage.gates) do
      Ids[#Ids + 1] = Match3BoardModel.Get(Board, Gate.r, Gate.c)[Gate.slot].id
    end
    Board.digState.gateEntityIds[StageIndex] = Ids
  end
end

function Match3DigModeResolver.Advance(Board, Catalog, RuleContext)
  local InitialEffects = {}
  local State = Board.digState
  local Definition = Board.level.digMode
  if not State or Board.status ~= "playing" or State.stage >= #Definition.stages then
    return false, InitialEffects
  end
  local Remaining = {}
  for _, Cell in ipairs(Board.cells) do
    for _, Slot in ipairs({
      "content",
      "cover",
      "ground",
      "underlay"
    }) do
      if Cell[Slot] then
        Remaining[Cell[Slot].id] = true
      end
    end
  end
  for _, EntityId in ipairs(State.gateEntityIds[State.stage]) do
    if Remaining[EntityId] then
      return false, InitialEffects
    end
  end
  local NextTopRow = Definition.stages[State.stage + 1].topRow
  if Definition.directionalCoverPolicy and require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver").FindRetirementBlocker(Board, Catalog, NextTopRow) then
    return false, InitialEffects
  end
  if Definition.edgePolicy and require(Match3ModulePath .. "Core/Match3EdgePlayfield").FindRetirementBlocker(Board, NextTopRow) then
    return false, InitialEffects
  end
  if Definition.footprintPolicy and require(Match3ModulePath .. "Core/Match3Footprint").FindRetirementBlocker(Board, Catalog, NextTopRow) then
    return false, InitialEffects
  end
  if Definition.routePolicy and require(Match3ModulePath .. "Core/Match3RoutePlayfield").FindRetirementBlocker(Board, Catalog, NextTopRow) then
    return false, InitialEffects
  end
  local PreviousTop, PreviousBottom = State.topRow, State.revealedBottomRow
  State.stage = State.stage + 1
  State.topRow = NextTopRow
  State.revealedBottomRow = State.topRow + State.visibleRows - 1
  Board.phase = "reveal"
  Match3ResolveTrace.NextWave(Board, "reveal")
  Match3GoalTracker.Emit(Board, Catalog, {
    kind = "digAdvanced",
    amount = State.topRow - PreviousTop,
    topRow = State.topRow,
    stage = State.stage
  })
  Match3ResolveTrace.Capture(Board, "camera", {
    FromTopRow = PreviousTop,
    ToTopRow = State.topRow,
    Stage = State.stage,
    RevealedFromRow = PreviousBottom + 1,
    RevealedToRow = State.revealedBottomRow
  })
  for RowIndex = PreviousBottom + 1, State.revealedBottomRow do
    for ColumnIndex = 1, Board.cols do
      local Cell = Match3BoardModel.Get(Board, RowIndex, ColumnIndex)
      for _, Slot in ipairs({
        "content",
        "cover",
        "ground",
        "underlay"
      }) do
        local Entity = Cell[Slot]
        local Callback = Entity and Catalog.Get("Entities", Entity.type).InitialStable
        if Callback and require(Match3ModulePath .. "Core/Match3Footprint").IsFullyActive(Board, RowIndex, ColumnIndex, Slot, Catalog) then
          Match3Util.Append(InitialEffects, RuleContext:WithPresentationBinding("entity", Entity.type, function()
            return Callback(RuleContext, Match3Util.Copy(Entity), Match3Util.Copy(Cell))
          end))
        end
      end
    end
  end
  return true, InitialEffects
end

function Match3DigModeResolver.Check(Board, Catalog)
  local Definition, State = Board.level.digMode, Board.digState
  if nil == Definition ~= (nil == State) then
    return Match3Failure.Reject("\230\140\150\229\156\176\229\174\154\228\185\137/\228\188\154\232\175\157\231\138\182\230\128\129\228\184\141\228\184\128\232\135\180")
  end
  if State then
    if type(State.stage) ~= "number" or 0 ~= State.stage % 1 or not Definition.stages[State.stage] then
      return Match3Failure.Reject("\230\140\150\229\156\176\233\152\182\230\174\181\231\180\162\229\188\149\233\157\158\230\179\149")
    end
    if State.topRow ~= Definition.stages[State.stage].topRow or 9 ~= State.visibleRows or State.revealedBottomRow ~= State.topRow + 8 then
      return Match3Failure.Reject("\230\140\150\229\156\176\232\167\134\231\170\151\231\138\182\230\128\129\233\157\158\230\179\149")
    end
    if #State.gateEntityIds ~= #Definition.stages then
      return Match3Failure.Reject("\230\140\150\229\156\176\233\151\168\230\167\155\232\186\171\228\187\189\233\155\134\229\144\136\228\184\162\229\164\177")
    end
    if Definition.directionalCoverPolicy and require(Match3ModulePath .. "Core/Match3DirectionalCoverResolver").FindRetirementBlocker(Board, Catalog, State.topRow) then
      return Match3Failure.Reject("\230\140\150\229\156\176\228\184\141\232\131\189\233\128\128\229\156\186\228\187\141\229\173\152\230\180\187\231\154\132\229\174\154\229\144\145\232\166\134\231\155\150\233\147\190")
    end
    if Definition.edgePolicy and require(Match3ModulePath .. "Core/Match3EdgePlayfield").FindRetirementBlocker(Board, State.topRow) then
      return Match3Failure.Reject("\230\140\150\229\156\176\228\184\141\232\131\189\233\128\128\229\156\186\228\187\141\229\173\152\230\180\187\231\154\132\232\190\185\231\188\152\231\155\174\230\160\135")
    end
    if Definition.footprintPolicy and require(Match3ModulePath .. "Core/Match3Footprint").FindRetirementBlocker(Board, Catalog, State.topRow) then
      return Match3Failure.Reject("\230\140\150\229\156\176\228\184\141\232\131\189\233\128\128\229\156\186\228\187\141\229\173\152\230\180\187\231\154\132\229\164\154\230\160\188\229\174\158\228\189\147")
    end
    if Definition.routePolicy and require(Match3ModulePath .. "Core/Match3RoutePlayfield").FindRetirementBlocker(Board, Catalog, State.topRow) then
      return Match3Failure.Reject("\230\140\150\229\156\176\228\184\141\232\131\189\233\128\128\229\156\186\228\187\141\229\173\152\230\180\187\231\154\132\232\183\175\231\186\191\231\155\174\230\160\135")
    end
  end
end

return Match3Failure.Expose(Match3DigModeResolver)
