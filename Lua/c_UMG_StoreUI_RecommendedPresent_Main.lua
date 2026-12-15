local c_UMG_StoreUI_RecommendedPresent_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_RecommendedPresent_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_SoldOut_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SoldOut_2_Text_SoldOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SoldOut_2_Text_SoldOut_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResidualTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_2_Text_CurrencyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NameBoard_2_Text_Greatvalue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_2_Text_Greatvalue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NameBoard_2_Overlay_RecommendedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_2_Text_GiftName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SoldOut_1_Text_SoldOut_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NameBoard_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_1_Text_CurrencyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NameBoard_1_Text_Greatvalue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_1_Text_Greatvalue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_NameBoard_1_Overlay_RecommendedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_NameBoard_1_Text_GiftName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResidualTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NormalTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NormalTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.SysUtilUI = self:GetSubModuleSystem("StoreUI_Util")
  self.SysRecommendedPresent = self:GetSubModuleSystem("RecommendPresentSys")
  self.Handle_GoodsListRefreshByIntervalTime = nil
  self.SlotGoodsID = {}
  self.OriginVisibility = nil
end

function c_UMG_StoreUI_RecommendedPresent_Main:OnUnInitialize()
  self:UnRegisterHandles()
  self.SysUtilUI = nil
  self.SysRecommendedPresent = nil
end

function c_UMG_StoreUI_RecommendedPresent_Main:OnShow()
  self:RegisterHandles()
  self:RefreshCountdown()
  self:SetWidgetLuaBindingLocalizedText("Text_ResidualTime_Text", 1010700164)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Btn_Buy_Text_Info_Text", 1671000017)
  self:SetWidgetLuaBindingLocalizedText("Text_NormalTitle_Text", 1040500090)
  local ConfirmText = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  self.WidgetBP.UMG_Common_Btn_Buy.Key_Console:WBPSetText(ConfirmText)
  self.bRestoreOnVisible = true
  self:RefreshPageVisibility()
end

function c_UMG_StoreUI_RecommendedPresent_Main:OnHidden()
  self.bRestoreOnVisible = false
  self:UnRegisterHandles()
end

function c_UMG_StoreUI_RecommendedPresent_Main:RegisterHandles()
  self.Handle_GoodsListRefreshByIntervalTime = self.SysUtilUI:RegisterDelegate_GoodsListRefreshByIntervalTime(self, self.OnGoodsListRefreshByIntervalTime)
end

function c_UMG_StoreUI_RecommendedPresent_Main:UnRegisterHandles()
  if self.Handle_GoodsListRefreshByIntervalTime then
    self.SysUtilUI:UnRegisterDelegate_GoodsListRefreshByIntervalTime(self.Handle_GoodsListRefreshByIntervalTime)
    self.Handle_GoodsListRefreshByIntervalTime = nil
  end
end

function c_UMG_StoreUI_RecommendedPresent_Main:RefreshItemsData()
  if not self.SysRecommendedPresent then
    _SP.Logger.LogWarn("c_UMG_StoreUI_RecommendedPresent_Main:RefreshItemsData self.SysRecommendedPresent is nil")
    return
  end
  local GoodsIdList = self.SysRecommendedPresent:GetCurGoodsIdList() or {}
  self.SlotGoodsID = {}
  for SlotIndex, GoodsID in ipairs(GoodsIdList) do
    self.SlotGoodsID[SlotIndex] = GoodsID
    self:RefreshOneNameBoard(SlotIndex, self.SysRecommendedPresent:MakeSingleGoodsInfo(SlotIndex - 1))
  end
  self:RefreshPageVisibility()
end

function c_UMG_StoreUI_RecommendedPresent_Main:RefreshPageVisibility()
  if not self.WidgetBP then
    return
  end
  local collapsed = UE.ESlateVisibility.Collapsed
  local current = self.WidgetBP:GetVisibility()
  local bPending = self.SysRecommendedPresent ~= nil and self.SysRecommendedPresent:IsGoodsDataPending()
  if bPending then
    if self.WidgetBP:IsVisible() then
      self.OriginVisibility = current
      self.WidgetBP:SetVisibility(collapsed)
    end
    return
  end
  if nil ~= self.OriginVisibility then
    if current == collapsed then
      self.WidgetBP:SetVisibility(self.OriginVisibility)
    end
    self.OriginVisibility = nil
  end
  if self.bRestoreOnVisible and self.WidgetBP:IsVisible() then
    self.bRestoreOnVisible = false
    self:RevertAnimationStateOnOpen()
  end
end

function c_UMG_StoreUI_RecommendedPresent_Main:RefreshOneNameBoard(SlotIndex, GoodsInfo)
  local WidgetSwitcher = self.WidgetBP and self.WidgetBP["WidgetSwitcher_" .. SlotIndex]
  if not WidgetSwitcher then
    _SP.Logger.LogWarn("c_UMG_StoreUI_RecommendedPresent_Main:RefreshOneNameBoard WidgetSwitcher is nil, SlotIndex=%s", tostring(SlotIndex))
    return
  end
  if not GoodsInfo then
    WidgetSwitcher:SetActiveWidgetIndex(1)
    local TakenDownText = self.SysUtilUI:localizationTextByText("TakenDown") or ""
    self:SetWidgetLuaBindingValue(self:GetSoldOutKey(SlotIndex, "Text_SoldOut_Text"), TakenDownText)
    return
  end
  local bSoldOut = (GoodsInfo.LimitCount or 0) > 0 and (GoodsInfo.RemainingCount or 0) <= 0
  if bSoldOut then
    WidgetSwitcher:SetActiveWidgetIndex(1)
    local SoldOutText = self.SysUtilUI:localizationTextByText("SoldOut") or ""
    self:SetWidgetLuaBindingValue(self:GetSoldOutKey(SlotIndex, "Text_SoldOut_Text"), SoldOutText)
    return
  end
  WidgetSwitcher:SetActiveWidgetIndex(0)
  self:SetWidgetLuaBindingValue(self:GetNameBoardKey(SlotIndex, "Visibility"), UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText(self:GetNameBoardKey(SlotIndex, "Text_GiftName_Text"), GoodsInfo.Name_Key)
  self:SetWidgetLuaBindingValue(self:GetNameBoardKey(SlotIndex, "Text_CurrencyNumber_Text"), GoodsInfo.PriceText or 0)
  self:RefreshOneNameBoardGreatValue(SlotIndex, GoodsInfo)
end

function c_UMG_StoreUI_RecommendedPresent_Main:RefreshOneNameBoardGreatValue(SlotIndex, GoodsInfo)
  local Util = self.SysUtilUI
  local bShowGreatValue = Util and (Util:IsTagOn(GoodsInfo.Tag_CP_Original) or Util:IsTagOn(GoodsInfo.Tag_CP_On_Sale))
  if not bShowGreatValue then
    self:SetWidgetLuaBindingValue(self:GetNameBoardKey(SlotIndex, "Overlay_RecommendedText_Visibility"), UE.ESlateVisibility.Collapsed)
    return
  end
  local Multiplier = GoodsInfo.IsDiscount and GoodsInfo.Tag_CP_On_Sale or GoodsInfo.Tag_CP_Original
  local TimeTrans = _SP.MultiLanguageManager:GetLanguageTransData(1040500091)
  local Price = type(Multiplier) == "string" and "" ~= Multiplier and Multiplier or ""
  local ShowText = UE.USPFunctionLibrary.FormatText_CPP(TimeTrans, Price)
  self:SetWidgetLuaBindingValue(self:GetNameBoardKey(SlotIndex, "Text_Greatvalue_Text"), ShowText)
  self:SetWidgetLuaBindingValue(self:GetNameBoardKey(SlotIndex, "Overlay_RecommendedText_Visibility"), UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_StoreUI_RecommendedPresent_Main:RefreshCountdown()
  local EndTime = self.SysRecommendedPresent and self.SysRecommendedPresent:GetActivityEndTimestamp()
  local CountDownText, SuggestedRefresh
  if EndTime and self.SysUtilUI:InTargetTimeRange(nil, EndTime) then
    CountDownText, SuggestedRefresh = self.SysUtilUI:GetLastTime(EndTime)
  end
  local Visibility = CountDownText and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Txt_Time_Text", CountDownText or "")
  self:SetWidgetLuaBindingValue("Text_ResidualTime_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Img_Time_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Txt_Time_Visibility", Visibility)
  self.SysUtilUI:SetRefreshTime(SuggestedRefresh)
end

function c_UMG_StoreUI_RecommendedPresent_Main:RevertAnimationStateOnOpen()
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("c_UMG_StoreUI_RecommendedPresent_Main:RevertAnimationStateOnOpen self.WidgetBP is nil")
    return
  end
  if self.WidgetBP.UMG_NameBoard_1 and self.WidgetBP.UMG_NameBoard_1.Hover then
    self.WidgetBP.UMG_NameBoard_1:PlayAnimation(self.WidgetBP.UMG_NameBoard_1.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  if self.WidgetBP.UMG_NameBoard_2 and self.WidgetBP.UMG_NameBoard_2.Hover then
    self.WidgetBP.UMG_NameBoard_2:PlayAnimation(self.WidgetBP.UMG_NameBoard_2.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  if self.WidgetBP.UMG_Common_Btn_Buy and self.WidgetBP.UMG_Common_Btn_Buy.Hover and self.WidgetBP.UMG_Common_Btn_Buy.Pressed then
    self.WidgetBP.UMG_Common_Btn_Buy.Hover:WBPSetActive(false)
    self.WidgetBP.UMG_Common_Btn_Buy:PlayAnimation(self.WidgetBP.UMG_Common_Btn_Buy.Pressed, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_StoreUI_RecommendedPresent_Main:OnGoodsListRefreshByIntervalTime()
  self:RefreshCountdown()
  if self.bRestoreOnVisible then
    self:RefreshPageVisibility()
  end
end

function c_UMG_StoreUI_RecommendedPresent_Main:GetNameBoardKey(SlotIndex, Suffix)
  return string.format("UMG_NameBoard_%d_%s", SlotIndex, Suffix)
end

function c_UMG_StoreUI_RecommendedPresent_Main:GetSoldOutKey(SlotIndex, Suffix)
  return string.format("UMG_SoldOut_%d_%s", SlotIndex, Suffix)
end

function c_UMG_StoreUI_RecommendedPresent_Main:BindEvent_UMG_NameBoard_1_Btn_Click_OnClicked()
  self.SysRecommendedPresent:GoToGiftStore(self.SlotGoodsID[1])
end

function c_UMG_StoreUI_RecommendedPresent_Main:BindEvent_UMG_NameBoard_2_Btn_Click_OnClicked()
  self.SysRecommendedPresent:GoToGiftStore(self.SlotGoodsID[2])
end

function c_UMG_StoreUI_RecommendedPresent_Main:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent()
  self.SysRecommendedPresent:GoToGiftStore()
end

return c_UMG_StoreUI_RecommendedPresent_Main
