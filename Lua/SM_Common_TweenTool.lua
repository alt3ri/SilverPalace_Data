local SM_Common_TweenTool = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_TweenTool.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TweenTool/SMC_Common_TweenTool"):New()
SM_Common_TweenTool.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_TweenTool/SL_Common_TweenTool"):New()

function SM_Common_TweenTool:OnInitialize(MainModuleConfig)
  self.UITweenTool = self:GetSubModuleSystem("TweenToolSystem")
end

function SM_Common_TweenTool:OnUnInitialize()
end

function SM_Common_TweenTool:RegisterTweenTool(LuaObject)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:RegisterTweenTool UITweenTool is nil")
    return
  end
  return self.UITweenTool:RegisterTweenTool(LuaObject)
end

function SM_Common_TweenTool:UnregisterTweenTool(RegisterID)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:UnregisterTweenTool UITweenTool is nil")
    return
  end
  self.UITweenTool:UnregisterTweenTool(RegisterID)
end

function SM_Common_TweenTool:TweenProgressBarPercent(RegisterID, ProgressBarWidget, TargetPercent, PlayTime, DelayTime, FinishCallback, Curve)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:TweenProgressBarPercent UITweenTool is nil")
    return
  end
  self.UITweenTool:TweenProgressBarPercent(RegisterID, ProgressBarWidget, TargetPercent, PlayTime, DelayTime, FinishCallback, Curve)
end

function SM_Common_TweenTool:StopTweenProgressBarAnim(RegisterID, ProgressBarWidget, bStopInLastFrame)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:StopTweenProgressBarAnim UITweenTool is nil")
    return
  end
  self.UITweenTool:StopTweenProgressBarAnim(RegisterID, ProgressBarWidget, bStopInLastFrame)
end

function SM_Common_TweenTool:TweenNumberValueChange(RegisterID, StartValue, TargetValue, PlayTime, DelayTime, UpdateCallback, FinishCallback, Curve)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:TweenNumberValueChange UITweenTool is nil")
    return
  end
  return self.UITweenTool:TweenNumberValueChange(RegisterID, StartValue, TargetValue, PlayTime, DelayTime, UpdateCallback, FinishCallback, Curve)
end

function SM_Common_TweenTool:StopTweenNumberValueChange(RegisterID, ValueChangeUniqueID, bStopInLastFrame)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:StopTweenNumberValueChange UITweenTool is nil")
    return
  end
  self.UITweenTool:StopTweenNumberValueChange(RegisterID, ValueChangeUniqueID, bStopInLastFrame)
end

function SM_Common_TweenTool:SetTimer(RegisterID, DelayTime, Loop, Callback)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:SetTimer UITweenTool is nil")
    return
  end
  return self.UITweenTool:SetTimer(RegisterID, DelayTime, Loop, Callback)
end

function SM_Common_TweenTool:StopTimer(RegisterID, UniqueTimerIndex)
  self.UITweenTool = self.UITweenTool or self:GetSubModuleSystem("TweenToolSystem")
  if not self.UITweenTool then
    _SP.Logger.LogWarn("SM_Common_TweenTool:StopTimer UITweenTool is nil")
    return
  end
  self.UITweenTool:StopTimer(RegisterID, UniqueTimerIndex)
end

return SM_Common_TweenTool
