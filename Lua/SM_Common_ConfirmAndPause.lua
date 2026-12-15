local SM_Common_ConfirmAndPause = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ConfirmAndPause.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ConfirmAndPause/SMC_Common_ConfirmAndPause"):New()
SM_Common_ConfirmAndPause.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ConfirmAndPause/SL_Common_ConfirmAndPause"):New()

function SM_Common_ConfirmAndPause:OnConstruct()
end

function SM_Common_ConfirmAndPause:OnInitialize()
end

function SM_Common_ConfirmAndPause:OnUnInitialize()
end

function SM_Common_ConfirmAndPause:SetPauseParam(Param)
  return self:GetConfirmAndPauseSystem():SetPauseParam(Param)
end

function SM_Common_ConfirmAndPause:ClearPauseParam(Handle)
  return self:GetConfirmAndPauseSystem():ClearPauseParam(Handle)
end

function SM_Common_ConfirmAndPause:RegisterPauseFunction(LuaObject, Callback, ...)
  return self:GetConfirmAndPauseSystem().OnPauseDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_ConfirmAndPause:UnregisterPauseFunction(BindID)
  return self:GetConfirmAndPauseSystem().OnPauseDelegate:UnRegister(BindID)
end

function SM_Common_ConfirmAndPause:RegisterPauseButtonAction(LuaObject, Callback, ...)
  return self:GetConfirmAndPauseSystem().OnButtonActionDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_ConfirmAndPause:UnregisterPauseButtonAction(BindID)
  return self:GetConfirmAndPauseSystem().OnButtonActionDelegate:UnRegister(BindID)
end

function SM_Common_ConfirmAndPause:RegisterPauseParamChange(LuaObject, Callback, ...)
  return self:GetConfirmAndPauseSystem().OnPauseParamChangeDelegate:Register(LuaObject, Callback, ...)
end

function SM_Common_ConfirmAndPause:UnregisterPauseParamChange(BindID)
  return self:GetConfirmAndPauseSystem().OnPauseParamChangeDelegate:UnRegister(BindID)
end

function SM_Common_ConfirmAndPause:OpenPauseUI()
  return self:GetConfirmAndPauseSystem():OpenPauseUI()
end

function SM_Common_ConfirmAndPause:IsParamSet()
  return self:GetConfirmAndPauseSystem():IsParamSet()
end

function SM_Common_ConfirmAndPause:GetConfirmAndPauseSystem()
  return self:GetSubModuleSystem("ConfirmAndPause")
end

function SM_Common_ConfirmAndPause:SetFeatureInfoVisible(bVisible, Reason)
  return self:GetConfirmAndPauseSystem():SetFeatureInfoVisible(bVisible, Reason)
end

function SM_Common_ConfirmAndPause:GetFeatureInfoVisible()
  return self:GetConfirmAndPauseSystem():GetFeatureInfoVisible()
end

function SM_Common_ConfirmAndPause:HasEnteredFightWorldState()
  return self:GetConfirmAndPauseSystem():IsInBattleField()
end

return SM_Common_ConfirmAndPause
