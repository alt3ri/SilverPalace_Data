local c_UMG_BW_WPU_RedeemPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local RequestActitiyWantedPosterID = 101

function c_UMG_BW_WPU_RedeemPopup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Description = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Light_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Light_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RedeemRewardSystem = self.ParentSubModule.SubSystems.WantedPosterRedeemReward
  self.popup = self:GetOtherSubModule("Popup")
  self.UniFallViewRewardItemListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardItemListEntryInitialized)
  self.UniFallViewRewardItemListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnRewardItemListEntryReleased)
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.RefreshOptionalAwardCostShow)
  self.RedeemUIInfo = {}
  self.RewardItemClickHandles = {}
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", 1910000053)
  self:SetWidgetLuaBindingLocalizedText("GetTips", 1910000055)
  self:SetWidgetLuaBindingLocalizedText("Description", 1910000054)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_1_WBPText", 1910000250)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_WBPText", 1910000249)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_1_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_2_Key_Console_WBPText", 1000001004)
  self.WidgetBinding.Btn_Dark_SizeBox_Currency_Visibility = UE.ESlateVisibility.Collapsed
  self.MultiRewardActivityData = nil
  self.MultiRewardActivityModule = self:GetOtherSubModule("MultiRewardActivity")
  self.OnMultiRewardActivityDataBindID = self.MultiRewardActivityModule:RegisterMultiRewardActivityDataUpdateDelegate(self, self.OnMultiRewardActivityDataUpdate)
  self.MultiRewardActivityModule:RequestMultiRewardActivityData(_SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted, RequestActitiyWantedPosterID)
end

function c_UMG_BW_WPU_RedeemPopup:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewRewardItemListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewRewardItemListReleaseHandle)
  _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
  for k, v in pairs(self.RewardItemClickHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  if self.AsyncLoadHandle1 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle1)
    self.AsyncLoadHandle1 = nil
  end
  if self.AsyncLoadHandle2 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle2)
    self.AsyncLoadHandle2 = nil
  end
  self.RewardItemClickHandles = nil
  if self.OnMultiRewardActivityDataBindID then
    self.MultiRewardActivityModule:UnRegisterMultiRewardActivityDataUpdateDelegate(self.OnMultiRewardActivityDataBindID)
  end
  self.OnMultiRewardActivityDataBindID = nil
end

function c_UMG_BW_WPU_RedeemPopup:OnShow()
  self:InitFreeCount()
  self:UpdateCurrencyShow()
  self.RedeemUIInfo = self.RedeemRewardSystem:GetRedeemUIInfo()
  local rewardInfo = self.RedeemUIInfo.Reward
  self.WidgetBP.UniFallView_Item:BP_SetListItems(#rewardInfo)
  if self.popup then
    self.popup:OnCreateCurrencyWidget(self.WidgetName)
    self.bindCurrencyCreateHandle = self.popup:RegisterOnCurrencyCreateFinished(self, self.SetShowStaminaCurrency)
  else
    _SP.Logger.LogError("c_UMG_BagMain:OnShow popup is nil")
  end
  local _, OptionalAwardCost = self.RedeemRewardSystem:GetShowRewardTips()
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_2_WBPText", self.RedeemRewardSystem:GetRateTransID())
  self:RefreshOptionalAwardCostShow()
  local Rate = self.RedeemRewardSystem:GetRewardRate()
  self.WidgetBinding.Btn_Light_1_Text_Currency_Text = string.format("x%d", OptionalAwardCost)
  if not Rate or Rate <= 1 then
    self.WidgetBinding.Btn_Light_2_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Btn_Light_2_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.Btn_Light_2_Text_Currency_Text = string.format("x%d", OptionalAwardCost * Rate)
  end
  self:UpdateActivityTips()
end

function c_UMG_BW_WPU_RedeemPopup:OnHidden()
  self:SetHideStaminaCurrency()
end

function c_UMG_BW_WPU_RedeemPopup:InitFreeCount()
  self:SetWidgetLuaBindingValue("Function_Tip_Visibility", UE.ESlateVisibility.Collapsed)
  if not self.RedeemRewardSystem then
    return
  end
  local FreeCount = self.RedeemRewardSystem:GetFreeStaminaRemaining()
  if not FreeCount or FreeCount <= 0 then
    return
  end
  self:SetWidgetLuaBindingValue("Function_Tip_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  local TipsStr = _SP.MultiLanguageManager:GetLanguageTransData(1910000333) .. ": " .. FreeCount
  self:SetWidgetLuaBindingValue("Function_Tip_Text_Limit_Text", TipsStr)
end

function c_UMG_BW_WPU_RedeemPopup:UpdateCurrencyShow()
  local currencyInfo = self.RedeemRewardSystem:GetCurrencyInfo()
  local iconPath = currencyInfo.icon_path
  if self.AsyncLoadHandle1 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle1)
    self.AsyncLoadHandle1 = nil
  end
  if self.AsyncLoadHandle2 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle2)
    self.AsyncLoadHandle2 = nil
  end
  self.AsyncLoadHandle1 = _SP.LoadManager:AsyncLoadAsset(iconPath, self, self.OnLoadHeadIcon, {
    self.WidgetBP.Btn_Light_1.Icon_Currency,
    iconPath
  }, "Popup")
  self.AsyncLoadHandle2 = _SP.LoadManager:AsyncLoadAsset(iconPath, self, self.OnLoadHeadIcon, {
    self.WidgetBP.Btn_Light_2.Icon_Currency,
    iconPath
  }, "Popup")
end

function c_UMG_BW_WPU_RedeemPopup:OnLoadHeadIcon(DeleID, image, Widget, iconPath, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_BW_WPU_RedeemPopup:OnLoadHeadIcon load failed, iconPath=%s, ErrorCode=%s", tostring(iconPath), tostring(ErrorCode))
    return
  end
  if image and Widget then
    Widget:SetBrushFromTexture(image)
  else
    _SP.Logger.LogError("c_UMG_BW_WPU_RedeemPopup:OnLoadHeadIcon image or Widget is nil, iconPath=%s", tostring(iconPath))
  end
end

function c_UMG_BW_WPU_RedeemPopup:SetShowStaminaCurrency()
  local showItemID = self.RedeemRewardSystem:GetStaminaShowItemID()
  if nil == showItemID then
    _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup:SetShowStaminaCurrency showItemID is nil, StaminaType=%s", tostring(self.RedeemRewardSystem:GetStaminaType()))
    return
  end
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup:UpdateCurrencyList CurrencyController is nil!!!")
    return
  end
  local CurrencyInfoList = {
    {ItemID = showItemID, bShowAddButton = true}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_BW_WPU_RedeemPopup:SetHideStaminaCurrency()
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_BW_WPU_RedeemPopup:OnRewardItemListEntryInitialized(delegateID, Index, Widget)
  local rewardItemIndex = Index + 1
  local rewardInfo = self.RedeemUIInfo.Reward
  if not rewardInfo then
    return
  end
  local rewardItemInfo = rewardInfo[rewardItemIndex]
  if not rewardItemInfo then
    return
  end
  local itemCountStr = rewardItemInfo.item_amount and rewardItemInfo.item_amount > 0 and tostring(rewardItemInfo.item_amount) or nil
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, rewardItemInfo.item_id, itemCountStr, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if self.RewardItemClickHandles[rewardItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemClickHandles[rewardItemIndex])
  end
  self.RewardItemClickHandles[rewardItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, rewardItemIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_BW_WPU_RedeemPopup:OnRewardItemListEntryReleased()
  local num = self.WidgetBP.UniFallView_Item:GetListItems()
  for i = 1, num do
    local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if not Widget and self.RewardItemClickHandles[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemClickHandles[i])
      self.RewardItemClickHandles[i] = nil
    end
  end
end

function c_UMG_BW_WPU_RedeemPopup:OnRewardItemClicked(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local rewardInfo = self.RedeemUIInfo.Reward or {}
  local rewardItemInfo = rewardInfo[Index]
  if not rewardItemInfo then
    return
  end
  local itemListIds = {}
  for i = 1, #rewardInfo do
    itemListIds[#itemListIds + 1] = rewardInfo[i].item_id
  end
  if not self.RedeemRewardSystem:CheckItemIsValid(rewardItemInfo.item_id) then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget("\229\189\147\229\137\141\233\129\147\229\133\183ID\228\184\141\229\173\152\229\156\168\239\188\129")
    return
  end
  PopupSystem:OnShowPropsTips({ItemListIds = itemListIds, CurClickIndex = Index})
end

function c_UMG_BW_WPU_RedeemPopup:ButtonRateConfirmOnClicked()
  local RewardRate = self.RedeemRewardSystem:GetRewardRate()
  self:ButtonConfirmOnClicked(RewardRate)
end

function c_UMG_BW_WPU_RedeemPopup:ButtonConfirmOnClicked(RewardRate)
  RewardRate = RewardRate or 1
  local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not WantedPosterSettlement_SubModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup : WantedPosterSettlement_SubModule is nil")
    return
  end
  if not self.RedeemRewardSystem:IsStaminaEnough(RewardRate) then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
    return
  end
  local EntryID = self.RedeemRewardSystem:GetEntryID()
  WantedPosterSettlement_SubModule:RequestWPStaminaExchange(EntryID, RewardRate)
end

function c_UMG_BW_WPU_RedeemPopup:ButtonCancelOnClicked()
  local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not WantedPosterSettlement_SubModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup : WantedPosterSettlement_SubModule is nil")
    return
  end
  WantedPosterSettlement_SubModule:CloseWPStaminaExchangePopup(false)
end

function c_UMG_BW_WPU_RedeemPopup:ButtonCloseOnClicked()
  local WantedPosterSettlement_SubModule = self:GetOtherSubModule("WantedPosterSettlement")
  if not WantedPosterSettlement_SubModule then
    _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup : WantedPosterSettlement_SubModule is nil")
    return
  end
  WantedPosterSettlement_SubModule:CloseWPStaminaExchangePopup(false)
end

function c_UMG_BW_WPU_RedeemPopup:RefreshOptionalAwardCostShow()
  local CurrStamina = _SP.NetWork:GetStaminaCur()
  local _, OptionalAwardCost = self.RedeemRewardSystem:GetShowRewardTips()
  self.WidgetBP.Btn_Light_1:WBPSetState(CurrStamina < OptionalAwardCost and 1 or 0)
  local Rate = self.RedeemRewardSystem:GetRewardRate()
  if Rate and Rate > 1 then
    OptionalAwardCost = OptionalAwardCost * Rate
    self.WidgetBP.Btn_Light_2:WBPSetState(CurrStamina < OptionalAwardCost and 1 or 0)
  end
end

function c_UMG_BW_WPU_RedeemPopup:OnMultiRewardActivityDataUpdate(MultiRewardActivityPlayType, TargetID, Data, ErrorCode)
  if not MultiRewardActivityPlayType or MultiRewardActivityPlayType ~= _SP.DataManager.DataEnumTypeConfig.MultiRewardActivityPlayType.Wanted then
    return
  end
  self.MultiRewardActivityData = nil
  if ErrorCode and 0 == ErrorCode and Data then
    self.MultiRewardActivityData = Data
  end
  self:UpdateActivityTips()
end

function c_UMG_BW_WPU_RedeemPopup:UpdateActivityTips()
  self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not self.MultiRewardActivityData then
    return
  end
  self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local ShowStr = _SP.FormatMultiRewardActivityTips(self.MultiRewardActivityData.CountType, self.MultiRewardActivityData.RemainCount, self.MultiRewardActivityData.Count)
  self.WidgetBP.Umg_MultipleReward.Text_Limited:SetText(ShowStr)
end

return c_UMG_BW_WPU_RedeemPopup
