local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3Util = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Util")
local Match3Playfield = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Playfield")
local Match3ResolveTrace = {}
local Transactions = setmetatable({}, {__mode = "k"})

local function Entities(Board, Previous)
  local Result = {}
  for _, Cell in ipairs(Match3Playfield.Cells(Board)) do
    for _, Slot in ipairs({
      "underlay",
      "ground",
      "content",
      "cover"
    }) do
      if Cell[Slot] then
        local Entity = Cell[Slot]
        local Before = Previous and Previous[Entity.id]
        if Before and Before.Row == Cell.r and Before.Column == Cell.c and Before.Slot == Slot and Match3Util.Equal(Before.Entity, Entity) then
          Result[Entity.id] = Before
        else
          Result[Entity.id] = {
            Entity = Match3Util.Copy(Entity),
            Row = Cell.r,
            Column = Cell.c,
            Slot = Slot
          }
        end
      end
    end
  end
  for _, State in ipairs(require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3EdgeObstacleResolver").States(Board, true)) do
    local Before = Previous and Previous[State.Entity.id]
    Result[State.Entity.id] = Before and Match3Util.Equal(Before, State) and Before or State
  end
  for _, State in ipairs(require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3RouteQueueResolver").States(Board, true)) do
    local Before = Previous and Previous[State.Entity.id]
    Result[State.Entity.id] = Before and Match3Util.Equal(Before, State) and Before or {
      Entity = Match3Util.Copy(State.Entity),
      Row = State.Row,
      Column = State.Column,
      Slot = State.Slot
    }
  end
  return Result
end

local function HUD(Board)
  local HUDSnapshot = {
    Moves = Board.moves,
    Score = Board.score,
    Goals = Match3Util.Copy(Board.goals),
    Status = Board.status,
    Items = Match3Util.Copy(Board.items)
  }
  return HUDSnapshot
end

function Match3ResolveTrace.Begin(Board, Command, bEnabled)
  if false == bEnabled then
    return
  end
  Transactions[Board] = {
    Version = 1,
    Command = Match3Util.Copy(Command),
    Records = {},
    LastEntities = Entities(Board),
    InitialHUD = HUD(Board),
    PendingGoalProgress = {},
    Wave = 0
  }
end

function Match3ResolveTrace.RecordGoalProgress(Board, GoalIndex, Event, BeforeProgress, AfterProgress, SourceState)
  local Trace = Transactions[Board]
  if not Trace then
    return
  end
  Trace.PendingGoalProgress[#Trace.PendingGoalProgress + 1] = {
    GoalIndex = GoalIndex,
    Event = Match3Util.Copy(Event),
    BeforeProgress = BeforeProgress,
    AfterProgress = AfterProgress,
    SourceState = Match3Util.Copy(SourceState or Event.id and Trace.LastEntities[Event.id] or nil)
  }
end

function Match3ResolveTrace.Record(Board, Kind, Details)
  local Trace = Transactions[Board]
  if not Trace then
    return
  end
  Trace.Records[#Trace.Records + 1] = {
    Sequence = #Trace.Records + 1,
    Kind = Kind,
    Phase = Board.phase,
    Wave = Trace.Wave,
    Details = Match3Util.Copy(Details or {})
  }
  return #Trace.Records
end

function Match3ResolveTrace.Capture(Board, Kind, Details)
  local Trace = Transactions[Board]
  if not Trace then
    return
  end
  local Current = Entities(Board, Trace.LastEntities)
  local Ids, Changes = {}, {}
  for Id, Before in pairs(Trace.LastEntities) do
    if Current[Id] ~= Before then
      Ids[#Ids + 1] = Id
    end
  end
  for Id in pairs(Current) do
    if not Trace.LastEntities[Id] then
      Ids[#Ids + 1] = Id
    end
  end
  table.sort(Ids)
  for _, Id in ipairs(Ids) do
    local Before, After = Trace.LastEntities[Id], Current[Id]
    Changes[#Changes + 1] = {
      Id = Id,
      Before = Before,
      After = After
    }
  end
  Match3ResolveTrace.Record(Board, Kind, Details)
  local Record = Trace.Records[#Trace.Records]
  Record.Changes, Record.HUD = Changes, HUD(Board)
  Record.GoalProgress = Trace.PendingGoalProgress
  Trace.PendingGoalProgress = {}
  Trace.LastEntities = Current
end

function Match3ResolveTrace.NextWave(Board, Phase)
  local Trace = Transactions[Board]
  if Trace then
    Trace.Wave = Trace.Wave + 1
    Match3ResolveTrace.Record(Board, "barrier", {Phase = Phase})
  end
end

function Match3ResolveTrace.Finish(Board, bCommitted)
  local Trace = Transactions[Board]
  if not Trace then
    return nil
  end
  if bCommitted then
    Match3ResolveTrace.Capture(Board, "committed")
  end
  Transactions[Board] = nil
  if not bCommitted then
    return nil
  end
  Trace.LastEntities = nil
  Trace.PendingGoalProgress = nil
  return Trace
end

return Match3Failure.Expose(Match3ResolveTrace)
