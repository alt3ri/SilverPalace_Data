local s_CSM_GUT_JumpUpSubsytem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GUT_JumpUpSubsytem:OnConstruct()
  self.SkipUIHandle = 0
  self.bMainUIVisible = false
end

function s_CSM_GUT_JumpUpSubsytem:OnInitialize()
  self.GuideDispatcher = _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher
  self.GuideStepStartHandle = self.GuideDispatcher:RegisterGuideStepStartDelegate(self, self.OnGuideStepStart)
  self.GuideStepStopHandle = self.GuideDispatcher:RegisterGuideStepStopDelegate(self, self.OnGuideStepStop)
end

function s_CSM_GUT_JumpUpSubsytem:HideSkipUI()
  self.ParentSubModule:GetViewModel():CloseWidget("UMG_GuideUnitTestMain")
end

function s_CSM_GUT_JumpUpSubsytem:ShowSkipUI()
  self.ParentSubModule:GetViewModel():OpenWidget("UMG_GuideUnitTestMain")
end

function s_CSM_GUT_JumpUpSubsytem:OnGuideStepStart(GuideID, GuideInfo)
  _SP.Logger.Log("s_CSM_GUT_JumpUpSubsytem:OnGuideStepStart GuideID :", GuideID)
  if self.bMainUIVisible then
    return
  end
  self.bMainUIVisible = true
  self:ShowSkipUI()
end

function s_CSM_GUT_JumpUpSubsytem:OnGuideStepStop(GuideID, GuideInfo, Reason, ReasonParam)
  if self.GuideDispatcher and not self.GuideDispatcher:IsAllGuideFinished() then
    return
  end
  if not self.bMainUIVisible then
    return
  end
  self.bMainUIVisible = false
  self:HideSkipUI()
end

return s_CSM_GUT_JumpUpSubsytem
