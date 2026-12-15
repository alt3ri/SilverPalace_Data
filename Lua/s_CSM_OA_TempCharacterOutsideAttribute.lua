local s_CSM_OA_TempCharacterOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_TempCharacterOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._character_attribute_local = {}
  self._character_attribute_server = {}
  self._use_server_data = not not _SP.NetWork:IsNetMode()
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_OA_TempCharacterOutsideAttribute:OnInitialize()
end

function s_CSM_OA_TempCharacterOutsideAttribute:OnUnInitialize()
end

function s_CSM_OA_TempCharacterOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[TempCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_TempCharacterOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[TempCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_TempCharacterOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[TempCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_TempCharacterOutsideAttribute:_GetDataMap(use_server_data)
  if type(use_server_data) ~= "boolean" then
    use_server_data = self._use_server_data
  end
  if use_server_data then
    return self._character_attribute_server
  else
    return self._character_attribute_local
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:InitAttributeContainerFromLocalData(character_data, no_broadcast)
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
  if not no_broadcast and not self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:InitAttributeContainerFromProtocolData(protocol_data, no_broadcast)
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
  if not no_broadcast and self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Server")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:FillFixedAttributeData(inst_id, fixed_attribute_id, no_broadcast)
  if type(inst_id) ~= "number" or type(fixed_attribute_id) ~= "number" or fixed_attribute_id <= 0 then
    return
  end
  local attribute_container = self:_GetDataMap()[inst_id]
  if nil == attribute_container then
    return
  end
  attribute_container:FillFixedAttributeData(fixed_attribute_id)
  if not no_broadcast then
    self:_BroadcastAttributeChangedDelegate(attribute_container, self._use_server_data and "Server" or "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:RemoveAttributeContainer(inst_id)
  self._character_attribute_local[inst_id] = nil
  self._character_attribute_server[inst_id] = nil
  self._attribute_changed_delegate:Broadcast(inst_id, {})
end

function s_CSM_OA_TempCharacterOutsideAttribute:GetAttributeContainer(inst_id, use_server_data)
  local attribute_container = self:_GetDataMap(use_server_data)[inst_id]
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_TempCharacterOutsideAttribute:GetAttributeDataMap(inst_id, use_server_data)
  local attribute_container = self:GetAttributeContainer(inst_id, use_server_data)
  return nil ~= attribute_container and attribute_container.AttributeDataMap or nil
end

function s_CSM_OA_TempCharacterOutsideAttribute:GetAttributeData(inst_id, attr_enum, use_server_data)
  local attribute_container = self:GetAttributeContainer(inst_id, use_server_data)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

function s_CSM_OA_TempCharacterOutsideAttribute:GetAttributeValue(inst_id, attr_enum, use_server_data)
  local attribute_data = self:GetAttributeData(inst_id, attr_enum, use_server_data)
  return nil ~= attribute_data and attribute_data:GetValue() or 0
end

function s_CSM_OA_TempCharacterOutsideAttribute:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  if type(attr_enum_to_data_map) == "table" then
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
  if not self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:SetLocalAttributeData(inst_id, attr_source, outside_attribute_data)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  attribute_container:CopyAttributeModifyValue(outside_attribute_data, attr_source)
  if not self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  if type(attr_enum_to_value_map) == "table" then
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
  if not self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:SetLocalAttributeValue(inst_id, attr_source, attr_enum, attr_value)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  attribute_container:SetAttributeModifyValue(attr_source, attr_enum, attr_value)
  if not self._use_server_data then
    self:_BroadcastAttributeChangedDelegate(attribute_container, "Local")
  end
end

function s_CSM_OA_TempCharacterOutsideAttribute:_BroadcastAttributeChangedDelegate(outside_attribute_container, attribute_source)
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

function s_CSM_OA_TempCharacterOutsideAttribute:RegisterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_OA_TempCharacterOutsideAttribute:UnRegisterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_OA_TempCharacterOutsideAttribute
