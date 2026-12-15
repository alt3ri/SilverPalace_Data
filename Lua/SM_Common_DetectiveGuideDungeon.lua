local SM_Common_DetectiveGuideDungeon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_TabContentUI)
SM_Common_DetectiveGuideDungeon.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideDungeon/SMC_Common_DetectiveGuideDungeon"):New()
SM_Common_DetectiveGuideDungeon.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_DetectiveGuideDungeon/SL_Common_DetectiveGuideDungeon"):New()

function SM_Common_DetectiveGuideDungeon:OnConstruct()
  self:SetTabWidgetName("UMG_DetectiveGuideUI_DungeonPanel")
end

function SM_Common_DetectiveGuideDungeon:OnInitialize()
end

function SM_Common_DetectiveGuideDungeon:OnUnInitialize()
end

function SM_Common_DetectiveGuideDungeon:OnTabInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideDungeon")
  if System then
    System:OnTabInitialize()
  end
end

function SM_Common_DetectiveGuideDungeon:OnTabUnInitialize()
  local System = self:GetSubModuleSystem("DetectiveGuideDungeon")
  if System then
    System:OnTabUnInitialize()
  end
end

function SM_Common_DetectiveGuideDungeon:GetDeActiveParams_Dungeon()
  local System = self:GetSubModuleSystem("DetectiveGuideDungeon")
  if System then
    return System:GetDeActiveParams()
  end
  return {}
end

function SM_Common_DetectiveGuideDungeon:OnTabActive(tab_current, tab_before)
  self.Super.Super.OnTabActive(self, tab_current, tab_before)
  self:OnTabActiveFinish()
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("DetectiveGuideDungeon")
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Dungeons, _SP.TrackSystem.Config.SubCategoryType.Battle_Interface_Enter, event_data)
end

function SM_Common_DetectiveGuideDungeon:OnTabDeActive(tab_current, tab_next)
  self.Super.Super.OnTabDeActive(self, tab_current, tab_next)
  self:OnTabDeActiveFinish()
end

return SM_Common_DetectiveGuideDungeon
