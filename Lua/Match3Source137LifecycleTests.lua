local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Source137LifecycleTests = {}

local function CheckAttackBounds(Trace, InitialTopRow)
  local TopRow, Releases = InitialTopRow, 0
  for _, Record in ipairs(Trace.Records) do
    if Record.Kind == "camera" then
      if Record.Details.FromTopRow ~= TopRow then
        return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      TopRow = Record.Details.ToTopRow
    elseif Record.Kind == "attack" then
      for _, Cell in ipairs(Record.Details.Cells) do
        if not (TopRow <= Cell.r) or not (Cell.r < TopRow + 9) then
          return Match3Failure.Reject("\230\157\165\230\186\144137\230\148\187\229\135\187\232\182\138\229\135\186\231\156\159\229\174\158\230\156\137\230\149\136\232\167\134\231\170\151")
        end
      end
      if Record.Details.BindingKind == "entity" and Record.Details.BindingId == "Missile" then
        if not (#Record.Details.Cells > 0) or not (#Record.Details.Cells <= 35) then
          return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if not Record.Details.Origin or not Record.Details.EntityId then
          return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Releases = Releases + 1
      end
    end
  end
  return Releases
end

local function NextDiagnosticCommand(Board)
  for _, EntityType in ipairs({
    "Missile",
    "GemCloud",
    "DigCloud"
  }) do
    for RowIndex = Board.digState.topRow, Board.digState.topRow + 8 do
      for ColumnIndex = 1, Board.cols do
        local Entity = Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex].content
        if Entity and Entity.type == EntityType then
          local Command = {
            kind = "item",
            item = "Hammer",
            r = RowIndex,
            c = ColumnIndex
          }
          return Command
        end
      end
    end
  end
end

function Match3Source137LifecycleTests.Run(Level, Catalog)
  if Level.id ~= "Source137" or 17 ~= Level.rows or 9 ~= Level.cols or #Level.cells ~= 153 then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 27 ~= Level.moves or 1 ~= #Level.goals or Level.goals[1].kind ~= "EntityClear" then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Level.goals[1].type ~= "GemCloud" or 58 ~= Level.goals[1].count or not not Level.allowDeadlock then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalData = Match3Util.Encode(Level)
  local DiagnosticLevel = Match3Util.Copy(Level)
  DiagnosticLevel.items.Hammer = 300
  local Game = Match3Session.New(DiagnosticLevel, Catalog)
  local Counts, GemLayers = {}, 0
  for _, Cell in ipairs(Game.board.cells) do
    local Entity = Cell.content
    if not Entity then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Counts[Entity.type] = (Counts[Entity.type] or 0) + 1
    if Entity.type == "GemCloud" then
      GemLayers = GemLayers + Entity.hp
    elseif Entity.type == "Missile" and (3 ~= Entity.hp or 35 ~= Entity.attackCount) then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if 35 ~= Counts.Animal or 58 ~= Counts.DigCloud or 58 ~= Counts.GemCloud or 2 ~= Counts.Missile then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 82 ~= GemLayers or Game.board.status ~= "playing" or 1 ~= Game.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local HiddenMissile = Match3Util.Copy(Game.board.cells[122].content)
  local Initial = Match3Util.Encode(Game.board)
  if Game:Command({
    kind = "item",
    item = "Hammer",
    r = 14,
    c = 5
  }).ok then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Game.board) ~= Initial then
    return Match3Failure.Reject("\233\154\144\232\151\143\229\175\188\229\188\185\230\139\146\231\187\157\229\191\133\233\161\187\229\174\140\230\149\180\229\155\158\230\187\154")
  end
  local Command = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 5
  }
  for ExpectedHp = 2, 1, -1 do
    local Result = Game:Command(Command)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    if Game.board.cells[32].content.hp ~= ExpectedHp or 0 ~= CheckAttackBounds(Result.trace, 1) then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not Match3Util.Equal(Game.board.cells[122].content, HiddenMissile) then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local BeforeRelease = Game:Snapshot()
  local Release = Game:Command(Command)
  if not Release.ok or 1 ~= CheckAttackBounds(Release.trace, 1) then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= Game.board.goals[1].progress or 1 ~= Game.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Authority = Match3Util.Encode(Game.board)
  local WithoutTrace, Quiet = Match3CommandExecutor.Execute(BeforeRelease, Command, Catalog, false)
  if not Quiet.ok or Quiet.trace or Match3Util.Encode(WithoutTrace) ~= Authority then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Configurations = {
    Match3ConfigLoader.Load(),
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          MissileFlight = {
            WidgetResourceId = "Match3.Effect.BombExplosion",
            DurationSeconds = 0.6,
            FlightCurve = "Linear",
            FlightArcHeightCells = 0
          }
        }
      }
    }),
    Match3ConfigLoader.Load({
      LevelOverrides = {
        Effects = {
          MissileFlight = {bEnabled = false}
        }
      }
    })
  }
  for ConfigIndex, Configuration in ipairs(Configurations) do
    local Packet = Match3PresentationPlan.Build(Game.board, BeforeRelease, Release.trace, Configuration, "source137", 1)
    local Flights = 0
    for _, Effect in ipairs(Packet.effects) do
      if "MissileFlight" == Effect.effectId then
        Flights = Flights + 1
        if not (Effect.targetPosition[2] >= 0) or not (Effect.targetPosition[2] < 9) then
          return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        if 2 == ConfigIndex then
          if "Match3.Effect.BombExplosion" ~= Effect.resource or 0.6 ~= Effect.duration then
            return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
          if "Linear" ~= Effect.travelCurve or 0 ~= Effect.arcHeightCells then
            return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
          end
        end
      end
    end
    if (3 ~= ConfigIndex or 0 ~= Flights) and (not (3 ~= ConfigIndex and Flights > 0) or not (Flights <= 35)) then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if not (#Packet.effects <= Configuration.MaxEffectInstances) or not (#Packet.tracks > 0) then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Match3Util.Encode(Game.board) ~= Authority then
      return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local Commands, Releases, CameraRecords = 3, 1, 0
  local FirstAdvanceBefore, FirstAdvanceCommand
  while Game.board.status == "playing" do
    local NextCommand = NextDiagnosticCommand(Game.board)
    if not NextCommand then
      return Match3Failure.Reject("\230\157\165\230\186\144137\229\176\154\231\188\186\231\155\174\230\160\135\228\189\134\230\178\161\230\156\137\230\156\137\230\149\136\233\154\156\231\162\141")
    end
    local Before = Game:Snapshot()
    local Result = Game:Command(NextCommand)
    if not Result.ok then
      return Match3Failure.Reject(Result.reason)
    end
    Commands = Commands + 1
    if not (Commands <= 250) then
      return Match3Failure.Reject("\230\157\165\230\186\144137\231\156\159\229\174\158\233\151\173\231\142\175\230\156\170\230\148\182\230\149\155")
    end
    Releases = Releases + CheckAttackBounds(Result.trace, Before.digState.topRow)
    for _, Record in ipairs(Result.trace.Records) do
      if Record.Kind == "camera" then
        CameraRecords = CameraRecords + 1
        if not FirstAdvanceBefore then
          FirstAdvanceBefore, FirstAdvanceCommand = Before, Match3Util.Copy(NextCommand)
        end
      end
    end
    if Before.digState.topRow ~= Game.board.digState.topRow then
      if not (#Match3CommandExecutor.LegalMoves(Game.board, Catalog) > 0) then
        return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      local Packet = Match3PresentationPlan.Build(Game.board, Before, Result.trace, Configurations[1], "source137-camera", Commands)
      if not (#Packet.cameraTracks > 0) or Packet.cameraTracks[1].from ~= Before.digState.topRow - 1 then
        return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
      if Packet.cameraTracks[#Packet.cameraTracks].to ~= Game.board.digState.topRow - 1 then
        return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if Game.board.status ~= "won" or 58 ~= Game.board.goals[1].progress or 9 ~= Game.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Releases or 2 ~= CameraRecords or not FirstAdvanceBefore then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for _, Cell in ipairs(Game.board.cells) do
    if Cell.content and "GemCloud" == Cell.content.type then
      return Match3Failure.Reject("\233\128\128\229\156\186\229\140\186\228\184\141\232\131\189\230\188\143\230\142\137\230\156\170\230\148\182\233\155\134\229\174\157\231\159\179")
    end
  end
  if not Match3Util.Equal(Match3Replay.Play(Match3Replay.Export(Game.board), Catalog).board, Game.board) then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local OriginalGoal = Catalog.Get("Goals", "EntityClear")
  local FailingGoal = Match3Util.Copy(OriginalGoal)
  
  function FailingGoal.Count(Goal, Event)
    if Event.kind == "digAdvanced" then
      return Match3Failure.Reject("ExpectedSource137FailureAfterDigAdvance")
    end
    return OriginalGoal.Count(Goal, Event)
  end
  
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local BeforeFailure = Match3Util.Encode(FirstAdvanceBefore)
  local FailedBoard, Failed = Match3CommandExecutor.Execute(FirstAdvanceBefore, FirstAdvanceCommand, FailingCatalog)
  if Failed.ok or not Failed.reason:find("ExpectedSource137FailureAfterDigAdvance", 1, true) then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if FailedBoard ~= FirstAdvanceBefore or Failed.trace or 0 ~= #Failed.events then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(FailedBoard) ~= BeforeFailure or Match3Util.Encode(Level) ~= OriginalData then
    return Match3Failure.Reject("Tests/Match3Source137LifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Report = {
    commands = Commands,
    missileReleases = Releases,
    cameraRecords = CameraRecords,
    gemCount = Game.board.goals[1].progress,
    status = Game.board.status,
    topRow = Game.board.digState.topRow
  }
  return Report
end

return Match3Failure.Expose(Match3Source137LifecycleTests)
