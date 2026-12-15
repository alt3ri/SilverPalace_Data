local S_CSM_P_ItemToolTip = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Constants = {
  UIMapping = {
    [_SP.DataManager.DataEnumTypeConfig.ItemType.Equipment] = "UMG_Common_ItemTooltip_Equipment",
    DefaultUIName = "UMG_Common_ItemTooltip_Basic"
  },
  DefaultItemType = _SP.DataManager.DataEnumTypeConfig.ItemType.General
}

function S_CSM_P_ItemToolTip:OnConstruct(WaitingList)
  self.TooltipCreateFinishedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function S_CSM_P_ItemToolTip:OnInitialize(WaitingList)
  self.ControllerIDs = {}
  self.ControllerInstances = {}
  self.ItemIDs = {}
  self.ItemUIDs = {}
  self.ItemTypes = {}
  self.LoadHandleIDs = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("S_CSM_P_ItemToolTip:OnInitialize() : PlayerDetailDataModule is nil")
    return
  end
  self.ItemTableReaderModule = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not self.ItemTableReaderModule then
    _SP.Logger.LogWarn("S_CSM_P_ItemToolTip:OnInitialize() : ItemTableReaderModule is nil")
    return
  end
end

function S_CSM_P_ItemToolTip:OnInitializeNetworkData(WaitingList)
end

function S_CSM_P_ItemToolTip:OnActive()
end

function S_CSM_P_ItemToolTip:CreateItemTooltipWidget(Tag, ParentOverlay, ItemID, UID)
  if not self.ItemTableReaderModule or not ItemID then
    return Constants.DefaultItemType
  end
  local ItemType = self.ItemTableReaderModule:GetItemTypeByItemID(ItemID)
  local UIWidgetName = Constants.UIMapping[ItemType] or Constants.DefaultUIName
  local UiWidgetPath = self.SubModuleConfig.ItemTooltipPath[UIWidgetName]
  self.ItemIDs[Tag] = ItemID
  self.ItemUIDs[Tag] = UID
  self.ItemTypes[Tag] = ItemType
  self.LoadHandleIDs[Tag] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self, {UiWidgetPath}, Tag, self, self.OnUiWidgetLoaded, Tag, ParentOverlay, ItemID, UID)
end

function S_CSM_P_ItemToolTip:OnUiWidgetLoaded(LoadHandleID, LoadedWidget, Tag, ParentOverlay, ItemID, UID)
  self.ControllerIDs[Tag] = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({LoadHandleID}, true, self.ParentSubModule, self.ViewModel.ViewModelID, self, self.OnUiWidgetControllerCreated, Tag, ParentOverlay, ItemID, UID)
end

function S_CSM_P_ItemToolTip:OnUiWidgetControllerCreated(CreateHandleId, Tag, ParentOverlay, ItemID, UID)
  local ControllerID = self.ControllerIDs[Tag] and self.ControllerIDs[Tag][1]
  local ControllerInstance = ControllerID and self.ViewModel:GetWidgetLuaObjectByID(ControllerID) or nil
  if not ControllerInstance then
    return
  end
  self.ControllerInstances[Tag] = ControllerInstance
  if ParentOverlay then
    ParentOverlay:AddChild(ControllerInstance.WidgetBP)
  end
  ControllerInstance.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if ControllerInstance.SetToolTipData then
    ControllerInstance:SetToolTipData(ItemID, UID)
  end
  self.TooltipCreateFinishedEvent:Broadcast(Tag)
end

function S_CSM_P_ItemToolTip:ShowItemTooltip(Tag, ItemID, UID, ParentOverlay, bHideGetMethod)
  local ControllerInstance = self.ControllerInstances[Tag]
  if not ControllerInstance and ParentOverlay then
    self:CreateItemTooltipWidget(Tag, ParentOverlay, ItemID, UID)
    self:RegisterTooltipCreateFinishedEvent(self, function(EventTag)
      if EventTag ~= Tag then
        return
      end
      local CreatedController = self.ControllerInstances[EventTag]
      if CreatedController then
        CreatedController:SetToolTipData(self.ItemIDs[EventTag], self.ItemUIDs[EventTag])
        CreatedController:ShowGetMethod()
        CreatedController.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end)
  elseif ControllerInstance then
    ControllerInstance:SetToolTipData(ItemID, UID)
    ControllerInstance:ShowGetMethod(bHideGetMethod)
    ControllerInstance.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function S_CSM_P_ItemToolTip:HideItemTooltip(Tag)
  local ControllerInstance = self.ControllerInstances[Tag]
  if ControllerInstance then
    ControllerInstance.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function S_CSM_P_ItemToolTip:DestroyItemTooltipWidget(Tag)
  local ControllerID = self.ControllerIDs[Tag]
  if ControllerID then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID[1])
    self.ControllerIDs[Tag] = nil
    self.ControllerInstances[Tag] = nil
    self.ItemIDs[Tag] = nil
    self.ItemUIDs[Tag] = nil
    self.ItemTypes[Tag] = nil
  end
  if self.LoadHandleIDs[Tag] then
    for _, HandleID in pairs(self.LoadHandleIDs[Tag]) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
    self.LoadHandleIDs[Tag] = nil
  end
end

function S_CSM_P_ItemToolTip:RegisterTooltipCreateFinishedEvent(BindObject, CallbackFunction)
  return self.TooltipCreateFinishedEvent:Register(BindObject, CallbackFunction) or 0
end

function S_CSM_P_ItemToolTip:UnregisterTooltipCreateFinishedEvent(BindID)
  if 0 ~= BindID then
    self.TooltipCreateFinishedEvent:UnRegister(BindID)
  end
end

function S_CSM_P_ItemToolTip:OnClear(WaitingList)
end

function S_CSM_P_ItemToolTip:OnUnInitialize()
  for Tag, ControllerID in pairs(self.ControllerIDs) do
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID[1])
  end
  for _, HandleIDs in pairs(self.LoadHandleIDs) do
    for _, HandleID in pairs(HandleIDs) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self.ControllerIDs = {}
  self.ControllerInstances = {}
  self.LoadHandleIDs = {}
  self.ItemIDs = {}
  self.ItemUIDs = {}
  self.ItemTypes = {}
end

return S_CSM_P_ItemToolTip
