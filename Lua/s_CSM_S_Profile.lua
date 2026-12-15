local s_CSM_S_Profile = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_Profile:OnConstruct()
  self._player_profile_data = self.ParentSubModule.SubModuleConfig.ProfileDataClass.New(_SP.NetWork:GetPlayerUID() or 0)
  self._player_profile_data.Name = _SP.NetWork:GetMainRoleName() or ""
  self._player_profile_data.NameCode = _SP.NetWork:GetPlayerNameCode()
  self._player_profile_data.Level = _SP.NetWork:GetPlayerTeamLevel()
  self._player_profile_data.WorldLevel = _SP.NetWork:GetWorldLevelMax()
  local player_info = _SP.NetWork:GetPlayerInfo()
  self._player_profile_data.Gender = nil ~= player_info and player_info.gender or _SP.MsgEnum.EnmGender.ENM_GENDER_INVALID
  self._unlocked_head_icon_map = {}
  self._unlocked_head_frame_map = {}
  self._unlocked_title_map = {}
  self._unlocked_decoration_map = {}
  self._other_player_profile_map = {}
  self._profile_query_queue = {}
  self._active_profile_query = nil
  self._display_character_query_queue = {}
  self._active_display_character_query = nil
  self._profile_derived_bind_map = {}
  self._profile_derived_module_map = {}
  self._is_google_play_channel = nil
  self._player_name_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_family_role_name_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_head_icon_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_head_frame_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_title_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_decoration_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_introduction_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_display_characters_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_head_icon_unlocked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_head_frame_unlocked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_title_unlocked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._player_decoration_unlocked_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._full_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_FULL_DATA_RSP.cmd, self, self._Response_Data)
  self._query_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_RSP.cmd, self, self._Response_QueryProfile)
  self._query_display_characters_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_QUERY_DISPLAY_CHARACTERS_RSP.cmd, self, self._Response_QueryDisplayCharacters)
  self._rename_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RENAME_ROLE.cmd, self, self._Response_Rename)
  self._rename_family_role_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RENAME_SECOND_ROLE.cmd, self, self._Response_RenameFamilyRole)
  self._change_head_icon_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_ICON_RSP.cmd, self, self._Response_ChangeHeadIcon)
  self._change_head_frame_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_HEAD_FRAME_RSP.cmd, self, self._Response_ChangeHeadFrame)
  self._change_title_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_TITLE_RSP.cmd, self, self._Response_ChangeTitle)
  self._change_decoration_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DECORATION_RSP.cmd, self, self._Response_ChangeDecoration)
  self._introduction_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_INTRODUCTION_RSP.cmd, self, self._Response_ChangeIntroduction)
  self._change_display_characters_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_CHANGE_DISPLAY_CHARACTERS_RSP.cmd, self, self._Response_ChangeDisplayCharacters)
  self._head_icon_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_HEAD_ICON_UNLOCK_NTF.cmd, self, self._Notify_HeadIconUnlocked)
  self._head_frame_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_HEAD_FRAME_UNLOCK_NTF.cmd, self, self._Notify_HeadFrameUnlocked)
  self._title_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_TITLE_UNLOCK_NTF.cmd, self, self._Notify_TitleUnlocked)
  self._decoration_unlock_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_PROFILE_DECORATION_UNLOCK_NTF.cmd, self, self._Notify_DecorationUnlocked)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._net_on_establish_event_id = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablish)
end

function s_CSM_S_Profile:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:Request_Data()
  self._data_waiting_handle = waiting_list:RegisterWaitingList("s_CSM_S_Profile")
end

function s_CSM_S_Profile:OnInitialize()
  self:_ValidateProfileElementConfig()
  self:_InitDefaultElementIDs()
  self:_RegisterProfileDerivedDataDelegates()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(SystemFunctionType.ProfilePreviewUI, self, self._CheckProfilePreviewUIParams)
  self:_SyncAllProfileDerivedData()
end

function s_CSM_S_Profile:OnUnInitialize()
  self:_UnRegisterProfileDerivedDataDelegates()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(SystemFunctionType.ProfilePreviewUI)
  _SP.NetWork:UnRegisterNetHandler(self._full_data_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._query_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._query_display_characters_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._rename_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._rename_family_role_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_head_icon_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_head_frame_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_title_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_decoration_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._introduction_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._change_display_characters_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._head_icon_unlock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._head_frame_unlock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._title_unlock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._decoration_unlock_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._net_on_establish_event_id)
  _SP.SPUtil.ResetTable(self._unlocked_head_icon_map)
  _SP.SPUtil.ResetTable(self._unlocked_head_frame_map)
  _SP.SPUtil.ResetTable(self._unlocked_title_map)
  _SP.SPUtil.ResetTable(self._unlocked_decoration_map)
  _SP.SPUtil.ResetTable(self._other_player_profile_map)
  self._default_head_icon_id_male = nil
  self._default_head_icon_id_female = nil
  self._default_head_frame_id = nil
  self._default_title_id = nil
  self._default_decoration_id = nil
  self._is_google_play_channel = nil
  for _, request in ipairs(self._profile_query_queue) do
    self:_ReleaseQueryRequest(request)
  end
  for _, request in ipairs(self._display_character_query_queue) do
    self:_ReleaseQueryRequest(request)
  end
  _SP.SPUtil.ResetTable(self._profile_query_queue)
  _SP.SPUtil.ResetTable(self._display_character_query_queue)
  if nil ~= self._active_profile_query then
    self:_ReleaseQueryRequest(self._active_profile_query)
    self._active_profile_query = nil
  end
  if nil ~= self._active_display_character_query then
    self:_ReleaseQueryRequest(self._active_display_character_query)
    self._active_display_character_query = nil
  end
  if nil ~= self._data_waiting_handle then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
end

function s_CSM_S_Profile:_ReleaseQueryRequest(request)
  self.ParentSubModule:ReturnTempTable(request.request_result_list)
  self.ParentSubModule:ReturnTempTable(request)
end

function s_CSM_S_Profile:Request_Data(local_resp)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_Data")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_FULL_DATA_REQ, {}, false, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_Data(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_Data: %s", tostring(msg.result))
  if self._data_waiting_handle ~= nil then
    self._data_waiting_handle:OnWaitingOver()
    self._data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  self._player_profile_data:ParseFromProtocol(msg.profile_data)
  self:_ApplyLocalPlayerGender(self._player_profile_data)
  _SP.SPUtil.ResetTable(self._unlocked_head_icon_map)
  _SP.SPUtil.ResetTable(self._unlocked_head_frame_map)
  _SP.SPUtil.ResetTable(self._unlocked_title_map)
  _SP.SPUtil.ResetTable(self._unlocked_decoration_map)
  for _, head_icon_id in pairs(msg.unlocked_head_icon_list or {}) do
    self._unlocked_head_icon_map[head_icon_id] = true
  end
  for _, head_frame_id in pairs(msg.unlocked_head_frame_list or {}) do
    self._unlocked_head_frame_map[head_frame_id] = true
  end
  for _, title_id in pairs(msg.unlocked_title_list or {}) do
    self._unlocked_title_map[title_id] = true
  end
  for _, decoration_id in pairs(msg.unlocked_decoration_list or {}) do
    self._unlocked_decoration_map[decoration_id] = true
  end
end

function s_CSM_S_Profile:Request_QueryProfile(uid_list, lua_object, callback, force, local_resp)
  if type(uid_list) ~= "table" or #uid_list < 1 or type(lua_object) ~= "table" or type(callback) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_QueryProfile: Invalid or empty uid list")
    return false
  end
  local request_uid_list = {}
  local request_result_list = self.ParentSubModule:BorrowTempTable()
  local query_result_list = {}
  local visited_uid_map = self.ParentSubModule:BorrowTempTable()
  for index, uid in ipairs(uid_list) do
    if type(uid) ~= "number" or 0 == uid then
      _SP.Logger.LogWarn("s_CSM_S_Profile:Request_QueryProfile: Invalid uid = %s", tostring(uid))
      self.ParentSubModule:ReturnTempTable(visited_uid_map)
      self.ParentSubModule:ReturnTempTable(request_result_list)
      return false
    end
    local query_result = visited_uid_map[uid]
    if nil == query_result then
      local profile_data = self:_RawGetProfileData(uid)
      if not force and nil ~= profile_data and not profile_data:IsExpired() then
        query_result = {
          result = 0,
          profile_data = profile_data:Const()
        }
      else
        query_result = {result = -1}
        request_uid_list[#request_uid_list + 1] = uid
        request_result_list[#request_result_list + 1] = query_result
      end
      visited_uid_map[uid] = query_result
    end
    query_result_list[index] = query_result
  end
  self.ParentSubModule:ReturnTempTable(visited_uid_map)
  if 0 == #request_uid_list then
    self.ParentSubModule:ReturnTempTable(request_result_list)
    callback(lua_object, 0, query_result_list)
    return true
  end
  local request = self.ParentSubModule:BorrowTempTable()
  request.request_id_list = request_uid_list
  request.request_result_list = request_result_list
  request.query_result_list = query_result_list
  request.lua_object = lua_object
  request.callback = callback
  request.local_resp = local_resp
  request.canceled = false
  self._profile_query_queue[#self._profile_query_queue + 1] = request
  self:_TryStartNextProfileQuery()
  return true
end

function s_CSM_S_Profile:_SendActiveProfileQuery()
  local request = self._active_profile_query
  if nil == request then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_QueryProfile: { %s }", table.concat(request.request_id_list, ", "))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_REQ, {
    uid_list = request.request_id_list
  }, false, nil ~= request.local_resp, request.local_resp)
end

function s_CSM_S_Profile:_TryStartNextProfileQuery()
  if self._active_profile_query ~= nil or 0 == #self._profile_query_queue then
    return
  end
  self._active_profile_query = table.remove(self._profile_query_queue, 1)
  self:_SendActiveProfileQuery()
end

function s_CSM_S_Profile:_FinishActiveProfileQuery()
  local request = self._active_profile_query
  if nil == request then
    return
  end
  self._active_profile_query = nil
  self:_ReleaseQueryRequest(request)
  self:_TryStartNextProfileQuery()
end

function s_CSM_S_Profile:_Response_QueryProfile(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_QueryProfile: %s", tostring(msg.result))
  local request = self._active_profile_query
  if nil == request then
    _SP.Logger.LogWarn("s_CSM_S_Profile:_Response_QueryProfile: Active request not found")
    return
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    if not request.canceled then
      request.callback(request.lua_object, msg.result, {})
    end
    self:_FinishActiveProfileQuery()
    return
  end
  for index, uid in ipairs(request.request_id_list) do
    local protocol_result = nil ~= msg.query_result_list and msg.query_result_list[index] or nil
    local item_result = nil ~= protocol_result and protocol_result.result or -1
    local query_result = request.request_result_list[index]
    query_result.result = item_result
    if 0 == item_result and nil ~= protocol_result.profile_data then
      local profile_data
      if uid == self._player_profile_data.UID then
        self._player_profile_data:ParseFromProtocol(protocol_result.profile_data)
        self:_ApplyLocalPlayerGender(self._player_profile_data)
        profile_data = self._player_profile_data
      else
        profile_data = self:_AddOtherPlayerProfile(uid, protocol_result.profile_data)
      end
      if nil ~= profile_data then
        query_result.profile_data = profile_data:Const()
      end
    end
  end
  if not request.canceled then
    request.callback(request.lua_object, msg.result, request.query_result_list)
  end
  self:_FinishActiveProfileQuery()
end

function s_CSM_S_Profile:CancelRequest_QueryProfile(lua_object, callback)
  if type(lua_object) ~= "table" or type(callback) ~= "function" then
    return false
  end
  local matched = false
  for index = #self._profile_query_queue, 1, -1 do
    local request = self._profile_query_queue[index]
    if request.lua_object == lua_object and request.callback == callback then
      table.remove(self._profile_query_queue, index)
      self:_ReleaseQueryRequest(request)
      matched = true
    end
  end
  local active_request = self._active_profile_query
  if nil ~= active_request and active_request.lua_object == lua_object and active_request.callback == callback then
    active_request.canceled = true
    active_request.lua_object = nil
    active_request.callback = nil
    matched = true
  end
  return matched
end

function s_CSM_S_Profile:Request_QueryDisplayCharacters(player_uid, inst_id_list, lua_object, callback, force, local_resp)
  if type(player_uid) ~= "number" or 0 == player_uid then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_QueryDisplayCharacters: Invalid player uid = %s", tostring(player_uid))
    return false
  end
  if type(inst_id_list) ~= "table" or #inst_id_list < 1 or type(lua_object) ~= "table" or type(callback) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_QueryDisplayCharacters: Invalid or empty uid list")
    return false
  end
  local profile_data = self:_RawGetProfileData(player_uid)
  local request_inst_id_list = {}
  local request_result_list = self.ParentSubModule:BorrowTempTable()
  local query_result_list = {}
  local visited_inst_id_map = self.ParentSubModule:BorrowTempTable()
  for index, inst_id in ipairs(inst_id_list) do
    if type(inst_id) ~= "number" or 0 == inst_id then
      _SP.Logger.LogWarn("s_CSM_S_Profile:Request_QueryDisplayCharacters: Invalid inst id = %s", tostring(inst_id))
      self.ParentSubModule:ReturnTempTable(visited_inst_id_map)
      self.ParentSubModule:ReturnTempTable(request_result_list)
      return false
    end
    local query_result = visited_inst_id_map[inst_id]
    if nil == query_result then
      local display_character_data = nil ~= profile_data and profile_data:FindDisplayCharacterData(inst_id) or nil
      if not force and nil ~= display_character_data and display_character_data:IsCompleteData() then
        query_result = {
          result = 0,
          display_character_data = display_character_data:Const()
        }
      else
        query_result = {result = -1}
        request_inst_id_list[#request_inst_id_list + 1] = inst_id
        request_result_list[#request_result_list + 1] = query_result
      end
      visited_inst_id_map[inst_id] = query_result
    end
    query_result_list[index] = query_result
  end
  self.ParentSubModule:ReturnTempTable(visited_inst_id_map)
  if 0 == #request_inst_id_list then
    self.ParentSubModule:ReturnTempTable(request_result_list)
    callback(lua_object, 0, query_result_list)
    return true
  end
  local request = self.ParentSubModule:BorrowTempTable()
  request.player_uid = player_uid
  request.request_id_list = request_inst_id_list
  request.request_result_list = request_result_list
  request.query_result_list = query_result_list
  request.lua_object = lua_object
  request.callback = callback
  request.local_resp = local_resp
  request.canceled = false
  self._display_character_query_queue[#self._display_character_query_queue + 1] = request
  self:_TryStartNextDisplayCharacterQuery()
  return true
end

function s_CSM_S_Profile:_SendActiveDisplayCharacterQuery()
  local request = self._active_display_character_query
  if nil == request then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_QueryDisplayCharacters: %s { %s }", tostring(request.player_uid), table.concat(request.request_id_list, ", "))
  if nil ~= request.local_resp then
    self:_Response_QueryDisplayCharacters(request.local_resp)
    return
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_QUERY_DISPLAY_CHARACTERS_REQ, {
    uid = request.player_uid,
    display_character_id_list = request.request_id_list
  }, false)
end

function s_CSM_S_Profile:_TryStartNextDisplayCharacterQuery()
  if self._active_display_character_query ~= nil or 0 == #self._display_character_query_queue then
    return
  end
  self._active_display_character_query = table.remove(self._display_character_query_queue, 1)
  self:_SendActiveDisplayCharacterQuery()
end

function s_CSM_S_Profile:_FinishActiveDisplayCharacterQuery()
  local request = self._active_display_character_query
  if nil == request then
    return
  end
  self._active_display_character_query = nil
  self:_ReleaseQueryRequest(request)
  self:_TryStartNextDisplayCharacterQuery()
end

function s_CSM_S_Profile:_Response_QueryDisplayCharacters(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_QueryDisplayCharacters: %s, %s", tostring(msg.result), tostring(msg.uid))
  local request = self._active_display_character_query
  if nil == request then
    _SP.Logger.LogWarn("s_CSM_S_Profile:_Response_QueryDisplayCharacters: Active request not found")
    return
  end
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    if not request.canceled then
      request.callback(request.lua_object, msg.result, {})
    end
    self:_FinishActiveDisplayCharacterQuery()
    return
  end
  local profile_data = self:_RawGetProfileData(request.player_uid)
  for index, inst_id in ipairs(request.request_id_list) do
    local protocol_result = nil ~= msg.query_result_list and msg.query_result_list[index] or nil
    local item_result = nil ~= protocol_result and protocol_result.result or -1
    local query_result = request.request_result_list[index]
    query_result.result = item_result
    if 0 == item_result and nil ~= protocol_result.display_character_data then
      local display_character_data = nil ~= profile_data and profile_data:FindDisplayCharacterData(inst_id) or nil
      if nil ~= display_character_data then
        display_character_data:ParseFromProtocol(protocol_result.display_character_data)
      else
        local character_protocol_data = protocol_result.display_character_data.character_data
        if nil ~= character_protocol_data then
          display_character_data = self.ParentSubModule.SubModuleConfig.ProfileDisplayCharacterDataClass.New(character_protocol_data.character_id, inst_id)
          if nil ~= display_character_data and not display_character_data:ParseFromProtocol(protocol_result.display_character_data) then
            display_character_data = nil
          end
        end
      end
      if nil ~= display_character_data and display_character_data:IsCompleteData() then
        query_result.display_character_data = display_character_data:Const()
      end
    end
  end
  if not request.canceled then
    request.callback(request.lua_object, msg.result, request.query_result_list)
  end
  self:_FinishActiveDisplayCharacterQuery()
end

function s_CSM_S_Profile:CancelRequest_QueryDisplayCharacters(lua_object, callback)
  if type(lua_object) ~= "table" or type(callback) ~= "function" then
    return false
  end
  local matched = false
  for index = #self._display_character_query_queue, 1, -1 do
    local request = self._display_character_query_queue[index]
    if request.lua_object == lua_object and request.callback == callback then
      table.remove(self._display_character_query_queue, index)
      self:_ReleaseQueryRequest(request)
      matched = true
    end
  end
  local active_request = self._active_display_character_query
  if nil ~= active_request and active_request.lua_object == lua_object and active_request.callback == callback then
    active_request.canceled = true
    active_request.lua_object = nil
    active_request.callback = nil
    matched = true
  end
  return matched
end

function s_CSM_S_Profile:CanEditProfile()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.ProfileEditUI
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
end

function s_CSM_S_Profile:CanRename()
  local SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.RenameUI
  return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) and _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType)
end

function s_CSM_S_Profile:CanRenameFamilyRole()
  return self:CanRename()
end

function s_CSM_S_Profile:Request_Rename(new_name, local_resp)
  if not self:CanRename() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_Rename: rename disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_Rename: %s", tostring(new_name))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_RENAME_ROLE, {new_name = new_name}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:Request_RenameFamilyRole(new_name, local_resp)
  if not self:CanRenameFamilyRole() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_RenameFamilyRole: rename disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_RenameFamilyRole: %s", tostring(new_name))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_RENAME_SECOND_ROLE, {new_name = new_name}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_IsNameCheckUnavailableResult(result)
  local SensitiveWord = self.ParentSubModule:GetOtherSubModule("SensitiveWord")
  return nil ~= SensitiveWord and SensitiveWord:IsNameCheckUnavailableResult(result)
end

function s_CSM_S_Profile:_ShowNameCheckUnavailableToast()
  self.ParentSubModule:ShowNameCheckUnavailableToast()
end

function s_CSM_S_Profile:_Response_Rename(msg)
  local result = msg.result
  local old_name = self._player_profile_data.Name
  local new_name = msg.new_name
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_Rename: %s", tostring(result))
  if 0 == msg.result then
    self._player_profile_data.Name = msg.new_name
    self._player_profile_data.NameCode = msg.name_code
    _SP.NetWork:UpdateRoleNameInfo(msg.new_name, msg.name_code, msg.next_rename_time)
  else
    new_name = self._player_profile_data.Name
    if self:_IsNameCheckUnavailableResult(result) then
      self:_ShowNameCheckUnavailableToast()
    else
      self.ParentSubModule:OnProtocolErrorCode(result)
    end
  end
  self._player_name_changed_delegate:Broadcast(result, new_name, old_name)
end

function s_CSM_S_Profile:_Response_RenameFamilyRole(msg)
  local result = msg.result
  local old_name = _SP.NetWork:GetFamilyRoleName()
  local new_name = msg.new_name
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_RenameFamilyRole: %s", tostring(result))
  if 0 == result then
    _SP.NetWork:UpdateFamilyRoleNameInfo(msg.new_name, msg.next_second_rename_time)
  else
    new_name = old_name
    if self:_IsNameCheckUnavailableResult(result) then
      self:_ShowNameCheckUnavailableToast()
    else
      self.ParentSubModule:OnProtocolErrorCode(result)
    end
  end
  self._player_family_role_name_changed_delegate:Broadcast(result, new_name, old_name)
end

function s_CSM_S_Profile:Request_ChangeHeadIcon(head_icon_id, local_resp)
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeHeadIcon: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeHeadIcon: %s", tostring(head_icon_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_ICON_REQ, {head_icon_id = head_icon_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeHeadIcon(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeHeadIcon: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local new_head_icon_id = msg.head_icon_id
  local old_head_icon_id = self._player_profile_data.HeadIconID
  self._player_profile_data.HeadIconID = new_head_icon_id
  self._player_head_icon_changed_delegate:Broadcast(new_head_icon_id, old_head_icon_id)
end

function s_CSM_S_Profile:Request_ChangeHeadFrame(head_frame_id, local_resp)
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeHeadFrame: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeHeadFrame: %s", tostring(head_frame_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_HEAD_FRAME_REQ, {head_frame_id = head_frame_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeHeadFrame(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeHeadFrame: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local new_head_frame_id = msg.head_frame_id
  local old_head_frame_id = self._player_profile_data.HeadFrameID
  self._player_profile_data.HeadFrameID = new_head_frame_id
  self._player_head_frame_changed_delegate:Broadcast(new_head_frame_id, old_head_frame_id)
end

function s_CSM_S_Profile:Request_ChangeTitle(title_id, local_resp)
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeTitle: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeTitle: %s", tostring(title_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_TITLE_REQ, {title_id = title_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeTitle(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeTitle: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local new_title_id = msg.title_id
  local old_title_id = self._player_profile_data.TitleID
  self._player_profile_data.TitleID = new_title_id
  self._player_title_changed_delegate:Broadcast(new_title_id, old_title_id)
end

function s_CSM_S_Profile:Request_ChangeDecoration(decoration_id, local_resp)
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeDecoration: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeDecoration: %s", tostring(decoration_id))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DECORATION_REQ, {decoration_id = decoration_id}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeDecoration(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeDecoration: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local new_decoration_id = msg.decoration_id
  local old_decoration_id = self._player_profile_data.DecorationID
  self._player_profile_data.DecorationID = new_decoration_id
  self._player_decoration_changed_delegate:Broadcast(new_decoration_id, old_decoration_id)
end

function s_CSM_S_Profile:Request_ChangeIntroduction(introduction, local_resp)
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeIntroduction: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeIntroduction: %s", tostring(introduction))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_INTRODUCTION_REQ, {introduction = introduction}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeIntroduction(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeIntroduction: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local new_introduction = msg.introduction
  local old_introduction = self._player_profile_data.Introduction
  self._player_profile_data.Introduction = new_introduction
  self._player_introduction_changed_delegate:Broadcast(new_introduction, old_introduction)
end

function s_CSM_S_Profile:Request_ChangeDisplayCharacters(inst_id_list, local_resp)
  if type(inst_id_list) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeDisplayCharacters: Invalid inst id list")
    return false
  end
  if not self:CanEditProfile() then
    _SP.Logger.LogWarn("s_CSM_S_Profile:Request_ChangeDisplayCharacters: profile edit disabled")
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:Request_ChangeDisplayCharacters: { %s }", table.concat(inst_id_list, ", "))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_PROFILE_CHANGE_DISPLAY_CHARACTERS_REQ, {display_character_id_list = inst_id_list}, true, nil ~= local_resp, local_resp)
  return true
end

function s_CSM_S_Profile:_Response_ChangeDisplayCharacters(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Response_ChangeDisplayCharacters: %s", tostring(msg.result))
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  self._player_profile_data:ParseFromProtocol({
    display_character_list = msg.display_character_list
  })
  self._player_display_characters_changed_delegate:Broadcast(self._player_profile_data:Const().DisplayCharacterList)
end

function s_CSM_S_Profile:_Notify_HeadIconUnlocked(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Notify_HeadIconUnlocked: { %s }", table.concat(msg.unlocked_head_icon_list, ", "))
  for _, head_icon_id in ipairs(msg.unlocked_head_icon_list) do
    self._unlocked_head_icon_map[head_icon_id] = true
  end
  self._player_head_icon_unlocked_delegate:Broadcast(msg.unlocked_head_icon_list)
end

function s_CSM_S_Profile:_Notify_HeadFrameUnlocked(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Notify_HeadFrameUnlocked: { %s }", table.concat(msg.unlocked_head_frame_list, ", "))
  for _, head_frame_id in ipairs(msg.unlocked_head_frame_list) do
    self._unlocked_head_frame_map[head_frame_id] = true
  end
  self._player_head_frame_unlocked_delegate:Broadcast(msg.unlocked_head_frame_list)
end

function s_CSM_S_Profile:_Notify_TitleUnlocked(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Notify_TitleUnlocked: { %s }", table.concat(msg.unlocked_title_list, ", "))
  for _, title_id in ipairs(msg.unlocked_title_list) do
    self._unlocked_title_map[title_id] = true
  end
  self._player_title_unlocked_delegate:Broadcast(msg.unlocked_title_list)
end

function s_CSM_S_Profile:_Notify_DecorationUnlocked(msg)
  _SP.Logger.LogWithGFrameNumber("s_CSM_S_Profile:_Notify_DecorationUnlocked: { %s }", table.concat(msg.unlocked_decoration_list, ", "))
  for _, decoration_id in ipairs(msg.unlocked_decoration_list) do
    self._unlocked_decoration_map[decoration_id] = true
  end
  self._player_decoration_unlocked_delegate:Broadcast(msg.unlocked_decoration_list)
end

function s_CSM_S_Profile:_OnEstablish()
  self:Request_Data()
  if self._active_profile_query ~= nil then
    if self._active_profile_query.canceled then
      self:_FinishActiveProfileQuery()
    else
      self:_SendActiveProfileQuery()
    end
  else
    self:_TryStartNextProfileQuery()
  end
  if nil ~= self._active_display_character_query then
    if self._active_display_character_query.canceled then
      self:_FinishActiveDisplayCharacterQuery()
    else
      self:_SendActiveDisplayCharacterQuery()
    end
  else
    self:_TryStartNextDisplayCharacterQuery()
  end
end

function s_CSM_S_Profile:_CheckProfilePreviewUIParams(params)
  local preview_params = params.ActiveParams.ProfilePreviewUI
  if nil == preview_params then
    return false
  end
  local item_id = preview_params.ItemID
  if type(item_id) ~= "number" then
    return false, "Parameter \"ItemID\" expected !"
  end
  local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, item_id)
  if nil == item_cfg then
    return false, string.format("P_ItemTable row not found by ID = %s", tostring(item_id))
  end
  local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, item_id)
  if nil == item_ui_cfg then
    return false, string.format("C_ItemUITable row not found by ID = %s", tostring(item_id))
  end
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  if item_cfg.UseType ~= UseEffectType.AddHeadIcon and item_cfg.UseType ~= UseEffectType.AddHeadFrame and item_cfg.UseType ~= UseEffectType.AddTitle and item_cfg.UseType ~= UseEffectType.AddProfileDecoration then
    return false, string.format("Item(%s) use type is %s, %s or %s or %s or %s expected", tostring(item_id), tostring(item_cfg.UseType), tostring(UseEffectType.AddHeadIcon), tostring(UseEffectType.AddHeadFrame), tostring(UseEffectType.AddTitle), tostring(UseEffectType.AddProfileDecoration))
  end
  return true
end

function s_CSM_S_Profile:_ValidateProfileElementConfig()
  local UseEffectType = _SP.DataManager.DataEnumTypeConfig.UseEffectType
  local element_config_list = {
    {
      table_name = "P_HeadIconTable",
      use_type = UseEffectType.AddHeadIcon
    },
    {
      table_name = "P_HeadFrameTable",
      use_type = UseEffectType.AddHeadFrame
    },
    {
      table_name = "P_TitleTable",
      use_type = UseEffectType.AddTitle
    },
    {
      table_name = "P_ProfileDecorationTable",
      use_type = UseEffectType.AddProfileDecoration
    }
  }
  local valid = true
  for _, element_config in ipairs(element_config_list) do
    local table_type = _SP.DataManager.DBConfig.TableType[element_config.table_name]
    local element_table = nil ~= table_type and _SP.DataManager:GetTable(table_type) or nil
    if nil == element_table then
      valid = false
      _SP.Logger.LogCfgError(element_config.table_name, nil, nil, "s_CSM_S_Profile:_ValidateProfileElementConfig: Table not found")
    else
      for table_key, row in pairs(element_table) do
        local id = row.ID or table_key
        local item_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, id)
        local item_ui_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, id)
        if nil == item_cfg then
          valid = false
          _SP.Logger.LogCfgError("P_ItemTable", id, nil, "%s ID = %s has no matching item row", element_config.table_name, tostring(id))
        else
          if item_cfg.UseType ~= element_config.use_type then
            valid = false
            _SP.Logger.LogCfgError("P_ItemTable", id, "UseType", "%s ID = %s expects UseType = %s, actual = %s", element_config.table_name, tostring(id), tostring(element_config.use_type), tostring(item_cfg.UseType))
          end
          if nil == item_cfg.Param or item_cfg.Param[1] ~= id then
            valid = false
            _SP.Logger.LogCfgError("P_ItemTable", id, "Param", "%s ID = %s expects Param[1] = %s, actual = %s", element_config.table_name, tostring(id), tostring(id), tostring(nil ~= item_cfg.Param and item_cfg.Param[1] or nil))
          end
        end
        if nil == item_ui_cfg then
          valid = false
          _SP.Logger.LogCfgError("C_ItemUITable", id, nil, "%s ID = %s has no matching item UI row", element_config.table_name, tostring(id))
        end
      end
    end
  end
  return valid
end

function s_CSM_S_Profile:_GetProfileConstNumber(key)
  local value = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_ProfileConstConfig, key))
  if nil == value then
    _SP.Logger.LogCfgError("P_ProfileConstConfig", key, nil, "s_CSM_S_Profile: Invalid numeric profile const %s", tostring(key))
    return 0
  end
  return value
end

function s_CSM_S_Profile:_IsProfileElementDefaultUnlocked(table_type, element_id)
  if nil == table_type then
    return false
  end
  local element_config = _SP.DataManager:GetTableRowByID(table_type, element_id)
  return nil ~= element_config and element_config.DefaultUnlock == true
end

function s_CSM_S_Profile:_ApplyLocalPlayerGender(profile_data)
  if nil == profile_data or profile_data.UID ~= _SP.NetWork:GetPlayerUID() then
    return
  end
  local EnmGender = _SP.MsgEnum.EnmGender
  if profile_data.Gender ~= EnmGender.ENM_GENDER_INVALID then
    return
  end
  local player_info = _SP.NetWork:GetPlayerInfo()
  local gender = nil ~= player_info and player_info.gender or nil
  if type(gender) == "number" and gender > EnmGender.ENM_GENDER_INVALID and gender < EnmGender.ENM_GENDER_MAX then
    profile_data.Gender = gender
  end
end

function s_CSM_S_Profile:_InitDefaultElementIDs()
  self._default_head_icon_id_male = self:_GetProfileConstNumber("DefaultHeadIconMale")
  self._default_head_icon_id_female = self:_GetProfileConstNumber("DefaultHeadIconFemale")
  self._default_head_frame_id = self:_GetProfileConstNumber("DefaultHeadFrame")
  self._default_title_id = self:_GetProfileConstNumber("DefaultTitle")
  self._default_decoration_id = self:_GetProfileConstNumber("DefaultProfileDecoration")
end

function s_CSM_S_Profile:_RawGetProfileData(uid)
  if uid == self._player_profile_data.UID then
    return self._player_profile_data
  end
  return self._other_player_profile_map[uid]
end

function s_CSM_S_Profile:_CheckProfileDerivedModuleMethods(module, method_name_list)
  for _, method_name in ipairs(method_name_list) do
    if type(module[method_name]) ~= "function" then
      return false
    end
  end
  return true
end

function s_CSM_S_Profile:_GetOptionalProfileDerivedModule(module_key, module_name_list, method_name_list)
  local cached_module = self._profile_derived_module_map[module_key]
  if nil ~= cached_module then
    return cached_module
  end
  for _, module_name in ipairs(module_name_list) do
    local module = self:GetOtherSubModule(module_name)
    if nil ~= module and self:_CheckProfileDerivedModuleMethods(module, method_name_list) then
      self._profile_derived_module_map[module_key] = module
      return module
    end
  end
  return nil
end

function s_CSM_S_Profile:_RegisterProfileDerivedBind(bind_key, owner, register_func_name, unregister_func_name, callback)
  if self._profile_derived_bind_map[bind_key] ~= nil then
    return true
  end
  if nil == owner or type(owner[register_func_name]) ~= "function" or type(owner[unregister_func_name]) ~= "function" then
    return false
  end
  local bind_id = owner[register_func_name](owner, self, callback)
  if type(bind_id) ~= "number" or bind_id <= 0 then
    return false
  end
  self._profile_derived_bind_map[bind_key] = {
    Owner = owner,
    UnRegisterFuncName = unregister_func_name,
    BindID = bind_id
  }
  return true
end

function s_CSM_S_Profile:_RegisterProfileDerivedDataDelegates()
  self:_UnRegisterProfileDerivedDataDelegates()
  self:_RegisterProfileDerivedBind("TeamLevel", _SP.NetWork, "RegisterTeamLevelChangeDelegate", "UnRegisterTeamLevelChangeDelegate", self._OnProfileDerivedTeamLevelChanged)
  self:_RegisterProfileDerivedBind("WorldLevelMax", _SP.NetWork, "RegisterWorldLevelMaxChangeDelegate", "UnRegisterWorldLevelMaxChangeDelegate", self._OnProfileDerivedWorldLevelMaxChanged)
  local player_detail_data = self:_GetOptionalProfileDerivedModule("PlayerDetailData", {
    "PlayerDetailDataModule",
    "PlayerDetailData"
  }, {})
  if nil ~= player_detail_data then
    self:_RegisterProfileDerivedBind("CharacterUnlockCount", player_detail_data, "RegisterOnNewCharacter", "UnRegisterOnNewCharacter", self._OnProfileDerivedCharacterDataChanged)
    self:_RegisterProfileDerivedBind("MotiveItemDataAdd", player_detail_data, "RegisterMotiveItemDataAddDelegate", "UnRegisterMotiveItemDataAddDelegate", self._OnProfileDerivedMotiveDataChanged)
    self:_RegisterProfileDerivedBind("MotiveItemDataRemove", player_detail_data, "RegisterMotiveItemDataRemoveDelegate", "UnRegisterMotiveItemDataRemoveDelegate", self._OnProfileDerivedMotiveDataChanged)
  end
  local intel_center = self:_GetOptionalProfileDerivedModule("IntelCenter", {
    "IntelCenter"
  }, {
    "GetIntelLevel",
    "RegisterIntelUpgradeRspDelegate",
    "UnRegisterIntelUpgradeRspDelegate"
  })
  if nil ~= intel_center then
    self:_RegisterProfileDerivedBind("IntelCenterLevel", intel_center, "RegisterIntelUpgradeRspDelegate", "UnRegisterIntelUpgradeRspDelegate", self._OnProfileDerivedIntelCenterLevelChanged)
  end
  local house = self:_GetOptionalProfileDerivedModule("House", {"House"}, {
    "GetCurrentGrade",
    "RegisterGradeUpDelegate",
    "UnRegisterGradeUpDelegate"
  })
  if nil ~= house then
    self:_RegisterProfileDerivedBind("RealtyLevel", house, "RegisterGradeUpDelegate", "UnRegisterGradeUpDelegate", self._OnProfileDerivedRealtyLevelChanged)
  end
end

function s_CSM_S_Profile:_UnRegisterProfileDerivedDataDelegates()
  for _, bind_data in pairs(self._profile_derived_bind_map) do
    local owner = bind_data.Owner
    local unregister_func_name = bind_data.UnRegisterFuncName
    if nil ~= owner and type(owner[unregister_func_name]) == "function" then
      owner[unregister_func_name](owner, bind_data.BindID)
    end
  end
  _SP.SPUtil.ResetTable(self._profile_derived_bind_map)
  _SP.SPUtil.ResetTable(self._profile_derived_module_map)
end

function s_CSM_S_Profile:_IsGooglePlayChannel()
  if self._is_google_play_channel == nil then
    self._is_google_play_channel = nil ~= _SP.HESDKExt and _SP.HESDKExt:IsGooglePlay() == true
  end
  return self._is_google_play_channel == true
end

function s_CSM_S_Profile:_SetPlayerProfileDerivedValue(field_name, value)
  if self._player_profile_data == nil or type(value) ~= "number" then
    return false
  end
  if self._player_profile_data[field_name] == value then
    return false
  end
  self._player_profile_data[field_name] = value
  return true
end

function s_CSM_S_Profile:_SyncAllProfileDerivedData()
  self:_SyncNetworkProfileDerivedData()
  self:_SyncPlayerDetailCharacterUnlockCount()
  self:_SyncPlayerDetailMotiveUnlockCount()
  self:_SyncIntelCenterProfileDerivedData()
  self:_SyncRealtyProfileDerivedData()
end

function s_CSM_S_Profile:_SyncNetworkProfileDerivedData()
  self:_SetPlayerProfileDerivedValue("Level", _SP.NetWork:GetPlayerTeamLevel(true))
  self:_SetPlayerProfileDerivedValue("WorldLevel", _SP.NetWork:GetWorldLevelMax())
end

function s_CSM_S_Profile:_SyncPlayerDetailCharacterUnlockCount()
  local player_detail_data = self._profile_derived_module_map.PlayerDetailData
  if nil == player_detail_data then
    return
  end
  if nil ~= self._profile_derived_bind_map.CharacterUnlockCount and type(player_detail_data.GetCharacterUnlockCount) == "function" then
    self:_SetPlayerProfileDerivedValue("CharacterUnlockCount", player_detail_data:GetCharacterUnlockCount())
  end
end

function s_CSM_S_Profile:_SyncPlayerDetailMotiveUnlockCount()
  local player_detail_data = self._profile_derived_module_map.PlayerDetailData
  if nil == player_detail_data then
    return
  end
  if nil ~= self._profile_derived_bind_map.MotiveItemDataAdd and nil ~= self._profile_derived_bind_map.MotiveItemDataRemove and type(player_detail_data.GetMotiveUnlockCount) == "function" then
    self:_SetPlayerProfileDerivedValue("MotiveUnlockCount", player_detail_data:GetMotiveUnlockCount())
  end
end

function s_CSM_S_Profile:_SyncIntelCenterProfileDerivedData()
  local intel_center = self._profile_derived_module_map.IntelCenter
  if nil == intel_center or nil == self._profile_derived_bind_map.IntelCenterLevel then
    return
  end
  self:_SetPlayerProfileDerivedValue("IntelCenterLevel", intel_center:GetIntelLevel())
end

function s_CSM_S_Profile:_SyncRealtyProfileDerivedData()
  local house = self._profile_derived_module_map.House
  if nil == house or nil == self._profile_derived_bind_map.RealtyLevel then
    return
  end
  self:_SetPlayerProfileDerivedValue("RealtyLevel", house:GetCurrentGrade())
end

function s_CSM_S_Profile:_OnProfileDerivedTeamLevelChanged(previous_team_level, current_team_level)
  self:_SetPlayerProfileDerivedValue("Level", current_team_level)
end

function s_CSM_S_Profile:_OnProfileDerivedWorldLevelMaxChanged(previous_world_level_max, current_world_level_max)
  self:_SetPlayerProfileDerivedValue("WorldLevel", current_world_level_max)
end

function s_CSM_S_Profile:_OnProfileDerivedCharacterDataChanged()
  self:_SyncPlayerDetailCharacterUnlockCount()
end

function s_CSM_S_Profile:_OnProfileDerivedMotiveDataChanged()
  self:_SyncPlayerDetailMotiveUnlockCount()
end

function s_CSM_S_Profile:_OnProfileDerivedIntelCenterLevelChanged()
  self:_SyncIntelCenterProfileDerivedData()
end

function s_CSM_S_Profile:_OnProfileDerivedRealtyLevelChanged()
  self:_SyncRealtyProfileDerivedData()
end

function s_CSM_S_Profile:GetNameLengthLimit()
  return self:_GetProfileConstNumber("NameLengthLimit")
end

function s_CSM_S_Profile:GetNameByteLengthLimit()
  return self:_GetProfileConstNumber("NameByteLengthLimit")
end

function s_CSM_S_Profile:GetIntroductionLengthLimit()
  return self:_GetProfileConstNumber("IntroductionLengthLimit")
end

function s_CSM_S_Profile:GetIntroductionNumberLengthLimit()
  return self:_GetProfileConstNumber("PSIntroductionNumberLengthLimit")
end

function s_CSM_S_Profile:GetIntroductionByteLengthLimit()
  return self:_GetProfileConstNumber("IntroductionByteLengthLimit")
end

function s_CSM_S_Profile:GetDisplayCharacterCountLimit()
  return self:_GetProfileConstNumber("DisplayCharacterCountLimit")
end

function s_CSM_S_Profile:GetChangeNameIntervalSeconds()
  return self:_GetProfileConstNumber("ChangeNameIntervalSeconds")
end

function s_CSM_S_Profile:GetChangeFamilyNameIntervalSeconds()
  return self:_GetProfileConstNumber("ChangeFamilyNameIntervalSeconds")
end

function s_CSM_S_Profile:GetProfileCacheSeconds()
  return self:_GetProfileConstNumber("ProfileCacheSeconds")
end

function s_CSM_S_Profile:GetDefaultHeadIconID(gender)
  if gender == _SP.MsgEnum.EnmGender.ENM_GENDER_MALE then
    return self._default_head_icon_id_male
  end
  return self._default_head_icon_id_female
end

function s_CSM_S_Profile:GetDefaultHeadFrameID()
  return self._default_head_frame_id
end

function s_CSM_S_Profile:GetDefaultTitleID()
  return self._default_title_id
end

function s_CSM_S_Profile:GetDefaultDecorationID()
  return self._default_decoration_id
end

function s_CSM_S_Profile:IsPlayerHeadIconUnlocked(head_icon_id)
  return self._unlocked_head_icon_map[head_icon_id] == true or self:_IsProfileElementDefaultUnlocked(_SP.DataManager.DBConfig.TableType.P_HeadIconTable, head_icon_id)
end

function s_CSM_S_Profile:IsPlayerHeadFrameUnlocked(head_frame_id)
  return self._unlocked_head_frame_map[head_frame_id] == true or self:_IsProfileElementDefaultUnlocked(_SP.DataManager.DBConfig.TableType.P_HeadFrameTable, head_frame_id)
end

function s_CSM_S_Profile:IsPlayerTitleUnlocked(title_id)
  return self._unlocked_title_map[title_id] == true or self:_IsProfileElementDefaultUnlocked(_SP.DataManager.DBConfig.TableType.P_TitleTable, title_id)
end

function s_CSM_S_Profile:IsPlayerDecorationUnlocked(decoration_id)
  return self._unlocked_decoration_map[decoration_id] == true or self:_IsProfileElementDefaultUnlocked(_SP.DataManager.DBConfig.TableType.P_ProfileDecorationTable, decoration_id)
end

function s_CSM_S_Profile:GetPlayerProfile()
  return self._player_profile_data:Const()
end

function s_CSM_S_Profile:GetPlayerProfileCopy()
  return self.ParentSubModule.SubModuleConfig.ProfileDataClass.NewFromInstance(self._player_profile_data)
end

function s_CSM_S_Profile:GetPlayerNameCode()
  return _SP.NetWork:GetPlayerNameCode()
end

function s_CSM_S_Profile:GetPlayerNextRenameTime()
  return _SP.NetWork:GetPlayerNextRenameTime()
end

function s_CSM_S_Profile:GetPlayerRenameRemainingSeconds()
  local current_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == current_time then
    return 0
  end
  return math.max(self:GetPlayerNextRenameTime() - current_time, 0)
end

function s_CSM_S_Profile:GetPlayerRenameRemainingTimeString()
  local remaining_seconds = self:GetPlayerRenameRemainingSeconds()
  local hours = math.floor(remaining_seconds / 3600)
  local minutes = math.floor(remaining_seconds % 3600 / 60)
  local seconds = remaining_seconds % 60
  return string.format("%02d:%02d:%02d", hours, minutes, seconds)
end

function s_CSM_S_Profile:GetPlayerFamilyRoleName()
  return _SP.NetWork:GetFamilyRoleName()
end

function s_CSM_S_Profile:GetPlayerNextFamilyRenameTime()
  return _SP.NetWork:GetPlayerNextFamilyRenameTime()
end

function s_CSM_S_Profile:GetPlayerFamilyRenameRemainingSeconds()
  local current_time = _SP.GameTimeClockSystem:GetGameServerTimeInSeconds()
  if nil == current_time then
    return 0
  end
  return math.max(self:GetPlayerNextFamilyRenameTime() - current_time, 0)
end

function s_CSM_S_Profile:GetPlayerFamilyRenameRemainingTimeString()
  local remaining_seconds = self:GetPlayerFamilyRenameRemainingSeconds()
  local hours = math.floor(remaining_seconds / 3600)
  local minutes = math.floor(remaining_seconds % 3600 / 60)
  local seconds = remaining_seconds % 60
  return string.format("%02d:%02d:%02d", hours, minutes, seconds)
end

function s_CSM_S_Profile:GetPlayerName()
  return self._player_profile_data.Name
end

function s_CSM_S_Profile:GetPlayerUID()
  return self._player_profile_data.UID
end

function s_CSM_S_Profile:GetPlayerLevel()
  return self._player_profile_data.Level
end

function s_CSM_S_Profile:GetPlayerHeadIconID()
  return self._player_profile_data.HeadIconID
end

function s_CSM_S_Profile:GetPlayerHeadFrameID()
  return self._player_profile_data.HeadFrameID
end

function s_CSM_S_Profile:GetPlayerTitleID()
  return self._player_profile_data.TitleID
end

function s_CSM_S_Profile:GetPlayerDecorationID()
  return self._player_profile_data.DecorationID
end

function s_CSM_S_Profile:GetPlayerIntroduction()
  return self._player_profile_data.Introduction
end

function s_CSM_S_Profile:GetPlayerDisplayCharacterList()
  return self._player_profile_data:Const().DisplayCharacterList
end

function s_CSM_S_Profile:_AddOtherPlayerProfile(uid, protocol_data)
  local profile_data = self._other_player_profile_map[uid]
  if nil == profile_data then
    profile_data = self.ParentSubModule.SubModuleConfig.ProfileDataClass.New(uid)
    self._other_player_profile_map[uid] = profile_data
  end
  profile_data:ParseFromProtocol(protocol_data)
  return profile_data
end

function s_CSM_S_Profile:GetOtherPlayerProfile(uid)
  local profile_data = self._other_player_profile_map[uid]
  return nil ~= profile_data and profile_data:Const() or nil
end

function s_CSM_S_Profile:AddOtherPlayerProfile(protocol_data)
  local uid = type(protocol_data) == "table" and protocol_data.uid or nil
  if type(protocol_data) ~= "table" or type(uid) ~= "number" or 0 == uid or uid == self._player_profile_data.UID then
    return nil
  end
  return self:_AddOtherPlayerProfile(uid, protocol_data)
end

function s_CSM_S_Profile:RemoveOtherPlayerProfile(uid)
  if self._other_player_profile_map[uid] == nil then
    return false
  end
  self._other_player_profile_map[uid] = nil
  return true
end

function s_CSM_S_Profile:RegisterPlayerNameChangedDelegate(lua_object, callback, ...)
  return self._player_name_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerNameChangedDelegate(bind_id)
  self._player_name_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerFamilyRoleNameChangedDelegate(lua_object, callback, ...)
  return self._player_family_role_name_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerFamilyRoleNameChangedDelegate(bind_id)
  self._player_family_role_name_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerHeadIconChangedDelegate(lua_object, callback, ...)
  return self._player_head_icon_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerHeadIconChangedDelegate(bind_id)
  self._player_head_icon_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerHeadFrameChangedDelegate(lua_object, callback, ...)
  return self._player_head_frame_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerHeadFrameChangedDelegate(bind_id)
  self._player_head_frame_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerTitleChangedDelegate(lua_object, callback, ...)
  return self._player_title_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerTitleChangedDelegate(bind_id)
  self._player_title_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerDecorationChangedDelegate(lua_object, callback, ...)
  return self._player_decoration_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerDecorationChangedDelegate(bind_id)
  self._player_decoration_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerIntroductionChangedDelegate(lua_object, callback, ...)
  return self._player_introduction_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerIntroductionChangedDelegate(bind_id)
  self._player_introduction_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerDisplayCharactersChangedDelegate(lua_object, callback, ...)
  return self._player_display_characters_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerDisplayCharactersChangedDelegate(bind_id)
  self._player_display_characters_changed_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerHeadIconUnlockedDelegate(lua_object, callback, ...)
  return self._player_head_icon_unlocked_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerHeadIconUnlockedDelegate(bind_id)
  self._player_head_icon_unlocked_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerHeadFrameUnlockedDelegate(lua_object, callback, ...)
  return self._player_head_frame_unlocked_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerHeadFrameUnlockedDelegate(bind_id)
  self._player_head_frame_unlocked_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerTitleUnlockedDelegate(lua_object, callback, ...)
  return self._player_title_unlocked_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerTitleUnlockedDelegate(bind_id)
  self._player_title_unlocked_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:RegisterPlayerDecorationUnlockedDelegate(lua_object, callback, ...)
  return self._player_decoration_unlocked_delegate:Register(lua_object, callback, ...)
end

function s_CSM_S_Profile:UnRegisterPlayerDecorationUnlockedDelegate(bind_id)
  self._player_decoration_unlocked_delegate:UnRegister(bind_id)
end

function s_CSM_S_Profile:_PlayerGoogleGameEvent(Event)
  local Accepted, ErrorMessage = _SP.HESDKExt:PlayerGameEvent(Event)
  _SP.Logger.LogTable("s_CSM_S_Profile:_PlayerGoogleGameEvent", Event)
  if not Accepted then
    _SP.Logger.LogWarn("s_CSM_S_Profile:_PlayerGoogleGameEvent: ErrorMessage is %s", tostring(ErrorMessage))
  end
end

return s_CSM_S_Profile
