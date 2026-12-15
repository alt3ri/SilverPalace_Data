local c_UMG_BigMonthCard_ObtainItemsUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local ERewardType = {Free = 1, Pay = 2}

function c_UMG_BigMonthCard_ObtainItemsUI:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_PayTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ok_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ok_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ObtainItems_Frame_Txt_Title_AddLight_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ObtainItems_Frame_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Free_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Pay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_40_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self:GetSubModuleSystem("System")
  self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.AwardList = {}
  self.AwardIDList = {}
end

function c_UMG_BigMonthCard_ObtainItemsUI:OnUnInitialize()
  self:ClearAwards()
end

function c_UMG_BigMonthCard_ObtainItemsUI:OnShow()
  self.UISystem:TrackDataReport_BigMonthCard_Recommend()
  self:InitBaseInfo()
  self:RefreshRewardItemList()
end

function c_UMG_BigMonthCard_ObtainItemsUI:OnHidden()
end

function c_UMG_BigMonthCard_ObtainItemsUI:OnInputDeviceChanged(DeviceType)
  self.WidgetBP.UMG_Common_ClosePrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMonthCard_ObtainItemsUI:OnObtainItemClicked(DelegateID, RewardType, ItemID, ItemIndex)
  if not self.UISystem then
    return
  end
  local RewardItemIDList = {}
  if RewardType == ERewardType.Free then
    RewardItemIDList = self.AwardIDList
  elseif RewardType == ERewardType.Pay then
    _, RewardItemIDList = self.UISystem:GetChargeRewardByLevel()
  end
  if _SP.SPUtil.CountTableNum(RewardItemIDList) > 0 then
    local Args = {
      ItemListIds = RewardItemIDList,
      CurClickIndex = ItemIndex,
      isShowJumpLocked = false
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "BigMonthCardUI")
    end
  end
end

function c_UMG_BigMonthCard_ObtainItemsUI:InitAwards(AwardList)
  local AwardIDList, MergedAwardList = {}, {}
  if self.UISystem then
    MergedAwardList = self.UISystem:GetSortedAndMergedObtainItemsReward(AwardList)
  end
  self.AwardList = MergedAwardList or {}
  for i, Award in ipairs(self.AwardList) do
    AwardIDList[i] = Award.item_id
  end
  self.AwardIDList = AwardIDList
end

function c_UMG_BigMonthCard_ObtainItemsUI:ClearAwards()
  self.AwardList = {}
  self.AwardIDList = {}
end

function c_UMG_BigMonthCard_ObtainItemsUI:InitBaseInfo()
  self:InitTransText()
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMonthCard_ObtainItemsUI:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItems_Frame_Txt_Title_AddLight_Text", 1019900111)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItems_Frame_Txt_Title_Text", 1019900111)
  self:SetWidgetLuaBindingLocalizedText("Btn_Buy_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Ok_Key_Console_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("Btn_Ok_WBPText", 1000002001)
  self:SetWidgetLuaBindingLocalizedText("Text_PayTips_Text", 1010700261)
  local TextID = 1010700279
  if self.UISystem then
    local BigMonthCardInfo = self.UISystem:GetBigMonthCardInfo()
    if BigMonthCardInfo then
      local Grade = BigMonthCardInfo.grade
      if Grade == self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
        TextID = 1010700280
      elseif Grade == self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PRIME then
        TextID = 1010700281
      end
    end
  end
  self:SetWidgetLuaBindingLocalizedText("Btn_Buy_WBPText", TextID)
end

function c_UMG_BigMonthCard_ObtainItemsUI:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_BigMonthCard_ObtainItemsUI:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_BigMonthCard_ObtainItemsUI:RefreshRewardItemList()
  if not self.UISystem then
    return
  end
  local AwardCount = _SP.SPUtil.CountTableNum(self.AwardList)
  local _, ChargeRewardIDList = self.UISystem:GetChargeRewardByLevel()
  self.WidgetBP.UniFallView_Free:BP_SetListItems(AwardCount)
  self.WidgetBP.UniFallView_Pay:BP_SetListItems(#ChargeRewardIDList)
  self.WidgetBP.UniFallView_Free:ScrollToTop()
  self.WidgetBP.UniFallView_Pay:ScrollToTop()
end

function c_UMG_BigMonthCard_ObtainItemsUI:_RefreshRewardItem(Index, Widget, EntryWidgetControllerID, RewardType)
  local FuncNameForLog = "_RefreshPreviewRewardItem"
  if RewardType == ERewardType.Free then
    FuncNameForLog = "BindEvent_UniFallView_Free_BP_OnEntryInitialized"
  elseif RewardType == ERewardType.Pay then
    FuncNameForLog = "BindEvent_UniFallView_Pay_BP_OnEntryInitialized"
  end
  if not Index then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_ObtainItemsUI %s Index is nil", FuncNameForLog)
    return
  end
  local ItemIndex = Index + 1
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not ItemController then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_ObtainItemsUI %s \229\143\150\228\184\141\229\136\176\229\175\185\229\186\148ItemController, \231\180\162\229\188\149\228\184\186:%s, EntryWidgetControllerID\228\184\186:%s", FuncNameForLog, Index, EntryWidgetControllerID)
    return
  end
  ItemController:InitView()
  if not self.UISystem then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_ObtainItemsUI %s UISystem is nil", FuncNameForLog)
    return
  end
  local RewardItemInfoList = {}
  if RewardType == ERewardType.Free then
    RewardItemInfoList = self.AwardList
  elseif RewardType == ERewardType.Pay then
    RewardItemInfoList = self.UISystem:GetChargeRewardByLevel()
  end
  local RewardItemInfo = RewardItemInfoList[ItemIndex]
  if not RewardItemInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_ObtainItemsUI %s RewardItemInfo\228\184\186nil, ItemIndex\228\184\186%s", FuncNameForLog, ItemIndex)
    return
  end
  local ItemID, ItemCount = RewardItemInfo.item_id, RewardItemInfo.count
  local ItemInfo = self.ItemTableReader:GetItemInfoById(ItemID)
  if not ItemInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCard_ObtainItemsUI %s ItemInfo\228\184\186nil, ItemID\228\184\186%s", FuncNameForLog, ItemID)
    return
  end
  ItemController:SetItemID(ItemID, ItemCount)
  ItemController:BindClickedEvent_Btn_ClickArea(self, self.OnObtainItemClicked, 0, RewardType, ItemID, ItemIndex)
  if RewardType == ERewardType.Free then
    _SP.UIManager:SetNavigationContextId(Widget, 3)
  elseif RewardType == ERewardType.Pay then
    _SP.UIManager:SetNavigationContextId(Widget, 9)
  end
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_UniFallView_Free_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_RefreshRewardItem(Index, Widget, EntryWidgetControllerID, ERewardType.Free)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_UniFallView_Free_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self:_RefreshRewardItem(Index, Widget, EntryWidgetControllerID, ERewardType.Pay)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_Btn_Buy_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
  self.UISystem:OpenBigMonthCardBuyUI(2)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_Btn_Ok_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_BigMonthCard_ObtainItemsUI:BindEvent_UMG_Common_ObtainItems_Frame_Btn_Exit_OnClicked()
  if _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_BigMonthCard_ObtainItemsUI
