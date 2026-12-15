local s_CSM_OA_AutoFightCharacterOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_AutoFightCharacterOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._character_attribute_local = {}
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:OnInitialize()
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:OnUnInitialize()
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[AutoFightCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[AutoFightCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[AutoFightCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:_GetDataMap()
  return self._character_attribute_local
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:InitAttributeContainerFromLocalData(character_data, no_broadcast)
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
  if not no_broadcast then
    self:_BroadcastAttributeChangedDelegate(attribute_container)
  end
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:FillFixedAttributeData(inst_id, fixed_attribute_id, no_broadcast)
  if type(inst_id) ~= "number" or type(fixed_attribute_id) ~= "number" or fixed_attribute_id <= 0 then
    return
  end
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    return
  end
  attribute_container:FillFixedAttributeData(fixed_attribute_id)
  if not no_broadcast then
    self:_BroadcastAttributeChangedDelegate(attribute_container)
  end
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:RemoveAttributeContainer(inst_id)
  self._character_attribute_local[inst_id] = nil
  self._attribute_changed_delegate:Broadcast(inst_id, {})
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:GetAttributeContainer(inst_id)
  local attribute_container = self._character_attribute_local[inst_id]
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:GetAttributeDataMap(inst_id)
  local attribute_container = self:GetAttributeContainer(inst_id)
  return nil ~= attribute_container and attribute_container.AttributeDataMap or nil
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:GetAttributeData(inst_id, attr_enum)
  local attribute_container = self:GetAttributeContainer(inst_id)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:GetAttributeValue(inst_id, attr_enum)
  local attribute_data = self:GetAttributeData(inst_id, attr_enum)
  return nil ~= attribute_data and attribute_data:GetValue() or 0
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:SetLocalAttributeDataMap(inst_id, attr_source, attr_enum_to_data_map)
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
  self:_BroadcastAttributeChangedDelegate(attribute_container)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:SetLocalAttributeValueMap(inst_id, attr_source, attr_enum_to_value_map)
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
  self:_BroadcastAttributeChangedDelegate(attribute_container)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:SetLocalAttributeValue(inst_id, attr_source, attr_enum, attr_value)
  local attribute_container = self._character_attribute_local[inst_id]
  if nil == attribute_container then
    self:_LogWarn("Attribute container not found by inst_id = %s !", tostring(inst_id))
    return
  end
  attribute_container:SetAttributeModifyValue(attr_source, attr_enum, attr_value)
  self:_BroadcastAttributeChangedDelegate(attribute_container)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:_BroadcastAttributeChangedDelegate(outside_attribute_container)
  local const_outside_attribute_container = outside_attribute_container:Const()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if nil ~= PlayerDetailDataModule and PlayerDetailDataModule:IsCharacterInCurrentTeam(const_outside_attribute_container.ID) then
    local RoleManagerModule = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManagerModule then
      local CharacterOperatorSystem = RoleManagerModule:GetSubModuleSystem("CharacterOperatorSystem")
      if nil ~= CharacterOperatorSystem then
        CharacterOperatorSystem:UpdateCharacterAttributes(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap, "Local")
      end
    end
  end
  self._attribute_changed_delegate:Broadcast(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:RegisterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_OA_AutoFightCharacterOutsideAttribute:UnRegisterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_OA_AutoFightCharacterOutsideAttribute
