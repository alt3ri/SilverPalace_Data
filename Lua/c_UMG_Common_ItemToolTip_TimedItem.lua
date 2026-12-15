local c_UMG_Common_ItemToolTip_TimedItem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)
local TimedItemConfig = {
  RemainingTimeTextID = 1010700164,
  RedAlertSeconds = 86400,
  YellowAlertSeconds = 259200,
  TickIntervalSeconds = 1,
  BackgroundIndex = {
    Normal = 0,
    Yellow = 1,
    Red = 2
  }
}

function c_UMG_Common_ItemToolTip_TimedItem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_CD_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CDTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
end

function c_UMG_Common_ItemToolTip_TimedItem:OnUnInitialize()
  self:ItemTooltip_TimedItem_UnInit()
end

function c_UMG_Common_ItemToolTip_TimedItem:OnShow()
  if self.ItemData and self.PlayerDetailDataModule then
    self:_RegisterCoreTick()
  end
  self:RefreshTimedItem()
end

function c_UMG_Common_ItemToolTip_TimedItem:OnHidden()
  self:_UnRegisterCoreTick()
  self:ClearExternalCountdownDriver()
end

function c_UMG_Common_ItemToolTip_TimedItem:ItemTooltip_TimedItem_Init()
  self:ItemTooltip_TimedItem_UnInit()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_Common_ItemToolTip_TimedItem:ItemTooltip_TimedItem_Init PlayerDetailDataModule is nil")
    return false
  end
  local RegisterID = self.PlayerDetailDataModule:RegisterOnTimedItemStateChanged(self, self.OnTimedItemStateChanged)
  if type(RegisterID) == "number" and RegisterID >= 0 then
    self.TimedItemChangedRegisterID = RegisterID
  end
  return true
end

function c_UMG_Common_ItemToolTip_TimedItem:ItemTooltip_TimedItem_UnInit()
  self:_UnRegisterCoreTick()
  if self.TimedItemChangedRegisterID and self.PlayerDetailDataModule then
    self.PlayerDetailDataModule:UnRegisterOnTimedItemStateChanged(self.TimedItemChangedRegisterID)
  end
  self.TimedItemChangedRegisterID = nil
  self.PlayerDetailDataModule = nil
  self.ItemData = nil
  self:ClearExternalCountdownDriver()
  self.bExternalCountdownDriver = false
  self.LastRemainingTimeTips = nil
  self.LastRemainingTimeText = nil
  self.LastBackgroundIndex = nil
  self:_SetTimedItemVisible(false)
end

function c_UMG_Common_ItemToolTip_TimedItem:ShowItemToolTip(ItemData)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_Common_ItemToolTip_TimedItem:ShowItemToolTip PlayerDetailDataModule is nil")
    self:_ClearTimedItem()
    return false
  end
  local ItemID = ItemData and (ItemData.item_id or ItemData.ItemID)
  local ExpireTime = ItemData and ItemData.expire_time
  if type(ItemID) ~= "number" or type(ExpireTime) ~= "number" or not self.PlayerDetailDataModule:IsTimedItem(ItemData) then
    self:_ClearTimedItem()
    return false
  end
  local CurrentItemData = self.PlayerDetailDataModule:GetTimedItemGroup(ItemID, ExpireTime)
  if not CurrentItemData then
    self:_ClearTimedItem()
    return false
  end
  self.ItemData = CurrentItemData
  self.LastRemainingTimeTips = nil
  self.LastRemainingTimeText = nil
  self.LastBackgroundIndex = nil
  self:_RegisterCoreTick()
  return self:RefreshTimedItem()
end

function c_UMG_Common_ItemToolTip_TimedItem:SetExternalCountdownDriver(LuaObject, RequestRefreshCallback)
  self.bExternalCountdownDriver = true
  self._CountdownDriverObject = LuaObject
  self._CountdownRequestCallback = RequestRefreshCallback
  self:_UnRegisterCoreTick()
end

function c_UMG_Common_ItemToolTip_TimedItem:ClearExternalCountdownDriver()
  self._CountdownDriverObject = nil
  self._CountdownRequestCallback = nil
end

function c_UMG_Common_ItemToolTip_TimedItem:RefreshTimedItemAtTime(NowTime)
  local RemainingSeconds = self.ItemData and type(NowTime) == "number" and self.ItemData.expire_time - NowTime or nil
  if not RemainingSeconds or RemainingSeconds <= 0 then
    self:_SetTimedItemVisible(false)
    return false
  end
  local RemainingTimeText = _SP.GameTimeClockSystem:GetRemainingTimeShowString(self.ItemData.expire_time, 4)
  return self:_ApplyRemainingTime(RemainingSeconds, RemainingTimeText)
end

function c_UMG_Common_ItemToolTip_TimedItem:OnTimedItemStateChanged(Event)
  if not self.ItemData or not self.PlayerDetailDataModule then
    return
  end
  if Event and Event.reason == "TimeInvalid" then
    self:_SetTimedItemVisible(false)
    self:_UnRegisterCoreTick()
    if self.bExternalCountdownDriver then
      self:RefreshTimedItem()
    end
    return
  end
  local CurrentItemData = self.PlayerDetailDataModule:GetTimedItemGroup(self.ItemData.item_id, self.ItemData.expire_time)
  if not CurrentItemData then
    self:_ClearTimedItem()
    return
  end
  self.ItemData = CurrentItemData
  self:_RegisterCoreTick()
  self:RefreshTimedItem()
end

function c_UMG_Common_ItemToolTip_TimedItem:OnCoreTick(DeltaTime)
  if not self.ItemData then
    return
  end
  self.TickElapsedSeconds = (self.TickElapsedSeconds or 0) + (DeltaTime or 0)
  if self.TickElapsedSeconds < TimedItemConfig.TickIntervalSeconds then
    return
  end
  self.TickElapsedSeconds = self.TickElapsedSeconds % TimedItemConfig.TickIntervalSeconds
  self:RefreshTimedItem()
end

function c_UMG_Common_ItemToolTip_TimedItem:RefreshTimedItem()
  if self.bExternalCountdownDriver then
    if self._CountdownDriverObject and self._CountdownRequestCallback then
      self._CountdownRequestCallback(self._CountdownDriverObject, self)
    end
    return false
  end
  if not self.ItemData or not self.PlayerDetailDataModule then
    self:_SetTimedItemVisible(false)
    return false
  end
  local RemainingSeconds = self.PlayerDetailDataModule:GetItemRemainingTime(self.ItemData)
  if type(RemainingSeconds) ~= "number" or RemainingSeconds <= 0 then
    self:_SetTimedItemVisible(false)
    self:_UnRegisterCoreTick()
    return false
  end
  local RemainingTimeText = _SP.GameTimeClockSystem:GetRemainingTimeShowString(self.ItemData.expire_time, 4)
  if not RemainingTimeText then
    self:_SetTimedItemVisible(false)
    self:_UnRegisterCoreTick()
    return false
  end
  return self:_ApplyRemainingTime(RemainingSeconds, RemainingTimeText)
end

function c_UMG_Common_ItemToolTip_TimedItem:_ApplyRemainingTime(RemainingSeconds, RemainingTimeText)
  local RemainingTimeTips = _SP.MultiLanguageManager:GetLanguageTransData(TimedItemConfig.RemainingTimeTextID)
  if self.LastRemainingTimeTips ~= RemainingTimeTips then
    self.WidgetBinding.Text_CDTips_Text = RemainingTimeTips
    self.LastRemainingTimeTips = RemainingTimeTips
  end
  if self.LastRemainingTimeText ~= RemainingTimeText then
    self.WidgetBinding.Text_CD_Text = RemainingTimeText
    self.LastRemainingTimeText = RemainingTimeText
  end
  local BackgroundIndex = TimedItemConfig.BackgroundIndex.Normal
  if RemainingSeconds <= TimedItemConfig.RedAlertSeconds then
    BackgroundIndex = TimedItemConfig.BackgroundIndex.Red
  elseif RemainingSeconds <= TimedItemConfig.YellowAlertSeconds then
    BackgroundIndex = TimedItemConfig.BackgroundIndex.Yellow
  end
  if self.LastBackgroundIndex ~= BackgroundIndex then
    self.WidgetBinding.SW_Bg_ActiveWidgetIndex = BackgroundIndex
    self.LastBackgroundIndex = BackgroundIndex
  end
  self:_SetTimedItemVisible(true)
  return true
end

function c_UMG_Common_ItemToolTip_TimedItem:_RegisterCoreTick()
  if self.bExternalCountdownDriver or self.OnCoreTickHandle then
    return
  end
  self.TickElapsedSeconds = 0
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_Common_ItemToolTip_TimedItem:_UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.TickElapsedSeconds = nil
end

function c_UMG_Common_ItemToolTip_TimedItem:_ClearTimedItem()
  self:_UnRegisterCoreTick()
  self.ItemData = nil
  self.LastRemainingTimeTips = nil
  self.LastRemainingTimeText = nil
  self.LastBackgroundIndex = nil
  self:_SetTimedItemVisible(false)
  if self.bExternalCountdownDriver then
    self:RefreshTimedItem()
  end
end

function c_UMG_Common_ItemToolTip_TimedItem:_SetTimedItemVisible(bVisible)
  if not self.WidgetBP then
    return
  end
  local TargetVisibility = bVisible and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  if self.WidgetBP:GetVisibility() ~= TargetVisibility then
    self.WidgetBP:SetVisibility(TargetVisibility)
  end
end

return c_UMG_Common_ItemToolTip_TimedItem
