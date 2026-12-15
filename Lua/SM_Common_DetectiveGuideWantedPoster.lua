local SM_Common_DetectiveGuideWantedPoster = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideWantedPoster.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideWantedPoster/SMC_Common_DetectiveGuideWantedPoster"):New()
SM_Common_DetectiveGuideWantedPoster.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideWantedPoster/SL_Common_DetectiveGuideWantedPoster"):New()

function SM_Common_DetectiveGuideWantedPoster:OnConstruct()
  self:SetTabWidgetName("UMG_DetectiveGuide_WantedPoster_New")
end

function SM_Common_DetectiveGuideWantedPoster:OnInitialize(MainModuleConfig)
end

function SM_Common_DetectiveGuideWantedPoster:OnUnInitialize()
end

function SM_Common_DetectiveGuideWantedPoster:OnTabActive(tab_current, tab_before)
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  self:OnTabActiveFinish()
end

function SM_Common_DetectiveGuideWantedPoster:OnTabDeActive(tab_current, tab_next)
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

return SM_Common_DetectiveGuideWantedPoster
