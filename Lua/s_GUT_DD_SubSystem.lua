local s_GUT_DD_SubSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_GUT_DD_SubSystem:OnConstruct()
  self.GuideStepStartHandle = 0
  self.GuideStepStopHandle = 0
  self.CurrentGuideID = 0
  _SP.Logger.Log("s_GUT_DD_SubSystem: OnConstruct called")
end

function s_GUT_DD_SubSystem:OnInitialize()
  self.GuideDispatcher = _SP.ModuleManager.CurrentModule.SubModules.Guide.SubSystems.Dispatcher
  self.GuideStepStartHandle = self.GuideDispatcher:RegisterGuideStepStartDelegate(self, self.OnGuideStepStart)
  self.GuideStepStopHandle = self.GuideDispatcher:RegisterGuideStepStopDelegate(self, self.OnGuideStepStop)
end

function s_GUT_DD_SubSystem:OnUnInitialize()
end

function s_GUT_DD_SubSystem:OnCoreTick(delta_time)
end

function s_GUT_DD_SubSystem:OnGuideStepStart(GuideID, GuideInfo)
  _SP.Logger.Log("s_GUT_DD_SubSystem:OnGuideStepStart GuideID :", GuideID)
  self.CurrentGuideID = GuideID
end

function s_GUT_DD_SubSystem:OnGuideStepStop(GuideID, GuideInfo, Reason, ReasonParam)
  if self.CurrentGuideID ~= GuideID then
    _SP.Logger.Log("s_GUT_DD_SubSystem:OnGuideStepStop GuideID mismatch. Expected", self.CurrentGuideID, "Received:", GuideID)
    return
  end
  self.CurrentGuideID = 0
  _SP.Logger.Log("s_GUT_DD_SubSystem:OnGuideStepStop GuideID :", GuideID, "Reason:", Reason, "ReasonParam:", ReasonParam)
end

function s_GUT_DD_SubSystem:StartGuide(guide_id)
  self.GuideDispatcher:GM_StartGuide(tonumber(guide_id))
end

function s_GUT_DD_SubSystem:StopGuide()
  self.GuideDispatcher:GM_StopGuide(self.CurrentGuideID)
end

function s_GUT_DD_SubSystem:StopAllGuide()
  self.GuideDispatcher:GM_StopAllGuide()
end

return s_GUT_DD_SubSystem
