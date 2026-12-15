local SM_Common_ObtainItemsPopup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_ObtainItemsPopup.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ObtainItemsPopup/SMC_Common_ObtainItemsPopup"):New()
SM_Common_ObtainItemsPopup.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ObtainItemsPopup/SL_Common_ObtainItemsPopup"):New()

function SM_Common_ObtainItemsPopup:OnConstruct()
  self.ObtainItemData = self:GetSubModuleSystem("ObtainItemData")
end

function SM_Common_ObtainItemsPopup:OnInitialize(MainModuleConfig)
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "ObtainItemsPopup")
end

function SM_Common_ObtainItemsPopup:OnUnInitialize()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
  end
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_ObtainItemsPopup:OnInputDeviceChanged(DeviceType)
  local ViewModelHere = self:GetViewModel()
  if 2 == DeviceType then
    ViewModelHere:SetWidgetLuaBindingLocalizedTextNoControllerID("ClickCloseText", 1010700083)
  else
    ViewModelHere:SetWidgetLuaBindingLocalizedTextNoControllerID("ClickCloseText", 1010700014)
  end
end

function SM_Common_ObtainItemsPopup:RegisterOnObtainItemsUIOpenDelegate(LuaObject, Callback, ...)
  return self.ObtainItemData:RegisterOnObtainItemsUIOpenDelegate(LuaObject, Callback, ...)
end

function SM_Common_ObtainItemsPopup:UnRegisterOnObtainItemsUIOpenDelegate(BindID)
  return self.ObtainItemData:UnRegisterOnObtainItemsUIOpenDelegate(BindID)
end

function SM_Common_ObtainItemsPopup:RegisterOnObtainItemsUIClosedDelegate(LuaObject, Callback, ...)
  return self.ObtainItemData:RegisterOnObtainItemsUIClosedDelegate(LuaObject, Callback, ...)
end

function SM_Common_ObtainItemsPopup:UnRegisterOnObtainItemsUIClosedDelegate(BindID)
  return self.ObtainItemData:UnRegisterOnObtainItemsUIClosedDelegate(BindID)
end

function SM_Common_ObtainItemsPopup:NotifyConsumeFinished()
  local PopupQueue = self:GetOtherSubModule("PopupQueue")
  if not PopupQueue then
    return
  end
  local activeType = PopupQueue:GetActiveFullScreenPopupType()
  if "ObtainItems" ~= activeType then
    _SP.Logger.LogFormat("[SM_Common_ObtainItemsPopup] NotifyConsumeFinished - active=%s not ObtainItems, skip", tostring(activeType))
    return
  end
  _SP.Logger.Log("[SM_Common_ObtainItemsPopup] NotifyConsumeFinished - notify PopupQueue ObtainItems closed")
  PopupQueue:NotifyFullScreenFinished(self)
end

return SM_Common_ObtainItemsPopup
