local SM_Common_ItemsidePanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ItemsidePanel.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemsidePanel/SMC_Common_ItemsidePanel"):New()
SM_Common_ItemsidePanel.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemsidePanel/SL_Common_ItemsidePanel"):New()
local LocalSubType = {
  PreciousItem = "PreciousItem",
  NormalItem = "NormalItem"
}

function SM_Common_ItemsidePanel:OnInitialize(MainModuleConfig)
  _SP.AudioUtil.LoadAudioEventAssetAsync(self.SubModuleConfig.ITEM_GET_AUDIO_EVENT_ID, "ItemsidePanel")
  _SP.AudioUtil.LoadAudioEventAssetAsync(self.SubModuleConfig.CLUE_GET_AUDIO_EVENT_ID, "ItemsidePanel")
end

function SM_Common_ItemsidePanel:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAsset(self.SubModuleConfig.ITEM_GET_AUDIO_EVENT_ID)
  _SP.AudioUtil.ReleaseAudioEventAsset(self.SubModuleConfig.CLUE_GET_AUDIO_EVENT_ID)
end

function SM_Common_ItemsidePanel:NeedAutoTickSystem()
  return true
end

function SM_Common_ItemsidePanel:OnSystemActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  for k, v in pairs(Params.ActiveParams) do
    self:_DispatchLevelC(LocalSubType.PreciousItem, v)
  end
end

function SM_Common_ItemsidePanel:OnSystemDeActive(Params)
  local PreciousItemGetSystem = self:GetSubModuleSystem("PreciousItemGet")
  if PreciousItemGetSystem then
    PreciousItemGetSystem:ClearList()
  else
    _SP.Logger.LogError("[SM_Common_ItemsidePanel] OnSystemDeActive - PreciousItemGet not found")
  end
end

function SM_Common_ItemsidePanel:_DispatchLevelC(subType, showData)
  local bDispatchedByMobileScheduler = false
  if not bDispatchedByMobileScheduler then
    if subType == LocalSubType.PreciousItem then
      local PreciousItemGetSystem = self:GetSubModuleSystem("PreciousItemGet")
      if PreciousItemGetSystem then
        PreciousItemGetSystem:PushNewSideTip(showData)
      end
    elseif subType == LocalSubType.NormalItem then
      local NormalItemGetSystem = self:GetSubModuleSystem("NormalItemGet")
      if NormalItemGetSystem and showData then
        if showData.ItemType == self.SubModuleConfig.NormalItemType.Item then
          NormalItemGetSystem:OnBagItemChanged(showData.List)
        elseif showData.ItemType == self.SubModuleConfig.NormalItemType.Affinity then
          NormalItemGetSystem:OnAffinityChanged(showData.List)
        end
      end
    end
  end
end

function SM_Common_ItemsidePanel:PushNewSideTip(PreciousItemList)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    _SP.Logger.LogError("[SM_Common_ItemsidePanel] PushNewSideTip - PopupQueue not found, fallback direct dispatch")
    self:_DispatchLevelC(LocalSubType.PreciousItem, PreciousItemList)
    return
  end
  PopupQueue:EnqueueLevelC("ItemsidePanel", LocalSubType.PreciousItem, PreciousItemList, self, "PreciousItem")
end

function SM_Common_ItemsidePanel:PushNewNormalItem(NormalItemList, ItemType)
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  local payload = {List = NormalItemList, ItemType = ItemType}
  if not PopupQueue then
    _SP.Logger.LogError("[SM_Common_ItemsidePanel] PushNewNormalItem - PopupQueue not found, fallback direct dispatch")
    self:_DispatchLevelC(LocalSubType.NormalItem, payload)
    return
  end
  PopupQueue:EnqueueLevelC("ItemsidePanel", LocalSubType.NormalItem, payload, self, "NormalItem")
end

function SM_Common_ItemsidePanel:OnPopupConsume(Request)
  _SP.Logger.LogFormat("[SM_Common_ItemsidePanel] OnPopupConsume - SubType=%s", tostring(Request.SubType))
  self:_DispatchLevelC(Request.SubType, Request.ShowData)
end

function SM_Common_ItemsidePanel:CanConsumeNow()
  return self:GetBIsActive()
end

function SM_Common_ItemsidePanel:OnSubModuleActive(WaitingList)
  self:OpenWidget("UMG_PreciousItemGetPanel")
end

function SM_Common_ItemsidePanel:OnSubModuleClear(WaitingList)
  self:CloseWidget("UMG_PreciousItemGetPanel")
end

function SM_Common_ItemsidePanel:SetHudSystemFunctionEnable(TipType, bEnable)
  if not TipType then
    return
  end
  local PreciousInfo = self.SubModuleConfig.PreciousUIInfoTable[TipType]
  if not PreciousInfo then
    return
  end
  local InputBindingList = self.SubModuleConfig.PreciousUIInfoTable[TipType].InputBindingList
  if not InputBindingList then
    return
  end
  local TagInfo = {
    param = PreciousInfo.WidgetName
  }
  for _, BindingInfo in pairs(InputBindingList) do
    local AimSFT = self.SubModuleConfig.CoflictStstemFunctionTables[BindingInfo.LogicKey]
    if AimSFT then
      if bEnable then
        _SP.SystemFunctionController:StopSystemFunctionDisable(AimSFT, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker, {Params = TagInfo})
      else
        _SP.SystemFunctionController:SetSystemFunctionDisable(AimSFT, _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker, {Params = TagInfo})
      end
    end
  end
end

function SM_Common_ItemsidePanel:DisableHudSFT(UMGName)
  local TipType = self:_GetTipTypeByUMGName(UMGName)
  self:SetHudSystemFunctionEnable(TipType, false)
end

function SM_Common_ItemsidePanel:ResetHudSFT(UMGName)
  local TipType = self:_GetTipTypeByUMGName(UMGName)
  self:SetHudSystemFunctionEnable(TipType, true)
end

function SM_Common_ItemsidePanel:_GetTipTypeByUMGName(UMGName)
  for TipType, Info in pairs(self.SubModuleConfig.PreciousUIInfoTable) do
    if Info.WidgetName == UMGName then
      return TipType
    end
  end
end

return SM_Common_ItemsidePanel
