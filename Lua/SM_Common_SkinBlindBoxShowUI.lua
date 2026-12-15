local SM_Common_SkinBlindBoxShowUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SkinBlindBoxShowUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkinBlindBoxShowUI/SMC_Common_SkinBlindBoxShowUI"):New()
SM_Common_SkinBlindBoxShowUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkinBlindBoxShowUI/SL_Common_SkinBlindBoxShowUI"):New()

function SM_Common_SkinBlindBoxShowUI:OnInitialize(MainModuleConfig)
end

function SM_Common_SkinBlindBoxShowUI:OnUnInitialize()
end

function SM_Common_SkinBlindBoxShowUI:RegisterSkinBlindBoxShowUIFinished(luaObject, callback, ...)
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    return SkinBlindBoxShowUISystem:RegisterSkinBlindBoxShowUIFinished(luaObject, callback, ...)
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:RegisterSkinBlindBoxShowUIFinished SkinBlindBoxShowUISystem is nil")
  end
end

function SM_Common_SkinBlindBoxShowUI:UnRegisterSkinBlindBoxShowUIFinished(BindID)
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    SkinBlindBoxShowUISystem:UnRegisterSkinBlindBoxShowUIFinished(BindID)
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:UnRegisterSkinBlindBoxShowUIFinished SkinBlindBoxShowUISystem is nil")
  end
end

function SM_Common_SkinBlindBoxShowUI:GetRewardItem()
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    return SkinBlindBoxShowUISystem:GetRewardItem()
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:GetRewardItem SkinBlindBoxShowUISystem is nil")
  end
end

function SM_Common_SkinBlindBoxShowUI:GetSkipAnim()
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    return SkinBlindBoxShowUISystem:GetSkipAnim()
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:GetSkipAnim SkinBlindBoxShowUISystem is nil")
  end
end

function SM_Common_SkinBlindBoxShowUI:OnCompleteSkinBlindBoxShow()
  _SP.Logger.LogFormat("SM_Common_SkinBlindBoxShowUI:OnCompleteSkinBlindBoxShow")
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    return SkinBlindBoxShowUISystem:OnCompleteSkinBlindBoxShow()
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:OnCompleteSkinBlindBoxShow SkinBlindBoxShowUISystem is nil")
  end
end

function SM_Common_SkinBlindBoxShowUI:OnSkinBlindBoxVideoFinished()
  local SkinBlindBoxShowUISystem = self:GetSubModuleSystem("SkinBlindBoxShowUI")
  if SkinBlindBoxShowUISystem then
    SkinBlindBoxShowUISystem:OnSkinBlindBoxVideoFinished()
  else
    _SP.Logger.LogWarn("SM_Common_SkinBlindBoxShowUI:OnSkinBlindBoxVideoFinished SkinBlindBoxShowUISystem is nil")
  end
end

return SM_Common_SkinBlindBoxShowUI
