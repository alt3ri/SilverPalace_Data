local SM_Common_IntelCenter_EntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_IntelCenter_EntranceUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter_EntranceUI/SMC_Common_IntelCenter_EntranceUI"):New()
SM_Common_IntelCenter_EntranceUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_IntelCenter_EntranceUI/SL_Common_IntelCenter_EntranceUI"):New()

function SM_Common_IntelCenter_EntranceUI:OnConstruct(MainModuleConfig)
end

function SM_Common_IntelCenter_EntranceUI:OnInitialize(MainModuleConfig)
  self.Popup = self:GetOtherSubModule("Popup")
  self.RedDotUI = self:GetOtherSubModule("RedDotUI")
  self:ReportIntelCenter_EnterAction("Click", "Intel_Center", "Intel_Center_Enter", self:BorrowReportTable())
end

function SM_Common_IntelCenter_EntranceUI:OnUnInitialize()
  self:ReportIntelCenter_LeaveAction("Click", "Intel_Center", "Intel_Center_Leave", self:BorrowReportTable())
end

function SM_Common_IntelCenter_EntranceUI:NeedAutoTickSystem()
  return false
end

function SM_Common_IntelCenter_EntranceUI:ShowToastWidgetByID(trans_index, localize_mark, ...)
  if self.Popup == nil then
    _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index, localize_mark, ...)
end

function SM_Common_IntelCenter_EntranceUI:BorrowReportTable()
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
    if self._track_system == nil then
      return {}
    end
  end
  return self._track_system:GetEventDataFromPool()
end

function SM_Common_IntelCenter_EntranceUI:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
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
    _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter: %s not found in TrackConfig.Event_ID", tostring(event_key))
    return
  end
  local category_value = self._track_config.CategoryType[category_key]
  if nil == category_value then
    _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter: %s not found in TrackConfig.CategoryType", tostring(category_key))
    return
  end
  local sub_category_value = self._track_config.SubCategoryType[sub_category_key]
  if nil == sub_category_value then
    _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter: %s not found in TrackConfig.SubCategoryType", tostring(sub_category_key))
    return
  end
  if type(event_data) ~= "table" then
    _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter: Invalid event_data = %s", tostring(event_data))
    return
  end
  if nil == event_data.action_id then
    event_data.action_id = self._track_system:UpdateActionID(string.format("IntelCenter_%s_%s_%s", event_key, category_key, sub_category_key))
  end
  _SP.Logger.LogWithGFrameNumber("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter: event: %s, category: %s, sub_category: %s, event_data: %s", tostring(event_value), tostring(category_value), tostring(sub_category_value), _SP.TableToString(event_data, 1))
  self._track_system:ActiveFunctionalTrack(event_value, category_value, sub_category_value, event_data)
end

function SM_Common_IntelCenter_EntranceUI:ReportIntelCenter_EnterAction(event_key, category_key, sub_category_key, event_data)
  if type(event_data) == "table" then
    event_data.action_id = _SP.TrackSystem:UpdateActionID(string.format("IntelCenter_%s_%s", event_key, category_key))
  end
  self:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
end

function SM_Common_IntelCenter_EntranceUI:ReportIntelCenter_LeaveAction(event_key, category_key, sub_category_key, event_data)
  if type(event_data) == "table" then
    local action_id = _SP.TrackSystem:GetActionID(string.format("IntelCenter_%s_%s", event_key, category_key))
    if nil == action_id then
      _SP.Logger.LogError("SM_Common_IntelCenter_EntranceUI:ReportIntelCenter_LeaveAction: Should call ReportIntelCenter_EnterAction by event = %s and category = %s", tostring(event_key), tostring(category_key))
      return
    end
    event_data.action_id = action_id
  end
  self:ReportIntelCenter(event_key, category_key, sub_category_key, event_data)
end

return SM_Common_IntelCenter_EntranceUI
