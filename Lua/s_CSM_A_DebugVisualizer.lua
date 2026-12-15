local s_CSM_A_DebugVisualizer = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MODULE_NAME = "AffixSystem"

function s_CSM_A_DebugVisualizer:OnConstruct(waitingList)
end

function s_CSM_A_DebugVisualizer:OnInitialize(waitingList)
  self.CppAffixSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAffixSystem.StaticClass())
  if self.CppAffixSystem == nil then
    _SP.Logger.LogWarn("s_CSM_A_DebugVisualizer:OnInitialize: CppAffixSystem is nil.")
    return
  end
  self.CppAffixDebugSystem = self.CppAffixSystem:GetDebugSystem()
end

function s_CSM_A_DebugVisualizer:InitializeDebugPanel()
  self.SelectedActorName = nil
  self.SelectedAffixID = nil
  self.TraceBoundActorName = nil
  self.TraceBoundAffixID = nil
  self.CachedActorAffixInfos = nil
  self.LastActorComboBoxNames = nil
  self.LastAffixComboBoxOptions = nil
  self.LastSelectedActorDetails = nil
  local ComboboxData = {
    type = "combobox",
    elements = {
      "0.5s",
      "1s",
      "2s",
      "5s",
      "Manual"
    },
    object = self,
    callback = self.OnRefreshIntervalChanged,
    value = "1s"
  }
  local RefreshIntervalTable = {
    MODULE_NAME,
    "RefreshInterval",
    self,
    self.RefreshStatus,
    {ComboboxData}
  }
  self.RefreshInterval = 1.0
  self.TimeSinceLastRefresh = self.RefreshInterval
  self.AutoRefresh = true
  local PoolStatusGraph = {
    xrange = {0, 100},
    yrange = {0, 200},
    data = {
      {0, 0}
    },
    width = 400
  }
  self.GraphX = 0
end

function s_CSM_A_DebugVisualizer:UpdateActorComboBox(ActorAffixInfos)
  local actorNames = {"None"}
  if nil ~= ActorAffixInfos then
    local InfoNum = ActorAffixInfos:Num()
    for i = 1, InfoNum do
      local ActorInfo = ActorAffixInfos:Get(i)
      table.insert(actorNames, ActorInfo.ActorName)
    end
  end
  local lastNames = self.LastActorComboBoxNames
  local changed = false
  if nil == lastNames or #lastNames ~= #actorNames then
    changed = true
  else
    for i = 1, #actorNames do
      if lastNames[i] ~= actorNames[i] then
        changed = true
        break
      end
    end
  end
  if not changed then
    return
  end
  self.LastActorComboBoxNames = actorNames
  local currentValue = self.SelectedActorName or "None"
  local foundCurrent = false
  for _, name in ipairs(actorNames) do
    if name == currentValue then
      foundCurrent = true
      break
    end
  end
  if not foundCurrent then
    currentValue = "None"
    self.SelectedActorName = nil
  end
end

function s_CSM_A_DebugVisualizer:OnActorSelected(element, index)
  if "None" == element then
    self.SelectedActorName = nil
    self.SelectedAffixID = nil
    self.LastSelectedActorDetails = nil
    self:UpdateAffixComboBox(nil)
    self:UpdateTraceTarget()
    return
  end
  self.SelectedActorName = element
  self.LastSelectedActorDetails = nil
  self:UpdateSelectedActorDetails()
  self:UpdateButtonsForSelectedActor()
  self:UpdateTraceTarget()
end

function s_CSM_A_DebugVisualizer:BuildAffixOptions(Affixes)
  local options = {"None"}
  if nil == Affixes then
    return options
  end
  local affixIDs = {}
  local seen = {}
  local affixCount = Affixes:Num()
  for i = 1, affixCount do
    local affixInstance = Affixes:Get(i)
    local affixID = tonumber(affixInstance.AffixID)
    if nil ~= affixID and true ~= seen[affixID] then
      seen[affixID] = true
      table.insert(affixIDs, affixID)
    end
  end
  table.sort(affixIDs)
  for _, affixID in ipairs(affixIDs) do
    table.insert(options, tostring(affixID))
  end
  return options
end

function s_CSM_A_DebugVisualizer:UpdateAffixComboBox(Affixes)
  local options = self:BuildAffixOptions(Affixes)
  self.LastAffixComboBoxOptions = options
  local currentValue = self.SelectedAffixID and tostring(self.SelectedAffixID) or "None"
  local found = false
  for _, option in ipairs(options) do
    if option == currentValue then
      found = true
      break
    end
  end
  if not found then
    currentValue = "None"
    self.SelectedAffixID = nil
  end
end

function s_CSM_A_DebugVisualizer:OnAffixSelected(element, index)
  if "None" == element then
    self.SelectedAffixID = nil
    self:UpdateTraceTarget()
    return
  end
  self.SelectedAffixID = tonumber(element)
  self:UpdateTraceTarget()
end

function s_CSM_A_DebugVisualizer:UpdateTraceTarget()
  if self.CppAffixDebugSystem == nil then
    return
  end
  if nil ~= self.SelectedActorName and nil ~= self.SelectedAffixID then
    if self.TraceBoundActorName == self.SelectedActorName and self.TraceBoundAffixID == self.SelectedAffixID then
      return
    end
    self.CppAffixDebugSystem:SetTraceTargetByNameAndAffixID(self.SelectedActorName, self.SelectedAffixID)
    self.TraceBoundActorName = self.SelectedActorName
    self.TraceBoundAffixID = self.SelectedAffixID
  else
    if nil == self.TraceBoundActorName and nil == self.TraceBoundAffixID then
      return
    end
    self.CppAffixDebugSystem:ClearAffixTrace()
    self.TraceBoundActorName = nil
    self.TraceBoundAffixID = nil
  end
end

function s_CSM_A_DebugVisualizer:UpdateSelectedActorDetails()
  if self.SelectedActorName == nil or nil == self.CachedActorAffixInfos then
    return
  end
  local InfoNum = self.CachedActorAffixInfos:Num()
  for i = 1, InfoNum do
    local ActorInfo = self.CachedActorAffixInfos:Get(i)
    if ActorInfo.ActorName == self.SelectedActorName then
      local affixCount = ActorInfo.Affixes:Num()
      local affixDetails = self:FormatSelectedActorAffixes(ActorInfo.Affixes)
      local lastDetails = self.LastSelectedActorDetails
      if nil ~= lastDetails and lastDetails.ActorName == ActorInfo.ActorName and lastDetails.AffixCount == affixCount and lastDetails.AffixDetails == affixDetails then
        return
      end
      self.LastSelectedActorDetails = {
        ActorName = ActorInfo.ActorName,
        AffixCount = affixCount,
        AffixDetails = affixDetails
      }
      self:UpdateAffixComboBox(ActorInfo.Affixes)
      return
    end
  end
  local lastDetails = self.LastSelectedActorDetails
  if nil ~= lastDetails and lastDetails.ActorName == "Not Found" then
    return
  end
  self.LastSelectedActorDetails = {
    ActorName = "Not Found",
    AffixCount = 0,
    AffixDetails = "N/A"
  }
  self.SelectedAffixID = nil
  self:UpdateAffixComboBox(nil)
end

function s_CSM_A_DebugVisualizer:UpdateButtonsForSelectedActor()
end

function s_CSM_A_DebugVisualizer:FormatSelectedActorAffixes(Affixes)
  if nil == Affixes then
    return "N/A"
  end
  local affixCount = Affixes:Num()
  if 0 == affixCount then
    return "No affixes"
  end
  local lines = {}
  for i = 1, affixCount do
    local affixInstance = Affixes:Get(i)
    local atomIDs = {}
    local atomCount = affixInstance.AtomIDs:Num()
    for j = 1, atomCount do
      table.insert(atomIDs, tostring(affixInstance.AtomIDs:Get(j)))
    end
    local atomStr = table.concat(atomIDs, ",")
    table.insert(lines, string.format("%d[%s]", affixInstance.AffixID, atomStr))
  end
  return table.concat(lines, ", ")
end

function s_CSM_A_DebugVisualizer:OnRefreshIntervalChanged(element, index)
  if "0.5s" == element then
    self.RefreshInterval = 0.5
    self.AutoRefresh = true
  elseif "1s" == element then
    self.RefreshInterval = 1.0
    self.AutoRefresh = true
  elseif "2s" == element then
    self.RefreshInterval = 2.0
    self.AutoRefresh = true
  elseif "5s" == element then
    self.RefreshInterval = 5.0
    self.AutoRefresh = true
  elseif "Manual" == element then
    self.AutoRefresh = false
  end
  _SP.Logger.Log(string.format("AffixSystem Debug: Refresh interval changed to %s", element))
end

function s_CSM_A_DebugVisualizer:OnCoreTick(DeltaTime)
  if not self.AutoRefresh then
    return
  end
  self.TimeSinceLastRefresh = self.TimeSinceLastRefresh + DeltaTime
  if self.TimeSinceLastRefresh >= self.RefreshInterval then
    self.TimeSinceLastRefresh = 0.0
    self:RefreshStatus()
  end
end

function s_CSM_A_DebugVisualizer:RefreshStatus()
  if self.CppAffixSystem == nil then
    return
  end
  local Status = UE.FSPAffixSystemStatus()
  self.CppAffixSystem:GetSystemStatus(Status)
  local PoolStatus = Status.PoolStatus
  local UObjectStats = Status.UObjectStats
  if nil ~= UObjectStats then
    local summary = string.format("Template(C:%d O:%d) | Dynamic(C:%d O:%d)", UObjectStats.TemplateContainerCount, UObjectStats.TemplateOperatorCount, UObjectStats.DynamicContainerCount, UObjectStats.DynamicOperatorCount)
  end
  if nil ~= UObjectStats then
  end
  local FreeAtomByIDStr = self:FormatFreeAtomByID(PoolStatus.FreeAtomCountByID)
  self.CachedActorAffixInfos = Status.ActorAffixInfos
  self:UpdateActorComboBox(Status.ActorAffixInfos)
  if self.SelectedActorName then
    self:UpdateSelectedActorDetails()
  end
  self.GraphX = self.GraphX + 1
  if self.GraphX > 100 then
    self.GraphX = 0
  end
  local TotalActiveCount = PoolStatus.ActiveAffixCount + PoolStatus.ActiveAtomCount
end

function s_CSM_A_DebugVisualizer:FormatFreeAtomByID(FreeAtomCountByID)
  if nil == FreeAtomCountByID then
    return "{}"
  end
  local parts = {}
  local Keys = FreeAtomCountByID:Keys()
  local KeyNum = Keys:Num()
  if 0 == KeyNum then
    return "{}"
  end
  for i = 1, KeyNum do
    local key = Keys:Get(i)
    local value = FreeAtomCountByID:Find(key)
    if value and value > 0 then
      table.insert(parts, string.format("[%d]=%d", key, value))
    end
  end
  if 0 == #parts then
    return "{}"
  end
  return "{" .. table.concat(parts, ", ") .. "}"
end

function s_CSM_A_DebugVisualizer:OnInitializeNetworkData(waitingList)
end

function s_CSM_A_DebugVisualizer:OnActive()
  self:InitializeDebugPanel()
end

function s_CSM_A_DebugVisualizer:OnClear(waitingList)
end

function s_CSM_A_DebugVisualizer:OnUnInitialize()
  if self.CppAffixDebugSystem ~= nil then
    self.CppAffixDebugSystem:ClearAffixTrace()
  end
  self.CppAffixDebugSystem = nil
  self.TraceBoundActorName = nil
  self.TraceBoundAffixID = nil
end

return s_CSM_A_DebugVisualizer
