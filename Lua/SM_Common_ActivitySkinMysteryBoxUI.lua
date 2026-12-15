local SM_Common_ActivitySkinMysteryBoxUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ActivitySkinMysteryBoxUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/SMC_Common_ActivitySkinMysteryBoxUI"):New()
SM_Common_ActivitySkinMysteryBoxUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ActivityUI/SubModule_ActivitySkinMysteryBoxUI/SL_Common_ActivitySkinMysteryBoxUI"):New()

function SM_Common_ActivitySkinMysteryBoxUI:OnInitialize(MainModuleConfig)
end

function SM_Common_ActivitySkinMysteryBoxUI:OnUnInitialize()
end

function SM_Common_ActivitySkinMysteryBoxUI:GetActivitySkinMysteryBoxUISystem()
  return self:GetSubModuleSystem("ActivitySkinMysteryBoxUI")
end

function SM_Common_ActivitySkinMysteryBoxUI:GetActivityWidgetName()
  return self.SubModuleConfig.MainWidgetName or ""
end

function SM_Common_ActivitySkinMysteryBoxUI:SetActivityID(ActivityID, TaskID, PreparedActivityData)
  local System = self:GetActivitySkinMysteryBoxUISystem()
  if not System then
    _SP.Logger.LogWarn("SM_Common_ActivitySkinMysteryBoxUI:SetActivityID UISystem is unavailable")
    return false
  end
  return System:SetActivityID(ActivityID, PreparedActivityData)
end

function SM_Common_ActivitySkinMysteryBoxUI:GetActivityID()
  local System = self:GetActivitySkinMysteryBoxUISystem()
  if not System then
    return 0
  end
  return System:GetActivityID()
end

return SM_Common_ActivitySkinMysteryBoxUI
