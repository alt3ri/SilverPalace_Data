local SM_Common_QuickWheel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_QuickWheel.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_QuickWheel/SMC_Common_QuickWheel"):New()
SM_Common_QuickWheel.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_QuickWheel/SL_Common_QuickWheel"):New()

function SM_Common_QuickWheel:OnConstruct(MainModuleConfig)
end

function SM_Common_QuickWheel:OnInitialize(MainModuleConfig)
  self.SystemQuickWheel = self:GetSubModuleSystem("QuickWheel")
end

function SM_Common_QuickWheel:OnUnInitialize()
end

function SM_Common_QuickWheel:NeedAutoTickSystem()
  return true
end

function SM_Common_QuickWheel:RegisterSelectedChangeEvent(luaobj, callback, ...)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:RegisterOnSelectedChanged(luaobj, callback, ...)
  end
end

function SM_Common_QuickWheel:UnRegisterSelectedChangeEvent(bindID)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:UnregisterOnSelectedChanged(bindID)
  end
end

function SM_Common_QuickWheel:RegisterSelectedConfirmEvent(luaobj, callback, ...)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:RegisterOnSelectedConfirm(luaobj, callback, ...)
  end
end

function SM_Common_QuickWheel:UnRegisterSelectedConfirmEvent(bindID)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:UnregisterOnSelectedConfirm(bindID)
  end
end

function SM_Common_QuickWheel:RegisterWheelCloseEvent(luaobj, callback, ...)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:RegisterOnWheelClose(luaobj, callback, ...)
  end
end

function SM_Common_QuickWheel:UnRegisterWheelCloseEvent(bindID)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:UnregisterOnWheelClose(bindID)
  end
end

function SM_Common_QuickWheel:SetActiveMouseQuickWheel(bActive)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:SetActiveMouseQuickWheel(bActive)
  end
end

function SM_Common_QuickWheel:GetSession()
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:GetSession()
  end
  return nil
end

function SM_Common_QuickWheel:RegisterSessionChanged(LuaObject, Callback, ...)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:RegisterSessionChanged(LuaObject, Callback, ...)
  end
end

function SM_Common_QuickWheel:UnRegisterSessionChanged(BindID)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:UnRegisterSessionChanged(BindID)
  end
end

function SM_Common_QuickWheel:SubmitSelection(WheelSlot, Index, Source)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:SubmitSelection(WheelSlot, Index, Source)
  end
  return false
end

function SM_Common_QuickWheel:RequestPageSwitch(WheelSlot)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:RequestPageSwitch(WheelSlot)
  end
end

function SM_Common_QuickWheel:NotifyCommonInFinished()
  if self.SystemQuickWheel then
    self.SystemQuickWheel:NotifyCommonInFinished()
  end
end

function SM_Common_QuickWheel:NotifyCommonOutFinished()
  if self.SystemQuickWheel then
    self.SystemQuickWheel:NotifyCommonOutFinished()
  end
end

function SM_Common_QuickWheel:NotifyEnterFinished()
  if self.SystemQuickWheel then
    self.SystemQuickWheel:NotifyEnterFinished()
  end
end

function SM_Common_QuickWheel:NotifyFadeFinished()
  if self.SystemQuickWheel then
    self.SystemQuickWheel:NotifyFadeFinished()
  end
end

function SM_Common_QuickWheel:NotifyWidgetUnloaded()
  if self.SystemQuickWheel then
    self.SystemQuickWheel:NotifyWidgetUnloaded()
  end
end

function SM_Common_QuickWheel:IsRadialMenuActive()
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:IsRadialMenuActive()
  end
  return false
end

function SM_Common_QuickWheel:IsInQuickWheelWhiteList(QuickWheelID)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:IsInQuickWheelWhiteList(QuickWheelID)
  end
  return false
end

function SM_Common_QuickWheel:GetMenu_TrackHelper()
  if self.Menu_TrackHelper then
    return self.Menu_TrackHelper
  end
  self.Menu_TrackHelper = _SP.MakeClass("Module/CommonSubModule/SubModule_QuickWheel/ModuleSystem/It_Common_Menu_TrackHelper").New()
  return self.Menu_TrackHelper
end

function SM_Common_QuickWheel:OverrideRedDotEnumDynamicID(RedDotEnum, DynamicIDList)
  if self.SystemQuickWheel then
    self.SystemQuickWheel:OverrideRedDotEnumDynamicID(RedDotEnum, DynamicIDList)
  end
end

function SM_Common_QuickWheel:GetRedDotEnumDynamicIDMap(RedDotEnum)
  if self.SystemQuickWheel then
    return self.SystemQuickWheel:GetRedDotEnumDynamicIDMap(RedDotEnum)
  end
  return nil
end

return SM_Common_QuickWheel
