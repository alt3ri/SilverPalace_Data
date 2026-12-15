local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3BoardModel = require(Match3ModulePath .. "Core/Match3BoardModel")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3Context = require(Match3ModulePath .. "Core/Match3Context")
local Match3DamageResolver = require(Match3ModulePath .. "Core/Match3DamageResolver")

local function Match3MusicBoxEntityRuleTests(Catalog)
  local Level = Match3Util.Copy(require(Match3ModulePath .. "Data/Match3MusicBoxDemoLevel"))
  Level.cells[19].ground = {type = "Ice", hp = 2}
  if not Match3LevelValidator.Check(Level, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Board = Match3BoardModel.New(Level)
  local Runtime = Match3DamageResolver.NewRuntime()
  local Context = Match3Context.New(Board, Catalog)
  Match3DamageResolver.Apply(Board, Catalog, Context, {
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 1,
      source = "adjacent"
    },
    {
      kind = "hit",
      r = 3,
      c = 3,
      attack = 1,
      source = "special"
    },
    {
      kind = "hit",
      r = 4,
      c = 4,
      attack = 1,
      source = "special"
    },
    {
      kind = "hit",
      r = 4,
      c = 4,
      attack = 1,
      source = "special"
    }
  }, Runtime)
  if Board.cells[19].content or 3 ~= Board.cells[14].content.nodeIndex then
    return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Board.cells[19].ground.hp or 10 ~= Board.score or 0 ~= Board.goals[1].progress then
    return Match3Failure.Reject("\229\144\140\230\148\187\229\135\187\229\143\170\230\148\182\228\184\128\232\138\130\239\188\140\229\183\178\233\128\128\229\135\186\229\176\190\230\160\188\228\184\141\232\131\189\231\169\191\233\128\143\229\156\176\233\157\162\239\188\155\231\186\184\229\184\166\228\184\141\232\174\161\231\155\146\231\155\174\230\160\135")
  end
  Board.cells[13].cover = Match3BoardModel.Entity(Board, {type = "Honey", hp = 1})
  Match3DamageResolver.Apply(Board, Catalog, Context, {
    {
      kind = "hit",
      r = 3,
      c = 3,
      attack = 1,
      source = "item"
    }
  }, Runtime)
  if Board.cells[13].cover or not Board.cells[14].content then
    return Match3Failure.Reject("\228\191\157\230\138\164\229\134\133\229\174\185\228\184\141\229\186\148\229\144\158\230\142\137\232\166\134\231\155\150\229\145\189\228\184\173")
  end
  for AttackId = 2, 4 do
    Match3DamageResolver.Apply(Board, Catalog, Context, {
      {
        kind = "hit",
        r = 3,
        c = 2,
        attack = AttackId,
        source = "item"
      }
    }, Runtime)
  end
  if 1 ~= Board.goals[1].progress or 50 ~= Board.score or not not Board.cells[12].content then
    return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local RemovedBoxes, RetractedSegments = 0, 0
  for _, Event in ipairs(Board.events) do
    if Event.type == "MusicBox" then
      RemovedBoxes = RemovedBoxes + (Event.kind == "removed" and 1 or 0)
      RetractedSegments = RetractedSegments + (Event.kind == "routeRetracted" and 1 or 0)
    end
  end
  if 1 ~= RemovedBoxes or 3 ~= RetractedSegments or not Match3BoardModel.Check(Board, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Covered = Match3BoardModel.New(Level)
  Covered.cells[12].cover = Match3BoardModel.Entity(Covered, {type = "Honey", hp = 1})
  Match3DamageResolver.Apply(Covered, Catalog, Match3Context.New(Covered, Catalog), {
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 1,
      source = "item"
    },
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 1,
      source = "item"
    }
  }, Match3DamageResolver.NewRuntime())
  if not Covered.cells[19].content or not not Covered.cells[12].cover then
    return Match3Failure.Reject("\232\166\134\231\155\150\228\188\152\229\133\136\228\184\148\229\144\140\230\148\187\229\135\187\228\184\141\231\169\191\233\128\143")
  end
  local TileLevel = Match3Util.Copy(Level)
  TileLevel.cells[12].cover = {
    type = "SingleTurnTile",
    state = 1,
    countDownVal = 3,
    turnEnabled = false
  }
  if not Match3LevelValidator.Check(TileLevel, Catalog) then
    return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local TileBoard = Match3BoardModel.New(TileLevel)
  local TileContext = Match3Context.New(TileBoard, Catalog)
  Match3DamageResolver.Apply(TileBoard, Catalog, TileContext, {
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 1,
      source = "item"
    }
  }, Match3DamageResolver.NewRuntime())
  if not TileBoard.cells[19].content or 0 ~= TileBoard.score then
    return Match3Failure.Reject("\229\144\136\230\179\149\233\151\173\229\144\136\231\191\187\230\157\191\229\186\148\228\191\157\230\138\164\230\149\180\230\157\161\231\186\184\229\184\166\228\184\141\230\148\182\231\188\169")
  end
  TileBoard.cells[12].cover.state = 0
  Match3DamageResolver.Apply(TileBoard, Catalog, TileContext, {
    {
      kind = "hit",
      r = 3,
      c = 2,
      attack = 2,
      source = "item"
    }
  }, Match3DamageResolver.NewRuntime())
  if TileBoard.cells[19].content or not TileBoard.cells[12].cover then
    return Match3Failure.Reject("\229\188\128\230\148\190\231\191\187\230\157\191\233\128\143\228\188\160\228\189\134\232\135\170\232\186\171\228\191\157\231\149\153")
  end
  local InvalidEdits = {
    function(Value)
      Value.cells[14].content = nil
    end,
    function(Value)
      Value.cells[14].content.nodeIndex = 2
    end,
    function(Value)
      Value.cells[14].content.routeId = "Missing"
    end,
    function(Value)
      Value.cells[14].content.hp = 2
    end,
    function(Value)
      Value.routes[1].retractPolicy = "Unknown"
    end,
    function(Value)
      Value.routes[1].carryPolicy = "MovableContents"
    end,
    function(Value)
      Value.routes[1].nodes[4] = {r = 5, c = 5}
    end,
    function(Value)
      Value.goals[1].kind = "LayerClear"
    end,
    function(Value)
      Value.cells[1].content = Match3Util.Copy(Value.cells[12].content)
    end
  }
  for _, Edit in ipairs(InvalidEdits) do
    local Invalid = Match3Util.Copy(Level)
    Edit(Invalid)
    if Match3Failure.Try(Match3LevelValidator.Check, Invalid, Catalog) then
      return Match3Failure.Reject("\233\157\158\230\179\149\232\183\175\231\186\191/\229\189\146\229\177\158/\231\155\174\230\160\135\229\191\133\233\161\187\230\139\146\231\187\157")
    end
  end
  local Broken = Match3BoardModel.New(Level)
  Broken.cells[13].content = nil
  if Match3Failure.Try(Match3BoardModel.Check, Broken, Catalog) then
    return Match3Failure.Reject("\232\191\144\232\161\140\230\128\129\228\184\141\232\131\189\230\174\139\231\149\153\230\150\173\232\163\130\229\137\141\231\188\128")
  end
  for _, Property in ipairs({
    "movable",
    "swappable",
    "matchable",
    "shuffleable"
  }) do
    if Match3BoardModel.Query(Board, Board.cells[14], Property, Catalog) then
      return Match3Failure.Reject("Tests/Entities/Match3MusicBoxEntityRuleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
end

return Match3MusicBoxEntityRuleTests
