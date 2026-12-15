local s_CSM_A_AffinityTrackData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_A_AffinityTrackData.ACTION_NAME = "Affinity"

function s_CSM_A_AffinityTrackData:OnConstruct()
  self.TrackSource = ""
end

function s_CSM_A_AffinityTrackData:OnInitialize()
end

function s_CSM_A_AffinityTrackData:OnUnInitialize()
end

function s_CSM_A_AffinityTrackData:UpdateActionID()
  return _SP.TrackSystem:UpdateActionID(self.ACTION_NAME)
end

function s_CSM_A_AffinityTrackData:GetActionID()
  return _SP.TrackSystem:GetActionID(self.ACTION_NAME) or -1
end

function s_CSM_A_AffinityTrackData:SetTrackSource(Source)
  self.TrackSource = tostring(Source or "")
end

function s_CSM_A_AffinityTrackData:GetTrackSource()
  return self.TrackSource
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Main(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.preview_content = tostring(Params.preview_content or "")
  event_data.button_name = tostring(Params.button_name or "")
  event_data.is_unlock = tostring(Params.is_unlock or "")
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.fav_character_id_before = tonumber(Params.fav_character_id_before) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  event_data.favorability_num = tonumber(Params.favorability_num) or 0
  event_data.favorability_num_ceiling = tonumber(Params.favorability_num_ceiling) or 0
  event_data.resource_id = tostring(Params.resource_id or "")
  event_data.news_id = tostring(Params.news_id or "")
  event_data.voice_id = tostring(Params.voice_id or "")
  event_data.source = tostring(Params.source or self:GetTrackSource())
  event_data.red_dot = tostring(Params.red_dot or "")
  event_data.status = tostring(Params.status or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Main, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Set(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id_before = tonumber(Params.fav_character_id_before) or 0
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.place_id = tostring(Params.place_id or "")
  event_data.source = tostring(Params.source or self:GetTrackSource())
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Set, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Memoir(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.button_name = tostring(Params.button_name or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Memoir, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Mail(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  event_data.source = tostring(Params.source or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Mail, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Engagement(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.button_name = tostring(Params.button_name or "")
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.is_unlock = tostring(Params.is_unlock or "")
  event_data.location_id = tostring(Params.location_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Engagement, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_AssistantShow(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.place_id = tostring(Params.place_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Assistant_Show, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Mutual(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.button_name = tostring(Params.button_name or "")
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.favorability_stage = tonumber(Params.favorability_stage) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Mutual, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Idle(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  event_data.idle_id = tostring(Params.idle_id or "")
  event_data.is_unlock = tostring(Params.is_unlock or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Idle, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_IdleChange(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  event_data.idle_id = tostring(Params.idle_id or "")
  event_data.is_unlock = tostring(Params.is_unlock or "")
  event_data.result = tonumber(Params.result) or 0
  event_data.message = tostring(Params.message or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Idle_Change, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_Together(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.button_name = tostring(Params.button_name or "")
  event_data.result = tonumber(Params.result) or 0
  event_data.message = tostring(Params.message or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Together, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_TogetherClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.motion_id = tostring(Params.motion_id or "")
  event_data.is_unlock = tostring(Params.is_unlock or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Together_Click, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_TogetherMotion(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.motion_id = tostring(Params.motion_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Together_Motion, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_TogetherRemove(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.motion_id = tostring(Params.motion_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Together_Remove, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_TogetherExit(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.button_name = tostring(Params.button_name or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Together_Exit, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_EngagementLocation(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.location_id = tostring(Params.location_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Engagement_Location, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_EngagementStart(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.location_id = tostring(Params.location_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Engagement_Start, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_EngagementEnd(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.location_id = tostring(Params.location_id or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Engagement_End, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_SendGiftExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  event_data.favorability_num_ceiling = tonumber(Params.favorability_num_ceiling) or 0
  event_data.source = tostring(Params.source or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Send_Gift_Exposure, event_data)
end

function s_CSM_A_AffinityTrackData:TrackDataReport_Affinity_GiftReturn(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.action_id = self:GetActionID()
  event_data.fav_character_id = tonumber(Params.fav_character_id) or 0
  event_data.trigger_condition = tostring(Params.trigger_condition or "")
  event_data.favorability_level = tonumber(Params.favorability_level) or 0
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Favorability, config.SubCategoryType.Favorability_Gift_Return, event_data)
end

return s_CSM_A_AffinityTrackData
