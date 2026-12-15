local c_UMG_BigMonthCardGrade_ObtainItemsUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCardGrade_ObtainItemsUI:OnInitialize()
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
  self.BigMonthCardModule = self:GetOtherSubModule("BigMonthCard")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.AllGradeRewardInfoList = {}
  self.AllGradeRewardIDList = {}
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:OnUnInitialize()
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:OnShow()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1)
  self:InitUniFallView()
  self:InitBaseInfo()
  self:RefreshTitle()
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:OnHidden()
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:OnObtainItemClicked(ItemID, ItemIndex)
  if _SP.SPUtil.CountTableNum(self.AllGradeRewardIDList) > 0 then
    local Args = {
      ItemListIds = self.AllGradeRewardIDList,
      CurClickIndex = ItemIndex,
      isShowJumpLocked = false
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "BigMonthCardGradeUI")
    end
  end
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:InitBaseInfo()
  self:SetWidgetLuaBindingValue("Overlay_Free_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("HorizontalBox_40_Visibility", UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UMG_Common_ClosePrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1910000168)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002004)
  self:SetWidgetLuaBindingLocalizedText("Text_PayTips_Text", 1010700271)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", 1910000034)
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:InitUniFallView()
  self.AllGradeRewardInfoList, self.AllGradeRewardIDList = self.UISystem:GetAllGradeRewardInfoList()
  local RewardCount = _SP.SPUtil.CountTableNum(self.AllGradeRewardInfoList)
  self.WidgetBP.UniFallView_Pay:BP_ResetItems(RewardCount)
  self.WidgetBP.UniFallView_Pay:ScrollToTop()
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:RefreshTitle()
  local GradeParams = self.UISystem:GetGradeParams() or {}
  local NewGrade, EnmBigMonthCardGrade, TitleTextID = GradeParams.newGrade, self.ParentSubModule.SubModuleConfig.EnmBigMonthCardGrade, 0
  if self.BigMonthCardModule then
    EnmBigMonthCardGrade = self.BigMonthCardModule.SubModuleConfig.EnmBigMonthCardGrade or {}
  end
  if NewGrade then
    if NewGrade == EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
      TitleTextID = 1010700269
    elseif NewGrade == EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PRIME then
      TitleTextID = 1010700270
    end
  end
  if 0 ~= TitleTextID then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItems_Frame_Txt_Title_AddLight_Text", TitleTextID)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ObtainItems_Frame_Txt_Title_Text", TitleTextID)
  end
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local ItemIndex = Index + 1
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not ItemController then
    _SP.Logger.LogWarn("c_UMG_BigMonthCardGrade_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryInitialized \229\143\150\228\184\141\229\136\176\229\175\185\229\186\148ItemController, \231\180\162\229\188\149\228\184\186:%s, EntryWidgetControllerID\228\184\186:%s", Index, EntryWidgetControllerID)
    return
  end
  ItemController:InitView()
  local AllGradeRewardInfoList = self.AllGradeRewardInfoList or {}
  local RewardItemInfo = AllGradeRewardInfoList[ItemIndex]
  if not RewardItemInfo then
    _SP.Logger.LogWarn("c_UMG_BigMonthCardGrade_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryInitialized RewardItemInfo\228\184\186nil, ItemIndex\228\184\186%s", ItemIndex)
    return
  end
  local ItemID, ItemCount = RewardItemInfo.item_id, RewardItemInfo.count
  ItemController:SetItemID(ItemID, ItemCount)
  ItemController:BindClickedEvent_Btn_ClickArea(self, self.OnObtainItemClicked, ItemID, ItemIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 3)
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:BindEvent_UniFallView_Pay_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
end

function c_UMG_BigMonthCardGrade_ObtainItemsUI:BindEvent_UMG_Common_ObtainItems_Frame_Btn_Exit_OnClicked()
  self.UISystem:TryExitSystem()
end

return c_UMG_BigMonthCardGrade_ObtainItemsUI
