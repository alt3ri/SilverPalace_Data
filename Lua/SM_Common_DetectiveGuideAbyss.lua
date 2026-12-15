local SM_Common_DetectiveGuideAbyss = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideAbyss.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideAbyss/SMC_Common_DetectiveGuideAbyss"):New()
SM_Common_DetectiveGuideAbyss.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideAbyss/SL_Common_DetectiveGuideAbyss"):New()

function SM_Common_DetectiveGuideAbyss:OnConstruct()
  self:SetTabWidgetName("UMG_DetectiveGuideUI_AbyssPanel")
end

function SM_Common_DetectiveGuideAbyss:OnInitialize(MainModuleConfig)
end

function SM_Common_DetectiveGuideAbyss:OnUnInitialize()
end

function SM_Common_DetectiveGuideAbyss:OnTabInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideAbyss")
  if System then
    System:OnTabInitialize()
  end
end

function SM_Common_DetectiveGuideAbyss:OnTabUnInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideAbyss")
  if System then
    System:OnTabUnInitialize()
  end
end

function SM_Common_DetectiveGuideAbyss:OnTabActive(tab_current, tab_before)
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  self:OnTabActiveFinish()
end

function SM_Common_DetectiveGuideAbyss:OnTabDeActive(tab_current, tab_next)
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

function SM_Common_DetectiveGuideAbyss:GetDeActiveParams_Abyss()
  local System = self:GetSubModuleSystem("DetectiveGuideAbyss")
  if System then
    return System:GetDeActiveParams()
  end
  return {}
end

return SM_Common_DetectiveGuideAbyss
