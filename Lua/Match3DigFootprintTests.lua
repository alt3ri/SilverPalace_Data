local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Footprint = require(Match3ModulePath .. "Core/Match3Footprint")
local Match3FootprintResolver = require(Match3ModulePath .. "Core/Match3FootprintResolver")
local Match3FootprintAbilityResolver = require(Match3ModulePath .. "Core/Match3FootprintAbilityResolver")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3DigFootprintTests = {}

local function Cell(Board, RowIndex, ColumnIndex)
  return Board.cells[(RowIndex - 1) * Board.cols + ColumnIndex]
end

local function Hammer(Session, RowIndex, ColumnIndex)
  local Before = Session:Snapshot()
  local Result = Session:Command({
    kind = "item",
    item = "Hammer",
    r = RowIndex,
    c = ColumnIndex
  })
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local Authority = Match3Util.Encode(Session.board)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Match3ConfigLoader.Load(), "DigFootprintTest", Session.board.revision)
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("\232\161\168\231\142\176\231\188\150\230\142\146\228\184\141\229\190\151\230\148\185\229\143\152\229\164\154\230\160\188/\232\167\134\231\170\151/\233\154\143\230\156\186")
  end
  return Before, Result, Packet
end

local function CheckHiddenRequests(Session, Catalog)
  local Board = Session:Snapshot()
  local Before = Match3Util.Encode(Board)
  for _, Example in ipairs({
    {
      r = 9,
      c = 6,
      slot = "underlay"
    },
    {
      r = 9,
      c = 3,
      slot = "content"
    }
  }) do
    local Parts = Match3Footprint.Parts(Board, Example.r, Example.c, Example.slot, Catalog)
    local Identities = {}
    for _, Part in ipairs(Parts) do
      Identities[#Identities + 1] = {
        r = Part.r,
        c = Part.c,
        id = Part.entity.id
      }
    end
    if Example.slot == "underlay" then
      if Match3FootprintResolver.Rescue(Board, Catalog, {
        r = Example.r,
        c = Example.c,
        slot = Example.slot,
        id = Parts[1].entity.id,
        parts = Identities
      }) then
        return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    else
      local Requests = Match3FootprintAbilityResolver.Apply(Board, Catalog, Match3Context.New(Board, Catalog), {
        id = Parts[1].entity.id,
        sources = {
          {
            r = 9,
            c = 3,
            id = Parts[1].entity.id,
            parts = Identities
          }
        },
        ability = "FullBoardAttack"
      })
      if 0 ~= #Requests then
        return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  if Match3Util.Encode(Board) ~= Before then
    return Match3Failure.Reject("\233\154\144\232\151\143\230\149\180\229\157\151\232\175\183\230\177\130\228\184\141\232\131\189\230\148\185\229\143\152\228\187\187\228\189\149\232\186\171\228\187\189\230\136\150\231\138\182\230\128\129")
  end
end

function Match3DigFootprintTests.Run(Catalog)
  local Level = Match3LevelRepository.Load("DigFootprintDemo")
  for _, Policy in ipairs({
    false,
    "Guess",
    1
  }) do
    local Invalid = Match3Util.Copy(Level)
    Invalid.digMode.footprintPolicy = Policy or nil
    if Match3Failure.Try(Match3Session.New, Invalid, Catalog) then
      return Match3Failure.Reject("\232\183\168\231\170\151\229\164\154\230\160\188\229\191\133\233\161\187\230\152\142\231\161\174\233\128\137\230\139\169\229\144\136\230\179\149\231\173\150\231\149\165")
    end
  end
  local Skipped = Match3Util.Copy(Level)
  Skipped.rows = 18
  for ColumnIndex = 1, 9 do
    Skipped.cells[#Skipped.cells + 1] = {
      content = {
        type = "Animal",
        color = ColumnIndex % 6 + 1
      }
    }
  end
  Skipped.digMode.stages = {
    {
      topRow = 1,
      gates = {
        {
          r = 9,
          c = 9,
          slot = "content"
        }
      }
    },
    {
      topRow = 10,
      gates = {}
    }
  }
  local bSkipped, Reason = Match3Failure.Try(Match3Session.New, Skipped, Catalog)
  if bSkipped or not tostring(Reason):find("\230\151\160\230\179\149\229\174\140\230\149\180\230\152\190\233\156\178", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Session = Match3Session.New(Level, Catalog)
  local Uncovered = Match3Util.Copy(Level)
  Cell(Uncovered, 10, 6).ground = nil
  local UncoveredSession = Match3Session.New(Uncovered, Catalog)
  if not Cell(UncoveredSession.board, 9, 6).underlay or 0 ~= UncoveredSession.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(UncoveredSession, 9, 9)
  if 1 ~= UncoveredSession.board.digState.topRow or 0 ~= UncoveredSession.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(UncoveredSession, 4, 7)
  if 5 ~= UncoveredSession.board.digState.topRow or 1 ~= UncoveredSession.board.goals[2].progress then
    return Match3Failure.Reject("\229\142\159\230\156\172\230\151\160\229\134\176\231\154\132\232\183\168\231\170\151\230\181\183\231\134\138\229\156\168\229\174\140\230\149\180\230\143\173\231\164\186\229\144\142\229\186\148\231\171\139\229\141\179\230\173\163\229\184\184\230\149\145\230\143\180\239\188\140\232\128\140\233\157\158\230\176\184\232\191\156\231\173\137\229\190\133\228\184\139\228\184\128\230\172\161\229\134\176\229\177\130\229\145\189\228\184\173")
  end
  local Shared = Match3Util.Copy(Level)
  Cell(Shared, 9, 1).content = {
    type = "Cupboard",
    hp = 2,
    state = 0,
    openingPolicy = "OpenOnly",
    cupboardDogAmount = 0
  }
  for _, Position in ipairs({
    {9, 2},
    {10, 1},
    {10, 2}
  }) do
    Cell(Shared, Position[1], Position[2]).content = {
      type = "Body",
      headItemType = "Cupboard",
      headPos = {r = 9, c = 1}
    }
  end
  Cell(Shared, 10, 1).ground = {type = "Ice", hp = 3}
  local SharedSession = Match3Session.New(Shared, Catalog)
  local HiddenBodyId = Cell(SharedSession.board, 10, 1).content.id
  local HiddenIce = Match3Util.Copy(Cell(SharedSession.board, 10, 1).ground)
  Hammer(SharedSession, 9, 2)
  if 1 ~= Cell(SharedSession.board, 9, 1).content.hp then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(SharedSession.board, 10, 1).content.id ~= HiddenBodyId then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local _, SharedRemoval = Hammer(SharedSession, 9, 2)
  if nil ~= Cell(SharedSession.board, 10, 1).content or nil ~= Cell(SharedSession.board, 10, 2).content then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Util.Equal(Cell(SharedSession.board, 10, 1).ground, HiddenIce) then
    return Match3Failure.Reject("\229\133\177\228\186\171\229\144\140\228\189\147\229\142\159\229\173\144\233\128\128\229\135\186\228\184\141\230\142\136\228\186\136\230\148\187\229\135\187\233\154\144\232\151\143\229\156\176\233\157\162\232\181\132\230\160\188\239\188\140\228\185\159\228\184\141\230\148\185\229\143\152\229\133\182\232\128\144\228\185\133/ID")
  end
  local SharedRemovals = 0
  for _, Event in ipairs(SharedRemoval.events) do
    if Event.kind == "removed" and Event.type == "Cupboard" then
      SharedRemovals = SharedRemovals + 1
    end
    if Event.kind == "removed" and Event.type == "Body" then
      return Match3Failure.Reject("\233\154\144\232\151\143\229\144\140\228\189\147\233\128\128\229\135\186\228\184\141\232\131\189\233\135\141\229\164\141\232\174\161\231\155\174\230\160\135")
    end
  end
  if 1 ~= SharedRemovals then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Session.board.status ~= "playing" or 0 ~= Session.board.goals[2].progress then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Cell(Session.board, 9, 6).underlay or 1 ~= Cell(Session.board, 10, 6).ground.hp then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Footprint.IsFullyActive(Session.board, 9, 3, "content", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Footprint.IsFullyActive(Session.board, 9, 6, "underlay", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  CheckHiddenRequests(Session, Catalog)
  local Authority = Match3Util.Encode(Session.board)
  if Session:Command({
    kind = "item",
    item = "Hammer",
    r = 10,
    c = 3
  }).ok then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Authority then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 9, 3)
  Hammer(Session, 9, 4)
  if not Cell(Session.board, 9, 3).content.partCleared or not Cell(Session.board, 9, 4).content.partCleared then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Cell(Session.board, 10, 3).content.partCleared or 0 ~= Session.board.goals[1].progress then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 9, 9)
  if 1 ~= Session.board.digState.topRow then
    return Match3Failure.Reject("\233\151\168\230\167\155\230\184\133\231\169\186\228\184\141\232\131\189\230\139\134\229\141\138\233\128\128\229\156\186\233\165\188\229\185\178\231\155\146")
  end
  local Blocker = Match3Footprint.FindRetirementBlocker(Session.board, Catalog, 5)
  if 3 ~= Blocker.r or 6 ~= Blocker.c or Blocker.type ~= "Cupboard" then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not require(Match3ModulePath .. "Diagnostics/Match3Inspector").Describe(Session.board, 9, 9, Catalog):find("\228\184\139\228\184\128\230\172\161\230\187\154\229\177\143\233\161\187\229\133\136\230\184\133\233\153\164\229\173\152\230\180\187\229\164\154\230\160\188", 1, true) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local BeforeAdvance = Session:Snapshot()
  local OriginalGoal = Catalog.Get("Goals", "EntityClear")
  local FailingGoal = Match3Util.Copy(OriginalGoal)
  
  function FailingGoal.Count(Definition, Event)
    if Event.kind == "digAdvanced" then
      return Match3Failure.Reject("ExpectedDigFootprintRollback")
    end
    return OriginalGoal.Count(Definition, Event)
  end
  
  local FailingCatalog = setmetatable({}, {__index = Catalog})
  
  function FailingCatalog.Get(Category, Id)
    if "Goals" == Category and "EntityClear" == Id then
      return Match3Failure.Expose(FailingGoal)
    end
    return Catalog.Get(Category, Id)
  end
  
  local FailedBoard, Failed = Match3CommandExecutor.Execute(BeforeAdvance, {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 7
  }, FailingCatalog)
  if not (not Failed.ok and Failed.reason:find("ExpectedDigFootprintRollback", 1, true)) or not not Failed.trace then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if FailedBoard ~= BeforeAdvance or 0 ~= #Failed.events then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(FailedBoard) ~= Match3Util.Encode(BeforeAdvance) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Match3Util.Encode(Session.board) ~= Match3Util.Encode(BeforeAdvance) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local _, _, AdvancePacket = Hammer(Session, 4, 7)
  if 5 ~= Session.board.digState.topRow or 1 ~= #AdvancePacket.cameraTracks then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 0 ~= AdvancePacket.cameraTracks[1].from or 4 ~= AdvancePacket.cameraTracks[1].to then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for RowIndex = 3, 4 do
    for ColumnIndex = 6, 7 do
      local PreviousId = Cell(BeforeAdvance, RowIndex, ColumnIndex).content.id
      local Current = Cell(Session.board, RowIndex, ColumnIndex).content
      if Current and (Current.id == PreviousId or Current.type == "Body" or Current.type == "Cupboard") then
        return Match3Failure.Reject("\230\149\180\229\157\151\229\186\148\233\128\128\229\135\186\239\188\155\230\173\163\229\184\184\232\161\165\230\163\139\229\143\175\228\187\165\229\156\168\233\128\128\229\156\186\229\137\141\229\161\171\229\155\158\230\150\176\229\138\168\231\137\169\239\188\140\228\184\141\232\131\189\232\166\129\230\177\130\231\137\169\231\144\134\230\160\188\230\176\184\228\185\133\228\184\186\231\169\186")
      end
    end
  end
  if not Match3Footprint.IsFullyActive(Session.board, 9, 3, "content", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if not Match3Footprint.IsFullyActive(Session.board, 9, 6, "underlay", Catalog) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 10, 6)
  if 1 ~= Session.board.goals[2].progress or nil ~= Cell(Session.board, 9, 6).underlay then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Hammer(Session, 10, 3)
  local BeforeRelease, Release = Hammer(Session, 10, 4)
  if 1 ~= Session.board.goals[1].progress or Cell(Session.board, 9, 3).content.type == "SnowMonster" then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Volleys = 0
  for _, Record in ipairs(Release.trace.Records) do
    if Record.Kind == "attack" and "SnowMonster" == Record.Details.BindingId then
      Volleys = Volleys + 1
      if 6 ~= #Record.Details.Cells then
        return Match3Failure.Reject("\233\149\191\231\155\152\228\184\141\232\131\189\230\138\1382\195\1513\229\140\186\229\159\159\232\163\129\230\136\144\232\190\185\231\188\152\228\184\128\232\161\140")
      end
      for _, Position in ipairs(Record.Details.Cells) do
        if not (Position.r >= 5) or not (Position.r <= 13) then
          return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
      end
    end
  end
  if 4 ~= Volleys or 5 ~= Session.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local WithoutTrace, Quiet = Match3CommandExecutor.Execute(BeforeRelease, {
    kind = "item",
    item = "Hammer",
    r = 10,
    c = 4
  }, Catalog, false)
  if not Quiet.ok or Quiet.trace or Match3Util.Encode(WithoutTrace) ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for RowIndex = 14, 17 do
    for ColumnIndex = 1, 9 do
      if not Match3Util.Equal(Cell(BeforeRelease, RowIndex, ColumnIndex), Cell(Session.board, RowIndex, ColumnIndex)) then
        return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
  end
  for Attempt = 1, 5 do
    if 9 == Session.board.digState.topRow then
      break
    end
    Hammer(Session, 13, 9)
  end
  if 9 ~= Session.board.digState.topRow then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  for HitIndex = 1, 3 do
    Hammer(Session, 17, 5)
  end
  if Session.board.status ~= "won" or 1 ~= Session.board.goals[3].progress then
    return Match3Failure.Reject("Tests/Match3DigFootprintTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Replay = Match3Replay.Play(Match3Replay.Export(Session.board), Catalog)
  if Match3Util.Encode(Replay.board) ~= Match3Util.Encode(Session.board) then
    return Match3Failure.Reject("\232\183\168\231\170\151\229\164\154\230\160\188\229\155\158\230\148\190\229\191\133\233\161\187\229\133\168\230\157\131\229\168\129\228\184\128\232\135\180")
  end
end

return Match3Failure.Expose(Match3DigFootprintTests)
