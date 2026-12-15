local s_CSM_RD_RedDotOtherSubModuleLogicManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnConstruct()
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnInitialize()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self:InitBagDataSystemRedDotLogic()
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnUnInitialize()
  if self.BagDataSystem and self.BagItemChangeRegisterId then
    self.BagDataSystem:UnRegisterOnBagItemChanged(self.BagItemChangeRegisterId)
    self.BagItemChangeRegisterId = nil
  end
  if self.BagDataSystem and self.TimedItemStateChangedRegisterID then
    self.BagDataSystem:UnRegisterOnTimedItemStateChanged(self.TimedItemStateChangedRegisterID)
    self.TimedItemStateChangedRegisterID = nil
  end
  self:_ClearTimedItemRedDots()
  if self.RedDotNetDataSystem then
    self.RedDotNetDataSystem:UnregisterRedDotNetUpdateIgnoreCallback(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New)
  end
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnInitializeNetworkData(WaitingList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  else
    _SP.Logger.LogWarn("s_CSM_RD_RedDotOtherSubModuleLogicManager : PlayerDetailDataModule is nil")
  end
  self.RedDotNetDataSystem = self:GetSubModuleOtherSystem("RedDotNetData")
  if self.RedDotNetDataSystem then
    self.RedDotNetDataSystem:RegisterRedDotNetUpdateIgnoreCallback(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New, self, self.OnBagItemRedDotServerUpdateIgnoreCheck)
  else
    _SP.Logger.LogWarn("s_CSM_RD_RedDotOtherSubModuleLogicManager : RedDotNetDataSystem is nil")
  end
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:InitBagDataSystemRedDotLogic()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    self.BagDataSystem = PlayerDetailDataModule:GetSubModuleSystem("BagData")
  end
  if self.BagDataSystem then
    self:UpdateItemDataRedDot(self.BagDataSystem:GetAllItemList())
    self.BagItemChangeRegisterId = self.BagDataSystem:RegisterOnBagItemChanged(self, self.UpdateItemDataRedDot)
    self._TimedRedDotGroupIDSet = {}
    self:RefreshTimedItemRedDots()
    self.TimedItemStateChangedRegisterID = self.BagDataSystem:RegisterOnTimedItemStateChanged(self, self.OnTimedItemStateChanged)
  else
    _SP.Logger.LogWarn("s_CSM_RD_RedDotOtherSubModuleLogicManager : BagDataSystem is nil")
  end
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:_GetTimedItemConfig()
  return self.ParentSubModule.SubModuleConfig.TimedItem
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:_GetTimedItemRedDotType()
  return self.ParentSubModule.SubModuleConfig.TimedItemRedDotType
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:_AddTimedItemRedDotLayer(filterType, groupID)
  if not (self.RedDotUIModule and filterType) or not groupID then
    return
  end
  local TimedRedDotType = self:_GetTimedItemRedDotType()
  local ParentNode = {
    RedDotConfigType = TimedRedDotType.Tab,
    DynamicId = filterType
  }
  for _, RedDotConfigType in ipairs({
    TimedRedDotType.ItemAlert,
    TimedRedDotType.ItemWarn
  }) do
    self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
      ParentNode,
      {RedDotConfigType = RedDotConfigType, DynamicId = groupID}
    })
  end
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:_RefreshTimedItemRedDot(groupID, itemData)
  if not self.RedDotUIModule or not groupID then
    return false
  end
  local TimedConfig = self:_GetTimedItemConfig()
  local TimedRedDotType = self:_GetTimedItemRedDotType()
  local RemainingTime = itemData and self.BagDataSystem:GetItemRemainingTime(itemData) or nil
  local bTimedActive = nil ~= RemainingTime and RemainingTime > TimedConfig.Zero
  local bAlertActive = bTimedActive and RemainingTime <= TimedConfig.AlertSeconds
  local bWarnActive = bTimedActive and RemainingTime <= TimedConfig.WarnSeconds
  if bTimedActive and self.ItemTableReader then
    local ItemFilterType = self.ItemTableReader:GetItemFilterTypeByItemType(itemData.ShowType)
    if ItemFilterType and ItemFilterType > TimedConfig.Zero then
      self:_AddTimedItemRedDotLayer(ItemFilterType, groupID)
    end
  end
  self.RedDotUIModule:SetRedDotActive(TimedRedDotType.ItemNormal, groupID, bTimedActive, "s_CSM_RD_RedDotOtherSubModuleLogicManager:_RefreshTimedItemRedDot ItemNormal")
  self.RedDotUIModule:SetRedDotActive(TimedRedDotType.ItemAlert, groupID, bAlertActive, "s_CSM_RD_RedDotOtherSubModuleLogicManager:_RefreshTimedItemRedDot ItemAlert")
  self.RedDotUIModule:SetRedDotActive(TimedRedDotType.ItemWarn, groupID, bWarnActive, "s_CSM_RD_RedDotOtherSubModuleLogicManager:_RefreshTimedItemRedDot ItemWarn")
  return bTimedActive
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:RefreshTimedItemRedDots()
  if not self.BagDataSystem or not self.RedDotUIModule then
    return
  end
  local TimedConfig = self:_GetTimedItemConfig()
  local NewGroupIDSet = {}
  for _, ItemData in pairs(self.BagDataSystem:GetAllItemList()) do
    local GroupID = self.BagDataSystem:GetTimedItemGroupID(ItemData)
    if GroupID and type(ItemData.expire_time) == "number" and ItemData.expire_time > TimedConfig.Zero and self:_RefreshTimedItemRedDot(GroupID, ItemData) then
      NewGroupIDSet[GroupID] = true
    end
  end
  for GroupID in pairs(self._TimedRedDotGroupIDSet or {}) do
    if not NewGroupIDSet[GroupID] then
      self:_RefreshTimedItemRedDot(GroupID, nil)
    end
  end
  self._TimedRedDotGroupIDSet = NewGroupIDSet
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:_ClearTimedItemRedDots()
  if self.RedDotUIModule then
    for GroupID in pairs(self._TimedRedDotGroupIDSet or {}) do
      self:_RefreshTimedItemRedDot(GroupID, nil)
    end
  end
  self._TimedRedDotGroupIDSet = nil
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnTimedItemStateChanged(event)
  if event then
    self:RefreshTimedItemRedDots()
  end
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:OnBagItemRedDotServerUpdateIgnoreCheck(ItemId, bActive)
  if not self.ItemTableReader then
    return false
  end
  local ItemTableData = self.ItemTableReader:GetItemTableDataByID(ItemId)
  if not ItemTableData then
    return false
  end
  local ItemFilterType = self.ItemTableReader:GetItemFilterTypeByItemType(ItemTableData.ShowType)
  return 0 == ItemFilterType
end

function s_CSM_RD_RedDotOtherSubModuleLogicManager:UpdateItemDataRedDot(ChangedItemDataList, Reason, Operation)
  if self.RedDotUIModule then
    for _, ItemData in pairs(ChangedItemDataList) do
      if ItemData.RedPointType then
        local IsShowRedDot = false
        if "Add" == Operation then
          IsShowRedDot = true
        elseif "Remove" == Operation then
          IsShowRedDot = false
        else
          IsShowRedDot = (ItemData.item_num or 0) > 0
        end
        if 2 == ItemData.RedPointType then
          self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item, ItemData.item_id, IsShowRedDot)
        elseif 0 == ItemData.RedPointType and not IsShowRedDot then
          self.ParentSubModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item_New, {
            ItemData.item_id
          })
        elseif 1 == ItemData.RedPointType and not IsShowRedDot then
          self.ParentSubModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Bag_Tab_Item, {
            ItemData.item_id
          })
        end
      end
    end
  end
end

return s_CSM_RD_RedDotOtherSubModuleLogicManager
