local s_CSM_OA_WantedSilverCreatureOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._attribute_container_map = {}
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._attribute_data_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BIONICS_ATTRIB_QUERY.cmd, self, self._Response_AttributeData)
  self._attribute_changed_event_id = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_BIONICS_ATTRIB_NTF.cmd, self, self._Notify_AttributeChanged)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:OnInitializeNetworkData(waiting_list)
  if not _SP.NetWork:IsNetMode() or _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.WantedPoster then
    return
  end
  self:_Request_AttributeData()
  self._attribute_data_waiting_handle = waiting_list:RegisterWaitingList("WantedSilverCreatureOutsideAttribute")
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:OnInitialize()
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._attribute_data_event_id)
  _SP.NetWork:UnRegisterNetHandler(self._attribute_changed_event_id)
  if self._attribute_data_waiting_handle ~= nil then
    self._attribute_data_waiting_handle:OnWaitingOver()
    self._attribute_data_waiting_handle = nil
  end
  if self.WPCreatureSystem and self.WPCreatureSystem.CreatureListInitializedDelegate then
    self.WPCreatureSystem.CreatureListInitializedDelegate:UnBind()
  end
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[WantedSilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[WantedSilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[WantedSilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_Request_AttributeData(inst_id_list, local_resp)
  self:_Log("Request_AttributeData: %s", _SP.TableToString(inst_id_list or {}, 1))
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_WANTED_BIONICS_ATTRIB_QUERY, {
    inst_id = inst_id_list or {}
  }, false, nil ~= local_resp, local_resp)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_Response_AttributeData(msg)
  if self._attribute_data_waiting_handle ~= nil then
    self._attribute_data_waiting_handle:OnWaitingOver()
    self._attribute_data_waiting_handle = nil
  end
  if 0 ~= msg.result then
    self.Utility:OnProtocolErrorCode("s_CSM_OA_WantedSilverCreatureOutsideAttribute:_Response_AttributeData", msg.result)
    return
  end
  local inst_id_list = {}
  self._character_attribute_server = {}
  self.WPCreatureModule = self:GetOtherSubModule("WantedPosterCreature")
  if self.WPCreatureModule then
    self.WPCreatureSystem = self.WPCreatureModule:GetSubModuleSystem("Creature")
    if self.WPCreatureSystem and not self.WPCreatureSystem.bCreatureListInitialized and self.WPCreatureSystem.CreatureListInitializedDelegate then
      self.WPCreatureSystem.CreatureListInitializedDelegate:Bind(self, self._OnCreatureListInitialized, msg)
      return
    end
  end
  for _, protocol_data in pairs(msg.data) do
    self:InitAttributeContainerFromProtocolData(protocol_data, true)
    inst_id_list[#inst_id_list + 1] = protocol_data.inst_id
  end
  self:_Log("Response_AttributeData: %s", _SP.TableToString(inst_id_list, 1))
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_OnCreatureListInitialized(msg)
  local inst_id_list = {}
  for _, protocol_data in pairs(msg.data) do
    self:InitAttributeContainerFromProtocolData(protocol_data, true)
    inst_id_list[#inst_id_list + 1] = protocol_data.inst_id
  end
  self:_Log("OnCreatureListInitialized: %s", _SP.TableToString(inst_id_list, 1))
  if self.WPCreatureSystem and self.WPCreatureSystem.CreatureListInitializedDelegate then
    self.WPCreatureSystem.CreatureListInitializedDelegate:UnBind()
  end
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_Notify_AttributeChanged(msg)
  self:_Log("Notify_AttributeChanged: %s", tostring(msg.data.inst_id))
  self:InitAttributeContainerFromProtocolData(msg.data)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:InitAttributeContainerFromProtocolData(protocol_data, no_broadcast)
  if nil == protocol_data then
    return
  end
  local attribute_container = self._attribute_container_map[protocol_data.inst_id]
  if nil ~= attribute_container then
    attribute_container:ParseProtocol(protocol_data)
  else
    attribute_container = self.Utility:BuildAttributeContainerFromProtocol(protocol_data)
  end
  if nil == attribute_container then
    return
  end
  self._attribute_container_map[protocol_data.inst_id] = attribute_container
  local WantedPosterCreature = self:GetOtherSubModule("WantedPosterCreature")
  if nil ~= WantedPosterCreature then
    local fixed_attribute_id = WantedPosterCreature:GetSilverCreatureID(protocol_data.inst_id)
    if fixed_attribute_id > 0 then
      self:FillFixedAttributeData(protocol_data.inst_id, fixed_attribute_id)
    end
  end
  if not no_broadcast then
    self:_BroadcastAttributeChangedDelegate(attribute_container)
  end
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:FillFixedAttributeData(id, fixed_attribute_id)
  local attribute_container = self._attribute_container_map[id]
  if nil == attribute_container then
    return
  end
  self.Utility:FillSilverCreatureFixedAttributeToMap(fixed_attribute_id, attribute_container.AttributeDataMap)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:RemoveAttributeContainer(id)
  self._attribute_container_map[id] = nil
  self._attribute_changed_delegate:Broadcast(id, {})
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:GetAttributeContainer(id)
  local attribute_container = self._attribute_container_map[id]
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:GetAttributeData(id, attr_enum)
  local attribute_container = self:GetAttributeContainer(id)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:_BroadcastAttributeChangedDelegate(outside_attribute_container)
  local const_outside_attribute_container = outside_attribute_container:Const()
  self._attribute_changed_delegate:Broadcast(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:RegisterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_OA_WantedSilverCreatureOutsideAttribute:UnRegisterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_OA_WantedSilverCreatureOutsideAttribute
