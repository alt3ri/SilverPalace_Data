local c_UMG_RedeemRewardMain = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RedeemRewardMain:OnInitialize()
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
    Btn_Light_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.RedeemRewardSystem = self.ParentSubModule.SubSystems.RedeemRewardSystem
  self.popup = self:GetOtherSubModule("Popup")
  self.UniFallViewRewardItemListHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardItemListEntryInitialized)
  self.UniFallViewRewardItemListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnRewardItemListEntryReleased)
  self.OnStaminaCurChangeBindID = nil
  self.OnStaminaProxyChangeBindID = nil
  self.BoundStaminaProxy = nil
  self.RedeemUIInfo = {}
  self.RewardItemClickHandles = {}
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_WBPText", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_Key_Console_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_1_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_2_Key_Console_WBPText", 1000001004)
  self.WidgetBinding.Btn_Dark_SizeBox_Currency_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_RedeemRewardMain:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewRewardItemListHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewRewardItemListReleaseHandle)
  self:UnBindStaminaChanged()
  if self.AsyncLoadHandle1 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle1)
    self.AsyncLoadHandle1 = nil
  end
  if self.AsyncLoadHandle2 then
    _SP.LoadManager:ReleaseLoadHandle(self.AsyncLoadHandle2)
    self.AsyncLoadHandle2 = nil
  end
  for k, v in pairs(self.RewardItemClickHandles) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RewardItemClickHandles = nil
  self:SetHideStaminaCurrency()
end

function c_UMG_RedeemRewardMain:OnShow()
  self:BindStaminaChanged()
  self:InitLocalizationText()
  self:UpdateCurrencyShow()
  self.RedeemUIInfo = self.RedeemRewardSystem:GetRedeemUIInfo()
  if self.RedeemUIInfo then
    local rewardInfo = self.RedeemUIInfo.Reward or {}
    self.WidgetBP.UniFallView_Item:BP_SetListItems(#rewardInfo)
  end
  self:SetShowStaminaCurrency()
  local OptionalAwardCost = self.RedeemRewardSystem:GetStaminaCost()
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
end

function c_UMG_RedeemRewardMain:InitLocalizationText()
  local TitleTransID = self.RedeemRewardSystem:GetTitleTransID()
  self:SetWidgetLuaBindingLocalizedText("UMG_Popup_Top_TextBlock_Title_Text", TitleTransID)
  local GetTipsTransID = self.RedeemRewardSystem:GetGetTipsTransID()
  self:SetWidgetLuaBindingLocalizedText("GetTips", GetTipsTransID)
  local GetDescTransID = self.RedeemRewardSystem:GetDescTransID()
  self:SetWidgetLuaBindingLocalizedText("Description", GetDescTransID)
  local ExchangeRewardTransID = self.RedeemRewardSystem:GetExchangeRewardTransID()
  self:SetWidgetLuaBindingLocalizedText("Btn_Light_1_WBPText", ExchangeRewardTransID)
  local CancelTransID = self.RedeemRewardSystem:GetCancelTransID()
  self:SetWidgetLuaBindingLocalizedText("Btn_Dark_WBPText", CancelTransID)
end

function c_UMG_RedeemRewardMain:OnHidden()
  self:UnBindStaminaChanged()
  self:SetHideStaminaCurrency()
end

function c_UMG_RedeemRewardMain:UpdateCurrencyShow()
  local currencyInfo = self.RedeemRewardSystem:GetCurrencyInfo()
  if not currencyInfo then
    _SP.Logger.LogError("c_UMG_RedeemRewardMain:UpdateCurrencyShow currencyInfo is nil")
    return
  end
  local iconPath = currencyInfo.icon_path
  if not iconPath then
    _SP.Logger.LogError("c_UMG_RedeemRewardMain:UpdateCurrencyShow iconPath is nil")
    return
  end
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

function c_UMG_RedeemRewardMain:OnLoadHeadIcon(DeleID, image, Widget, iconPath, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_RedeemRewardMain:OnLoadHeadIcon load failed, iconPath=%s, ErrorCode=%s", tostring(iconPath), tostring(ErrorCode))
    return
  end
  if image and Widget then
    Widget:SetBrushFromTexture(image)
  else
    _SP.Logger.LogError("c_UMG_RedeemRewardMain:OnLoadHeadIcon image or Widget is nil, iconPath=%s", tostring(iconPath))
  end
end

function c_UMG_RedeemRewardMain:SetShowStaminaCurrency()
  local showItemID = self.RedeemRewardSystem:GetStaminaShowItemID()
  if nil == showItemID then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain:SetShowStaminaCurrency showItemID is nil, StaminaType=%s", tostring(self.RedeemRewardSystem:GetStaminaType()))
    return
  end
  local CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Frame_Popup.UMG_Common_TopInfo_Group)
  if not CurrencyController then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain:UpdateCurrencyList CurrencyController is nil!!!")
    return
  end
  local CurrencyInfoList = {
    {ItemID = showItemID, bShowAddButton = true}
  }
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_RedeemRewardMain:OnClickStaminaCurrency()
  if self.RedeemRewardSystem == nil then
    return
  end
  _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
    StaminaType = self.RedeemRewardSystem:GetStaminaType()
  }, "StaminaExchangeUI")
end

function c_UMG_RedeemRewardMain:SetHideStaminaCurrency()
  if self.popup and self.bindCurrencyCreateHandle then
    self.popup:UnRegisterOnCurrencyCreateFinished(self.bindCurrencyCreateHandle)
    self.bindCurrencyCreateHandle = nil
    self.popup:OnDestroyCreatedUserWidget(self.WidgetName)
  end
end

function c_UMG_RedeemRewardMain:OnRewardItemListEntryInitialized(delegateID, Index, Widget)
  local rewardItemIndex = Index + 1
  local rewardInfo = self.RedeemUIInfo.Reward
  if not rewardInfo then
    return
  end
  local rewardItemInfo = rewardInfo[rewardItemIndex]
  if not rewardItemInfo then
    return
  end
  local Item_Amount = tonumber(rewardItemInfo.item_amount)
  local itemCountStr = Item_Amount and Item_Amount > 0 and tostring(rewardItemInfo.item_amount) or nil
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, rewardItemInfo.item_id, itemCountStr, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if self.RewardItemClickHandles[rewardItemIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemClickHandles[rewardItemIndex])
  end
  self.RewardItemClickHandles[rewardItemIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, rewardItemIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function c_UMG_RedeemRewardMain:OnRewardItemListEntryReleased()
  local num = self.WidgetBP.UniFallView_Item:GetListItems()
  for i = 1, num do
    local Widget = self.WidgetBP.UniFallView_Item:GetEntryWidgetFromItem(i - 1)
    if not Widget and self.RewardItemClickHandles[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardItemClickHandles[i])
      self.RewardItemClickHandles[i] = nil
    end
  end
end

function c_UMG_RedeemRewardMain:OnRewardItemClicked(DelegateID, Index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : Popup is nil")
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
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : Invalid item ID: " .. tostring(rewardItemInfo.item_id))
    return
  end
  PopupSystem:OnShowPropsTips({ItemListIds = itemListIds, CurClickIndex = Index})
end

function c_UMG_RedeemRewardMain:ButtonRateConfirmOnClicked()
  local RewardRate = self.RedeemRewardSystem:GetRewardRate()
  if not RewardRate or RewardRate <= 1 then
    RewardRate = 1
  end
  self:ButtonConfirmOnClicked(RewardRate)
end

function c_UMG_RedeemRewardMain:ButtonConfirmOnClicked(RewardRate)
  RewardRate = RewardRate or 1
  if not self.RedeemRewardSystem then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : RedeemRewardSystem is nil")
    return
  end
  if not self.RedeemRewardSystem:IsStaminaEnough(RewardRate) then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.RedeemRewardSystem:GetInsufficientToastTransID())
    end
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = self.RedeemRewardSystem:GetStaminaType()
    }, "StaminaExchangeUI")
    return
  end
  self.RedeemRewardSystem:TryDoExchangeCallback(RewardRate)
  self.RedeemRewardSystem:TryExitSystem()
end

function c_UMG_RedeemRewardMain:ButtonCancelOnClicked()
  if not self.RedeemRewardSystem then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : RedeemRewardSystem is nil")
    return
  end
  if self.RedeemRewardSystem.DontExitWhenClickCancelButton then
    self.RedeemRewardSystem:TryDoCancelCallback()
  else
    self.RedeemRewardSystem:TryDoCancelCallback()
    self.RedeemRewardSystem:TryExitSystem()
  end
end

function c_UMG_RedeemRewardMain:ButtonCloseOnClicked()
  if not self.RedeemRewardSystem then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : RedeemRewardSystem is nil")
    return
  end
  self.RedeemRewardSystem:TryDoCloseCallback()
  self.RedeemRewardSystem:TryExitSystem()
end

function c_UMG_RedeemRewardMain:TryExitSystem()
  if not self.RedeemRewardSystem then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain : RedeemRewardSystem is nil")
    return
  end
  self.RedeemRewardSystem:TryExitSystem()
end

function c_UMG_RedeemRewardMain:BindStaminaChanged()
  self:UnBindStaminaChanged()
  if self.RedeemRewardSystem == nil then
    return
  end
  if self.RedeemRewardSystem:GetStaminaType() == _SP.DataManager.DataEnumTypeConfig.StaminaType.Common then
    self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.RefreshOptionalAwardCostShow)
    return
  end
  local proxy = self.RedeemRewardSystem:GetStaminaProxy()
  if nil == proxy then
    _SP.Logger.LogWarn("c_UMG_RedeemRewardMain:BindStaminaChanged stamina proxy is nil, StaminaType=%s", tostring(self.RedeemRewardSystem:GetStaminaType()))
    return
  end
  self.OnStaminaProxyChangeBindID = proxy:RegisterChangedDelegate(self, self.RefreshOptionalAwardCostShow)
  self.BoundStaminaProxy = proxy
end

function c_UMG_RedeemRewardMain:UnBindStaminaChanged()
  if self.OnStaminaCurChangeBindID ~= nil then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
  if nil ~= self.BoundStaminaProxy and nil ~= self.OnStaminaProxyChangeBindID then
    self.BoundStaminaProxy:UnRegisterChangedDelegate(self.OnStaminaProxyChangeBindID)
  end
  self.BoundStaminaProxy = nil
  self.OnStaminaProxyChangeBindID = nil
end

function c_UMG_RedeemRewardMain:RefreshOptionalAwardCostShow()
  if self.RedeemRewardSystem == nil then
    return
  end
  local CurrStamina = self.RedeemRewardSystem:GetCurrentStaminaCount()
  local OptionalAwardCost = self.RedeemRewardSystem:GetStaminaCost()
  self.WidgetBP.Btn_Light_1:WBPSetState(CurrStamina < OptionalAwardCost and 1 or 0)
  local Rate = self.RedeemRewardSystem:GetRewardRate()
  if Rate and Rate > 1 then
    OptionalAwardCost = OptionalAwardCost * Rate
    self.WidgetBP.Btn_Light_2:WBPSetState(CurrStamina < OptionalAwardCost and 1 or 0)
  end
end

return c_UMG_RedeemRewardMain
