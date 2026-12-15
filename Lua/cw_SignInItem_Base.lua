local cw_SignInItem_Base = {}
cw_SignInItem_Base.WidgetNameMap = {}

function cw_SignInItem_Base:OnConstruct(ParentController, ClickHandlerMap)
  self.ParentController = ParentController
  self.ClickHandlerMap = ClickHandlerMap or {}
  self.bStaticInited = false
end

function cw_SignInItem_Base:SetEntryWidget(Widget)
  self.Widget = Widget
  if not self.bStaticInited then
    self.bStaticInited = true
    self:InitStaticUI()
  end
end

function cw_SignInItem_Base:InitStaticUI()
end

function cw_SignInItem_Base:SetItemData(RewardInfo, bJackpot, Day)
  self.RewardInfo = RewardInfo
  self.bJackpot = bJackpot
  self.Day = Day
end

function cw_SignInItem_Base:InitEntry(Widget, RewardInfo, bJackpot, Day)
  self:SetEntryWidget(Widget)
  self:SetItemData(RewardInfo, bJackpot, Day)
  self:UpdateItemUI()
end

function cw_SignInItem_Base:UpdateItemUI()
  local RewardInfo = self.RewardInfo
  if not self.Widget or not RewardInfo then
    return
  end
  self:UnBindEvents()
  self:UpdateStyleUI()
  self:ShowRewardItems(RewardInfo.RewardItems)
  self:SetDayText(self.Day)
  self:SetStateText(RewardInfo)
  self:SetClaimedMask(RewardInfo)
  self:BindClaimButton()
end

function cw_SignInItem_Base:GetNamedWidget(Key)
  local WidgetName = self.WidgetNameMap and self.WidgetNameMap[Key]
  if not WidgetName or not self.Widget then
    return nil
  end
  return self.Widget[WidgetName]
end

function cw_SignInItem_Base:UpdateStyleUI()
end

function cw_SignInItem_Base:ShowRewardItems(RewardItems)
  local ItemNameList = self.WidgetNameMap and self.WidgetNameMap.RewardItems
  if not ItemNameList then
    return
  end
  for Index, ItemName in ipairs(ItemNameList) do
    self:ShowRewardItem(self.Widget[ItemName], RewardItems and RewardItems[Index], Index)
  end
end

function cw_SignInItem_Base:SetDayText(Day)
  local DayWidget = self:GetNamedWidget("DayText")
  if not DayWidget then
    return
  end
  DayWidget:SetText(string.format("%02d", Day or 0))
end

function cw_SignInItem_Base:SetStateText(RewardInfo)
  local StateTextWidget = self:GetNamedWidget("StateText")
  if not StateTextWidget then
    return
  end
  StateTextWidget:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RewardInfo.StateText))
end

function cw_SignInItem_Base:SetClaimedMask(RewardInfo)
  local MaskWidget = self:GetNamedWidget("ClaimedMask")
  if not MaskWidget then
    return
  end
  local MaskVis = RewardInfo.HasClaimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  MaskWidget:SetVisibility(MaskVis)
end

function cw_SignInItem_Base:UnBindEvents()
  if self.BtnClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BtnClickHandle)
    self.BtnClickHandle = nil
  end
  for _, Handle in pairs(self.ItemClickHandleList or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.ItemClickHandleList = {}
  self:UnRegisterRewardRedDots()
end

function cw_SignInItem_Base:RegisterRewardRedDot(RedDotWidget)
  local RegisterRedDot = self.ClickHandlerMap.RegisterRedDot
  if not RegisterRedDot or not RedDotWidget then
    return
  end
  local RegisterID = RegisterRedDot(self.ParentController, RedDotWidget, self.Day)
  if RegisterID then
    self.RedDotHandleList = self.RedDotHandleList or {}
    self.RedDotHandleList[#self.RedDotHandleList + 1] = RegisterID
  end
end

function cw_SignInItem_Base:UnRegisterRewardRedDots()
  local UnRegisterRedDot = self.ClickHandlerMap.UnRegisterRedDot
  if UnRegisterRedDot then
    for _, RegisterID in ipairs(self.RedDotHandleList or {}) do
      UnRegisterRedDot(self.ParentController, RegisterID)
    end
  end
  self.RedDotHandleList = {}
end

function cw_SignInItem_Base:BindClaimButton()
  local ClickWidget = self:GetNamedWidget("ClaimButton")
  if not (ClickWidget and ClickWidget.OnClicked) or not self.Day then
    return
  end
  if not self.ClickHandlerMap.OnClaimClick then
    return
  end
  self.BtnClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickWidget.OnClicked, self, self.OnClaimButtonClickedInternal, self.Day)
end

function cw_SignInItem_Base:OnClaimButtonClickedInternal(DelegateID, Day)
  self.ClickHandlerMap.OnClaimClick(self.ParentController, Day)
end

function cw_SignInItem_Base:ShowRewardItem(ItemWidget, RewardItemData, RewardIndex)
  if not ItemWidget then
    return
  end
  if not RewardItemData then
    ItemWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  ItemWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ParentController.ControllerID, ItemWidget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItemData.ItemID, RewardItemData.ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if self.RewardInfo.HasClaimed then
    ItemUIState = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(ItemWidget, ItemUIState)
  local ClickAreaName = self.WidgetNameMap and self.WidgetNameMap.RewardItemClickArea
  local ClickArea = ClickAreaName and ItemWidget[ClickAreaName]
  if self.ClickHandlerMap.OnRewardItemClick and ClickArea then
    self.ItemClickHandleList = self.ItemClickHandleList or {}
    self.ItemClickHandleList[RewardIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(ClickArea.OnClicked, self, self.OnRewardItemClickedInternal, self.Day, RewardIndex)
  end
end

function cw_SignInItem_Base:OnRewardItemClickedInternal(DelegateID, Day, RewardIndex)
  self.ClickHandlerMap.OnRewardItemClick(self.ParentController, Day, RewardIndex)
end

return cw_SignInItem_Base
