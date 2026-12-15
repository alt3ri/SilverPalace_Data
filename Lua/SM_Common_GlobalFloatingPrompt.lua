local SM_Common_GlobalFloatingPrompt = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_GlobalFloatingPrompt.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalFloatingPrompt/SMC_Common_GlobalFloatingPrompt"):New()
SM_Common_GlobalFloatingPrompt.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GlobalFloatingPrompt/SL_Common_GlobalFloatingPrompt"):New()

function SM_Common_GlobalFloatingPrompt:OnInitialize(MainModuleConfig)
end

function SM_Common_GlobalFloatingPrompt:OnUnInitialize()
end

function SM_Common_GlobalFloatingPrompt:AddFloatingWindowToTarget(Target, InConfigID, OtherConfig, ...)
  local FloatingWindowSystem = self:GetSubModuleSystem("FloatingWindowSystem")
  return FloatingWindowSystem:AddFloatingWindowToTarget(Target, InConfigID, OtherConfig, ...)
end

function SM_Common_GlobalFloatingPrompt:CloseFloatingWindow()
  local FloatingWindowSystem = self:GetSubModuleSystem("FloatingWindowSystem")
  FloatingWindowSystem:CloseFloatingWindow()
end

function SM_Common_GlobalFloatingPrompt:RegisterFloatingWindowCloseCallBack(LuaObject, CallBack)
  local FloatingWindowSystem = self:GetSubModuleSystem("FloatingWindowSystem")
  return FloatingWindowSystem:RegisterFloatingWindowCloseCallBack(LuaObject, CallBack)
end

function SM_Common_GlobalFloatingPrompt:UnRegisterFloatingWindowCloseCallBack(BindID)
  local FloatingWindowSystem = self:GetSubModuleSystem("FloatingWindowSystem")
  FloatingWindowSystem:UnRegisterFloatingWindowCloseCallBack(BindID)
end

function SM_Common_GlobalFloatingPrompt:ShowFloatingDescTip(target, displayData, InOtherConfig)
  local FloatingDescTipManager = self:GetSubModuleSystem("FloatingDescTipManager")
  if FloatingDescTipManager then
    FloatingDescTipManager:ShowFloatingDescTip(target, displayData, InOtherConfig)
  end
end

return SM_Common_GlobalFloatingPrompt
