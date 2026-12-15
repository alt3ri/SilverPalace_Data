local c_UMG_WPUI_WeeklyPoints = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ProgressRedDotType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.WantedCreditReward

function c_UMG_WPUI_WeeklyPoints:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WeeklyPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    PointsProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    MaxPoints_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WPCreditUISystem = self.ParentSubModule:GetSubModuleSystem("CreditUI")
  self.WPCreditModule = self:GetOtherSubModule("WantedPosterCredit")
  self.CreditSystem = self.WPCreditModule:GetSubModuleSystem("Credit")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.PopupSystem = self.PopupModule:GetSubModuleSystem("PopupSystem")
  self.FirstCanReceiveIndex = -1
  self.FirstUnReceivedIndex = -1
  self.CurPoints = 0
  self.MaxPoints = 0
  self.WeeklyPointsInfo = {}
  self.ReceivedAwardIDs = {}
  self.ButtonBinds = {}
  self.RedDotWidgetRegisterIDTable = self.RedDotWidgetRegisterIDTable or {}
  self.WeeklyPointsInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Points.BP_OnEntryInitialized, self, self.OnWeeklyPointsInitialized)
  self.WeeklyPointsReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Points.BP_OnEntryReleased, self, self.OnWeeklyPointsReleased)
  self.WeeklyPointsFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Points.BP_OnListInitFinished, self, self.OnWeeklyPointsFinished)
  self.WeeklyCreditDataChangedHandle = self.WPCreditModule:RegisterOnWeeklyCreditDataChanged(self, self.WeeklyCreditDataChangedCallBack)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:SetWidgetLuaBindingLocalizedText("WeeklyPoints_Text", 1910000240)
  self:SetWidgetLuaBindingLocalizedText("PointsProgress_Text", 1910000241)
  self:UpdateWeeklyPointsUIData()
end

function c_UMG_WPUI_WeeklyPoints:OnUnInitialize()
  if self.WeeklyPointsInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WeeklyPointsInitHandle)
    self.WeeklyPointsInitHandle = nil
  end
  if self.WeeklyPointsReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WeeklyPointsReleaseHandle)
    self.WeeklyPointsReleaseHandle = nil
  end
  if self.WeeklyPointsFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WeeklyPointsFinishedHandle)
    self.WeeklyPointsFinishedHandle = nil
  end
  if self.WeeklyCreditDataChangedHandle then
    self.WPCreditModule:UnRegisterOnWeeklyCreditDataChanged(self.WeeklyCreditDataChangedHandle)
    self.WeeklyCreditDataChangedHandle = nil
  end
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  for Index, v in pairs(self.ButtonBinds) do
    self:ClearButtonEvent(Index)
  end
  self:UnRegisterRedPointInfo()
  self.CurPoints = 0
  self.MaxPoints = 0
  self.WeeklyPointsInfo = {}
  self.ReceivedAwardIDs = {}
  self.ButtonBinds = {}
end

function c_UMG_WPUI_WeeklyPoints:UnRegisterRedPointInfo()
  if self.RedDotWidgetRegisterIDTable then
    for i, v in pairs(self.RedDotWidgetRegisterIDTable) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(v)
    end
    self.RedDotWidgetRegisterIDTable = nil
  end
end

function c_UMG_WPUI_WeeklyPoints:OnShow()
  self:UpdateWeeklyPointsUI()
  self:RefreshCountdownInfo()
  self:CreateCurrencyWidget()
end

function c_UMG_WPUI_WeeklyPoints:OnHidden()
  self:ClearCurrencyWidget()
end

function c_UMG_WPUI_WeeklyPoints:OnCoreTick(DeltaTime)
  self:RefreshCountdownInfo()
end

function c_UMG_WPUI_WeeklyPoints:CreateCurrencyWidget()
  self.PopupModule:OnCreateCurrencyWidget(self.WidgetName)
  self.CurrencyCreateHandle = self.PopupModule:RegisterOnCurrencyCreateFinished(self, self.OnShowCurrencyWidget)
end

function c_UMG_WPUI_WeeklyPoints:OnShowCurrencyWidget()
  local UMG_Common_CurrencyList = self.PopupModule:OnGetCurrencyWidgetByTag(self.WidgetName)
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.UMG_Common_Top.Slot_Rule, self.WidgetBP, self.ControllerID, UMG_Common_CurrencyList.WidgetBP, UMG_Common_CurrencyList.ControllerID)
  self.PopupModule:GetViewModel():OpenWidget("UMG_Common_CurrencyList")
  UMG_Common_CurrencyList:OnShowRuleBtn("WPCredit")
  UMG_Common_CurrencyList.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_WPUI_WeeklyPoints:ClearCurrencyWidget()
  if self.PopupModule and self.CurrencyCreateHandle then
    self.PopupModule:UnRegisterOnCurrencyCreateFinished(self.CurrencyCreateHandle)
    self.CurrencyCreateHandle = nil
    self.PopupModule:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_WPUI_WeeklyPoints:ClearButtonEvent(Index)
  if not self.ButtonBinds[Index] then
    return
  end
  for i, ItemBindInfo in ipairs(self.ButtonBinds[Index]) do
    if ItemBindInfo.OnClicked then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(ItemBindInfo.OnClicked)
    end
  end
  self.ButtonBinds[Index] = nil
end

function c_UMG_WPUI_WeeklyPoints:UpdateWeeklyPointsUIData()
  self.FirstCanReceiveIndex = -1
  self.FirstUnReceivedIndex = -1
  local WeeklyPointsInfo = self.WPCreditModule:GetWeeklyCreditRewards()
  local tempList = {}
  for PointValue, WeeklyPointInfo in pairs(WeeklyPointsInfo) do
    WeeklyPointInfo.PointValue = PointValue
    table.insert(tempList, WeeklyPointInfo)
  end
  table.sort(tempList, function(a, b)
    return a.PointValue < b.PointValue
  end)
  self.WeeklyPointsInfo = tempList
  self.ReceivedAwardIDs = self.WPCreditModule:GetWeeeklyCriditAwardIds()
  self.CurPoints = math.ceil(self.CreditSystem:GetPlayerWeeklyCredit())
  self.MaxPoints = math.ceil(self.CreditSystem:GetPlayerWeeklyCreditMax())
end

function c_UMG_WPUI_WeeklyPoints:RefreshCountdownInfo()
  local Remain = self.WPCreditModule:GetWeeklyRefreshCountdownText()
  self.WidgetBinding.Text_Time_Text = Remain
end

function c_UMG_WPUI_WeeklyPoints:UpdateWeeklyPointsUI()
  self.WidgetBP.UniFallView_Points:BP_SetListItems(#self.WeeklyPointsInfo)
  self.WidgetBinding.CurPoints_Text = self.CurPoints
  self.WidgetBinding.MaxPoints_Text = "/" .. self.MaxPoints
end

function c_UMG_WPUI_WeeklyPoints:CheckCurrentAwardIDReceiveState(AwardID)
  for i, ReceivedAwardID in ipairs(self.ReceivedAwardIDs) do
    if AwardID == ReceivedAwardID then
      return true
    end
  end
  return false
end

function c_UMG_WPUI_WeeklyPoints:UpdateAwardItemUIData(Widget, State, ItemID, ItemCount, AwardItemIndex, TableIndex)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, ItemID, ItemCount, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, State)
  if self.ButtonBinds[TableIndex] == nil then
    self.ButtonBinds[TableIndex] = {}
  end
  if self.ButtonBinds[TableIndex][AwardItemIndex] == nil then
    self.ButtonBinds[TableIndex][AwardItemIndex] = {}
    self.ButtonBinds[TableIndex][AwardItemIndex].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:AwardItem_ButtonClickedEvent(TableIndex, AwardItemIndex)
    end)
  end
end

function c_UMG_WPUI_WeeklyPoints:OnWeeklyPointsInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local WeeklyPointInfo = self.WeeklyPointsInfo[TableIndex]
  local PointValue = WeeklyPointInfo.PointValue or 0
  local AwardID = WeeklyPointInfo.AwardId
  local AwardItemsInfo = WeeklyPointInfo.ItemInfo
  local ReceivedState = self:CheckCurrentAwardIDReceiveState(AwardID)
  local CanReceiveState = PointValue <= self.CurPoints and true or false
  self.WeeklyPointsInfo[TableIndex].ReceivedState = ReceivedState
  self.WeeklyPointsInfo[TableIndex].CanReceiveState = CanReceiveState
  if -1 == self.FirstCanReceiveIndex and CanReceiveState and not ReceivedState then
    self.FirstCanReceiveIndex = Index
  end
  if -1 == self.FirstUnReceivedIndex and not ReceivedState then
    self.FirstUnReceivedIndex = Index
  end
  local Percent = 1
  if not CanReceiveState then
    local PrePointValue = self.WeeklyPointsInfo[TableIndex - 1] and self.WeeklyPointsInfo[TableIndex - 1].PointValue or 0
    Percent = (self.CurPoints - PrePointValue) / (PointValue - PrePointValue)
  end
  Widget.Text_Points:SetText(PointValue)
  Widget.ProcessBar_Points:SetPercent(Percent)
  local TextColorList = Widget.TextColor:ToTable()
  local SelectColor = TextColorList[2]
  if ReceivedState or CanReceiveState then
    SelectColor = TextColorList[1]
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = SelectColor
  Widget.Text_Points:SetColorAndOpacity(SlateColor)
  if ReceivedState then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(0)
  elseif CanReceiveState then
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(1)
    if Widget.UnLock_In then
      Widget:PlayAnimation(Widget.UnLock_In)
    end
  else
    Widget.WidgetSwitcher_State:SetActiveWidgetIndex(2)
  end
  for i = 1, 2 do
    if AwardItemsInfo[i] then
      local ItemID = AwardItemsInfo[i].ItemID or 0
      local ItemNum = AwardItemsInfo[i].Num or 0
      if ItemID and ItemNum and ItemNum > 0 then
        local State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
        if ReceivedState then
          State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
        elseif CanReceiveState then
          State = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.WaitToReceive
        end
        self:UpdateAwardItemUIData(Widget["UMG_Common_Item_0" .. i], State, ItemID, ItemNum, i, TableIndex)
      else
        _SP.Logger.LogWarn("[WPWeeklyPoints]:OnWeeklyPointsInitialized: ItemData Error AwardID:%d ItemIndex:%d ItemID:%d ItemNum:%d", AwardID, i, ItemID, ItemNum)
      end
      Widget["UMG_Common_Item_0" .. i]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget["UMG_Common_Item_0" .. i]:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Widget.UMG_Common_RedDot and not self.RedDotWidgetRegisterIDTable[TableIndex] then
    local regID = self.RedDotUIModule:RegisterRedDotWidget(ProgressRedDotType, Widget.UMG_Common_RedDot, AwardID)
    if regID then
      self.RedDotWidgetRegisterIDTable[TableIndex] = regID
    end
    local shouldShow = CanReceiveState and true ~= ReceivedState
    self.RedDotUIModule:SetRedDotActive(ProgressRedDotType, AwardID, shouldShow, "CreditUIRed_" .. AwardID)
  end
end

function c_UMG_WPUI_WeeklyPoints:OnWeeklyPointsReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index + 1)
  if self.RedDotWidgetRegisterIDTable and self.RedDotWidgetRegisterIDTable[Index + 1] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDTable[Index + 1])
    self.RedDotWidgetRegisterIDTable[Index + 1] = nil
  end
end

function c_UMG_WPUI_WeeklyPoints:SetDefaultFocus()
  local TargetIndex = 0
  if -1 ~= self.FirstCanReceiveIndex then
    TargetIndex = self.FirstCanReceiveIndex
  elseif -1 ~= self.FirstUnReceivedIndex then
    TargetIndex = self.FirstUnReceivedIndex
  end
  self.WidgetBP.UniFallView_Points:BP_SetSelectedItem(TargetIndex)
end

function c_UMG_WPUI_WeeklyPoints:OnWeeklyPointsFinished()
  self:SetDefaultFocus()
end

function c_UMG_WPUI_WeeklyPoints:WeeklyCreditDataChangedCallBack()
  self:UpdateWeeklyPointsUIData()
  self:UpdateWeeklyPointsUI()
end

function c_UMG_WPUI_WeeklyPoints:AwardItem_ButtonClickedEvent(TableIndex, AwardItemIndex)
  local WeeklyPointInfo = self.WeeklyPointsInfo[TableIndex]
  local AwardID = WeeklyPointInfo.AwardId
  local AwardItemsInfo = WeeklyPointInfo.ItemInfo
  local ItemInfo = AwardItemsInfo[AwardItemIndex]
  if not ItemInfo then
    _SP.Logger.LogWarn("[WPWeeklyPoints]:AwardItem_ButtonClickedEvent: ItemInfo is nil AwardID:%d ItemIndex:%d", AwardID, AwardItemIndex)
    return
  end
  local ReceivedState = WeeklyPointInfo.ReceivedState
  local CanReceiveState = WeeklyPointInfo.CanReceiveState
  if CanReceiveState and not ReceivedState then
    self.WPCreditModule:RequestAllWantedCreditReward()
  else
    local RewardIdList = {}
    for i, AwardInfo in ipairs(AwardItemsInfo) do
      table.insert(RewardIdList, AwardInfo.ItemID)
    end
    local args = {ItemListIds = RewardIdList, CurClickIndex = 1}
    self.PopupSystem:OnShowPropsTips(args)
  end
end

function c_UMG_WPUI_WeeklyPoints:Close_ButtonClickedEvent()
  self.WPCreditUISystem:TryExitSystem()
end

function c_UMG_WPUI_WeeklyPoints:BindEvent_Button_Close_OnClicked()
  self.WPCreditUISystem:TryExitSystem()
end

function c_UMG_WPUI_WeeklyPoints:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetDefaultFocus()
  end
end

return c_UMG_WPUI_WeeklyPoints
