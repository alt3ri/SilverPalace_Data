local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Session = require(Match3ModulePath .. "Session/Match3Session")
local Match3LevelRepository = require(Match3ModulePath .. "Session/Match3LevelRepository")
local Match3LevelValidator = require(Match3ModulePath .. "Core/Match3LevelValidator")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3ConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3Inspector = require(Match3ModulePath .. "Diagnostics/Match3Inspector")
local Match3ThrowPriorityLifecycleTests = {}

local function EffectsOf(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

local function CommitAndVerify(Session, Command, Catalog, Config)
  local Before = Session:Snapshot()
  local Result = Session:Command(Command)
  if not Result.ok then
    return Match3Failure.Reject(Result.reason)
  end
  local UnrecordedBoard, UnrecordedResult = Match3CommandExecutor.Execute(Before, Command, Catalog, false)
  if not UnrecordedResult.ok or not not UnrecordedResult.trace then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(UnrecordedBoard, Session.board, "\229\188\128\229\133\179\232\191\135\231\168\139\232\174\176\229\189\149\228\184\141\232\131\189\230\148\185\229\143\152\228\188\152\229\133\136\231\186\167\227\128\129\228\186\139\228\187\182\230\136\150\233\154\143\230\156\186")
  Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot())
  local Authority = Match3Util.Encode(Session.board)
  local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "throw-priority", Session.board.revision)
  Match3Harness.Eq(Match3Util.Encode(Session.board), Authority, "\232\161\168\231\142\176\231\188\150\230\142\146\228\184\141\228\191\174\230\148\185\231\142\169\230\179\149")
  return Packet
end

function Match3ThrowPriorityLifecycleTests.Run(Catalog)
  local Config = Match3ConfigLoader.Load()
  local RoostLevel = Match3LevelRepository.Load("ThrowPriorityRoostDemo")
  local Roost = Match3Session.New(RoostLevel, Catalog)
  local HammerCommand = {
    kind = "item",
    item = "Hammer",
    r = 4,
    c = 4
  }
  for HitIndex = 1, 2 do
    local Packet = CommitAndVerify(Roost, HammerCommand, Catalog, Config)
    if 0 ~= #EffectsOf(Packet, "RoostConvert") or Roost.board.cells[25].content.hp ~= 3 - HitIndex then
      return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  local BeforeHatch = Roost:Snapshot()
  local HatchPacket = CommitAndVerify(Roost, HammerCommand, Catalog, Config)
  if 6 ~= Roost.board.cells[19].content.color or 6 ~= Roost.board.cells[29].content.color then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 6 ~= Roost.board.cells[1].content.color or 2 ~= Roost.board.cells[10].content.color then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 2 ~= Roost.board.cells[7].content.color or Roost.board.cells[14].content.special ~= "Bomb" then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if Roost.board.cells[21].cover.type ~= "Cage" or 20 ~= Roost.board.moves then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 96 ~= Roost.board.items.Hammer or 3 ~= Roost.board.cells[25].content.hp then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Conversions = EffectsOf(HatchPacket, "RoostConvert")
  if 3 ~= #Conversions or 1 ~= #EffectsOf(HatchPacket, "RoostHatch") then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq({
    Conversions[1].position,
    Conversions[2].position,
    Conversions[3].position
  }, {
    {4.5, 2.5},
    {0.5, 4.5},
    {0.5, 0.5}
  }, "\229\174\158\233\153\133\231\166\187\230\149\163\231\155\174\230\160\135\230\140\137\228\188\152\229\133\136\229\177\130\230\142\146\229\186\143\239\188\140\228\184\141\230\143\144\229\137\141\230\146\173\230\148\190\228\189\142\228\188\152\229\133\136\228\189\141\231\189\174")
  if not Match3Inspector.Describe(Roost.board, 2, 3, Catalog):find("lowPriorityThrow", 1, true) then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local Venom = Match3Session.New(Match3LevelRepository.Load("ThrowPriorityVenomDemo"), Catalog)
  local FirstPacket = CommitAndVerify(Venom, {
    kind = "swap",
    r = 1,
    c = 2,
    tr = 2,
    tc = 2
  }, Catalog, Config)
  if Venom.board.cells[33].content.type ~= "Venom" or 19 ~= Venom.board.moves then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 1 ~= #EffectsOf(FirstPacket, "VenomSpawn") then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(EffectsOf(FirstPacket, "VenomSpawn")[1].position, {4.5, 4.5})
  local SecondPacket = CommitAndVerify(Venom, {
    kind = "swap",
    r = 1,
    c = 6,
    tr = 2,
    tc = 6
  }, Catalog, Config)
  local SpreadEffects = EffectsOf(SecondPacket, "VenomSpawn")
  if 1 ~= #SpreadEffects or 18 ~= Venom.board.moves then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  local LowCount = 0
  for _, CellIndex in ipairs({
    25,
    31,
    39
  }) do
    LowCount = LowCount + (Venom.board.cells[CellIndex].content.type == "Venom" and 1 or 0)
  end
  if 1 ~= LowCount then
    return Match3Failure.Reject("\230\151\160\230\153\174\233\128\154\229\144\136\230\179\149\229\128\153\233\128\137\229\144\142\228\189\142\228\188\152\229\133\136\228\187\141\229\186\148\233\154\143\230\156\186\228\186\167\231\148\159\228\184\128\230\172\161\231\156\159\229\174\158\232\148\147\229\187\182")
  end
  local AllFlagsLevel = Match3Util.Copy(RoostLevel)
  AllFlagsLevel.restrictions = {
    ["2,3"] = {
      specialConvertible = false,
      throwTarget = false,
      lowPriorityThrow = {Roost = true, Venom = true}
    }
  }
  local AllFlags = Match3Session.New(AllFlagsLevel, Catalog)
  local Technical = Match3ConfigLoader.Load({ProfileId = "StyleDemo"})
  for _, Renderer in ipairs({
    "Sprite",
    "Material",
    "UMG"
  }) do
    local Skinned = Match3Util.Copy(Config)
    local Style = Skinned.ObstacleStyles["Mechanism.ThrowRestriction"]
    Style.Renderer = Renderer
    local SourceStyle = "UMG" == Renderer and Technical.GemStyles["Gem.Blue"] or Technical.GemStyles["Gem.Green"]
    if "Sprite" ~= Renderer then
      Style.ResourceId, Style.Widget, Style.Material = SourceStyle.ResourceId, Match3Util.Copy(SourceStyle.Widget), Match3Util.Copy(SourceStyle.Material)
    end
    local Packet = Match3PresentationPlan.Build(AllFlags.board, nil, nil, Skinned, "four-flags", 0)
    local Labels, Positions = {}, {}
    for _, Node in ipairs(Packet.nodes) do
      if "Mechanism.ThrowRestriction" == Node.styleSource then
        if Node.renderer ~= Renderer or Node.bPointerTarget or 0 ~= Node.entityId then
          return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        Labels[#Labels + 1] = Node.label
        local PositionKey = Match3Util.Encode(Node.position)
        if Positions[PositionKey] then
          return Match3Failure.Reject("\229\155\155\231\167\141\232\167\146\230\160\135\228\184\141\229\190\151\233\135\141\229\143\160")
        end
        Positions[PositionKey] = true
        Match3Harness.Eq(Node.cell, {2, 1}, "\229\155\186\229\174\154\230\160\188\229\157\144\230\160\135\228\184\186\229\142\159\231\148\1590\232\181\183\229\167\139\229\136\151\232\161\140")
      end
    end
    Match3Harness.Eq(Labels, {
      "\231\166\129\231\137\185",
      "\231\166\129\230\159\147",
      "\231\188\147\233\184\161",
      "\231\188\147\230\175\146"
    })
  end
  for _, InvalidFlags in ipairs({
    false,
    1,
    {lowPriorityThrow = true},
    {
      lowPriorityThrow = {Roost = false}
    },
    {
      lowPriorityThrow = {Roost = 1}
    },
    {
      lowPriorityThrow = {Snow = true}
    },
    {
      lowPriorityThrow = {UnknownSource = true}
    },
    {
      lowPriorityThrow = {
        [1] = true
      }
    },
    {
      lowPriorityThrows = {Roost = true}
    },
    {throwTarget = true}
  }) do
    local InvalidLevel = Match3Util.Copy(RoostLevel)
    InvalidLevel.restrictions = {
      ["1,1"] = InvalidFlags
    }
    local bValid, Reason = Match3Failure.Try(Match3LevelValidator.Check, InvalidLevel, Catalog)
    if bValid or not tostring(Reason):find("restrictions[1,1]", 1, true) then
      return Match3Failure.Reject("\230\156\170\231\159\165/\230\151\160\230\182\136\232\180\185\232\128\133/\233\148\153\232\175\175\229\173\151\229\133\184\229\191\133\233\161\187\230\139\146\231\187\157\228\184\148\232\175\138\230\150\173\229\174\154\228\189\141\229\136\176\229\174\158\233\153\133\229\133\179\229\141\161\230\160\188")
    end
  end
  local HoleLevel = Match3Util.Copy(RoostLevel)
  HoleLevel.cells[1] = {hole = true}
  if Match3Failure.Try(Match3LevelValidator.Check, HoleLevel, Catalog) then
    return Match3Failure.Reject("\231\169\186\230\180\158\228\184\138\231\154\132\228\188\152\229\133\136\230\160\135\232\174\176\228\184\141\232\131\189\229\138\160\232\189\189")
  end
  local FaultyRoostRule = Match3Util.Copy(Catalog.Get("Entities", "Roost"))
  
  function FaultyRoostRule.Stable(RuleContext, Entity, Cell)
    local Requests = Catalog.Get("Entities", "Roost").Stable(RuleContext, Entity, Cell)
    if Requests[3] then
      Requests[3].r = 0
    end
    return Requests
  end
  
  local FaultyCatalog = setmetatable({}, {__index = Catalog})
  
  function FaultyCatalog.Get(Category, FeatureId)
    if "Entities" == Category and "Roost" == FeatureId then
      return Match3Failure.Expose(FaultyRoostRule)
    end
    return Catalog.Get(Category, FeatureId)
  end
  
  local BeforeBytes = Match3Util.Encode(BeforeHatch)
  local FailedBoard, FailedResult = Match3CommandExecutor.Execute(BeforeHatch, HammerCommand, FaultyCatalog)
  if FailedResult.ok or FailedResult.trace or FailedBoard ~= BeforeHatch then
    return Match3Failure.Reject("Tests/Match3ThrowPriorityLifecycleTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Match3Harness.Eq(Match3Util.Encode(BeforeHatch), BeforeBytes, "\229\164\177\232\180\165\228\184\141\230\174\139\231\149\153\229\173\181\229\140\150/\230\148\185\232\137\178/\230\137\163\233\129\147\229\133\183/\233\154\143\230\156\186\230\142\168\232\191\155")
end

return Match3Failure.Expose(Match3ThrowPriorityLifecycleTests)
