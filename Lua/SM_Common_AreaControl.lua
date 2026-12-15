local SM_Common_AreaControl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AreaControl.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AreaControl/SMC_Common_AreaControl"):New()
SM_Common_AreaControl.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AreaControl/SL_Common_AreaControl"):New()

function SM_Common_AreaControl:OnConstruct(MainModuleConfig)
  self.SysFuncChangeDelegateMap = {}
  self.AreaControlSys = self:GetSubModuleSystem("AreaControl")
end

function SM_Common_AreaControl:OnInitialize(MainModuleConfig)
end

function SM_Common_AreaControl:OnUnInitialize()
end

function SM_Common_AreaControl:EnterPause(PauseType)
  if PauseType == UE.ESPGameSystemPauseType.EnterBattle then
    self.bSubModulePaused = true
  end
  if true == self.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("SM_Common_AreaControl:EnterPause, PauseType: %d", PauseType)
  end
end

function SM_Common_AreaControl:ExitPause(PauseType)
  if PauseType == UE.ESPGameSystemPauseType.EnterBattle then
    self.bSubModulePaused = false
  end
  if self.bEnableDebug == true then
    _SP.Logger.LogWithGFrameNumber("SM_Common_AreaControl:ExitPause, PauseType: %d", PauseType)
  end
end

function SM_Common_AreaControl:NeedAutoTickSystem()
  return true
end

function SM_Common_AreaControl:RegisterInstanceActiveChange(SysFuncType, LuaObject, Callback, ...)
  if not self.SysFuncChangeDelegateMap[SysFuncType] then
    self.SysFuncChangeDelegateMap[SysFuncType] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.SysFuncChangeDelegateMap[SysFuncType]:Register(LuaObject, Callback, ...)
end

function SM_Common_AreaControl:UnRegisterInstanceActiveChange(SysFuncType, BindID)
  if self.SysFuncChangeDelegateMap[SysFuncType] then
    self.SysFuncChangeDelegateMap[SysFuncType]:UnRegister(BindID)
  end
end

function SM_Common_AreaControl:CheckIsInRegionByID(X, Y, Z, InstanceID)
  return self.AreaControlSys:CheckIsInRegionByID(X, Y, Z, InstanceID)
end

function SM_Common_AreaControl:CheckIsCharacterInRegion(InstanceID)
  return self.AreaControlSys:CheckIsCharacterInRegion(InstanceID)
end

return SM_Common_AreaControl
