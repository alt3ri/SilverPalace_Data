local M = {}
local Shared = require("Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayShared")
local GetCatalog = Shared.GetCatalog
local GetScenarioSys = Shared.GetScenarioSys
local POS_SOURCE_LABEL = {
  map_default = "\229\135\186\231\148\159\231\130\185",
  sequence_camera = "\229\186\143\229\136\151\230\156\186\228\189\141",
  sequence_track = "\229\186\143\229\136\151\232\189\168\233\129\147",
  first_shot = "\228\184\128\233\149\156\229\135\186",
  npc = "NPC",
  instance = "\229\174\158\228\190\139",
  task = "\228\187\187\229\138\161",
  task_range = "\228\187\187\229\138\161\232\140\131\229\155\180",
  task_post = "\228\187\187\229\138\161\230\146\173\229\174\140",
  manual = "\230\137\139\229\183\165"
}
local MAP_SOURCE_LABEL = {
  task = "\228\187\187\229\138\161",
  npc = "NPC",
  sequence_camera = "\229\186\143\229\136\151\230\156\186\228\189\141",
  sequence_track = "\229\186\143\229\136\151\232\189\168\233\129\147",
  main_anchor = "\229\156\186\232\174\176\233\148\154\231\130\185",
  sequence_level = "\229\186\143\229\136\151\229\133\179\229\141\161",
  manual = "\230\137\139\229\183\165",
  default_world = "\233\187\152\232\174\164\229\164\167\228\184\150\231\149\140"
}
local POI_VISIBILITY_LABELS = {
  All = "\229\133\168\233\131\168POI",
  NormalConversationNPC = "\229\138\159\232\131\189NPC-\230\153\174\233\128\154\229\175\185\232\175\157NPC",
  NPCMonster = "\229\183\161\233\128\187\230\128\170",
  NPCFlow = "\228\186\186\230\181\129",
  SceneNPC = "\230\176\155\229\155\180NPC",
  Billboard = "\229\156\186\230\153\175\230\143\144\231\164\186\229\155\190\230\160\135",
  Puzzle = "\230\156\186\229\133\179",
  CollectionObject = "\233\135\135\233\155\134\231\137\169",
  Tram = "\230\156\137\232\189\168\231\148\181\232\189\166",
  CableCar = "\231\188\134\232\189\166",
  NPCBubble = "NPC\229\164\180\233\161\182\230\176\148\230\179\161",
  AirWall = "\231\169\186\230\176\148\229\162\153",
  NPCCrowd = "\228\186\186\231\190\164",
  NPCInfo = "NPC\229\164\180\233\161\182\229\173\151&\229\155\190\230\160\135",
  SpecialMoveInteracting = "\231\137\185\230\174\138\231\167\187\229\138\168\228\186\164\228\186\146\231\137\169",
  DungeonNPC = "\229\137\175\230\156\172NPC",
  TrafficFlow = "\232\189\166\230\181\129",
  Elevator = "\231\148\181\230\162\175"
}

function M:FormatPosSourceName(Source)
  return POS_SOURCE_LABEL[Source] or Source and tostring(Source) or "\230\156\170\231\159\165"
end

function M:FormatPosSource(Source)
  local Label = POS_SOURCE_LABEL[Source]
  if Label then
    return " " .. Label
  end
  return ""
end

function M:FormatPosRange(Info)
  local Range = Info and tonumber(Info.Range)
  if Range and Range > 0 then
    return string.format(" \232\140\131\229\155\180=%.0f", Range)
  end
  return ""
end

function M:FormatMapSourceName(Source)
  return MAP_SOURCE_LABEL[Source] or Source and tostring(Source) or "\230\156\170\231\159\165"
end

function M:FormatMapSource(Source)
  local Label = MAP_SOURCE_LABEL[Source]
  if Label then
    return " " .. Label
  end
  return ""
end

function M:GetPOIVisibilityEnum()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  return EnumConfig and EnumConfig.ScenarioPOIVisibility
end

function M:GetPOIPhaseEnum()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  return EnumConfig and EnumConfig.ScenarioPhasePOI
end

function M:GetPOIPhase(PlayType, Kind)
  local PhaseEnum = self:GetPOIPhaseEnum()
  if nil == PhaseEnum then
    return nil
  end
  if "OneShotOut" == Kind then
    if "B" == PlayType then
      return PhaseEnum.BOneShotOut
    elseif "C" == PlayType then
      return PhaseEnum.COneShotOut
    end
    return nil
  end
  if "B" == PlayType then
    return PhaseEnum.BNormal
  elseif "C" == PlayType then
    return PhaseEnum.CNormal
  elseif "E1" == PlayType or "E" == PlayType then
    return PhaseEnum.ENormal
  elseif "G" == PlayType then
    return PhaseEnum.GNormal
  end
  return nil
end

function M:FormatPOIVisibilityLabel(POIType)
  local Enum = self:GetPOIVisibilityEnum()
  if Enum then
    for Name, Value in pairs(Enum) do
      if Value == POIType then
        return POI_VISIBILITY_LABELS[Name] or Name
      end
    end
  end
  return tostring(POIType)
end

function M:CollectVisiblePOINamesFromList(VisiblePOIs)
  local Names = {}
  local Enum = self:GetPOIVisibilityEnum()
  local AllValue = Enum and Enum.All
  if nil == VisiblePOIs then
    return Names, false
  end
  for Key, Value in pairs(VisiblePOIs) do
    local POIType
    if type(Value) == "number" then
      POIType = Value
    elseif true == Value and type(Key) == "number" then
      POIType = Key
    end
    if nil ~= POIType then
      if nil ~= AllValue and POIType == AllValue then
        return {
          POI_VISIBILITY_LABELS.All
        }, true
      end
      Names[#Names + 1] = {
        Value = POIType,
        Text = self:FormatPOIVisibilityLabel(POIType)
      }
    end
  end
  table.sort(Names, function(Left, Right)
    return Left.Value < Right.Value
  end)
  local Texts = {}
  for i = 1, #Names do
    Texts[i] = Names[i].Text
  end
  return Texts, false
end

function M:CollectVisiblePOINamesFromState(StateMap)
  local Names = {}
  if nil == StateMap then
    return Names, false
  end
  local Enum = self:GetPOIVisibilityEnum()
  local AllValue = Enum and Enum.All
  local Total = 0
  local VisibleCount = 0
  for POIType, Visible in pairs(StateMap) do
    if nil == AllValue or POIType ~= AllValue then
      Total = Total + 1
      if Visible then
        VisibleCount = VisibleCount + 1
        Names[#Names + 1] = {
          Value = POIType,
          Text = self:FormatPOIVisibilityLabel(POIType)
        }
      end
    end
  end
  if Total > 0 and Total <= VisibleCount then
    return {
      POI_VISIBILITY_LABELS.All
    }, true
  end
  table.sort(Names, function(Left, Right)
    return Left.Value < Right.Value
  end)
  local Texts = {}
  for i = 1, #Names do
    Texts[i] = Names[i].Text
  end
  return Texts, false
end

function M:GetInstanceConfigRow(Entry)
  local ScenarioId = tonumber(Entry and Entry.Id) or Entry and Entry.Id
  local ScenarioSys = GetScenarioSys(self.DebugPanel) or GetScenarioSys(nil)
  local Player = ScenarioSys and ScenarioSys.Players and ScenarioId and ScenarioSys.Players[ScenarioId]
  if Player and Player.InstanceConfigTable and Player.InstanceConfigTable[1] then
    return Player.InstanceConfigTable[1]
  end
  return GetCatalog().GetGraphConfigById(ScenarioId)
end

function M:CountVisiblePOIList(VisiblePOIs)
  local Count = 0
  local bAll = false
  local Enum = self:GetPOIVisibilityEnum()
  local AllValue = Enum and Enum.All
  if nil == VisiblePOIs then
    return 0, false
  end
  for Key, Value in pairs(VisiblePOIs) do
    local POIType
    if type(Value) == "number" then
      POIType = Value
    elseif true == Value and type(Key) == "number" then
      POIType = Key
    end
    if nil ~= POIType then
      Count = Count + 1
      if nil ~= AllValue and POIType == AllValue then
        bAll = true
      end
    end
  end
  return Count, bAll
end

function M:HasOneShotOutStage(Entry)
  if nil == Entry then
    return false
  end
  if nil ~= Entry.HasOneShotOut then
    return Entry.HasOneShotOut == true
  end
  local Catalog = GetCatalog()
  if Catalog.HasOneShotOutById then
    return true == Catalog.HasOneShotOutById(Entry.Id)
  end
  if Entry.PlayType == "C" then
    local Config = self:GetInstanceConfigRow(Entry)
    local Curve = Config and tonumber(Config.CameraTransitionOutCurveID)
    return nil ~= Curve and 0 ~= Curve
  end
  return false
end

function M:InstanceNormalShowsPOI(Entry)
  local Config = self:GetInstanceConfigRow(Entry)
  local ScenarioId = tonumber(Entry and Entry.Id) or Entry and Entry.Id
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  if ScenarioSys and ScenarioSys.GetInstanceNormalPOIVisibilityConfig then
    local LiveList = ScenarioSys:GetInstanceNormalPOIVisibilityConfig(ScenarioId)
    if self:CountVisiblePOIList(LiveList) >= 1 then
      return true
    end
  end
  return nil ~= Config and Config.bOverrideNormalPOIVisible == true and self:CountVisiblePOIList(Config.NormalVisiblePOIs) >= 1
end

function M:HasConfiguredPOIPhase(PlayType, Kind)
  local Phase = self:GetPOIPhase(PlayType, Kind)
  if nil == Phase then
    return false
  end
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  local DefaultConfig = ScenarioSys and ScenarioSys.DefaultPOIVisibilityConfig
  local PhaseEnum = self:GetPOIPhaseEnum()
  if PhaseEnum and Phase == PhaseEnum.BigWorldNormal then
    return false
  end
  return nil ~= DefaultConfig and nil ~= DefaultConfig[Phase]
end

function M:GetGraphPOIOverride(Entry, Kind)
  local ScenarioId = tonumber(Entry and Entry.Id) or Entry and Entry.Id
  local Graph = self:GetInstanceConfigRow(Entry)
  if "OneShotOut" == Kind then
    if nil == Graph or Graph.bOverrideOneShotOutPOIVisible ~= true then
      return {}, false, Graph
    end
    local ShotList = Graph.OneShotOutVisiblePOIs
    if self:CountVisiblePOIList(ShotList) >= 1 then
      return ShotList, true, Graph
    end
    return {}, false, Graph
  end
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  local LiveList
  if ScenarioSys and ScenarioSys.GetInstanceNormalPOIVisibilityConfig then
    LiveList = ScenarioSys:GetInstanceNormalPOIVisibilityConfig(ScenarioId)
  end
  if self:CountVisiblePOIList(LiveList) >= 1 then
    return LiveList, true, Graph
  end
  if nil == Graph or true ~= Graph.bOverrideNormalPOIVisible then
    return {}, false, Graph
  end
  local NormalList = Graph.NormalVisiblePOIs
  if self:CountVisiblePOIList(NormalList) >= 1 then
    return NormalList, true, Graph
  end
  return {}, false, Graph
end

function M:ResolveVisiblePOINames(Entry, Kind)
  local PlayType = Entry and Entry.PlayType
  local Phase = self:GetPOIPhase(PlayType, Kind)
  if nil == Phase then
    return nil, false, "none"
  end
  local VisiblePOIs, bOverride = self:GetGraphPOIOverride(Entry, Kind)
  if bOverride then
    local Names, bAll = self:CollectVisiblePOINamesFromList(VisiblePOIs)
    return Names, bAll, "override"
  end
  local ScenarioSys = GetScenarioSys(self.DebugPanel)
  local DefaultConfig = ScenarioSys and ScenarioSys.DefaultPOIVisibilityConfig
  local PhaseState = DefaultConfig and DefaultConfig[Phase]
  if PhaseState then
    local Names, bAll = self:CollectVisiblePOINamesFromState(PhaseState)
    return Names, bAll, "global"
  end
  if nil == VisiblePOIs then
    return nil, false, "missing"
  end
  return nil, false, "no_global"
end

local FORCE_HIDE_POI_LABELS = {
  [POI_VISIBILITY_LABELS.NPCMonster] = true,
  [POI_VISIBILITY_LABELS.NPCFlow] = true,
  [POI_VISIBILITY_LABELS.Billboard] = true,
  [POI_VISIBILITY_LABELS.CollectionObject] = true,
  [POI_VISIBILITY_LABELS.Tram] = true,
  [POI_VISIBILITY_LABELS.CableCar] = true,
  [POI_VISIBILITY_LABELS.NPCBubble] = true,
  [POI_VISIBILITY_LABELS.AirWall] = true,
  [POI_VISIBILITY_LABELS.NPCInfo] = true,
  [POI_VISIBILITY_LABELS.DungeonNPC] = true,
  [POI_VISIBILITY_LABELS.TrafficFlow] = true
}

function M:GetForceHidePOILabelList()
  return {
    POI_VISIBILITY_LABELS.NPCMonster,
    POI_VISIBILITY_LABELS.NPCFlow,
    POI_VISIBILITY_LABELS.Billboard,
    POI_VISIBILITY_LABELS.CollectionObject,
    POI_VISIBILITY_LABELS.Tram,
    POI_VISIBILITY_LABELS.CableCar,
    POI_VISIBILITY_LABELS.NPCBubble,
    POI_VISIBILITY_LABELS.AirWall,
    POI_VISIBILITY_LABELS.NPCInfo,
    POI_VISIBILITY_LABELS.DungeonNPC,
    POI_VISIBILITY_LABELS.TrafficFlow
  }
end

function M:FilterClosedPOINames(Names, bAll)
  if bAll then
    return self:GetForceHidePOILabelList(), true
  end
  local Closed = {}
  for i = 1, #(Names or {}) do
    if FORCE_HIDE_POI_LABELS[Names[i]] then
      Closed[#Closed + 1] = Names[i]
    end
  end
  return Closed, #Closed > 0
end

function M:FormatVisiblePOISegment(Kind, Names, bAll, Result)
  local Label = "OneShotOut" == Kind and "\228\184\128\233\149\156\229\135\186" or "\230\153\174\233\128\154\230\146\173\230\148\190"
  if "missing" == Result then
    return Label .. "\230\151\160\230\179\149\232\175\187\229\143\150\233\133\141\231\189\174", false
  end
  if "no_global" == Result then
    return Label .. "\229\188\128\230\146\173\229\144\142\229\188\186\229\136\182\229\133\179\233\151\173\228\186\186\230\181\129\231\173\137\239\188\140\229\133\182\228\189\153\230\140\137\229\137\167\230\131\133", true
  end
  if nil == Names or 0 == #Names then
    return Label .. "\233\133\141\231\189\174\230\156\172\230\151\160POI\230\152\190\231\164\186", false
  end
  local Closed, bHasClosed = self:FilterClosedPOINames(Names, bAll)
  local Origin = "override" == Result and "\230\156\172\229\156\186\233\133\141\231\189\174" or "\229\133\168\229\177\128\233\187\152\232\174\164"
  if not bHasClosed then
    return string.format("%s\229\188\128\230\146\173\229\144\142\230\140\137\229\137\167\230\131\133\230\152\190\231\164\186(%s)", Label, Origin), false
  end
  return string.format("%s\229\188\128\230\146\173\229\144\142\229\188\186\229\136\182\229\133\179\233\151\173 %s(%s)", Label, table.concat(Closed, "\227\128\129"), Origin), true
end

function M:FormatPOIVisibilityLine(Entry)
  if nil == Entry or nil == Entry.Id then
    return ""
  end
  local PlayType = Entry.PlayType
  local bShowNormal = self:HasConfiguredPOIPhase(PlayType, "Normal")
  local bShot = self:HasConfiguredPOIPhase(PlayType, "OneShotOut") and self:HasOneShotOutStage(Entry)
  if not bShowNormal and not bShot then
    return "", false
  end
  local Parts = {}
  local bRisk = false
  
  local function AddKind(Kind)
    local Names, bAll, Result = self:ResolveVisiblePOINames(Entry, Kind)
    local Text, KindRisk = self:FormatVisiblePOISegment(Kind, Names, bAll, Result)
    Parts[#Parts + 1] = Text
    if KindRisk then
      bRisk = true
    end
  end
  
  if bShowNormal then
    AddKind("Normal")
  end
  if bShot then
    AddKind("OneShotOut")
  end
  if 0 == #Parts then
    return "", false
  end
  if bRisk then
    return "\229\188\128\230\146\173\229\144\142\229\188\186\229\136\182\229\133\179\233\151\173\228\186\186\230\181\129/\232\189\166\230\181\129\231\173\137\239\188\140\229\133\182\228\189\153\230\140\137\229\137\167\230\131\133\233\133\141\231\189\174\n" .. table.concat(Parts, "\n"), true
  end
  return "POI:\n" .. table.concat(Parts, "\n"), false
end

function M:CollectPOIRiskDetailLines(Entry)
  local Lines = {}
  if nil == Entry or nil == Entry.Id then
    return Lines
  end
  local PlayType = Entry.PlayType
  
  local function AddRiskLine(Kind)
    local Names, bAll, Result = self:ResolveVisiblePOINames(Entry, Kind)
    local Text, KindRisk = self:FormatVisiblePOISegment(Kind, Names, bAll, Result)
    if KindRisk and nil ~= Text and "" ~= Text then
      Lines[#Lines + 1] = Text
    end
  end
  
  if self:HasConfiguredPOIPhase(PlayType, "Normal") then
    AddRiskLine("Normal")
  end
  if self:HasConfiguredPOIPhase(PlayType, "OneShotOut") and self:HasOneShotOutStage(Entry) then
    AddRiskLine("OneShotOut")
  end
  return Lines
end

function M:FormatPOIRiskToast(Entry)
  local Details = self:CollectPOIRiskDetailLines(Entry)
  if 0 == #Details then
    return nil
  end
  local Lines = {
    "\229\188\128\230\146\173\229\144\142\229\188\186\229\136\182\229\133\179\233\151\173\228\184\139\229\136\151\230\156\172\228\188\154\230\152\190\231\164\186\231\154\132POI\239\188\140\229\133\182\228\189\153\230\140\137\229\137\167\230\131\133\233\133\141\231\189\174"
  }
  for i = 1, math.min(2, #Details) do
    Lines[#Lines + 1] = Details[i]
  end
  return table.concat(Lines, "\n")
end

return M
