local s_CSM_CEF_CoreEquipmentFilterSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CEF_CoreEquipmentFilterSystem:OnConstruct(waitingList)
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.MainEquipmentFilterUI,
    AudioID = 0,
    WidgetName = "UMG_CharacterEquipmentFilter_Popup_CoreEquip"
  })
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnActive()
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnClear(waitingList)
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnUnInitialize()
  self.PlayerDetailDataModule = nil
end

function s_CSM_CEF_CoreEquipmentFilterSystem:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnSystemFunctionActive(Params)
  self.EquipmentFilterContext = Params.ActiveParams.MainEquipmentFilterUI.EquipmentFilterContext or self.ParentSubModule:CreateEquipmentFilterData()
  self.EquipmentDataList = Params.ActiveParams.MainEquipmentFilterUI.EquipmentDataList or {}
  self.LuaFunctionName = Params.ActiveParams.MainEquipmentFilterUI.LuaFunctionName
  self.LuaObject = Params.ActiveParams.MainEquipmentFilterUI.LuaObject
  local LuaController = self.ViewModel:GetWidgetLuaObject("UMG_CharacterEquipmentFilter_Popup_CoreEquip")
  LuaController:OnLoadData(self.EquipmentFilterContext)
  self.ViewModel:OpenWidget("UMG_CharacterEquipmentFilter_Popup_CoreEquip")
end

function s_CSM_CEF_CoreEquipmentFilterSystem:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_CharacterEquipmentFilter_Popup_CoreEquip")
end

function s_CSM_CEF_CoreEquipmentFilterSystem:BroadcastEquipDataChange(EquipmentFilterContext, IsSave)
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
    _SP.Logger.LogWarn("s_CSM_CEF_CoreEquipmentFilterSystem:BroadcastEquipDataChange: callback is nil")
  end
end

function s_CSM_CEF_CoreEquipmentFilterSystem:TrackBagFilter(Params)
  if self.LuaObject and type(self.LuaObject.TrackDataReport_Bag_BagFilter) == "function" then
    self.LuaObject:TrackDataReport_Bag_BagFilter(Params)
  end
end

function s_CSM_CEF_CoreEquipmentFilterSystem:GetCoreEnchantList()
  local P_MainEquipmentEnchantTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MainEquipmentEnchantTable)
  if nil == P_MainEquipmentEnchantTable then
    _SP.Logger.LogCfgError("P_MainEquipmentEnchantTable", nil, nil, "s_CSM_PDD_EquipmentData:_BuildEnchantAffixCache: P_MainEquipmentEnchantTable not found !")
    return
  end
  local enchant_list = {}
  local enchant_Map = {}
  local ignore_character_id = self.PlayerDetailDataModule and self.PlayerDetailDataModule:GetCurrentFamilyCharacterID() or nil
  if nil ~= ignore_character_id then
    enchant_Map[ignore_character_id] = 1
  end
  for _, row in pairs(P_MainEquipmentEnchantTable) do
    local SuitableCharacterID = row.SuitableCharacterID or 0
    if nil == enchant_Map[SuitableCharacterID] then
      enchant_list[#enchant_list + 1] = SuitableCharacterID
      enchant_Map[SuitableCharacterID] = 1
    end
  end
  table.sort(enchant_list)
  return enchant_list
end

return s_CSM_CEF_CoreEquipmentFilterSystem
