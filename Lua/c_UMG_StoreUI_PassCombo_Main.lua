local c_UMG_StoreUI_PassCombo_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TEXT_ID_TITLE = 1040500057
local TEXT_ID_ACTIVITY_DESC = 1040500058
local TEXT_ID_TASK_DESC = 1040500059
local TEXT_ID_REMAIN_TIME = 1010700164
local TEXT_ID_IN_PROGRESS = 1011400006
local TEXT_ID_COMPLETED = 1030000105
local TEXT_ID_CLAIM = 1880000186
local KEY_PROMPT_CLAIM = 1000001001
local KEY_PROMPT_ITEM_DETAIL_VIEW = 1000001025
local TOTAL_PURCHASE_COUNT = 2
local CLAIM_RED_DOT_DYNAMIC_ID = 1

function c_UMG_StoreUI_PassCombo_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_NormalTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResidualTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Condition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Condition_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Get_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.StoreModule = self:GetOtherSubModule("StoreModule")
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RewardItems = {}
  self.RewardItemIds = {}
  self.ClaimBindID = nil
  self.StatusBindID = nil
  self.IntervalBindID = nil
  self.OriginVisibility = nil
end

function c_UMG_StoreUI_PassCombo_Main:OnShow()
  self:RegisterDelegateEvents()
  self:RegisterRedDotWidgets()
  self:RefreshAll()
  self:RefreshPageVisibility()
  if self.StoreModule then
    self.StoreModule:MarkCumulativePurchaseRewardActiveRedDotRead()
  end
end

function c_UMG_StoreUI_PassCombo_Main:OnHidden()
  self:UnRegisterDelegateEvents()
  self:UnRegisterRedDotWidgets()
end

function c_UMG_StoreUI_PassCombo_Main:OnUnInitialize()
  self:UnRegisterDelegateEvents()
  self:UnRegisterRedDotWidgets()
  self.StoreModule = nil
  self.SysUtilUI = nil
  self.RedDotUIModule = nil
  self.PopupModule = nil
end

function c_UMG_StoreUI_PassCombo_Main:RegisterDelegateEvents()
  self:UnRegisterDelegateEvents()
  if self.SysUtilUI then
    self.IntervalBindID = self.SysUtilUI:RegisterDelegate_GoodsListRefreshByIntervalTime(self, self.OnGoodsListRefreshByIntervalTime)
  end
  if self.StoreModule then
    self.ClaimBindID = self.StoreModule:RegisterOnCumulativePurchaseRewardClaimed(self, self.OnClaimResult)
    self.StatusBindID = self.StoreModule:RegisterOnCumulativePurchaseRewardStatusUpdated(self, self.OnStatusUpdated)
  end
end

function c_UMG_StoreUI_PassCombo_Main:UnRegisterDelegateEvents()
  if self.SysUtilUI and self.IntervalBindID then
    self.SysUtilUI:UnRegisterDelegate_GoodsListRefreshByIntervalTime(self.IntervalBindID)
    self.IntervalBindID = nil
  end
  if self.StoreModule and self.ClaimBindID then
    self.StoreModule:UnRegisterOnCumulativePurchaseRewardClaimed(self.ClaimBindID)
    self.ClaimBindID = nil
  end
  if self.StoreModule and self.StatusBindID then
    self.StoreModule:UnRegisterOnCumulativePurchaseRewardStatusUpdated(self.StatusBindID)
    self.StatusBindID = nil
  end
end

function c_UMG_StoreUI_PassCombo_Main:RegisterRedDotWidgets()
  self:UnRegisterRedDotWidgets()
  local ClaimConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MonthCardReward_Claim
  if self.RedDotUIModule == nil or nil == ClaimConfigType then
    return
  end
  if not (self.WidgetBP and self.WidgetBP.Btn_Get) or not self.WidgetBP.Btn_Get.UMG_Common_RedDot then
    _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main:RegisterRedDotWidgets Btn_Get.UMG_Common_RedDot is nil")
    return
  end
  self.ClaimRedDotRegisterID = self.RedDotUIModule:RegisterRedDotWidget(ClaimConfigType, self.WidgetBP.Btn_Get.UMG_Common_RedDot, CLAIM_RED_DOT_DYNAMIC_ID)
end

function c_UMG_StoreUI_PassCombo_Main:UnRegisterRedDotWidgets()
  if self.RedDotUIModule and self.ClaimRedDotRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ClaimRedDotRegisterID)
  end
  self.ClaimRedDotRegisterID = nil
end

function c_UMG_StoreUI_PassCombo_Main:RefreshAll()
  self:RefreshStaticTexts()
  self:RefreshCountdown()
  self:RefreshRewardList()
  self:RefreshClaimButton()
end

function c_UMG_StoreUI_PassCombo_Main:RefreshStaticTexts()
  self:SetWidgetLuaBindingLocalizedText("Text_NormalTitle_Text", TEXT_ID_TITLE)
  self:SetWidgetLuaBindingLocalizedText("Text_Describe_Text", TEXT_ID_ACTIVITY_DESC)
  self:SetWidgetLuaBindingLocalizedText("Text_Content_Text", TEXT_ID_TASK_DESC)
  self:SetWidgetLuaBindingLocalizedText("Text_ResidualTime_Text", TEXT_ID_REMAIN_TIME)
  self:SetWidgetLuaBindingLocalizedText("Btn_Get_Key_Console_WBPText", KEY_PROMPT_CLAIM)
  self:SetWidgetLuaBindingLocalizedText("Input_Prompt_WBPText", KEY_PROMPT_ITEM_DETAIL_VIEW)
end

function c_UMG_StoreUI_PassCombo_Main:RefreshCountdown()
  local CountDownText = ""
  local SuggestedRefresh
  if self.StoreModule then
    local ActivityTime = self.StoreModule:GetCumulativePurchaseRewardActivityTime()
    local EndTime = ActivityTime and ActivityTime.EndTimestamp
    if EndTime then
      CountDownText = _SP.GameTimeClockSystem:GetRemainingTimeShowString(EndTime, 3) or ""
      SuggestedRefresh = 60
    end
  end
  self:SetWidgetLuaBindingValue("Txt_Time_Text", CountDownText)
  if self.SysUtilUI then
    self.SysUtilUI:SetRefreshTime(SuggestedRefresh)
  end
end

function c_UMG_StoreUI_PassCombo_Main:RefreshRewardList()
  local Items, ItemListIds = {}, {}
  if self.StoreModule then
    Items = self.StoreModule:GetCumulativePurchaseRewardItems() or {}
  end
  for _, Item in ipairs(Items) do
    ItemListIds[#ItemListIds + 1] = Item.ItemID
  end
  self.RewardItems = Items
  self.RewardItemIds = ItemListIds
  if self.WidgetBP and self.WidgetBP.UniFallView_Single then
    self.WidgetBP.UniFallView_Single:BP_SetListItems(_SP.SPUtil.CountTableNum(Items))
  end
end

function c_UMG_StoreUI_PassCombo_Main:RefreshClaimButton()
  local Status = {}
  if self.StoreModule then
    Status = self.StoreModule:GetCumulativePurchaseRewardStatus() or {}
  end
  local bClaimed = Status.bClaimed == true
  local bClaimable = true == Status.bClaimable
  local bBigCardOwned = true == Status.bBigCardOwned
  local bMonthCardActive = true == Status.bMonthCardActive
  local OwnedCount = (bBigCardOwned and 1 or 0) + (bMonthCardActive and 1 or 0)
  local TextNum = string.format("<White>%s</> %d/%d", _SP.MultiLanguageManager:GetLanguageTransData(1880000106), OwnedCount, TOTAL_PURCHASE_COUNT)
  self:SetWidgetLuaBindingValue("Text_Num_Text", TextNum)
  if self.WidgetBP and self.WidgetBP.Btn_Get then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.Btn_Get, 1, false)
  end
  if bClaimed then
    self:SetWidgetLuaBindingValue("Btn_Get_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Text_Condition_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Text_Condition_Text", TEXT_ID_COMPLETED)
  elseif bClaimable then
    self:SetWidgetLuaBindingValue("Btn_Get_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Btn_Get_WBPText", TEXT_ID_CLAIM)
    self:SetWidgetLuaBindingValue("Text_Condition_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Btn_Get_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("Text_Condition_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingLocalizedText("Text_Condition_Text", TEXT_ID_IN_PROGRESS)
  end
end

function c_UMG_StoreUI_PassCombo_Main:RefreshPageVisibility()
  if not self.WidgetBP then
    return
  end
  if self.OriginVisibility == nil then
    self.OriginVisibility = self.WidgetBP:GetVisibility()
  end
  local bPending = nil ~= self.StoreModule and self.StoreModule:IsCumulativePurchaseRewardStatusPending()
  self.WidgetBP:SetVisibility(bPending and UE.ESlateVisibility.Collapsed or self.OriginVisibility)
end

function c_UMG_StoreUI_PassCombo_Main:OnGoodsListRefreshByIntervalTime()
  self:RefreshCountdown()
  self:RefreshClaimButton()
end

function c_UMG_StoreUI_PassCombo_Main:OnClaimResult(bSuccess)
  self:RefreshClaimButton()
end

function c_UMG_StoreUI_PassCombo_Main:OnStatusUpdated()
  self:RefreshClaimButton()
  self:RefreshPageVisibility()
end

function c_UMG_StoreUI_PassCombo_Main:BindEvent_UniFallView_Single_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  local RewardItem = self.RewardItems[Index + 1]
  if not RewardItem then
    return
  end
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if not ItemController then
    return
  end
  ItemController:InitView()
  ItemController:SetItemID(RewardItem.ItemID, RewardItem.Count)
  ItemController:BindClickedEvent_Btn_ClickArea(self, self.OnRewardItemClicked, Index + 1)
end

function c_UMG_StoreUI_PassCombo_Main:BindEvent_UniFallView_Single_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  local ItemController = self.ViewModel:GetWidgetLuaObjectByID(EntryWidgetControllerID)
  if ItemController then
    ItemController:UnBindClickedEvent_Btn_ClickArea()
  end
end

function c_UMG_StoreUI_PassCombo_Main:OnRewardItemClicked(ItemIndex)
  if not self.PopupModule then
    return
  end
  self.PopupModule:OnShowPropsTips({
    ItemListIds = self.RewardItemIds,
    CurClickIndex = ItemIndex
  }, "StoreUI")
end

function c_UMG_StoreUI_PassCombo_Main:BindEvent_Btn_Get_ButtonClickedEvent()
  if self.StoreModule then
    self.StoreModule:RequestClaimCumulativePurchaseReward()
  end
end

function c_UMG_StoreUI_PassCombo_Main:BindEvent_Btn_ClickBattlePass_OnClicked()
  local Button_BattlePass_LuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Button_BattlePass)
  if Button_BattlePass_LuaObject then
    Button_BattlePass_LuaObject:BindEvent_Btn_Click_OnClicked()
  end
end

function c_UMG_StoreUI_PassCombo_Main:BindEvent_Btn_ClickMonthCard_OnClicked()
  local Button_MonthCard_LuaObject = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.Button_MonthCard)
  if Button_MonthCard_LuaObject then
    Button_MonthCard_LuaObject:BindEvent_Btn_Click_OnClicked()
  end
end

return c_UMG_StoreUI_PassCombo_Main
