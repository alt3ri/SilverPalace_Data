local s_CSM_OA_CharacterOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_CharacterOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._character_attribute_local = {}
  self._character_attribute_server = {}
  self._character_attribute_override = {}
  self._use_override_data_map = {}
  self._use_server_data = not not _SP.NetWork:IsNetMode()
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._active_details_request = nil
  self._pending_details_request_list = {}
  self._attribute_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_OUTSIDE_ATTRIB_QUERY.cmd, self, self._Response_AttributeData)
  self._attribute_changed_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_OUTSIDE_ATTRIB_NTF.cmd, self, self._Notify_AttributeChanged)
  self._attribute_details_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_OUTSIDE_ATTRIB_DETAILS_QUERY_RSP.cmd, self, self._Response_Details)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self._net_on_establish_event_id = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablish)
end

function s_CSM_OA_CharacterOutsideAttribute:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() then
    return
  end
  self:_Request_AttributeData()
  self._attribute_data_waiting_handle = waiting_list:RegisterWaitingList("CharacterOutsideAttribute")
end

function s_CSM_OA_CharacterOutsideAttribute:OnInitialize()
end

function s_CSM_OA_CharacterOutsideAttribute:OnUnInitialize()
  if self._net_on_establish_event_id ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self._net_on_establish_event_id)
    self._net_on_establish_event_id = nil
  end
  if nil ~= self._attribute_details_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._attribute_details_event_id)
    self._attribute_details_event_id = nil
  end
  if nil ~= self._attribute_changed_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._attribute_changed_event_id)
    self._attribute_changed_event_id = nil
  end
  if nil ~= self._attribute_data_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._attribute_data_event_id)
    self._attribute_data_event_id = nil
  end
  self._active_details_request = nil
  self._pending_details_request_list = {}
  if nil ~= self._attribute_data_waiting_handle then
    self._attribute_data_waiting_handle:OnWaitingOver()
    self._attribute_data_waiting_handle = nil
  end
  _SP.SPUtil.ResetTable(self._character_attribute_override)
  _SP.SPUtil.ResetTable(self._use_override_data_map)
end

function s_CSM_OA_CharacterOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[CharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_CharacterOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[CharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_CharacterOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[CharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_CharacterOutsideAttribute:_Request_AttributeData(inst_id_list, local_resp)
  self:_Log("Request_AttributeData: %s", _SP.TableToString(inst_id_list or {}, 1))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_OUTSIDE_ATTRIB_QUERY, {
    inst_id = inst_id_list or {}
  }, false, nil ~= local_resp, local_resp)
end

function s_CSM_OA_CharacterOutsideAttribute:_Request_Details(inst_id)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_OUTSIDE_ATTRIB_DETAILS_QUERY_REQ, {inst_id = inst_id}, false)
end

function s_CSM_OA_CharacterOutsideAttribute:_SendNextDetailsRequest()
  if self._active_details_request ~= nil then
    return
  end
  local request = table.remove(self._pending_details_request_list, 1)
  if nil == request then
    return
  end
  self._active_details_request = request
  self:_Request_Details(request.inst_id)
end

function s_CSM_OA_CharacterOutsideAttribute:_OnEstablish()
  self:_Request_AttributeData()
  if self._active_details_request ~= nil then
    self:_Request_Details(self._active_details_request.inst_id)
  end
end

function s_CSM_OA_CharacterOutsideAttribute:_Response_Details(msg)
  local request = self._active_details_request
  if nil == request then
    self:_LogWarn("Response_Details received without an active request")
    return
  end
  self._active_details_request = nil
  local display_group_list
  if 0 == msg.result then
    display_group_list = self.Utility:BuildAttributeDisplayGroupFullListFromDetailsProtocol(msg.data, request.display_entry)
  else
    self.Utility:OnProtocolErrorCode("s_CSM_OA_CharacterOutsideAttribute:_Response_Details", msg.result)
  end
  if not request.canceled then
    request.callback(request.lua_object, msg.result, request.inst_id, display_group_list)
  end
  self:_SendNextDetailsRequest()
end

function s_CSM_OA_CharacterOutsideAttribute:_Response_AttributeData(msg)
  if self._attribute_data_waiting_handle ~= nil then
    self._attribute_data_waiting_handle:OnWaitingOver()
    self._attribute_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.Utility:OnProtocolErrorCode("s_CSM_OA_CharacterOutsideAttribute:_Response_AttributeData", msg.result)
    return
  end
  local inst_id_list = {}
  self._character_attribute_server = {}
  for _, protocol_data in pairs(msg.data) do
    self:InitAttributeContainerFromProtocolData(protocol_data, true)
    inst_id_list[#inst_id_list + 1] = protocol_data.inst_id
  end
  self:_Log("Response_AttributeData: %s", _SP.TableToString(inst_id_list, 1))
end

function s_CSM_OA_CharacterOutsideAttribute:_Notify_AttributeChanged(msg)
  self:_Log("Notify_AttributeChanged: %s", tostring(msg.data.inst_id))
  self:InitAttributeContainerFromProtocolData(msg.data)
end

function s_CSM_OA_CharacterOutsideAttribute:Request_QueryDetails(inst_id, display_entry, lua_object, callback)
  if type(inst_id) ~= "number" or inst_id <= 0 then
    return false
  end
  if type(display_entry) ~= "number" or self.Utility:GetAttributeDisplayEntryDetailsTable(display_entry, true) == nil then
    return false
  end
  if nil == lua_object or type(callback) ~= "function" then
    return false
  end
  local request = {
    inst_id = inst_id,
    display_entry = display_entry,
    lua_object = lua_object,
    callback = callback,
    canceled = false
  }
  self._pending_details_request_list[#self._pending_details_request_list + 1] = request
  self:_SendNextDetailsRequest()
  return true
end

function s_CSM_OA_CharacterOutsideAttribute:CancelRequest_QueryDetails(lua_object, callback)
  if nil == lua_object or type(callback) ~= "function" then
    return false
  end
  local canceled = false
  local active_request = self._active_details_request
  if nil ~= active_request and active_request.lua_object == lua_object and active_request.callback == callback then
    active_request.canceled = true
    canceled = true
  end
  for index = #self._pending_details_request_list, 1, -1 do
    local request = self._pending_details_request_list[index]
    if request.lua_object == lua_object and request.callback == callback then
      table.remove(self._pending_details_request_list, index)
      canceled = true
    end
  end
  return canceled
end

function s_CSM_OA_CharacterOutsideAttribute:_GetDataMap(use_server_data, use_override_data)
  if true == use_override_data then
    return self._character_attribute_override
  end
  if type(use_server_data) ~= "boolean" then
    use_server_data = self._use_server_data
  end
  if use_server_data then
    return self._character_attribute_server
  else
    return self._character_attribute_local
  end
end

function s_CSM_OA_CharacterOutsideAttribute:InitAttributeContainerFromLocalData(character_data, no_broadcast)
  if nil == character_data then
    return
  end
  local attribute_container = self._character_attribute_local[character_data.inst_id]
  if nil == attribute_container then
    attribute_container = self.Utility:BuildAttributeContainer(character_data.inst_id)
  end
  if nil == attribute_container then
    return
  end
  self._character_attribute_local[character_data.inst_id] = attribute_container
  attribute_container:SetAttributeDataMap(character_data.attribute_data_map)
  if not no_broadcast and not self._use_server_data and not self._use_override_data_map[character_data.inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:InitAttributeContainerFromProtocolData(protocol_data, no_broadcast)
  if nil == protocol_data then
    return
  end
  local attribute_container = self._character_attribute_server[protocol_data.inst_id]
  if nil ~= attribute_container then
    attribute_container:ParseProtocol(protocol_data)
  else
    attribute_container = self.Utility:BuildAttributeContainerFromProtocol(protocol_data)
  end
  if nil == attribute_container then
    return
  end
  self._character_attribute_server[protocol_data.inst_id] = attribute_container
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule then
    local fixed_attribute_id = PlayerDetailDataModule:GetCharacterFixedAttributeID(protocol_data.inst_id)
    if fixed_attribute_id > 0 then
      self.Utility:FillFixedAttributeToMap(fixed_attribute_id, attribute_container.AttributeDataMap)
    end
  end
  if not no_broadcast and self._use_server_data and not self._use_override_data_map[protocol_data.inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Server")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:FillFixedAttributeData(inst_id, fixed_attribute_id, no_broadcast)
  if type(inst_id) ~= "number" or type(fixed_attribute_id) ~= "number" or fixed_attribute_id <= 0 then
    return
  end
  local attribute_container = self:_GetDataMap()[inst_id]
  if nil == attribute_container then
    return
  end
  attribute_container:FillFixedAttributeData(fixed_attribute_id)
  if not no_broadcast and not self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, self._use_server_data and "Server" or "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:GetAttributeContainer(inst_id, use_server_data, use_override_data)
  local attribute_container
  if true == use_override_data or nil == use_override_data and type(use_server_data) ~= "boolean" and self._use_override_data_map[inst_id] then
    attribute_container = self._character_attribute_override[inst_id]
  else
    attribute_container = self:_GetDataMap(use_server_data, false)[inst_id]
  end
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_CharacterOutsideAttribute:GetFormalAttributeContainer(inst_id, use_server_data)
  local attribute_container = self:_GetDataMap(use_server_data)[inst_id]
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_CharacterOutsideAttribute:GetFormalAttributeDataMap(inst_id, use_server_data)
  local attribute_container = self:GetFormalAttributeContainer(inst_id, use_server_data)
  return nil ~= attribute_container and attribute_container.AttributeDataMap or nil
end

function s_CSM_OA_CharacterOutsideAttribute:IsUsingOverrideAttribute(inst_id)
  return not not self._use_override_data_map[inst_id]
end

function s_CSM_OA_CharacterOutsideAttribute:SetOverrideAttributeDataMap(inst_id, attribute_data_map, no_broadcast)
  if type(inst_id) ~= "number" or type(attribute_data_map) ~= "table" then
    return false
  end
  local attribute_container = self._character_attribute_override[inst_id]
  if nil == attribute_container then
    attribute_container = self.Utility:BuildAttributeContainer(inst_id)
  end
  if nil == attribute_container then
    return false
  end
  attribute_container:SetAttributeDataMap(attribute_data_map)
  self._character_attribute_override[inst_id] = attribute_container
  if not no_broadcast and self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "CharacterOverride")
  end
  return true
end

function s_CSM_OA_CharacterOutsideAttribute:SetUseOverrideAttribute(inst_id, use_override_data, no_broadcast)
  use_override_data = not not use_override_data
  local old_use_override_data = not not self._use_override_data_map[inst_id]
  if old_use_override_data == use_override_data then
    return true
  end
  local attribute_container
  if use_override_data then
    attribute_container = self._character_attribute_override[inst_id]
    if nil == attribute_container then
      self:_LogWarn("Override attribute container not found by inst_id = %s", tostring(inst_id))
      return false
    end
    self._use_override_data_map[inst_id] = true
  else
    self._use_override_data_map[inst_id] = nil
    attribute_container = self:_GetDataMap()[inst_id]
  end
  if not no_broadcast and nil ~= attribute_container then
    self:_BroadcastAttributeChangedDelegate(attribute_container, use_override_data and "CharacterOverride" or "Server")
  end
  return true
end

function s_CSM_OA_CharacterOutsideAttribute:ApplyOverrideAttributeDataMap(inst_id, attribute_data_map)
  if not self:SetOverrideAttributeDataMap(inst_id, attribute_data_map, true) then
    return false
  end
  if self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(self._character_attribute_override[inst_id], "CharacterOverride")
    return true
  end
  return self:SetUseOverrideAttribute(inst_id, true)
end

function s_CSM_OA_CharacterOutsideAttribute:RemoveOverrideAttributeData(inst_id)
  if not self._use_override_data_map[inst_id] and self._character_attribute_override[inst_id] == nil then
    return false
  end
  self:SetUseOverrideAttribute(inst_id, false)
  self._character_attribute_override[inst_id] = nil
  return true
end

function s_CSM_OA_CharacterOutsideAttribute:GetAttributeDataMap(inst_id, use_server_data, use_override_data)
  local attribute_container = self:GetAttributeContainer(inst_id, use_server_data, use_override_data)
  return nil ~= attribute_container and attribute_container.AttributeDataMap or nil
end

function s_CSM_OA_CharacterOutsideAttribute:GetAttributeData(inst_id, attr_enum, use_server_data, use_override_data)
  local attribute_container = self:GetAttributeContainer(inst_id, use_server_data, use_override_data)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

function s_CSM_OA_CharacterOutsideAttribute:GetAttributeValue(inst_id, attr_enum, use_server_data, use_override_data)
  local attribute_data = self:GetAttributeData(inst_id, attr_enum, use_server_data, use_override_data)
  return nil ~= attribute_data and attribute_data:GetValue() or 0
end

function s_CSM_OA_CharacterOutsideAttribute:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  if type(attr_enum_to_data_map) == "table" and nil ~= next(attr_enum_to_data_map) then
    for _, outside_attribute_data in pairs(attr_enum_to_data_map) do
      attribute_container:CopyAttributeModifyValue(outside_attribute_data, attr_source)
    end
  else
    for _, outside_attribute_data in pairs(attribute_container.AttributeDataMap) do
      outside_attribute_data:SetModValueBase(attr_source, 0)
      outside_attribute_data:SetModValueAdd(attr_source, 0)
      outside_attribute_data:SetModValueMulti(attr_source, 0)
    end
  end
  if not self._use_server_data and not self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:SetLocalAttributeData(inst_id, attr_source, outside_attribute_data)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  attribute_container:CopyAttributeModifyValue(outside_attribute_data, attr_source)
  if not self._use_server_data and not self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  if type(attr_enum_to_value_map) == "table" and nil ~= next(attr_enum_to_value_map) then
    for attr_enum, attr_value in pairs(attr_enum_to_value_map) do
      attribute_container:SetAttributeModifyValue(attr_source, attr_enum, attr_value)
    end
  else
    for _, outside_attribute_data in pairs(attribute_container.AttributeDataMap) do
      outside_attribute_data:SetModValueBase(attr_source, 0)
      outside_attribute_data:SetModValueAdd(attr_source, 0)
      outside_attribute_data:SetModValueMulti(attr_source, 0)
    end
  end
  if not self._use_server_data and not self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:SetLocalAttributeValue(inst_id, attr_source, attr_enum, attr_value)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  attribute_container:SetAttributeModifyValue(attr_source, attr_enum, attr_value)
  if not self._use_server_data and not self._use_override_data_map[inst_id] then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_CharacterOutsideAttribute:_BroadcastAttributeChangedDelegate(outside_attribute_container, attribute_source)
  local const_outside_attribute_container = outside_attribute_container:Const()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule and PlayerDetailDataModule:IsCharacterInCurrentTeam(const_outside_attribute_container.ID) then
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
      if nil ~= CharacterOperatorSystem then
        CharacterOperatorSystem:UpdateCharacterAttributes(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap, attribute_source)
      end
    end
  end
  self._attribute_changed_delegate:Broadcast(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap, attribute_source)
end

function s_CSM_OA_CharacterOutsideAttribute:RegisterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_OA_CharacterOutsideAttribute:UnRegisterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_OA_CharacterOutsideAttribute
