local s_CSM_CEF_CharacterEquipmentFilterSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnConstruct(waitingList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.EquipmentFilterUI,
    AudioID = 0,
    WidgetName = "UMG_CharacterEquipmentFilter"
  })
  self.EquipmentFilterConfigMap = self:InitEquipFilterAllConfig()
  self.EquipAttrFilterMap, self.EquipAttrToSlotMap = self:InitEquipAttrFilterMap()
  self.EquipmentDataList = {}
  self.EquipmentFilterContext = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnActive()
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnClear(waitingList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnUnInitialize()
  self.EquipmentFilterConfigMap = nil
  self.EquipAttrFilterMap = nil
  self.EquipAttrToSlotMap = nil
  self.EquipmentDataList = nil
  self.EquipmentFilterContext = nil
  self.LuaFunctionName = nil
  self.LuaObject = nil
  self.CurSlot = nil
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnSystemFunctionActive(Params)
  self.EquipmentFilterContext = Params.ActiveParams.EquipmentFilterUI.EquipmentFilterContext or self.ParentSubModule:CreateEquipmentFilterData()
  self.EquipmentDataList = Params.ActiveParams.EquipmentFilterUI.EquipmentDataList or {}
  self.LuaFunctionName = Params.ActiveParams.EquipmentFilterUI.LuaFunctionName
  self.LuaObject = Params.ActiveParams.EquipmentFilterUI.LuaObject
  self.CurSlot = 1
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter")
  LuaController:OnLoadData(self.EquipmentFilterContext)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OnSystemFunctionDeActive(Params)
  self:BroadcastEquipDataChange(self.EquipmentFilterContext, true)
  self.ViewModel:CloseWidget("UMG_CharacterEquipmentFilter")
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:BroadcastEquipDataChange(EquipmentFilterContext, IsSave)
  local OutEquipDataList = {}
  if not IsSave then
    self.EquipmentFilterContext = EquipmentFilterContext
    OutEquipDataList = self.PlayerDetailDataModule:FilterEquipmentData(EquipmentFilterContext, self.EquipmentDataList, OutEquipDataList)
  end
  local IsDefault = self.ParentSubModule:IsDefaultEquipmentFilterData(EquipmentFilterContext)
  if self.LuaFunctionName and self.LuaObject then
    local func = self.LuaObject and self.LuaObject[self.LuaFunctionName]
    if type(func) == "function" then
      func(self.LuaObject, OutEquipDataList, EquipmentFilterContext, IsSave, IsDefault)
    end
  else
    _SP.Logger.LogWarn("s_CSM_CEF_CharacterEquipmentFilterSystem:BroadcastEquipDataChange: callback is nil")
  end
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OpenSuitSelectWidget(SuitIDList)
  local SuitIDList = SuitIDList or {}
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter_Popup_SetSelection")
  LuaController:OnLoadData(SuitIDList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OpenMainAttrSelectWidget(MainAttrPartMap)
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter_Popup_PriAttr")
  LuaController:OnLoadData(MainAttrPartMap, self.CurSlot)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:OpenSubAttrSelectWidget(SecAttrList, IncludeNum, Exclude)
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter_Popup_SecAttr")
  LuaController:OnLoadData(SecAttrList, IncludeNum, Exclude)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:UpdateEquipmentFilterWidgetBySuit(SelectedSuitIDList)
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter")
  LuaController:UpdateSuitContext(SelectedSuitIDList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:UpdateEquipmentFilterWidgetByMainAttr(AttrNameList)
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter")
  LuaController:UpdateMainAttrContext(AttrNameList)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:UpdateEquipmentFilterWidgetBySubAttr(SecAttrList, IncludeNum, Exclude)
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter")
  LuaController:UpdateSubAttrContext(SecAttrList, IncludeNum, Exclude)
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:InitEquipFilterAllConfig()
  if self.EquipmentFilterConfigMap then
    return self.EquipmentFilterConfigMap
  end
  local EquipmentFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentFilterRuleTable) or {}
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSubFilterRuleTable) or {}
  local EquipmentFilterMap = {}
  for _, FilterValue in pairs(EquipmentFilterTable) do
    if FilterValue.EquipFilterType then
      EquipmentFilterMap[FilterValue.EquipFilterType] = {}
      for _, FilterID in pairs(FilterValue.SubFilterID) do
        if EquipmentSubFilterTable[FilterID] then
          table.insert(EquipmentFilterMap[FilterValue.EquipFilterType], {
            EquipmentSubFilterTable[FilterID].SubFilterValue,
            FilterID
          })
        else
          _SP.Logger.Log("s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipFilterConfig FilterID = " .. FilterID .. " not Config")
        end
      end
    end
  end
  return EquipmentFilterMap
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:InitEquipAttrFilterMap()
  local MainAttrData = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.MainAttribute] or {}
  local EquipmentAttrFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentAttributeFilterTable) or {}
  local EquipAttrFilterMap = {}
  local EquipAttrToSlotMap = {}
  for _, FilterValue in pairs(MainAttrData) do
    for _, AttrFilter in pairs(EquipmentAttrFilterTable) do
      if AttrFilter.Attribute == FilterValue[1] then
        for _, SlotID in pairs(AttrFilter.MainAttributeSlot) do
          EquipAttrFilterMap[SlotID] = EquipAttrFilterMap[SlotID] or {}
          table.insert(EquipAttrFilterMap[SlotID], AttrFilter)
          EquipAttrToSlotMap[AttrFilter.Attribute] = EquipAttrToSlotMap[AttrFilter.Attribute] or {}
          table.insert(EquipAttrToSlotMap[AttrFilter.Attribute], SlotID)
        end
        break
      end
    end
  end
  return EquipAttrFilterMap, EquipAttrToSlotMap
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipSuitFilterList()
  return self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.EquipSuit]
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipRareFilterList()
  local RareData = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.Rare]
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSubFilterRuleTable) or {}
  local RareList = {}
  for _, FilterValue in pairs(RareData) do
    local EquipmentSubFilter = EquipmentSubFilterTable[FilterValue[2]]
    table.insert(RareList, EquipmentSubFilter)
  end
  return RareList
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipMainAttrFilterMap()
  return self.EquipAttrFilterMap
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipAttrToSlotFilterMap()
  return self.EquipAttrToSlotMap
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipSubAttrFilterList()
  local SubAttrData = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.SubAttribute] or {}
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentAttributeFilterTable) or {}
  local SubAttributeList = {}
  for _, FilterValue in pairs(SubAttrData) do
    for _, AttrInfo in pairs(EquipmentSubFilterTable) do
      if AttrInfo.Attribute == FilterValue[1] and AttrInfo.SubAttributeVisible then
        table.insert(SubAttributeList, AttrInfo.Attribute)
        break
      end
    end
  end
  return SubAttributeList
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipSubAttrExcludeTabList()
  local SubAttributeExclude = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.SubAttributeExclude]
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSubFilterRuleTable) or {}
  local SubAttributeExcludeList = {}
  for _, FilterValue in pairs(SubAttributeExclude) do
    local EquipmentSubFilter = EquipmentSubFilterTable[FilterValue[2]]
    table.insert(SubAttributeExcludeList, EquipmentSubFilter)
  end
  return SubAttributeExcludeList
end

function s_CSM_CEF_CharacterEquipmentFilterSystem:GetEquipFilterStateList()
  local EquipmentSubFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_EquipmentSubFilterRuleTable) or {}
  local StateList = {}
  local IsLockFilterData = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.IsLock]
  local IsLockData = self.ParentSubModule.SubModuleConfig.StateContextConfig[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.IsLock]
  local IsLockList = {}
  for _, FilterValue in pairs(IsLockFilterData) do
    local EquipmentSubFilter = EquipmentSubFilterTable[FilterValue[2]]
    table.insert(IsLockList, EquipmentSubFilter)
  end
  table.insert(StateList, {IsLockData, IsLockList})
  local EquipedFilterData = self.EquipmentFilterConfigMap[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.Equiped]
  local EquipedData = self.ParentSubModule.SubModuleConfig.StateContextConfig[_SP.DataManager.DataEnumTypeConfig.EquipFilterType.Equiped]
  local EquipedList = {}
  for _, FilterValue in pairs(EquipedFilterData) do
    local EquipmentSubFilter = EquipmentSubFilterTable[FilterValue[2]]
    table.insert(EquipedList, EquipmentSubFilter)
  end
  table.insert(StateList, {EquipedData, EquipedList})
  return StateList
end

return s_CSM_CEF_CharacterEquipmentFilterSystem
