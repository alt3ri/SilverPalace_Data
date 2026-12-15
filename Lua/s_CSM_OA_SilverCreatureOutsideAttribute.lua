local s_CSM_OA_SilverCreatureOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_SilverCreatureOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._attribute_container_map = {}
  self._attribute_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_OA_SilverCreatureOutsideAttribute:OnInitializeNetworkData(waiting_list)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:OnInitialize()
end

function s_CSM_OA_SilverCreatureOutsideAttribute:OnUnInitialize()
end

function s_CSM_OA_SilverCreatureOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[SilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[SilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[SilverCreatureOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:GetInitAttribute(id, quality, level)
  local silver_creature_attribute_id = id * 100000 + quality * 100 + level
  local silver_creature_attribute_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SilverCreatureFightAttribute, silver_creature_attribute_id)
  if nil == silver_creature_attribute_cfg then
    self:_LogWarn("C_SilverCreatureFightAttribute row not found by id = %s", tostring(silver_creature_attribute_id))
    return nil
  end
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Init
  local attribute_data_map = {}
  for column, value in pairs(silver_creature_attribute_cfg) do
    if "ID" ~= column and 0 ~= value then
      local attr_enum = self.Utility:GetAttrEnum(column)
      if nil ~= attr_enum then
        local outside_attribute_data = attribute_data_map[attr_enum]
        if nil == outside_attribute_data then
          outside_attribute_data = self.Utility:BuildAttributeData(attr_enum)
          if nil ~= outside_attribute_data then
            outside_attribute_data:SetModValueBase(attr_source, value)
            attribute_data_map[attr_enum] = outside_attribute_data
          end
        end
      else
        self:_LogWarn("C_SilverCreatureFightAttribute column [%s] is not Attr_Enum !", column)
      end
    end
  end
  self.Utility:FillSilverCreatureFixedAttributeToMap(id, attribute_data_map)
  return attribute_data_map
end

function s_CSM_OA_SilverCreatureOutsideAttribute:InitAttributeContainerFromProtocolData(protocol_data, no_broadcast)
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
  self:FillFixedAttributeData(protocol_data.inst_id)
  if not no_broadcast then
    self:_BroadcastAttributeChangedDelegate(attribute_container)
  end
end

function s_CSM_OA_SilverCreatureOutsideAttribute:FillFixedAttributeData(id)
  local attribute_container = self._attribute_container_map[id]
  if nil == attribute_container then
    return
  end
  self.Utility:FillSilverCreatureFixedAttributeToMap(id, attribute_container.AttributeDataMap)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:GetAttributeContainer(id)
  local attribute_container = self._attribute_container_map[id]
  if nil == attribute_container then
    local SilverCreatureSystem = self:GetOtherSubModule("SilverCreatureSystem")
    if nil ~= SilverCreatureSystem then
      local SCData = SilverCreatureSystem:GetSCDataByBindID(id)
      if nil ~= SCData then
        attribute_container = self.Utility:BuildAttributeContainer(id)
        local tid = SCData.ID
        local attribute_data_map = self:GetInitAttribute(tid, SCData.quality, SCData.level)
        if nil ~= attribute_container and nil ~= attribute_data_map then
          attribute_container:SetAttributeDataMap(attribute_data_map)
        end
      end
    end
  end
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_SilverCreatureOutsideAttribute:GetAttributeData(id, attr_enum)
  local attribute_container = self:GetAttributeContainer(id)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

function s_CSM_OA_SilverCreatureOutsideAttribute:_BroadcastAttributeChangedDelegate(outside_attribute_container)
  local const_outside_attribute_container = outside_attribute_container:Const()
  self._attribute_changed_delegate:Broadcast(const_outside_attribute_container.ID, const_outside_attribute_container.AttributeDataMap)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:RegisterAttributeChangedDelegate(lua_object, callback, ...)
  return self._attribute_changed_delegate:Register(lua_object, callback, ...)
end

function s_CSM_OA_SilverCreatureOutsideAttribute:UnRegisterAttributeChangedDelegate(bind_id)
  self._attribute_changed_delegate:UnRegister(bind_id)
end

return s_CSM_OA_SilverCreatureOutsideAttribute
