local SM_Common_IntelCenter_GameplayEntryUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_IntelCenter_GameplayEntryUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_GameplayEntryUI/SMC_Common_IntelCenter_GameplayEntryUI"):New()
SM_Common_IntelCenter_GameplayEntryUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_IntelCenter_GameplayEntryUI/SL_Common_IntelCenter_GameplayEntryUI"):New()

function SM_Common_IntelCenter_GameplayEntryUI:OnInitialize(MainModuleConfig)
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
end

function SM_Common_IntelCenter_GameplayEntryUI:OnUnInitialize()
end

function SM_Common_IntelCenter_GameplayEntryUI:BorrowReportTable()
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
    if self._track_system == nil then
      return {}
    end
  end
  return self._track_system:GetEventDataFromPool()
end

function SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
  end
  if nil == self._track_config then
    self._track_config = _SP.TrackSystem.Config
  end
  if self._track_system == nil or nil == self._track_config then
    return
  end
  local event_value = self._track_config.Event_ID[event_key]
  if nil == event_value then
    _SP.Logger.LogError("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter: %s not found in TrackConfig.Event_ID", tostring(event_key))
    return
  end
  local category_value = self._track_config.CategoryType[category_key]
  if nil == category_value then
    _SP.Logger.LogError("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter: %s not found in TrackConfig.CategoryType", tostring(category_key))
    return
  end
  local sub_category_value = self._track_config.SubCategoryType[sub_category_key]
  if nil == sub_category_value then
    _SP.Logger.LogError("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter: %s not found in TrackConfig.SubCategoryType", tostring(sub_category_key))
    return
  end
  if type(event_data) ~= "table" then
    _SP.Logger.LogError("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter: Invalid event_data = %s", tostring(event_data))
    return
  end
  if nil == event_data.action_id then
    event_data.action_id = self._track_system:UpdateActionID(string.format("IntelCenter_%s_%s_%s", event_key, category_key, sub_category_key))
  end
  _SP.Logger.LogWithGFrameNumber("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter: event: %s, category: %s, sub_category: %s, event_data: %s", tostring(event_value), tostring(category_value), tostring(sub_category_value), _SP.TableToString(event_data, 1))
  self._track_system:ActiveFunctionalTrack(event_value, category_value, sub_category_value, event_data)
end

function SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter_EnterAction(event_key, category_key, sub_category_key, event_data)
  if type(event_data) == "table" then
    event_data.action_id = _SP.TrackSystem:UpdateActionID(string.format("IntelCenter_%s_%s", event_key, category_key))
  end
  self:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
end

function SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter_LeaveAction(event_key, category_key, sub_category_key, event_data)
  if type(event_data) == "table" then
    local action_id = _SP.TrackSystem:GetActionID(string.format("IntelCenter_%s_%s", event_key, category_key))
    if nil == action_id then
      _SP.Logger.LogError("SM_Common_IntelCenter_GameplayEntryUI:ReportIntelCenter_LeaveAction: Should call ReportIntelCenter_EnterAction by event = %s and category = %s", tostring(event_key), tostring(category_key))
      return
    end
    event_data.action_id = action_id
  end
  self:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
end

return SM_Common_IntelCenter_GameplayEntryUI
