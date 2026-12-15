local OutsideAttributeUIRowDataClass = require("Module/CommonSubModule/SubModule_OutsideAttributeUI/Utility/OutsideAttributeUIRowData")
local s_CSM_OAUI_DisplayList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OAUI_DisplayList:OnConstruct()
  local OutsideAttributeDisplayEntry = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeDisplayEntry
  self._parse_info_map = {
    Character = {
      func = self._ParseCharacter,
      default_display_entry = OutsideAttributeDisplayEntry.CharacterTotal
    },
    PreviewCharacter = {
      func = self._ParsePreviewCharacter,
      default_display_entry = OutsideAttributeDisplayEntry.CharacterTotal
    },
    TempCharacter = {
      func = self._ParseTempCharacter,
      default_display_entry = OutsideAttributeDisplayEntry.CharacterTotal
    },
    SilverCreature = {
      func = self._ParseSilverCreature,
      default_display_entry = OutsideAttributeDisplayEntry.SilverCreatureTotal
    },
    WantedSilverCreature = {
      func = self._ParseWantedSilverCreature,
      default_display_entry = OutsideAttributeDisplayEntry.SilverCreatureTotal
    }
  }
  self._request_details = false
  self._details_load_succeeded = false
  self._details_request_pending = false
end

function s_CSM_OAUI_DisplayList:OnInitialize()
  local OutsideAttributeModule = self:GetOtherSubModule("OutsideAttribute")
  self.OutsideAttributeModule = OutsideAttributeModule
  if nil ~= OutsideAttributeModule then
    self.OutsideAttributeUtility = OutsideAttributeModule:GetSubModuleSystem("Utility")
    if nil == self.OutsideAttributeUtility then
      _SP.Logger.LogError("s_CSM_OAUI_DisplayList:OnInitialize: SubSystem Utility not found in SubModule OutsideAttributeModule !")
    end
  else
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:OnInitialize: SubModule OutsideAttributeModule not found !")
  end
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.OutsideAttributeDisplayList,
    WidgetName = "UMG_AttributeList_Main"
  })
end

function s_CSM_OAUI_DisplayList:OnUnInitialize()
  self:_CancelDetailsRequest()
  self._display_group_list = nil
  self._ui_row_data_list = {}
  self._request_details = false
  self._details_load_succeeded = false
end

function s_CSM_OAUI_DisplayList:OnSystemFunctionLoad(Params, WaitingList, SystemFunctionType)
  self:_CancelDetailsRequest()
  self._display_group_list = nil
  self._ui_row_data_list = {}
  self._request_details = false
  self._details_load_succeeded = false
  local active_reason, active_params, parse_info = self:_ExtractParams(Params, "LoadParams")
  if nil == active_params or "Character" ~= active_reason and "TempCharacter" ~= active_reason or active_params.RequestDetails ~= true then
    return
  end
  self._request_details = true
  self:_ParseParams(active_params, "TID", 1)
  self:_ParseParams(active_params, "DisplayEntry", 2, parse_info.default_display_entry)
  local inst_id = self:_ResolveDetailsInstID(active_reason, active_params)
  if nil == inst_id or nil == self.OutsideAttributeModule or nil == WaitingList then
    return
  end
  self._details_waiting_handle = WaitingList:RegisterWaitingList("s_CSM_OAUI_DisplayList_RequestDetails")
  if nil == self._details_waiting_handle then
    return
  end
  self._details_request_pending = true
  local requested = self.OutsideAttributeModule:Request_QueryDetails(inst_id, active_params.DisplayEntry, self, self._OnDetailsResponse)
  if not requested then
    self._details_request_pending = false
    self:_FinishDetailsWaiting()
  end
end

function s_CSM_OAUI_DisplayList:OnSystemFunctionActive(Params, SystemFunctionType)
  self:_ParseCharacterCommonReportParams(Params)
  self:ReportCharacterOutsideAttributeUI("Click", "Character", "Character_Detail")
  if self._request_details then
    if self._details_load_succeeded then
      self.ParentSubModule:OpenWidget("UMG_AttributeList_Main")
    else
      _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:OnSystemFunctionActive: Request details failed !")
      self:ManualActiveFinish()
      self:TryExitSystem()
    end
    return
  end
  if self:_Parse(Params) then
    self.ParentSubModule:OpenWidget("UMG_AttributeList_Main")
  else
    _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:OnSystemFunctionActive: Parse params failed ! %s", _SP.TableToString(Params.ActiveParams, 3))
    self:ManualActiveFinish()
    self:TryExitSystem()
  end
end

function s_CSM_OAUI_DisplayList:OnSystemFunctionUnLoad(Params, SystemFunctionType)
  self:_CancelDetailsRequest()
  self._display_group_list = nil
  self._ui_row_data_list = {}
  self._request_details = false
  self._details_load_succeeded = false
end

function s_CSM_OAUI_DisplayList:ManualActiveFinish()
  if self.HandleProxy ~= nil then
    if nil ~= self.HandleProxy.SystemFunctionHandle then
      self.HandleProxy.SystemFunctionHandle:OnSystemFunctionActiveFinish()
    else
      _SP.Logger.LogError("s_CSM_OAUI_DisplayList:ManualActiveFinish: self.HandleProxy.SystemFunctionHandle is nil !")
    end
  else
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:ManualActiveFinish: self.HandleProxy is nil !")
  end
end

function s_CSM_OAUI_DisplayList:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  else
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:TryExitSystem: self.HandleProxy is nil !")
  end
end

function s_CSM_OAUI_DisplayList:_FinishDetailsWaiting()
  if self._details_waiting_handle ~= nil then
    self._details_waiting_handle:OnWaitingOver()
    self._details_waiting_handle = nil
  end
end

function s_CSM_OAUI_DisplayList:_CancelDetailsRequest()
  local canceled = false
  if self._details_request_pending and self.OutsideAttributeModule ~= nil then
    canceled = self.OutsideAttributeModule:CancelRequest_QueryDetails(self, self._OnDetailsResponse)
  end
  self._details_request_pending = false
  self:_FinishDetailsWaiting()
  return canceled
end

function s_CSM_OAUI_DisplayList:_OnDetailsResponse(result, inst_id, display_group_list)
  if not self._details_request_pending then
    return
  end
  self._details_request_pending = false
  if 0 == result and type(display_group_list) == "table" then
    self._display_group_list = display_group_list
    self:Build(display_group_list)
    self._details_load_succeeded = true
  end
  self:_FinishDetailsWaiting()
end

function s_CSM_OAUI_DisplayList:_ResolveDetailsInstID(active_reason, active_params)
  local inst_id = active_params.UID
  if type(inst_id) == "number" and 0 ~= inst_id then
    return inst_id
  end
  local tid = active_params.TID
  if type(tid) ~= "number" then
    return nil
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil == PlayerDetailDataModule then
    return nil
  end
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource
  local data_source = "Character" == active_reason and CharacterDataSource.Server or CharacterDataSource.Trial
  inst_id = PlayerDetailDataModule:GetInstIDByCharacterID(tid, data_source)
  return type(inst_id) == "number" and inst_id > 0 and inst_id or nil
end

function s_CSM_OAUI_DisplayList:_ExtractParams(params, from)
  if type(params) ~= "table" or type(params[from]) ~= "table" then
    return nil, nil, nil
  end
  local map = params[from]
  for active_reason, parse_info in pairs(self._parse_info_map) do
    local active_params = map[active_reason]
    if type(active_params) == "table" then
      return active_reason, active_params, parse_info
    end
  end
  return nil, nil, nil
end

function s_CSM_OAUI_DisplayList:_Parse(params)
  if self.OutsideAttributeUtility == nil then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:_Parse: OutsideAttributeUtility not found !")
    return false
  end
  if type(params) ~= "table" then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:_Parse: Params is nil !")
    return false
  end
  if "table" ~= type(params.ActiveParams) then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:_Parse: Params.ActiveParams is nil !")
    return false
  end
  local _, active_params, parse_info = self:_ExtractParams(params, "ActiveParams")
  if nil == active_params then
    return false
  end
  self:_ParseParams(active_params, "TID", 1)
  self:_ParseParams(active_params, "DisplayEntry", 2, parse_info.default_display_entry)
  self:_ParseParams(active_params, "IsFull", 3)
  local result = self:_ParseDataMap(active_params)
  result = result or parse_info.func(self, active_params)
  if result then
    self:Build(self._display_group_list)
  end
  return result
end

function s_CSM_OAUI_DisplayList:_ParseParams(active_params, field_name, int_args_index, default_value)
  if nil ~= active_params[field_name] then
    return
  end
  if nil ~= int_args_index and type(active_params.IntArgs) == "table" and nil ~= active_params.IntArgs[int_args_index] then
    active_params[field_name] = active_params.IntArgs[int_args_index]
  elseif nil ~= default_value then
    active_params[field_name] = default_value
  end
end

function s_CSM_OAUI_DisplayList:_ParseDataMap(active_params)
  if type(active_params.DataMap) == "table" then
    if 1 == active_params.IsFull then
      self._display_group_list = self.OutsideAttributeUtility:BuildAttributeDisplayGroupFullList(active_params.DataMap, active_params.DisplayEntry)
    else
      self._display_group_list = self.OutsideAttributeUtility:BuildAttributeDisplayGroupList(active_params.DataMap, active_params.DisplayEntry)
    end
    return true
  elseif "table" == type(active_params.BriefDataMap) then
    if 1 == active_params.IsFull then
      self._display_group_list = self.OutsideAttributeUtility:BuildAttributeDisplayGroupFullList_Brief(active_params.BriefDataMap, active_params.DisplayEntry)
    else
      self._display_group_list = self.OutsideAttributeUtility:BuildAttributeDisplayGroupList_Brief(active_params.BriefDataMap, active_params.DisplayEntry)
    end
    return true
  end
  return false
end

function s_CSM_OAUI_DisplayList:_ParseCharacter(active_params)
  local uid = active_params.UID
  if type(uid) ~= "number" then
    local tid = active_params.TID
    if type(tid) ~= "number" then
      _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseCharacter: Character id not found in ActiveParams !")
      return false
    end
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseCharacter: SubModule PlayerDetailDataModule not found !")
      return false
    end
    uid = PlayerDetailDataModule:GetInstIDByCharacterID(tid, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server)
    if uid <= 0 then
      return false
    end
  end
  if 1 == active_params.IsFull then
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupFullList("CharacterOutsideAttribute", uid, active_params.DisplayEntry)
  else
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupList("CharacterOutsideAttribute", uid, active_params.DisplayEntry)
  end
  return nil ~= self._display_group_list
end

function s_CSM_OAUI_DisplayList:_ParsePreviewCharacter(active_params)
  local tid = active_params.UID or active_params.TID
  if type(tid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseTempCharacter: Character id not found in ActiveParams !")
    return false
  end
  if 1 == active_params.IsFull then
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupFullList("PreviewCharacterOutsideAttribute", tid, active_params.DisplayEntry)
  else
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupList("PreviewCharacterOutsideAttribute", tid, active_params.DisplayEntry)
  end
  return self._display_group_list ~= nil
end

function s_CSM_OAUI_DisplayList:_ParseTempCharacter(active_params)
  local uid = active_params.UID
  if type(uid) ~= "number" then
    local tid = active_params.TID
    if type(tid) ~= "number" then
      _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseCharacter: Character id not found in ActiveParams !")
      return false
    end
    local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseCharacter: SubModule PlayerDetailDataModule not found !")
      return false
    end
    uid = PlayerDetailDataModule:GetInstIDByCharacterID(tid, _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Trial)
    if uid <= 0 then
      return false
    end
  end
  if 1 == active_params.IsFull then
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupFullList("TempCharacterOutsideAttribute", uid, active_params.DisplayEntry)
  else
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupList("TempCharacterOutsideAttribute", uid, active_params.DisplayEntry)
  end
  return nil ~= self._display_group_list
end

function s_CSM_OAUI_DisplayList:_ParseSilverCreature(active_params)
  local uid = active_params.UID
  if type(uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseSilverCreature: Silver creature unique id not found in ActiveParams !")
    return false
  end
  if 1 == active_params.IsFull then
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupFullList("SilverCreatureOutsideAttribute", uid, active_params.DisplayEntry)
  else
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupList("SilverCreatureOutsideAttribute", uid, active_params.DisplayEntry)
  end
  return self._display_group_list ~= nil
end

function s_CSM_OAUI_DisplayList:_ParseWantedSilverCreature(active_params)
  local uid = active_params.UID
  if type(uid) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_OAUI_DisplayList:_ParseWantedSilverCreature: Wanted poster silver creature unique id not found in ActiveParams !")
    return false
  end
  if 1 == active_params.IsFull then
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupFullList("WantedSilverCreatureOutsideAttribute", uid, active_params.DisplayEntry)
  else
    self._display_group_list = self.OutsideAttributeUtility:GetAttributeDisplayGroupList("WantedSilverCreatureOutsideAttribute", uid, active_params.DisplayEntry)
  end
  return self._display_group_list ~= nil
end

function s_CSM_OAUI_DisplayList:_AppendRow(row_type, data, parent)
  local row = OutsideAttributeUIRowDataClass.New(#self._ui_row_data_list + 1, row_type, data, parent)
  self._ui_row_data_list[#self._ui_row_data_list + 1] = row
  if nil ~= parent then
    parent:AddChild(row)
  end
  return row
end

function s_CSM_OAUI_DisplayList:_BuildSourceGroup(attribute_row, attribute_data, is_extra)
  local source_list = attribute_data.SourceList
  if type(source_list) ~= "table" then
    return
  end
  local has_source = false
  for _, source_data in ipairs(source_list) do
    if is_extra and source_data:HasExtraValue() or not is_extra and source_data:HasBaseValue() then
      has_source = true
      break
    end
  end
  if not has_source then
    return
  end
  local title_config = self.ParentSubModule.SubModuleConfig.SourceGroupTitleTextID
  local text_id = is_extra and title_config.Extra or title_config.Base
  local value = attribute_data.BaseValue
  if is_extra then
    value = attribute_data.ExtraValue
  end
  if nil == value then
    value = self.OutsideAttributeUtility:GetOutsideAttributeValueString(attribute_data.ID, 0)
  end
  local title_data = OutsideAttributeUIRowDataClass.NewSourceGroupTitleData(text_id, value, is_extra)
  local row_type = OutsideAttributeUIRowDataClass.OutsideAttributeUIRowType
  local title_row = self:_AppendRow(row_type.AttributeSourceGroupTitle, title_data, attribute_row)
  for _, source_data in ipairs(source_list) do
    if is_extra and source_data:HasExtraValue() or not is_extra and source_data:HasBaseValue() then
      self:_AppendRow(row_type.AttributeSource, source_data, title_row)
    end
  end
end

function s_CSM_OAUI_DisplayList:Build(display_group_list)
  self._ui_row_data_list = {}
  if type(display_group_list) ~= "table" then
    return self._ui_row_data_list
  end
  local row_type = OutsideAttributeUIRowDataClass.OutsideAttributeUIRowType
  for _, display_group in ipairs(display_group_list) do
    local group_row = self:_AppendRow(row_type.AttributeGroupTitle, display_group, nil)
    for _, attribute_data in ipairs(display_group.AttributeList) do
      local attribute_row = self:_AppendRow(row_type.Attribute, attribute_data, group_row)
      self:_BuildSourceGroup(attribute_row, attribute_data, false)
      self:_BuildSourceGroup(attribute_row, attribute_data, true)
    end
  end
  return self._ui_row_data_list
end

function s_CSM_OAUI_DisplayList:GetDisplayGroupList()
  return self._display_group_list
end

function s_CSM_OAUI_DisplayList:GetUIRowDataList()
  return self._ui_row_data_list
end

function s_CSM_OAUI_DisplayList:_ParseCharacterCommonReportParams(params)
  if type(params) ~= "table" then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:_ParseCharacterCommonReportParams: Params is nil !")
    return false
  end
  if "table" ~= type(params.ActiveParams) then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:_ParseCharacterCommonReportParams: Params.ActiveParams is nil !")
    return false
  end
  local active_reason, active_params, parse_info = self:_ExtractParams(params, "ActiveParams")
  if "Character" ~= active_reason and "PreviewCharacter" ~= active_reason and "TempCharacter" ~= active_reason or nil == active_params then
    return false
  end
  self:_ParseParams(active_params, "TID", 1)
  if nil == active_params.TID or nil == active_params.CharacterTrainingMode then
    return false
  end
  self._character_common_report_params = {
    action_id = nil ~= self.HandleProxy and self.HandleProxy:GetTrackActionID() or _SP.TrackSystem:UpdateActionID("s_CSM_OAUI_DisplayList"),
    character_system_mode = tostring(math.tointeger(active_params.CharacterTrainingMode) or 0),
    current_character_id = tostring(math.tointeger(active_params.TID) or 0),
    current_character_uid = tostring(math.tointeger(active_params.UID or active_params.TID) or 0)
  }
  return true
end

function s_CSM_OAUI_DisplayList:BorrowReportTable()
  if self._track_system == nil then
    self._track_system = _SP.TrackSystem
    if self._track_system == nil then
      return {}
    end
  end
  return self._track_system:GetEventDataFromPool()
end

function s_CSM_OAUI_DisplayList:ReportCharacterOutsideAttributeUI(event_key, category_key, sub_category_key, event_data)
  if self._character_common_report_params == nil then
    return
  end
  if nil == self._track_system then
    self._track_system = _SP.TrackSystem
  end
  if nil == self._track_config then
    self._track_config = _SP.TrackSystem.Config
  end
  if nil == self._track_system or nil == self._track_config then
    return
  end
  local event_value = self._track_config.Event_ID[event_key]
  if nil == event_value then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:ReportCharacterOutsideAttributeUI: %s not found in TrackConfig.Event_ID", tostring(event_key))
    return
  end
  local category_value = self._track_config.CategoryType[category_key]
  if nil == category_value then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:ReportCharacterOutsideAttributeUI: %s not found in TrackConfig.CategoryType", tostring(category_key))
    return
  end
  local sub_category_value = self._track_config.SubCategoryType[sub_category_key]
  if nil == sub_category_value then
    _SP.Logger.LogError("s_CSM_OAUI_DisplayList:ReportCharacterOutsideAttributeUI: %s not found in TrackConfig.SubCategoryType", tostring(sub_category_key))
    return
  end
  if type(event_data) ~= "table" then
    event_data = self._track_system:GetEventDataFromPool()
  end
  _SP.SPUtil.MergeTable(event_data, self._character_common_report_params)
  _SP.Logger.LogWithGFrameNumber("s_CSM_OAUI_DisplayList:ReportCharacterOutsideAttributeUI: event: %s, category: %s, sub_category: %s, event_data: %s", tostring(event_value), tostring(category_value), tostring(sub_category_value), _SP.TableToString(event_data, 1))
  self._track_system:ActiveFunctionalTrack(event_value, category_value, sub_category_value, event_data)
end

return s_CSM_OAUI_DisplayList
