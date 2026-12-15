local Match3Failure = require("Module/MainModule_UnitTest/SM_UT_Match3GameTest/Core/Match3Failure")
local Match3ModulePath = "Module/MainModule_UnitTest/SM_UT_Match3GameTest/"
local Match3ConfigLoader = require(Match3ModulePath .. "Presentation/Match3ConfigLoader")
local Match3TestConfigLoader = require(Match3ModulePath .. "Tests/Match3TestConfigLoader")
local Match3Util = require(Match3ModulePath .. "Core/Match3Util")
local Match3PlannerConfigContract = require(Match3ModulePath .. "Contracts/Match3PlannerConfigContract")
local Match3PlannerConfigTests = {}

local function ExpectError(Callback, Fragment)
  local bSuccess, Reason = Match3Failure.Try(Callback)
  if bSuccess or not tostring(Reason):find(Fragment, 1, true) then
    return Match3Failure.Reject(tostring(Reason) .. "\239\188\155\233\162\132\230\156\159 " .. Fragment)
  end
end

local function Rows()
  local Tables = {}
  for _, Definition in ipairs(Match3PlannerConfigContract.Tables) do
    Tables[Definition.Sheet] = Match3TestConfigLoader.ReadPlannerTable(Definition.Sheet)
  end
  return Tables
end

local function Load(Tables, Extra)
  local Options = Match3Util.Copy(Extra or {})
  
  function Options.ReadPlannerTable(Sheet)
    return Tables[Sheet]
  end
  
  return Match3ConfigLoader.Load(Options)
end

local function Find(TableRows, Field, Value)
  for _, Row in ipairs(TableRows) do
    if Row[Field] == Value and Row.ScopeKind == "Default" then
      return Row
    end
  end
  return Match3Failure.Reject("\230\181\139\232\175\149\231\188\186\229\176\145\231\156\159\229\174\158\232\174\176\229\189\149 " .. Field .. "=" .. Value)
end

function Match3PlannerConfigTests.Run()
  ExpectError(function()
    Match3ConfigLoader.Load()
  end, "ReadPlannerTable")
  local Tables = Rows()
  Tables.C_Match3Effect = nil
  ExpectError(function()
    Load(Tables)
  end, "C_Match3Effect")
  Tables = Rows()
  Tables.C_Match3GameConfig[1].Typo = 1
  ExpectError(function()
    Load(Tables)
  end, "Typo")
  Tables = Rows()
  Tables.C_Match3GameConfig[1].Key = "Input.AnyExpression()"
  ExpectError(function()
    Load(Tables)
  end, "\230\156\170\230\179\168\229\134\140\228\184\154\229\138\161\233\148\174")
  Tables = Rows()
  Tables.C_Match3Effect[#Tables.C_Match3Effect + 1] = Match3Util.Copy(Tables.C_Match3Effect[1])
  ExpectError(function()
    Load(Tables)
  end, "\233\135\141\229\164\141\232\174\176\229\189\149ID")
  Tables.C_Match3Effect[#Tables.C_Match3Effect].ID = 4294900000
  ExpectError(function()
    Load(Tables)
  end, "\228\184\154\229\138\161\233\148\174\233\135\141\229\164\141")
  Tables = Rows()
  local Follow = Find(Tables.C_Match3GameConfig, "Key", "Input.DragFollowRatio")
  Follow.NumberValue = 0
  local Preview = Find(Tables.C_Match3GameConfig, "Key", "Input.bEnableDragPreview")
  Preview.BooleanValue = false
  local First = Load(Tables)
  if 0 ~= First.Input.DragFollowRatio or not not First.Input.bEnableDragPreview then
    return Match3Failure.Reject("Tests/Match3PlannerConfigTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Follow.NumberValue = 0.9
  local Second = Load(Tables)
  if 0 ~= First.Input.DragFollowRatio or Second.Input.DragFollowRatio ~= 0.9 then
    return Match3Failure.Reject("\230\151\167\228\188\154\232\175\157\229\191\171\231\133\167\228\184\141\229\143\152")
  end
  Follow.NumberValue = 100
  ExpectError(function()
    Load(Tables)
  end, "Input.DragFollowRatio")
  Tables = Rows()
  local State = Find(Tables.C_Match3VisualState, "StateId", "Hovered")
  State.ScaleX = nil
  ExpectError(function()
    Load(Tables)
  end, "\229\136\134\233\135\143\229\191\133\233\161\187\229\144\140\230\151\182\229\161\171\229\134\153")
  Tables = Rows()
  local Blue = Find(Tables.C_Match3GemStyle, "StyleId", "Gem.Blue")
  Blue.TintR, Blue.TintG, Blue.TintB, Blue.TintA = 1, 1, 1, 0.5
  local Styled = Load(Tables)
  if 0.5 ~= Styled.GemsByColor[1].Tint[4] or 4 ~= #Styled.GemsByColor[1].Tint then
    return Match3Failure.Reject("Tests/Match3PlannerConfigTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  Blue.ResourceId = "NotRegistered"
  ExpectError(function()
    Load(Tables)
  end, "NotRegistered")
  Tables = Rows()
  local Effect = Find(Tables.C_Match3Effect, "EffectId", "ColumnClear")
  Effect.bEnabled = false
  if Load(Tables).Effects.ColumnClear.bEnabled then
    return Match3Failure.Reject("\232\163\133\233\165\176\229\133\179\233\151\173\228\184\141\229\189\177\229\147\141\231\142\169\230\179\149")
  end
  Tables = Rows()
  for _, Row in ipairs(Tables.C_Match3GameConfig) do
    if Row.Key == "Input.DragFollowRatio" then
      local Override = Match3Util.Copy(Row)
      Override.ID, Override.ScopeKind, Override.ScopeId = 4294900001, "Platform", "Mobile"
      Override.NumberValue = nil
      Tables.C_Match3GameConfig[#Tables.C_Match3GameConfig + 1] = Override
      break
    end
  end
  if Load(Tables, {PlatformId = "Mobile"}).Input.DragFollowRatio ~= 0.65 then
    return Match3Failure.Reject("\231\169\186\231\153\189\228\184\141\232\166\134\231\155\150")
  end
  Tables = Rows()
  for _, Row in ipairs(Tables.C_Match3GameConfig) do
    Row.ScopeId = Row.ScopeId == "" and "None" or Row.ScopeId
    if type(Row.BooleanValue) == "boolean" then
      Row.BooleanValue = tostring(Row.BooleanValue)
    end
  end
  if not Load(Tables).Input.bEnableDragPreview then
    return Match3Failure.Reject("\230\151\162\230\156\137\229\175\188\232\161\168\229\153\168\231\169\186\230\150\135\230\156\172/\229\184\131\229\176\148\229\173\152\229\130\168\229\133\188\229\174\185")
  end
  if Load(Tables).HUD.ScoreTextPrefix ~= "\229\136\134\230\149\176 " then
    return Match3Failure.Reject("\230\152\190\229\188\143\229\176\190\231\169\186\230\160\188\228\184\141\232\131\189\232\162\171\229\175\188\232\161\168\229\153\168\232\163\129\229\137\170")
  end
  local AudioRows = Rows()
  local Swap = Find(AudioRows.C_Match3Audio, "Process", "swap")
  Swap.bEnabled = true
  ExpectError(function()
    Load(AudioRows)
  end, "AudioID")
  if Match3TestConfigLoader.Load().Audio.bEnabled then
    return Match3Failure.Reject("\230\156\170\229\161\171\229\134\153\231\156\159\229\174\158AudioID\228\184\141\229\190\151\229\144\175\231\148\168")
  end
  AudioRows = Rows()
  Swap = Find(AudioRows.C_Match3Audio, "Process", "swap")
  Swap.bEnabled, Swap.AudioID = true, 1001
  local AudioOverride = Match3Util.Copy(Swap)
  AudioOverride.ID, AudioOverride.ScopeKind, AudioOverride.ScopeId = 4294900002, "Platform", "Mobile"
  AudioOverride.bEnabled, AudioOverride.AudioID = false, nil
  AudioRows.C_Match3Audio[#AudioRows.C_Match3Audio + 1] = AudioOverride
  if 1001 ~= Load(AudioRows, {PlatformId = "PC"}).Audio.Bindings.swap.AudioID then
    return Match3Failure.Reject("Tests/Match3PlannerConfigTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if nil ~= Load(AudioRows, {PlatformId = "Mobile"}).Audio.Bindings.swap then
    return Match3Failure.Reject("\230\152\190\229\188\143\229\133\179\233\151\173\228\184\141\232\131\189\232\162\171\229\173\151\229\133\184\231\187\167\230\137\191\229\164\141\230\180\187")
  end
  Tables = Rows()
  Blue = Find(Tables.C_Match3GemStyle, "StyleId", "Gem.Blue")
  Blue.Label, Blue.ClearTextFields = nil, {"Label"}
  if "" ~= Load(Tables).GemsByColor[1].Label then
    return Match3Failure.Reject("\231\169\186\230\160\135\231\173\190\228\184\142\231\169\186\231\153\189\231\187\167\230\137\191\229\191\133\233\161\187\229\140\186\229\136\134")
  end
  Blue.Label = "\229\134\178\231\170\129"
  ExpectError(function()
    Load(Tables)
  end, "ClearTextFields")
  Tables = Rows()
  local SnowLayer
  for _, Row in ipairs(Tables.C_Match3StyleLayer) do
    if Row.StyleId == "Obstacle.Snow" and Row.LayerIndex == "1" and Row.ScopeKind == "Default" then
      SnowLayer = Row
      break
    end
  end
  if not SnowLayer then
    return Match3Failure.Reject("\233\155\170\229\157\151\231\172\172\228\184\128\229\177\130\231\156\159\229\174\158\232\161\168\232\174\176\229\189\149\229\173\152\229\156\168")
  end
  local LayerOverride = Match3Util.Copy(SnowLayer)
  LayerOverride.ID, LayerOverride.ScopeKind, LayerOverride.ScopeId = 4294900003, "Platform", "PC"
  LayerOverride.Opacity = 0
  Tables.C_Match3StyleLayer[#Tables.C_Match3StyleLayer + 1] = LayerOverride
  local Layered = Load(Tables)
  if 0 ~= Layered.ObstacleStyles["Obstacle.Snow"].Layers[1].Opacity then
    return Match3Failure.Reject("Tests/Match3PlannerConfigTests.lua \230\160\161\233\170\140\229\164\177\232\180\165")
  end
  if 5 ~= #Layered.ObstacleStyles["Obstacle.Snow"].Layers then
    return Match3Failure.Reject("\229\141\149\229\177\130\232\161\168\232\166\134\231\155\150\228\187\141\230\143\144\228\186\164\229\174\140\230\149\180\232\191\158\231\187\173\230\149\176\231\187\132")
  end
end

return Match3Failure.Expose(Match3PlannerConfigTests)
