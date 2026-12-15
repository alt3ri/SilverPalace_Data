local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3Scenario = require(Match3ModulePath .. "Tests/Match3AssetHandoffScenario")
local Match3NativeCase = require(Match3ModulePath .. "Tests/Match3AssetHandoffNativeCase")
local Match3Harness = require(Match3ModulePath .. "Tests/Match3Harness")
local Match3Replay = require(Match3ModulePath .. "Core/Match3Replay")
local Match3CommandExecutor = require(Match3ModulePath .. "Core/Match3CommandExecutor")
local Match3PresentationPlan = require(Match3ModulePath .. "Presentation/Match3PresentationPlan")
local Match3HUDPresentation = require(Match3ModulePath .. "Presentation/Match3HUDPresentation")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3AssetHandoffTests = {}

local function FindEffects(Packet, EffectId)
  local Effects = {}
  for _, Effect in ipairs(Packet.effects) do
    if Effect.effectId == EffectId then
      Effects[#Effects + 1] = Effect
    end
  end
  return Effects
end

function Match3AssetHandoffTests.Run(Catalog)
  local RemovedByCase = {
    BalloonPair = 6,
    BalloonChain = 6,
    BalloonExpired = 0,
    AssetPaletteColors = 0,
    AssetPaletteDirections = 0
  }
  local SilentCases = {
    BalloonDisabled = true,
    BalloonNoDecoration = true,
    BalloonUnbound = true
  }
  for _, CaseName in ipairs(Match3Scenario.CaseNames) do
    local Session, Before, Result, Config = Match3Scenario.Open(CaseName, Catalog)
    local Authority = Match3Util.Encode(Session.board)
    local Packet = Match3PresentationPlan.Build(Session.board, Before, Result.trace, Config, "HandoffTest", 1)
    local RemovedCount, GrantCount, ExpiredCount = 0, 0, 0
    local RemovedIds = {}
    for _, Event in ipairs(Result.events) do
      if Event.type == "Balloon" and Event.kind == "removed" then
        if RemovedIds[Event.id] then
          return Match3Failure.Reject("\229\144\140\228\184\128\230\176\148\231\144\131\228\184\141\232\131\189\229\156\168\228\184\128\230\157\161\229\145\189\228\187\164\229\134\133\233\135\141\229\164\141\231\167\187\233\153\164")
        end
        RemovedIds[Event.id] = true
        RemovedCount = RemovedCount + 1
      elseif Event.kind == "movesGranted" then
        if Event.type ~= "Balloon" or 5 ~= Event.amount then
          return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
        end
        GrantCount = GrantCount + 1
      elseif Event.type == "Balloon" and Event.kind == "expired" then
        ExpiredCount = ExpiredCount + 1
      end
    end
    local ExpectedRemoved = RemovedByCase[CaseName] or 1
    if RemovedCount ~= ExpectedRemoved or GrantCount ~= ExpectedRemoved then
      return Match3Failure.Reject(CaseName .. "\231\156\159\229\174\158\229\165\150\229\138\177\230\149\176\233\135\143")
    end
    if ExpiredCount ~= ("BalloonExpired" == CaseName and 1 or 0) then
      return Match3Failure.Reject(CaseName .. "\232\191\135\230\156\159\228\184\141\230\152\175\230\184\133\233\153\164")
    end
    local SwapCost = Result.trace.Command.kind == "swap" and 1 or 0
    if Session.board.moves ~= Before.moves - SwapCost + 5 * GrantCount then
      return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if Session.board.status ~= "playing" then
      return Match3Failure.Reject("\230\156\128\229\144\142\228\184\128\230\173\165\229\165\150\229\138\177\229\191\133\233\161\187\229\133\136\228\186\142\229\164\177\232\180\165\229\136\164\229\174\154")
    end
    local Bursts = FindEffects(Packet, "BalloonBurst")
    if #Bursts ~= (SilentCases[CaseName] and 0 or ExpectedRemoved) then
      return Match3Failure.Reject(CaseName .. "\231\139\172\231\171\139\231\160\180\232\163\130\232\163\133\233\165\176\230\149\176\233\135\143")
    end
    if #FindEffects(Packet, "BalloonExpire") ~= ExpiredCount then
      return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    local FeedbackCount = 0
    for _, Record in ipairs(Result.trace.Records) do
      if Record.Kind == "entityFeedback" and "Balloon" == Record.Details.State.Entity.type and Record.Details.FeedbackKind == "Clear" then
        FeedbackCount = FeedbackCount + 1
        local State = Record.Details.State
        if not RemovedIds[State.Entity.id] then
          return Match3Failure.Reject("\229\143\141\233\166\136\229\191\133\233\161\187\229\175\185\229\186\148\231\156\159\229\174\158\229\183\178\231\167\187\233\153\164\230\176\148\231\144\131\239\188\140\232\128\140\228\184\141\230\152\175\230\150\176\230\160\188\228\184\173\230\155\191\228\187\163\232\128\133")
        end
        if not SilentCases[CaseName] then
          local bFound = false
          for _, Effect in ipairs(Bursts) do
            bFound = bFound or Effect.position[1] == State.Column - 0.5 and Effect.position[2] == State.Row - 0.5
          end
          if not bFound then
            return Match3Failure.Reject("\233\128\128\229\135\186\232\128\133\229\191\171\231\133\167\229\191\133\233\161\187\228\191\157\231\149\153\231\156\159\229\174\158\228\189\141\231\189\174\228\190\155\231\137\185\230\149\136\228\189\191\231\148\168")
          end
        end
      end
    end
    if FeedbackCount ~= ExpectedRemoved then
      return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    if 1 == ExpectedRemoved and 1 == #Bursts then
      local Burst = Bursts[1]
      local EndSeconds = Burst.delay + Burst.duration
      local BeforeGrant = Before.moves - SwapCost
      if Match3HUDPresentation.Sample(Packet, "HUD.Moves", "number", EndSeconds - 1.0E-5) ~= BeforeGrant then
        return Match3Failure.Reject(CaseName .. "\239\188\154\228\184\141\232\131\189\231\160\180\232\163\130\230\156\170\231\187\147\230\157\159\229\176\177\230\152\190\231\164\186\230\156\128\231\187\136\229\138\160\230\173\165")
      end
      if Match3HUDPresentation.Sample(Packet, "HUD.Moves", "number", Packet.duration) ~= BeforeGrant + 5 then
        return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    end
    if "BalloonReplacement" == CaseName then
      if Bursts[1].resource ~= "Match3.Effect.ColumnClear" or Bursts[1].duration ~= 0.6 or 0.5 ~= Bursts[1].impact or Bursts[1].size[1] ~= 1.3 then
        return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
      end
    elseif "BalloonNoDecoration" == CaseName then
      if 0 ~= #Packet.effects or not (#Packet.tracks > 0) then
        return Match3Failure.Reject("\229\133\168\229\133\179\232\163\133\233\165\176\228\187\141\230\156\137\231\156\159\229\174\158\233\128\128\229\135\186\229\146\140\229\159\186\231\161\128HUD")
      end
    elseif "AssetPaletteColors" == CaseName then
      local Styles = {}
      for _, Node in ipairs(Packet.finalNodes) do
        Styles[Node.styleSource] = true
      end
      for _, ColorName in ipairs({
        "Blue",
        "Green",
        "Brown",
        "Purple",
        "Red",
        "Yellow"
      }) do
        for _, EntityType in ipairs({
          "Balloon",
          "Gift",
          "BigEyeMonster"
        }) do
          if not Styles["Obstacle." .. EntityType .. "." .. ColorName] then
            return Match3Failure.Reject("\229\133\173\232\137\178\229\191\133\233\161\187\229\174\158\233\153\133\231\148\159\230\136\144\229\142\159\231\148\159\232\138\130\231\130\185")
          end
        end
      end
    elseif "AssetPaletteDirections" == CaseName then
      local Heads, Vines = {}, {}
      for _, Cell in ipairs(Session.board.cells) do
        if Cell.content and Cell.content.type == "Mimosa" then
          Heads[Cell.content.state] = (Heads[Cell.content.state] or 0) + 1
        end
        if Cell.cover and Cell.cover.type == "MimosaVine" then
          if not Cell.cover.ownerId or not Cell.content then
            return Match3Failure.Reject("\232\151\164\232\148\147\229\191\133\233\161\187\230\152\175\231\156\159\229\174\158\230\156\137\229\174\191\228\184\187\228\184\148\229\133\179\232\129\148\229\164\180\233\131\168\231\154\132\232\191\144\232\161\140\230\128\129")
          end
          Vines[Cell.cover.state] = (Vines[Cell.cover.state] or 0) + 1
        end
      end
      for _, Direction in ipairs({
        0,
        10,
        20,
        30
      }) do
        if 1 ~= Heads[Direction] or 2 ~= Vines[Direction] then
          return Match3Failure.Reject("\230\175\143\230\150\185\229\144\145\228\184\128\228\184\170\229\164\180\233\131\168\227\128\129\229\174\158\233\153\133\231\148\159\233\149\191\228\184\164\232\151\164\232\148\147")
        end
      end
    end
    if Match3Util.Encode(Session.board) ~= Authority then
      return Match3Failure.Reject("\231\188\150\230\142\146\228\184\141\232\131\189\230\148\185\229\143\152\230\157\131\229\168\129\230\136\150\233\154\143\230\156\186")
    end
    Match3Harness.Eq(Match3Replay.Play(Match3Replay.Export(Session.board), Catalog):Snapshot(), Session:Snapshot(), CaseName .. "\231\161\174\229\174\154\230\128\167\229\155\158\230\148\190")
    local NoTrace, Unrecorded = Match3CommandExecutor.Execute(Before, Result.trace.Command, Catalog, false)
    if not Unrecorded.ok or not not Unrecorded.trace then
      return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
    Match3Harness.Eq(NoTrace, Session.board, CaseName .. "\229\188\128\229\133\179Trace\228\184\141\230\148\185\230\157\131\229\168\129")
    local Fixture = Match3NativeCase.Build(CaseName)
    if Fixture.AssetHandoffEvidence.finalMoves ~= Session.board.moves then
      return Match3Failure.Reject("Tests/Match3AssetHandoffTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
    end
  end
  if Match3Failure.Try(Match3Scenario.Open, "UnknownAssetCase", Catalog) then
    return Match3Failure.Reject("\228\186\164\230\142\165\229\133\165\229\143\163\228\184\141\229\190\151\230\142\165\229\143\151\228\187\187\230\132\143\232\183\175\229\190\132")
  end
end

return Match3Failure.Expose(Match3AssetHandoffTests)
