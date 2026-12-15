local SM_Common_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Popup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Popup/SMC_Common_Popup"):New()
SM_Common_Popup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Popup/SL_Common_Popup"):New()
SM_Common_Popup.SubPopupType = {
  Description = "UMG_Popup_Dialog",
  DescriptionDownload = "UMG_Popup_Description_Download",
  DescriptionPaymentDue = "UMG_Popup_Description_PaymentDue",
  DetailsLarge = "UMG_Common_Popup_Details_Large",
  DescriptionCountSelect = "UMG_Popup_CountSelect"
}
SM_Common_Popup.DefaultSubPopupType = "UMG_Popup_Dialog"

function SM_Common_Popup:OnConstruct(MainModuleConfig)
end

function SM_Common_Popup:OnInitialize(MainModuleConfig)
  self.handleCurrency = {}
  self.currencyControllerIDs = {}
  self.currencyLoadHandleIDs = {}
  self.UMG_Common_CurrencyList = {}
  self.OnCurrencyListRuleBtnClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "Popup")
end

function SM_Common_Popup:NeedAutoTickSystem()
  return true
end

function SM_Common_Popup:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
  if self.OnCurrencyListRuleBtnClickedDelegate ~= nil then
    self.OnCurrencyListRuleBtnClickedDelegate:RemoveAll()
    self.OnCurrencyListRuleBtnClickedDelegate = nil
  end
end

function SM_Common_Popup:RegisterOnCurrencyListRuleBtnClicked(LuaObject, Callback, ...)
  if self.OnCurrencyListRuleBtnClickedDelegate == nil then
    return -1
  end
  return self.OnCurrencyListRuleBtnClickedDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_Popup:UnRegisterOnCurrencyListRuleBtnClicked(BindID)
  if self.OnCurrencyListRuleBtnClickedDelegate ~= nil then
    self.OnCurrencyListRuleBtnClickedDelegate:UnRegister(BindID)
  end
end

function SM_Common_Popup:BroadcastCurrencyListRuleBtnClicked(FeatureKey)
  if self.OnCurrencyListRuleBtnClickedDelegate ~= nil then
    self.OnCurrencyListRuleBtnClickedDelegate:Broadcast(FeatureKey)
  end
end

function SM_Common_Popup:OpenComposeCreaturePopup(NewCreatureID, OldCreatureData)
  local PopupComposeSystem = self:GetSubModuleSystem("PopupComposeSystem")
  if PopupComposeSystem then
    PopupComposeSystem:OpenComposeCreaturePopup(NewCreatureID, OldCreatureData)
  end
end

function SM_Common_Popup:ShowToastWidget(content)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidget(content)
  end
end

function SM_Common_Popup:ShowToastWidgetByID(ContentID, LocalizeMark, ...)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:ShowToastWidgetByID(ContentID, LocalizeMark, ...)
  end
end

function SM_Common_Popup:OnShowPropsTips(Params, DependentGroup)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:OnShowPropsTips(Params, DependentGroup)
  end
end

function SM_Common_Popup:OnOpenDialog(args)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:OnOpenDialog(args)
  end
end

function SM_Common_Popup:OnShowReviveTipsWidget(CharacterID)
  local RevivePopupSystem = self:GetSubModuleSystem("RevivePopupSystem")
  if RevivePopupSystem then
    RevivePopupSystem:OnShowReviveTipsWidget(CharacterID)
  end
end

function SM_Common_Popup:OnNeedOpenReviveWidget(Index)
  local RevivePopupSystem = self:GetSubModuleSystem("RevivePopupSystem")
  if RevivePopupSystem then
    RevivePopupSystem:OnNeedOpenReviveWidget(Index)
  end
end

function SM_Common_Popup:OnSetIsTickTime(bool)
  local RevivePopupSystem = self:GetSubModuleSystem("RevivePopupSystem")
  if RevivePopupSystem then
    RevivePopupSystem:OnSetIsTickTime(bool)
  end
end

function SM_Common_Popup:RegisterItemCDChanged(lua_object, callback, ...)
  local RevivePopupSystem = self:GetSubModuleSystem("RevivePopupSystem")
  return nil ~= RevivePopupSystem and RevivePopupSystem:RegisterItemCDChanged(lua_object, callback, ...) or -1
end

function SM_Common_Popup:UnRegisterItemCDChanged(bindID)
  local RevivePopupSystem = self:GetSubModuleSystem("RevivePopupSystem")
  if nil ~= RevivePopupSystem then
    RevivePopupSystem:UnRegisterItemCDChanged(bindID)
  end
end

function SM_Common_Popup:RegisterOnCurrencyCreateFinished(lua_object, callback, ...)
  local PopupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  return nil ~= PopupStaminaSystem and PopupStaminaSystem:RegisterOnCurrencyCreateFinished(lua_object, callback, ...) or -1
end

function SM_Common_Popup:UnRegisterOnCurrencyCreateFinished(bind_id)
  local PopupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  if nil ~= PopupStaminaSystem then
    PopupStaminaSystem:UnRegisterOnCurrencyCreateFinished(bind_id)
  end
end

function SM_Common_Popup:OnCreateCurrencyWidget(Tag)
  if self.UMG_Common_CurrencyList[Tag] ~= nil then
    local PopupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
    if nil ~= PopupStaminaSystem and PopupStaminaSystem.currencyCreateFinishEvent then
      PopupStaminaSystem.currencyCreateFinishEvent:Broadcast(Tag)
    end
    return
  end
  self.currencyLoadHandleIDs[Tag] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self, {
    self.SubModuleConfig.CurrencyListPath.UMG_Common_CurrencyList
  }, Tag, self, self.OnLoadOverCurrencyWidget, Tag)
end

function SM_Common_Popup:OnLoadOverCurrencyWidget(HandleID, LoadedWidget, Tag)
  self.currencyControllerIDs[Tag] = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self, self:GetViewModel().ViewModelID, self, self.OnShowCurrencyWidget, Tag)
end

function SM_Common_Popup:OnShowCurrencyWidget(HandleID, Tag)
  self.UMG_Common_CurrencyList[Tag] = self:GetViewModel():GetWidgetLuaObjectByID(self.currencyControllerIDs[Tag][1])
  local PopupStaminaSystem = self:GetSubModuleSystem("PopupStaminaSystem")
  if nil ~= PopupStaminaSystem and PopupStaminaSystem.currencyCreateFinishEvent then
    PopupStaminaSystem.currencyCreateFinishEvent:Broadcast(Tag)
  end
end

function SM_Common_Popup:OnGetCurrencyWidgetByTag(Tag)
  if Tag and "" ~= Tag then
    return self.UMG_Common_CurrencyList[Tag]
  else
    return nil
  end
end

function SM_Common_Popup:OnDestroyCreatedUserWidget(Tag)
  if self.currencyControllerIDs[Tag] ~= nil then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.currencyControllerIDs[Tag][1])
    self.currencyControllerIDs[Tag] = nil
    self.UMG_Common_CurrencyList[Tag] = nil
    _SP.Logger.LogWithGFrameNumber("SM_Common_Popup : OnDestroyCreatedUserWidget Tag=%s  ", Tag)
  else
    _SP.Logger.LogWarn("SM_Common_Popup : OnDestroyCreatedUserWidget  self.currencyControllerIDs[Tag] is nil Tag=%s : ", Tag)
  end
  if nil ~= self.currencyLoadHandleIDs[Tag] then
    for _, HandleID in pairs(self.currencyLoadHandleIDs[Tag]) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
    self.currencyLoadHandleIDs[Tag] = nil
  end
end

function SM_Common_Popup:GetErrorCodeText(ErrorCodeID)
  local ErrorCodeText
  if ErrorCodeID then
    ErrorCodeText = string.format("%s(%s)", _SP.NetWork:GetErrorMessage(ErrorCodeID), tostring(ErrorCodeID))
  else
    ErrorCodeText = "None"
  end
  return ErrorCodeText
end

function SM_Common_Popup:ShowErrorCodeToast(ErrorCodeID, ...)
  if nil == ErrorCodeID then
    _SP.Logger.LogError("SM_Common_Popup:ShowErrorCodeToast ErrorCodeID is nil")
    return
  end
  if ErrorCodeID == _SP.MsgEnum.EnmTextCode.ENM_TEXT_PACKAGE_FULL or ErrorCodeID == _SP.MsgEnum.EnmTextCode.ENM_TEXT_ITEM_HOLD_MAX then
    return
  end
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    local ErrorCodeTransIDRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ErrorCodeTransID, ErrorCodeID)
    if ErrorCodeTransIDRow and ErrorCodeTransIDRow.TransID and ErrorCodeTransIDRow.TransID > 0 then
      PopupSystem:ShowToastWidgetByID(ErrorCodeTransIDRow.TransID, nil, ...)
      _SP.Logger.LogFormat("SM_Common_Popup:ShowErrorCodeToast NormalErrorCode: %s", self:GetErrorCodeText(ErrorCodeID))
    else
      PopupSystem:ShowToastWidgetByID(self.SubModuleConfig.DefaultErrorCodeTransID, nil, tostring(ErrorCodeID))
      _SP.Logger.LogError("SM_Common_Popup:ShowErrorCodeToast ErrorCode: %s", self:GetErrorCodeText(ErrorCodeID))
    end
  else
    _SP.Logger.LogError("SM_Common_Popup:ShowErrorCodeToast PopupSystem is nil, ErrorCodeID: %s", tostring(ErrorCodeID))
  end
end

function SM_Common_Popup:ShowItemTooltip(Tag, ItemID, UID, ParentOverlay, bHideGetMethod)
  local ItemToolTipSystem = self:GetSubModuleSystem("ItemToolTip")
  if not ItemToolTipSystem then
    _SP.Logger.LogWarn("SM_Common_Popup:ShowItemTooltip() : ItemToolTipSystem is nil")
    return
  end
  ItemToolTipSystem:ShowItemTooltip(Tag, ItemID, UID, ParentOverlay, bHideGetMethod)
end

function SM_Common_Popup:HideItemTooltip(Tag)
  local ItemToolTipSystem = self:GetSubModuleSystem("ItemToolTip")
  if not ItemToolTipSystem then
    _SP.Logger.LogWarn("SM_Common_Popup:HideItemTooltip() : ItemToolTipSystem is nil")
    return
  end
  ItemToolTipSystem:HideItemTooltip(Tag)
end

function SM_Common_Popup:DestroyItemTooltipWidget(Tag)
  local ItemToolTipSystem = self:GetSubModuleSystem("ItemToolTip")
  if not ItemToolTipSystem then
    _SP.Logger.LogWarn("SM_Common_Popup:DestroyItemTooltipWidget() : ItemToolTipSystem is nil")
    return
  end
  ItemToolTipSystem:DestroyItemTooltipWidget(Tag)
end

function SM_Common_Popup:RegisterTooltipCreateFinishedEvent(LuaObject, Callback, ...)
  local ItemToolTipSystem = self:GetSubModuleSystem("ItemToolTip")
  if not ItemToolTipSystem then
    _SP.Logger.LogWarn("SM_Common_Popup:RegisterTooltipCreateFinishedEvent() : ItemToolTipSystem is nil")
    return -1
  end
  return ItemToolTipSystem:RegisterTooltipCreateFinishedEvent(LuaObject, Callback, ...)
end

function SM_Common_Popup:UnregisterTooltipCreateFinishedEvent(BindID)
  local ItemToolTipSystem = self:GetSubModuleSystem("ItemToolTip")
  if not ItemToolTipSystem then
    _SP.Logger.LogWarn("SM_Common_Popup:UnregisterTooltipCreateFinishedEvent() : ItemToolTipSystem is nil")
    return
  end
  ItemToolTipSystem:UnregisterTooltipCreateFinishedEvent(BindID)
end

function SM_Common_Popup:OnOpenConfirmText(args)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    PopupSystem:OnOpenConfirmText(args)
  end
end

function SM_Common_Popup:ShowCommonItemExchangePopup(Params)
  if _SP.SystemFunctionController == nil then
    _SP.Logger.LogError("SM_Common_Popup:ShowCommonItemExchangePopup: SystemFunctionController is nil")
    return nil
  end
  return _SP.SystemFunctionController:SwitchDependentGroup("ItemExchange", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Single", Params, false)
end

function SM_Common_Popup:ShowPaymentDueReminderPopup(Params)
  local PopupSystem = self:GetSubModuleSystem("PopupSystem")
  if PopupSystem then
    Params.subPopupType = self.SubPopupType.DescriptionPaymentDue
    PopupSystem:ShowPaymentDueReminderPopup(Params)
  end
end

return SM_Common_Popup
