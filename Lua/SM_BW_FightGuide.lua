local SM_BW_FightGuide = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_FightGuide.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_FightGuide/SMC_BW_FightGuide"):New()
SM_BW_FightGuide.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_FightGuide/SL_BW_FightGuide"):New()

function SM_BW_FightGuide:OnInitialize(MainModuleConfig)
  self.OnGuideTipsStartDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FightGuideDisabledForAutomationTest = false
end

function SM_BW_FightGuide:OnUnInitialize()
  self.OnGuideTipsStartDelegate:RemoveAll()
end

function SM_BW_FightGuide:OnActive(Args)
end

function SM_BW_FightGuide:OnGuideStart_ForAutomationTest(func)
  self.OnGuideTipsStartDelegate:Broadcast(func)
end

function SM_BW_FightGuide:RegistOnGuideStart_ForAutomationTest(luaobject, callback, ...)
  return self.OnGuideTipsStartDelegate:Register(luaobject, callback, ...)
end

function SM_BW_FightGuide:FightGuideDisabled_ForAutomationTest()
  self.FightGuideDisabledForAutomationTest = true
  if self:IsGuideStarted() then
    self:EndGuide()
  end
end

function SM_BW_FightGuide:FightGuideEnabled_ForAutomationTest()
  self.FightGuideDisabledForAutomationTest = false
end

function SM_BW_FightGuide:GetFightGuideDisabled()
  return self.FightGuideDisabledForAutomationTest
end

function SM_BW_FightGuide:StartGuide(GuideID)
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:StartGuide - FightGuideSystem is nil")
    return
  end
  if self:IsGuideStarted() then
    self:EndGuide()
  end
  self.SubSystems.FightGuideSystem:StartGuide(GuideID)
end

function SM_BW_FightGuide:RegisterGuideEndDelegate(LuaObj, Callback)
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:RegisterGuideEndDelegate - FightGuideSystem is nil")
    return
  end
  return self.SubSystems.FightGuideSystem:RegisterGuideEndDelegate(LuaObj, Callback)
end

function SM_BW_FightGuide:UnRegisterGuideEndDelegate(BindID)
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:UnRegisterGuideEndDelegate - FightGuideSystem is nil")
    return
  end
  self.SubSystems.FightGuideSystem:UnRegisterGuideEndDelegate(BindID)
end

function SM_BW_FightGuide:SkipGuide()
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:SkipGuide - FightGuideSystem is nil")
    return
  end
  self.SubSystems.FightGuideSystem:SkipGuide()
end

function SM_BW_FightGuide:EndGuide()
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:EndGuide - FightGuideSystem is nil")
    return
  end
  self.SubSystems.FightGuideSystem:EndGuide()
end

function SM_BW_FightGuide:NeedAutoTickSystem()
  local IsGuideStarted = self:IsGuideStarted()
  local InputSubSystem = self:GetOtherSubModule("InputSystem")
  if InputSubSystem then
    InputSubSystem:SetFightGuideState(IsGuideStarted)
  end
end

function SM_BW_FightGuide:IsGuideStarted()
  if not self.SubSystems.FightGuideSystem then
    _SP.Logger.LogError("SM_BW_FightGuide:IsGuideStarted - FightGuideSystem is nil")
    return false
  end
  return self.SubSystems.FightGuideSystem:IsGuideStarted()
end

return SM_BW_FightGuide
