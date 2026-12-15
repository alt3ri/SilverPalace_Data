local Base = require(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local s_CSM_NUI_NewspaperHistoryUI = _SP.LuaClass(Base)
local WIDGET_NAME = "UMG_NewsPaper_History"

function s_CSM_NUI_NewspaperHistoryUI:OnConstruct(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.NewspaperHistoryUI,
    WidgetName = WIDGET_NAME
  })
end

function s_CSM_NUI_NewspaperHistoryUI:OnInitialize(waitingList)
  self._newspaperSys = self:GetOtherSubModule("Newspaper")
end

function s_CSM_NUI_NewspaperHistoryUI:OnInitializeNetworkData(waitingList)
end

function s_CSM_NUI_NewspaperHistoryUI:OnActive()
end

function s_CSM_NUI_NewspaperHistoryUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_NUI_NewspaperHistoryUI:OnClear(waitingList)
end

function s_CSM_NUI_NewspaperHistoryUI:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_NUI_NewspaperHistoryUI:GetCurFeatureKey()
  return "NewspaperHistory"
end

function s_CSM_NUI_NewspaperHistoryUI:GetHistory()
  return self._newspaperSys:GetHistory()
end

function s_CSM_NUI_NewspaperHistoryUI:GetHistoryMessageDisplayData(historyIssueViewData)
  local ret = {}
  if self._newspaperSys ~= nil and nil ~= historyIssueViewData then
    local messages = historyIssueViewData.MessageIDs
    for slot, id in ipairs(messages) do
      local displayData = self._newspaperSys:GetMessageDisplayData(id, slot)
      ret[slot] = displayData
    end
  end
  return ret
end

function s_CSM_NUI_NewspaperHistoryUI:TrackDataReport_Newspaper_ViewPaper(NewsID)
  if type(NewsID) ~= "number" or NewsID <= 0 or 0 ~= NewsID % 1 then
    _SP.Logger.LogWarn("[NewspaperHistoryUI] TrackDataReport_Newspaper_ViewPaper: invalid period ID %s", tostring(NewsID))
    return false
  end
  local TrackSystem = _SP.TrackSystem
  if nil == TrackSystem then
    _SP.Logger.LogWarn("[NewspaperHistoryUI] TrackDataReport_Newspaper_ViewPaper: TrackSystem unavailable")
    return false
  end
  local EventData = TrackSystem:GetEventDataFromPool()
  EventData.news_id = tostring(NewsID)
  TrackSystem:ActiveFunctionalTrack(TrackSystem.Config.Event_ID.Click, TrackSystem.Config.CategoryType.Newspaper, TrackSystem.Config.SubCategoryType.View_Paper, EventData)
  return true
end

return s_CSM_NUI_NewspaperHistoryUI
