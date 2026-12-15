local s_CSM_GM_InstanceSystemDebugPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_GM_InstanceSystemDebugPanel.SystemNameToIndexMap = {
  All = 0,
  ScenarioEditMode = 1,
  SplineEditMode = 2,
  BattleAreaEditMode = 3,
  WorldRegionEditMode = 4,
  SpecialMoveEditMode = 5,
  CollectionObjectEditMode = 6,
  MonsterAIEditMode = 7,
  PuzzleEditMode = 8,
  SPLEAudioEditMode = 9,
  TaskSystemEditMode = 10,
  SystemFunctionControllerEditMode = 11,
  DestructableObjectEditMode = 12,
  WorldSubRegionEditMode = 13,
  HouseRegionEditMode = 14,
  VisibilityEditMode = 16,
  DuctEditMode = 17,
  POITaskRegion = 18,
  MonsterAITemplateEditMode = 19,
  PuzzleInstanceEditMode = 22,
  TramEditMode = 23,
  CableCarEditMode = 24,
  SplineTemplateEditMode = 25,
  ClaimEditMode = 26,
  PassiveObjectEditMode = 27,
  NPCCrowdEditMode = 28,
  NPCCrowdTemplateEditMode = 29,
  ScenarioTemplateEditMode = 30,
  POIFlagEditMode = 31,
  TrafficEditMode = 33,
  ElevatorEditMode = 34,
  IntersectionScheduleEditMode = 35
}

function s_CSM_GM_InstanceSystemDebugPanel:OnConstruct()
end

function s_CSM_GM_InstanceSystemDebugPanel:OnInitialize()
  self:UpdateChangeLoadingRangeRate()
  self:UpdateLoadDataPlatform()
  self:UpdateExternalFilter()
  local SystemNameTable = {}
  local SystemIndexToNameTable = {}
  for k, v in pairs(self.SystemNameToIndexMap) do
    table.insert(SystemNameTable, k)
    SystemIndexToNameTable[v] = k
  end
  table.sort(SystemNameTable)
  self.CurrentSystemBlackList = {}
  local ComboboxData2 = {type = "combobox", elements = SystemNameTable}
  local SpawnTable1 = {
    "InstanceSystem",
    "SetSystemToBlackList",
    self,
    self.OnComboBoxSelectedChanged,
    {ComboboxData2}
  }
  local SpawnTable2 = {
    "InstanceSystem",
    "ClearSystemToBlackList",
    self,
    self.OnClearSystemToBlackList,
    {ComboboxData2}
  }
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil ~= InstanceSystem then
    local SystemNameIndexList = InstanceSystem:GetCurrentBlackList():ToTable()
    if nil ~= SystemNameIndexList then
      for _, index in pairs(SystemNameIndexList) do
        if nil ~= SystemIndexToNameTable[index] then
          self.CurrentSystemBlackList[index] = SystemIndexToNameTable[index]
        end
      end
    end
  end
  self:UpdateSystemBlackListText()
end

function s_CSM_GM_InstanceSystemDebugPanel:OnUnInitialize()
end

function s_CSM_GM_InstanceSystemDebugPanel:OnClear()
  self.CurrentSystemBlackList = {}
end

function s_CSM_GM_InstanceSystemDebugPanel:UpdateChangeLoadingRangeRate()
  local InstanceSystem = self:GetOtherSubModule("InstanceSystemModule")
  if nil == InstanceSystem then
    return
  end
  local GMInfo = InstanceSystem:GetGMInfo()
  local InputLoadingRangeRateInfo = {
    type = "input",
    hinttext = "",
    width = 500
  }
  local LoadingRangeRateBtnInfo = {
    "InstanceSystem",
    "ChangeLoadingRangeRate",
    self,
    self.OnChangeLoadingRangeRate,
    {InputLoadingRangeRateInfo}
  }
end

function s_CSM_GM_InstanceSystemDebugPanel:UpdateLoadDataPlatform()
  local PlatformTypes = {}
  table.insert(PlatformTypes, "NoneForce")
  table.insert(PlatformTypes, "ForceMobile")
  table.insert(PlatformTypes, "ForcePC")
  self.CurrentSystemBlackList = {}
  local ComboboxData = {type = "combobox", elements = PlatformTypes}
  local SpawnTable1 = {
    "InstanceSystem",
    "SetLoadDataPlatform",
    self,
    self.OnSetLoadDataPlatform,
    {ComboboxData}
  }
end

function s_CSM_GM_InstanceSystemDebugPanel:UpdateExternalFilter()
  self.ExternalFilterTypeMap = {
    Newspaper = UE.ESPLEExternalFilterType.Newspaper
  }
  local FilterTypeNames = {}
  for TypeName, _ in pairs(self.ExternalFilterTypeMap) do
    table.insert(FilterTypeNames, TypeName)
  end
  table.sort(FilterTypeNames)
  local FilterTypeCombobox = {type = "combobox", elements = FilterTypeNames}
  local IDsInputData = {
    type = "input",
    hinttext = "ID1,ID2,ID3\239\188\136\231\149\153\231\169\186\232\161\168\231\164\186\230\184\133\231\169\186\232\175\165\231\177\187\229\158\139\239\188\137",
    width = 500
  }
  local SpawnTable = {
    "InstanceSystem",
    "SetExternalFilter",
    self,
    self.OnSetExternalFilter,
    {FilterTypeCombobox, IDsInputData}
  }
end

function s_CSM_GM_InstanceSystemDebugPanel:OnSetExternalFilter(TypeName, IDsStr)
  local FilterType = self.ExternalFilterTypeMap and self.ExternalFilterTypeMap[TypeName]
  if nil == FilterType then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel unknown ExternalFilterType:%s", tostring(TypeName)))
    return
  end
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel USPLEInstanceManager is nil"))
    return
  end
  local IDs = {}
  local InvalidTokens = {}
  if nil ~= IDsStr then
    for Token in string.gmatch(IDsStr, "[^,]+") do
      local ID = tonumber(Token)
      if nil ~= ID then
        table.insert(IDs, ID)
      else
        table.insert(InvalidTokens, Token)
      end
    end
  end
  local bResult = InstanceSystem:UpdateExternalFilterInfo(FilterType, IDs)
  _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel SetExternalFilter Type:%s IDs:[%s] Result:%s", tostring(TypeName), table.concat(IDs, ","), tostring(bResult)))
  if #InvalidTokens > 0 then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel ignored invalid IDs:[%s]", table.concat(InvalidTokens, ",")))
  end
end

function s_CSM_GM_InstanceSystemDebugPanel:OnSetLoadDataPlatform(element1)
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel USPLEInstanceManager is nil"))
    return
  end
  if "NoneForce" == element1 then
    InstanceSystem:DebugSetForceLoadPlatformData(false, false)
  elseif "ForceMobile" == element1 then
    InstanceSystem:DebugSetForceLoadPlatformData(true, true)
  elseif "ForcePC" == element1 then
    InstanceSystem:DebugSetForceLoadPlatformData(true, false)
  end
end

function s_CSM_GM_InstanceSystemDebugPanel:OnChangeLoadingRangeRate(element1)
  local NumLoadingRangeRate = tonumber(element1) or 0
  local InstanceSystem = self:GetOtherSubModule("InstanceSystemModule")
  if nil == InstanceSystem then
    return
  end
  InstanceSystem:SetLoadingRangeRate(NumLoadingRangeRate)
  self:UpdateChangeLoadingRangeRate()
end

function s_CSM_GM_InstanceSystemDebugPanel:OnComboBoxSelectedChanged(element)
  local Value = self.SystemNameToIndexMap[element]
  if nil == Value or -1 == Value then
    return
  end
  if nil ~= self.CurrentSystemBlackList[Value] then
    return
  end
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel USPLEInstanceManager is nil"))
    return
  end
  if 0 == Value then
    for k, v in pairs(self.SystemNameToIndexMap) do
      if 0 ~= v and nil == self.CurrentSystemBlackList[v] then
        self.CurrentSystemBlackList[v] = k
      end
    end
  else
    self.CurrentSystemBlackList[Value] = element
  end
  InstanceSystem:SetSystemToBlackList(Value, false)
  self:UpdateSystemBlackListText()
end

function s_CSM_GM_InstanceSystemDebugPanel:OnClearSystemToBlackList(element)
  local Value = self.SystemNameToIndexMap[element]
  if nil == Value or -1 == Value then
    return
  end
  if 0 ~= Value and nil == self.CurrentSystemBlackList[Value] then
    return
  end
  local InstanceSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPLEInstanceManager.StaticClass())
  if nil == InstanceSystem then
    _SP.Logger.Log(string.format("s_CSM_GM_InstanceSystemDebugPanel USPLEInstanceManager is nil"))
    return
  end
  if 0 == Value then
    for k, v in pairs(self.SystemNameToIndexMap) do
      if 0 ~= v and nil ~= self.CurrentSystemBlackList[v] then
        self.CurrentSystemBlackList[v] = nil
      end
    end
  else
    self.CurrentSystemBlackList[Value] = nil
  end
  InstanceSystem:SetSystemToBlackList(Value, true)
  self:UpdateSystemBlackListText()
end

function s_CSM_GM_InstanceSystemDebugPanel:UpdateSystemBlackListText()
  local Values = {}
  for _, v in pairs(self.CurrentSystemBlackList) do
    table.insert(Values, v)
  end
  table.sort(Values)
  local BlackSystemListStr = table.concat(Values, "\n")
end

return s_CSM_GM_InstanceSystemDebugPanel
