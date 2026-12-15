local s_CSM_FC_FilterConsumable = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FC_FilterConsumable:OnConstruct(waitingList)
end

function s_CSM_FC_FilterConsumable:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ConsumableFilterUI,
    AudioID = 0,
    WidgetName = "UMG_FilterConsumable_Popup_V2"
  })
  self.filterTable = {}
  self:SetFilterTable()
end

function s_CSM_FC_FilterConsumable:OnInitializeNetworkData(waitingList)
end

function s_CSM_FC_FilterConsumable:OnActive()
end

function s_CSM_FC_FilterConsumable:OnClear(waitingList)
end

function s_CSM_FC_FilterConsumable:OnUnInitialize()
  self.ConsumableList = {}
end

function s_CSM_FC_FilterConsumable:OnSystemFunctionActive(Params)
  local args = Params.ActiveParams.ConsumableFilterUI
  if not args or 0 == _SP.SPUtil.CountTableNum(args) then
    _SP.Logger.LogError("s_CSM_FC_FilterConsumable:OnSystemFunctionActive args is nil")
    return
  end
  self:SetConsumableList()
  self.IsShowNum = args.IsShowNum
  self.LuaObject = args.LuaObject
  self.Function = args.Function
  self.ViewModel:OpenWidget("UMG_FilterConsumable_Popup_V2")
end

function s_CSM_FC_FilterConsumable:OnSystemFunctionDeActive(Params)
  self.ViewModel:CloseWidget("UMG_FilterConsumable_Popup_V2")
end

function s_CSM_FC_FilterConsumable:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_FC_FilterConsumable:GetIsShowNum()
  return self.IsShowNum
end

function s_CSM_FC_FilterConsumable:GetLuaObject()
  return self.LuaObject
end

function s_CSM_FC_FilterConsumable:GetFunction()
  return self.Function
end

function s_CSM_FC_FilterConsumable:SetFilterTable()
  local filterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterRuleTable)
  for _, v in pairs(filterTable) do
    if v.FilterID == _SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial then
      self.filterTable[#self.filterTable + 1] = v
    end
  end
end

function s_CSM_FC_FilterConsumable:GetFilterTable()
  return self.filterTable
end

function s_CSM_FC_FilterConsumable:SetConsumableList()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_FC_FilterConsumable:Test PlayerDetailDataModule is nil")
    return
  end
  self.BagDataSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogError("s_CSM_FC_FilterConsumable:Test BagDataSystem is nil")
    return
  end
  self.ConsumableList = self.BagDataSystem:GetAllItemListByFilterType(_SP.DataManager.DataEnumTypeConfig.FilterType.ConsumMaterial)
end

function s_CSM_FC_FilterConsumable:GetRecoverItemNum(RecoverType)
  local num = 0
  if not self.ConsumableList then
    _SP.Logger.LogError("s_CSM_FC_FilterConsumable:GetConsumableList ConsumableList is nil")
    return num
  end
  if 0 == _SP.SPUtil.CountTableNum(self.ConsumableList) then
    _SP.Logger.Log("s_CSM_FC_FilterConsumable:GetConsumableList ConsumableList is empty")
    return num
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogError("s_CSM_FC_FilterConsumable:GetConsumableList ItemTableReader is nil")
    return num
  end
  for _, v in pairs(self.ConsumableList) do
    local type = ItemTableReader:GetItemEffectType(v.item_id)
    if type == RecoverType then
      local ItemNum = self.BagDataSystem:GetItemNumByID(v.item_id)
      num = num + ItemNum
    end
  end
  return num
end

return s_CSM_FC_FilterConsumable
