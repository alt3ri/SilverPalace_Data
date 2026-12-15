local c_UMG_Common_CurrencyList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_CurrencyList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CurrencyTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RuleTip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RuleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RuleSwitchIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RuleTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.popupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  self.OnCoinNumChangeHandle = {}
  self.bindHovered = {}
  self.binds = {}
  self.bind = {}
  self.bindUnHovered = {}
  self.isShowTips = false
  self.currencyTypeList = {}
  self.currencyCallbackList = {}
  self.StaminaProxyChangeHandles = {}
  self.bindLoad = {}
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.currencyListItemContextID = 0
  self:SetWidgetLuaBindingValue("CurrencyTip", "<InputTypeOnly Type=\"Gamepad\"><img id=\"Gamepad_RightThumbstick\"/></InputTypeOnly>")
end

function c_UMG_Common_CurrencyList:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:OnHidden()
end

function c_UMG_Common_CurrencyList:OnShowListCurrency(CurrencyTypeList)
  self.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:ResetCurremcyList()
  local itemIDs = {}
  for _, v in pairs(CurrencyTypeList) do
    if v ~= _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      itemIDs[#itemIDs + 1] = self:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(v)
    else
      itemIDs[#itemIDs + 1] = v
    end
  end
  for _, v in ipairs(itemIDs) do
    self.currencyTypeList[#self.currencyTypeList + 1] = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(v)
  end
  for _, v in pairs(CurrencyTypeList) do
    if v ~= _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      self.OnCoinNumChangeHandle[v] = _SP.NetWork:GetMoneyDelegate(v):Register(self, self.OnUpdataCurCoin)
    end
  end
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnShowCurStamina)
  self:OnShowCurrencyList()
end

function c_UMG_Common_CurrencyList:OnShowListCurrencyWithCallback(CurrencyTypeList)
  self:ResetCurremcyList()
  self.WidgetBP.SizeBox_ListCurrency:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local itemIDs = {}
  for _, v in pairs(CurrencyTypeList) do
    if not v.currencyType then
      _SP.Logger.LogError("c_UMG_Common_CurrencyList:OnShowListCurrencyWithCallback() v.currencyType is nil")
      return
    end
    if v ~= _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      itemIDs[#itemIDs + 1] = self:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(v.currencyType)
    else
      itemIDs[#itemIDs + 1] = v.currencyType
    end
  end
  for _, v in ipairs(itemIDs) do
    self.currencyTypeList[#self.currencyTypeList + 1] = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(v)
  end
  for _, v in pairs(CurrencyTypeList) do
    if v.currencyType ~= _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      self.OnCoinNumChangeHandle[v.currencyType] = _SP.NetWork:GetMoneyDelegate(v.currencyType):Register(self, self.OnUpdataCurCoin)
    end
  end
  self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnShowCurStamina)
  for _, v in pairs(CurrencyTypeList) do
    self.currencyCallbackList[#self.currencyCallbackList + 1] = v
  end
  self:OnShowCurrencyList()
end

function c_UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs(CurrencyItemList)
  if not CurrencyItemList then
    _SP.Logger.LogError("c_UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs() CurrencyItemList is nil")
    return
  end
  self:ResetCurremcyList()
  for _, v in ipairs(CurrencyItemList) do
    if not v.currencyID then
      _SP.Logger.LogError("c_UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs() v.currencyID is nil")
      return
    end
    local ItemData = self:GetOtherSubModule("ItemTableReader"):GetItemInfoById(v.currencyID)
    if ItemData then
      self.currencyTypeList[#self.currencyTypeList + 1] = ItemData
      self.currencyCallbackList[#self.currencyCallbackList + 1] = v
    else
      _SP.Logger.LogError("c_UMG_Common_CurrencyList:OnShowListCurrencyByItemIDs() item data is nil, CurrencyID: %s", tostring(v.currencyID))
    end
  end
  local bNeedBagItemChangeDelegate = false
  for index, itemData in ipairs(self.currencyTypeList) do
    local callbackData = self.currencyCallbackList[index]
    if callbackData and callbackData.StaminaType then
      self:BindStaminaProxyChanged(index, callbackData.StaminaType)
    elseif itemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddStamina then
      self.OnStaminaCurChangeBindID = _SP.NetWork:RegisterStaminaCurChangeDelegate(self, self.OnShowCurStamina)
    elseif itemData.UseType == _SP.DataManager.DataEnumTypeConfig.UseEffectType.AddCoin then
      local moneyType = self:GetOtherSubModule("ItemTableReader"):GetItemMoneyType(itemData.ItemID)
      self.OnCoinNumChangeHandle[moneyType] = _SP.NetWork:GetMoneyDelegate(moneyType):Register(self, self.OnUpdataCurCoin)
    else
      bNeedBagItemChangeDelegate = true
    end
  end
  if bNeedBagItemChangeDelegate then
    self.itemChangeHandle = self.PlayerDetailDataModule:RegisterOnBagItemChanged(self, self.OnItemDataChanged)
  end
  self:OnShowCurrencyList()
end

function c_UMG_Common_CurrencyList:OnShowCurrencyList()
  self:UnBindBtnDelegate()
  if not self.entryInitHandle then
    self.entryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.ListCurrency.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  end
  self:CheckFocusClickByListCurrencyNum()
  local len = _SP.SPUtil.CountTableNum(self.currencyTypeList)
  local listLen = self.WidgetBP.ListCurrency:GetListItems()
  if listLen > 0 then
    if len ~= listLen then
      self.WidgetBP.ListCurrency:BP_ResetItems(len)
    else
      self.WidgetBP.ListCurrency:ResetAllItems()
    end
  else
    self.WidgetBP.ListCurrency:BP_SetListItems(len)
  end
  self:BindGamepadInput()
end

function c_UMG_Common_CurrencyList:OnShowRuleBtn(FeatureKey, RuleTextID, RuleTipID)
  if not FeatureKey then
    return
  end
  self.WidgetBP.UMG_Common_Rule_Btn:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.BindRuleBtn then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtn)
    self.BindRuleBtn = nil
  end
  if self.BindRuleBtnHover then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtnHover)
    self.BindRuleBtnHover = nil
  end
  if self.BindRuleBtnUnHovered then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtnUnHovered)
    self.BindRuleBtnUnHovered = nil
  end
  self.BindRuleBtn = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Rule_Btn.Btn_Info_Cilck.OnClicked, self, self.OnBindRuleBtnEvent, FeatureKey)
  self.BindRuleBtnHover = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Rule_Btn.Btn_Info_Cilck.OnHovered, self, self.OnRuleBtnHovered, true)
  self.BindRuleBtnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Rule_Btn.Btn_Info_Cilck.OnHovered, self, self.OnRuleBtnHovered, false)
  if RuleTextID then
    self:SetWidgetLuaBindingLocalizedText("RuleText", RuleTextID)
  else
    self:SetWidgetLuaBindingLocalizedText("RuleText", 1011400005)
  end
  if RuleTipID then
    self:SetWidgetLuaBindingLocalizedText("RuleTip", RuleTipID)
  else
    self:SetWidgetLuaBindingLocalizedText("RuleTip", 1080100018)
  end
  if not self.InputDeviceChangedHandle then
    self:BindGamepadInput()
  end
  self:CheckFocusClickByListCurrencyNum()
end

function c_UMG_Common_CurrencyList:OnBindRuleBtnEvent(DelegateID, FeatureKey)
  local PopupModule = self:GetOtherSubModule("Popup")
  if PopupModule and PopupModule.BroadcastCurrencyListRuleBtnClicked then
    PopupModule:BroadcastCurrencyListRuleBtnClicked(FeatureKey)
  end
  local FeatrueInfoModule = self:GetOtherSubModule("FeatureInfo")
  if FeatrueInfoModule then
    FeatrueInfoModule:ShowFeatureInfo(FeatureKey)
  end
end

function c_UMG_Common_CurrencyList:OnRuleBtnHovered(bHovered)
  self.bRuleBtnHovered = bHovered
end

function c_UMG_Common_CurrencyList:OnHiddenRuleBtn()
  if self.BindRuleBtn then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtn)
    self.BindRuleBtn = nil
  end
  if self.BindRuleBtnHover then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtnHover)
    self.BindRuleBtnHover = nil
  end
  if self.BindRuleBtnUnHovered then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindRuleBtnUnHovered)
    self.BindRuleBtnUnHovered = nil
  end
  self.WidgetBP.UMG_Common_Rule_Btn:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:CheckFocusClickByListCurrencyNum()
end

function c_UMG_Common_CurrencyList:OnShow()
end

function c_UMG_Common_CurrencyList:OnUpdataCurCoin(curCoinNum, LastCoinNum, moneyType)
  local index = 0
  if not self.currencyTypeList or _SP.SPUtil.CountTableNum(self.currencyTypeList) <= 0 then
    return
  end
  local moneyItemID = self:GetOtherSubModule("ItemTableReader"):GetMoneyItemID(moneyType)
  for k, v in pairs(self.currencyTypeList) do
    if v.ItemID == moneyItemID then
      index = k
    end
  end
  local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
  if widget and widget.TextBlock_StaminaNum then
    widget.TextBlock_StaminaNum:SetText(curCoinNum)
  end
end

function c_UMG_Common_CurrencyList:OnShowCurStamina(curStamina)
  if not self.currencyTypeList or _SP.SPUtil.CountTableNum(self.currencyTypeList) <= 0 then
    return
  end
  for k, v in pairs(self.currencyTypeList) do
    if v.ItemID == _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
      fullStamina = fullStamina or 999
      if curStamina == fullStamina then
        self.popupStaminaSystem:OnSetIsTickShowTime(false)
        self.ViewModel:SetWidgetLuaBindingValueNoControllerID("StaminaTipsTypeIndex", 1)
      end
      local staminaNum = curStamina .. "/" .. fullStamina
      local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(k - 1)
      if widget and widget.TextBlock_StaminaNum then
        widget.TextBlock_StaminaNum:SetText(staminaNum)
      end
    end
  end
end

function c_UMG_Common_CurrencyList:OnItemDataChanged(ItemDataList)
  local index = {}
  if not self.currencyTypeList or _SP.SPUtil.CountTableNum(self.currencyTypeList) <= 0 then
    return
  end
  for k, v in pairs(self.currencyTypeList) do
    local callbackData = self.currencyCallbackList[k]
    if not callbackData or not callbackData.StaminaType then
      for _, v2 in pairs(ItemDataList) do
        if v.ItemID == v2.ItemID then
          index[#index + 1] = k
        end
      end
    end
  end
  for _, v in pairs(index) do
    local itemNum = self.PlayerDetailDataModule:GetItemCount(self.currencyTypeList[v].ItemID)
    local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(v - 1)
    if widget and widget.TextBlock_StaminaNum then
      widget.TextBlock_StaminaNum:SetText(itemNum)
    end
  end
end

function c_UMG_Common_CurrencyList:ChangeTipState(widget)
  self.isShowTips = not self.isShowTips
  if self.isShowTips then
    widget.FrameTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.FrameTip:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_CurrencyList:OnEntryInitialized(DelegateID, i, widget)
  i = i + 1
  if widget then
    if widget.Image_Hover then
      widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.bind[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bind[i])
    end
    self.bind[i] = nil
    if widget.Button_AddCurrency and widget.Button_AddCurrency.OnClicked then
      self.bind[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_AddCurrency.OnClicked, self, self.OnClickedAddButton, i)
    end
    if self.binds[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.binds[i])
    end
    self.binds[i] = nil
    if self.bindHovered[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindHovered[i])
    end
    self.bindHovered[i] = nil
    if self.bindUnHovered[i] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.bindUnHovered[i])
    end
    self.bindUnHovered[i] = nil
    self.binds[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_SelectCurrency.OnClicked, self, self.OnClickedButtonItem, i, widget)
    self.bindHovered[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_SelectCurrency.OnHovered, self, self.OnHoveredButtonItem, i)
    self.bindUnHovered[i] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(widget.Button_SelectCurrency.OnUnhovered, self, self.OnUnHoveredButtonItem, i)
    local itemData = self.currencyTypeList[i]
    local callbackData = self.currencyCallbackList[i]
    if itemData then
      if itemData.ItemID == _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
        widget.Button_AddCurrency:SetVisibility(UE.ESlateVisibility.Visible)
        local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
        if not fullStamina then
          fullStamina = 999
          _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnEntryInitialized", "stamina_regen_max is nil")
        end
        local curStamina = self.popupStaminaSystem:OnGetCurStamina()
        if curStamina == fullStamina then
          self.popupStaminaSystem:OnSetIsTickShowTime(false)
          self.ViewModel:SetWidgetLuaBindingValueNoControllerID("StaminaTipsTypeIndex", 1)
        end
        local staminaNum = curStamina .. "/" .. fullStamina
        if widget.TextBlock_StaminaNum then
          widget.TextBlock_StaminaNum:SetText(staminaNum)
        end
        if widget.FrameTip then
          widget.FrameTip:SetVisibility(UE.ESlateVisibility.Collapsed)
          local WBP_Common_Strength_Tip = self.ViewModel:GetWidgetLuaObject("WBP_Common_Strength_Tip")
          _SP.UIUtil.AddChildToPanel(widget.FrameTip, self.WidgetBP, self.ControllerID, WBP_Common_Strength_Tip.WidgetBP, WBP_Common_Strength_Tip.ControllerID)
          self.ViewModel:OpenWidget("WBP_Common_Strength_Tip")
          widget.FrameTip:AddChild(WBP_Common_Strength_Tip.WidgetBP)
          WBP_Common_Strength_Tip:OnShowTIps()
        else
          _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnEntryInitialized", "FrameTip is nil")
        end
      elseif callbackData and callbackData.StaminaType then
        if widget.FrameTip then
          widget.FrameTip:SetVisibility(UE.ESlateVisibility.Collapsed)
        else
          _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnEntryInitialized", "FrameTip is nil")
        end
        if callbackData.isShowAdd then
          widget.Button_AddCurrency:SetVisibility(UE.ESlateVisibility.Visible)
        else
          widget.Button_AddCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        self:RefreshStaminaProxyCurrencyText(i)
      else
        if widget.FrameTip then
          widget.FrameTip:SetVisibility(UE.ESlateVisibility.Collapsed)
        else
          _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnEntryInitialized", "FrameTip is nil")
        end
        local MoneyCallbackType = self.currencyCallbackList[i]
        if MoneyCallbackType and MoneyCallbackType.isShowAdd then
          widget.Button_AddCurrency:SetVisibility(UE.ESlateVisibility.Visible)
        else
          widget.Button_AddCurrency:SetVisibility(UE.ESlateVisibility.Collapsed)
        end
        local CoinCount = self.PlayerDetailDataModule:GetItemCount(itemData.ItemID)
        if widget.TextBlock_StaminaNum then
          widget.TextBlock_StaminaNum:SetText(CoinCount)
        end
      end
      local iconPath = itemData.Icon
      self.IconLoader:LoadIcon(iconPath, self, self.OnLoadIcon, i)
    end
    _SP.UIManager:SetNavigationContextId(widget, self.currencyListItemContextID, false)
  end
end

function c_UMG_Common_CurrencyList:OnClickedAddButton(DeleID, index)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if self.currencyTypeList[index].ItemID == _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
    _SP.SystemFunctionController:SwitchGroupByUserOperation("CommonStamina", {
      StaminaType = _SP.DataManager.DataEnumTypeConfig.StaminaType.Common
    }, "StaminaExchangeUI")
  elseif self.currencyTypeList[index] and self.currencyTypeList[index].ItemID == ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond) then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup and Popup.ShowCommonItemExchangePopup then
      Popup:ShowCommonItemExchangePopup({
        SourceItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond),
        TargetItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond),
        OnExchangeFail = self.OnRMBToBindExchangeFail,
        LuaObject = self
      })
    end
  elseif self.currencyCallbackList[index] and self.currencyCallbackList[index].isShowAdd then
    local LuaObj = self.currencyCallbackList[index].luaObject
    local LuaFunc = self.currencyCallbackList[index].Callback
    local args = self.currencyCallbackList[index].args or {}
    if LuaObj and LuaFunc then
      LuaFunc(LuaObj, args)
    end
  end
end

function c_UMG_Common_CurrencyList:OnClickedButtonItem(DeleID, index, widget)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() and self.isShowTips then
    self:OnClickedAddButton(_, index)
    self:ChangeTipState(widget)
    return
  end
  if self.currencyTypeList[index].ItemID == _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
    self:ChangeTipState(widget)
    self:OnShowStaminaTips()
  elseif self.currencyTypeList[index] and self.currencyTypeList[index].ItemID == ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond) and self.currencyCallbackList[index].isShowAdd then
    local Popup = self:GetOtherSubModule("Popup")
    if Popup and Popup.ShowCommonItemExchangePopup then
      Popup:ShowCommonItemExchangePopup({
        SourceItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond),
        TargetItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.BindDiamond),
        OnExchangeFail = self.OnRMBToBindExchangeFail,
        LuaObject = self
      })
    end
  elseif self.currencyCallbackList[index] then
    local LuaObj = self.currencyCallbackList[index].luaObject
    local LuaFunc = self.currencyCallbackList[index].Callback
    local args = self.currencyCallbackList[index].args or {}
    if LuaObj and LuaFunc then
      LuaFunc(LuaObj, args)
    end
  else
    self:OnCurrencyClicked(index)
  end
end

function c_UMG_Common_CurrencyList:OnRMBToBindExchangeFail()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:OnRMBToBindExchangeFail Popup is nil")
    return
  end
  local SourceItemName = ""
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  if ItemTableReader then
    local SourceItemID = ItemTableReader:GetMoneyItemID(_SP.DataManager.DataEnumTypeConfig.MoneyType.RMBDiamond)
    local SourceItemData = ItemTableReader:GetItemInfoById(SourceItemID)
    if SourceItemData then
      local NameID = SourceItemData.NameID or SourceItemData.Name
      if NameID then
        SourceItemName = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
      end
    end
  end
  local args = {
    title = _SP.MultiLanguageManager:GetLanguageTransData(1010700182),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(1010700230, nil, SourceItemName),
    confirmCallBack = self.OnGoToRecharge,
    cancelCallBack = function()
    end,
    luaObject = self
  }
  Popup:OnOpenDialog(args)
end

function c_UMG_Common_CurrencyList:OnGoToRecharge()
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
    nil
  }, false)
end

function c_UMG_Common_CurrencyList:OnShowStaminaTips()
  self.popupStaminaSystem:OnSetIsTickTime(self.isShowTips)
  local curStamina = self.popupStaminaSystem:OnGetCurStamina()
  if curStamina < _SP.NetWork.ServerGlobalConfig.stamina_regen_max then
    self.popupStaminaSystem:OnSetIsTickShowTime(self.isShowTips)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("StaminaTipsTypeIndex", 0)
    self.popupStaminaSystem:UpdateStaminaTime()
    local curStaminaFullTime = self.popupStaminaSystem:OnGetCurStaminaFullTime()
    local curStaminaRecovereTimeStamp = self.popupStaminaSystem:OnGetCurStaminaRecoverTime()
    local WBP_Common_Strength_Tip = self.ViewModel:GetWidgetLuaObject("WBP_Common_Strength_Tip")
    WBP_Common_Strength_Tip:OnShowCurStaminaTime(curStaminaRecovereTimeStamp, curStaminaFullTime)
  else
    self.popupStaminaSystem:OnSetIsTickShowTime(false)
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("StaminaTipsTypeIndex", 1)
  end
end

function c_UMG_Common_CurrencyList:OnHoveredButtonItem(DelegateID, index)
  local buttonItem = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
  if not buttonItem or 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
  else
    buttonItem.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.HoverItemIndex = index
end

function c_UMG_Common_CurrencyList:OnUnHoveredButtonItem(DelegateID, index)
  local buttonItem = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
  if not buttonItem or 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
  else
    buttonItem.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_Common_CurrencyList:OnCurrencyClicked(index)
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList : Popup is nil")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList : PlayerDetailDataModule is nil")
    return
  end
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local itemIDs = {}
  for _, v in pairs(self.currencyTypeList) do
    itemIDs[#itemIDs + 1] = v.ItemID
  end
  local args = {ItemListIds = itemIDs, CurClickIndex = index}
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_Common_CurrencyList:OnLoadIcon(image, index)
  local Widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
  if image and Widget then
    Widget.Image_Icon_Currency:SetBrushFromTexture(image)
  end
end

function c_UMG_Common_CurrencyList:OnHidden()
  self:ResetCurremcyList()
  self:UnBindDelegate()
  self.bNavigation = false
  self.LastNavigationID = nil
  self:OnHiddenRuleBtn()
end

function c_UMG_Common_CurrencyList:UnBindDelegate()
  if self.entryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.entryInitHandle)
    self.entryInitHandle = nil
  end
  for _, v in pairs(self.bindLoad) do
    _SP.LoadManager:ReleaseLoadHandle(v)
  end
  self.bindLoad = {}
  self:UnBindBtnDelegate()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_Common_CurrencyList:UnBindBtnDelegate()
  for _, v in pairs(self.bind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.bind = {}
  if _SP.SPUtil.CountTableNum(self.binds) > 0 then
    for i, v in pairs(self.binds) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.binds = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindHovered) > 0 then
    for i, v in pairs(self.bindHovered) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.bindHovered = {}
  end
  if _SP.SPUtil.CountTableNum(self.bindUnHovered) > 0 then
    for i, v in pairs(self.bindUnHovered) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.bindUnHovered = {}
  end
end

function c_UMG_Common_CurrencyList:ResetCurremcyList()
  for i = 1, #self.currencyTypeList do
    local itemData = self.currencyTypeList[i]
    if itemData and itemData.ItemID == _SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina then
      local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(i - 1)
      if widget and widget.FrameTip then
        local WBP_Common_Strength_Tip = self.ViewModel:GetWidgetLuaObject("WBP_Common_Strength_Tip")
        if WBP_Common_Strength_Tip then
          _SP.UIUtil.RemoveChildFromPanel(widget.FrameTip, WBP_Common_Strength_Tip.WidgetBP, WBP_Common_Strength_Tip.ControllerID)
        end
      end
    end
  end
  self.currencyTypeList = {}
  self.currencyCallbackList = {}
  self.popupStaminaSystem:OnSetIsTickTime(false)
  self.isShowTips = false
  if self.OnStaminaCurChangeBindID then
    _SP.NetWork:UnRegisterStaminaCurChangeDelegate(self.OnStaminaCurChangeBindID)
    self.OnStaminaCurChangeBindID = nil
  end
  if _SP.SPUtil.CountTableNum(self.OnCoinNumChangeHandle) > 0 then
    for i, v in pairs(self.OnCoinNumChangeHandle) do
      _SP.NetWork:GetMoneyDelegate(i):UnRegister(v)
    end
    self.OnCoinNumChangeHandle = {}
  end
  if self.itemChangeHandle then
    self.PlayerDetailDataModule:UnRegisterOnBagItemChanged(self.itemChangeHandle)
    self.itemChangeHandle = nil
  end
  self:UnBindStaminaProxyChanged()
  self.ViewModel:CloseWidget("WBP_Common_Strength_Tip")
end

function c_UMG_Common_CurrencyList:BindStaminaProxyChanged(index, staminaType)
  local staminaExchange = self:GetOtherSubModule("StaminaExchange")
  local proxy = staminaExchange and staminaExchange:GetStaminaProxy(staminaType, true)
  if nil == proxy then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:BindStaminaProxyChanged stamina proxy is nil, StaminaType=%s", tostring(staminaType))
    return
  end
  local bindId = proxy:RegisterChangedDelegate(self, self.OnStaminaProxyChanged, index)
  self.StaminaProxyChangeHandles = self.StaminaProxyChangeHandles or {}
  self.StaminaProxyChangeHandles[#self.StaminaProxyChangeHandles + 1] = {proxy = proxy, bindId = bindId}
end

function c_UMG_Common_CurrencyList:UnBindStaminaProxyChanged()
  if self.StaminaProxyChangeHandles ~= nil then
    for _, handleInfo in ipairs(self.StaminaProxyChangeHandles) do
      if nil ~= handleInfo.proxy and nil ~= handleInfo.bindId then
        handleInfo.proxy:UnRegisterChangedDelegate(handleInfo.bindId)
      end
    end
  end
  self.StaminaProxyChangeHandles = {}
end

function c_UMG_Common_CurrencyList:OnStaminaProxyChanged(staminaCurrent, staminaBefore, index)
  self:RefreshStaminaProxyCurrencyText(index)
end

function c_UMG_Common_CurrencyList:RefreshStaminaProxyCurrencyText(index)
  local callbackData = self.currencyCallbackList[index]
  if nil == callbackData or nil == callbackData.StaminaType then
    return
  end
  if nil == self.WidgetBP or nil == self.WidgetBP.ListCurrency then
    return
  end
  local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
  if nil == widget or nil == widget.TextBlock_StaminaNum then
    return
  end
  local staminaExchange = self:GetOtherSubModule("StaminaExchange")
  local proxy = staminaExchange and staminaExchange:GetStaminaProxy(callbackData.StaminaType, true)
  if nil == proxy then
    _SP.Logger.LogWarn("c_UMG_Common_CurrencyList:RefreshStaminaProxyCurrencyText stamina proxy is nil, StaminaType=%s", tostring(callbackData.StaminaType))
    return
  end
  widget.TextBlock_StaminaNum:SetText(string.format("%d/%d", proxy:GetCurrentCount() or 0, proxy:GetRecoverCapacity() or 0))
end

function c_UMG_Common_CurrencyList:BindGamepadInput()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_Common_CurrencyList:OnInputDeviceChanged(deviceType)
  if 2 ~= deviceType then
    self:SetWidgetLuaBindingValue("CurrencyVisibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("CurrencyVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
    if self.bNavigation then
      _SP.UIManager:ResetAllNavigation()
      _SP.UIManager:ReArriveCurrentNavigationView()
      self.LastNavigationID = nil
      self.bNavigation = false
    end
  end
end

function c_UMG_Common_CurrencyList:OnCurrencyListFocusStateChanged(bFocus)
  if bFocus then
    if self.LastNavigationID then
      return
    end
    self.LastNavigationID = _SP.UIManager:GetCurrentNavigationItemID()
    _SP.UIManager:ResetCurrentNavigationView(true)
    if self.BindRuleBtn then
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UMG_Common_Rule_Btn.Btn_Info_Cilck)
    else
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.ListCurrency, 0)
    end
  else
    if self.HoverItemIndex then
      local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(self.HoverItemIndex - 1)
      if widget then
        widget.FrameFocus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    if self.bRuleBtnHovered then
      self.WidgetBP.UMG_Common_Rule_Btn.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.bRuleBtnHovered = false
    end
  end
end

function c_UMG_Common_CurrencyList:GamepadKeyBPressed()
  if self.isShowTips then
    local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(self.HoverItemIndex - 1)
    if widget then
      self:ChangeTipState(widget)
    end
  else
    self:OnCurrencyListFocusStateChanged(false)
    local bNavigationScucess = false
    if self.LastNavigationID and -1 ~= self.LastNavigationID then
      bNavigationScucess = _SP.UIManager:NavigationToItem(self.LastNavigationID)
    end
    if not bNavigationScucess then
      _SP.UIManager:ResetCurrentNavigationView()
    end
    self.LastNavigationID = nil
    self.bNavigation = false
  end
end

function c_UMG_Common_CurrencyList:CheckFocusClickByListCurrencyNum()
  local currencyTypeCount = _SP.SPUtil.CountTableNum(self.currencyTypeList)
  local bShowListItem = currencyTypeCount >= 1 and self.WidgetBP.SizeBox_ListCurrency:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  local bShowBtnRule = self.WidgetBP.UMG_Common_Rule_Btn:GetVisibility() ~= UE.ESlateVisibility.Collapsed
  
  local function changeListItemContextID()
    local listLen = self.WidgetBP.ListCurrency:GetListItems()
    for index = 1, listLen do
      local widget = self.WidgetBP.ListCurrency:GetEntryWidgetFromItem(index - 1)
      if widget then
        _SP.UIManager:SetNavigationContextId(widget, self.currencyListItemContextID, false)
      end
    end
  end
  
  if bShowListItem and bShowBtnRule then
    self.currencyListItemContextID = 0
    changeListItemContextID()
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Rule_Btn, 0, false)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
  elseif bShowListItem then
    self.currencyListItemContextID = 1
    if currencyTypeCount > 1 then
      self.currencyListItemContextID = 0
    end
    changeListItemContextID()
    local contextID = currencyTypeCount > 1 and 0 or 1
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, contextID, false)
  elseif bShowBtnRule then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Rule_Btn, 1, false)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false)
  else
    self.currencyListItemContextID = 0
    changeListItemContextID()
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false)
  end
end

return c_UMG_Common_CurrencyList
