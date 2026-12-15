local SM_Common_Tutorial = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Tutorial.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Tutorial/SMC_Common_Tutorial"):New()
SM_Common_Tutorial.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Tutorial/SL_Common_Tutorial"):New()

function SM_Common_Tutorial:OnInitialize(MainModuleConfig)
  self.CurrentTab = "search"
  self.LastTutorialID = ""
  self.LastPageIndex = -1
  self.TabNameMap = {
    [1] = "search",
    [2] = "system",
    [3] = "fight",
    [4] = "enemy"
  }
end

function SM_Common_Tutorial:OnUnInitialize()
  self.CurrentTab = nil
  self.LastTutorialID = nil
  self.LastPageIndex = nil
end

function SM_Common_Tutorial:GetCurrentTutorialLeaveInfo()
  if not self.LastTutorialID or self.LastTutorialID == "" then
    return nil
  end
  return {
    tutorial_id = self.LastTutorialID,
    last_page = self.LastPageIndex
  }
end

function SM_Common_Tutorial:UpdateCurrentTab(TabName)
  self.CurrentTab = TabName
end

function SM_Common_Tutorial:UpdateCurrentTutorial(TutorialID, PageIndex)
  self.LastTutorialID = TutorialID or self.LastTutorialID
  self.LastPageIndex = PageIndex or self.LastPageIndex
end

function SM_Common_Tutorial:TrackDataReport_Tutorial_Enter(TabName)
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Tutorial")
  event_data.current_tab = TabName
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Tutorial_System, config.SubCategoryType.Tutorial_Enter, event_data)
end

function SM_Common_Tutorial:TrackDataReport_Tutorial_Click(button_name, Params)
  Params = Params or {}
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Tutorial")
  event_data.button_name = button_name
  event_data.current_tab = Params.current_tab or self.CurrentTab
  event_data.tutorial_id = Params.tutorial_id
  event_data.page_current = Params.page_current
  event_data.page_total = Params.page_total
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.Click, _SP.TrackSystem.Config.CategoryType.Tutorial_System, _SP.TrackSystem.Config.SubCategoryType.Tutorial_Click, event_data)
end

function SM_Common_Tutorial:TrackDataReport_Tutorial_Leave(close_type)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = _SP.TrackSystem:UpdateActionID("Tutorial")
  event_data.current_tab = self.CurrentTab
  local TutorialLeaveInfo = self:GetCurrentTutorialLeaveInfo()
  if TutorialLeaveInfo then
    event_data.tutorial_id = tostring(TutorialLeaveInfo.tutorial_id)
    event_data.last_page = TutorialLeaveInfo.last_page
  end
  event_data.close_type = close_type or 2
  _SP.TrackSystem:ActiveFunctionalTrack(_SP.TrackSystem.Config.Event_ID.User_Event, _SP.TrackSystem.Config.CategoryType.Tutorial_System, _SP.TrackSystem.Config.SubCategoryType.Tutorial_Leave, event_data)
end

return SM_Common_Tutorial
