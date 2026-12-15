local s_CSM_OA_PreviewCharacterOutsideAttribute = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_OA_PreviewCharacterOutsideAttribute:OnConstruct()
  self.Utility = self:GetSubModuleOtherSystem("Utility")
  self._attribute_container_map = {}
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:OnInitialize()
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:OnUnInitialize()
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:_Log(text, ...)
  _SP.Logger.LogWithGFrameNumber("[PreviewCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:_LogWarn(text, ...)
  _SP.Logger.LogWarn("[PreviewCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:_LogError(text, ...)
  _SP.Logger.LogError("[PreviewCharacterOutsideAttribute] " .. text, ...)
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:BuildAttributeContainer(character_id)
  local character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, character_id)
  if nil == character_cfg then
    self:_LogWarn("P_CharacterTable row not found by ID = %s", tostring(character_id))
    return nil
  end
  local develop_attribute_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DevelopAttributeTable, character_cfg.Develop_Attribute_Id)
  if nil == develop_attribute_cfg then
    self:_LogWarn("P_DevelopAttributeTable row not found by id = %s !", tostring(character_cfg.Develop_Attribute_Id))
    return nil
  end
  local attribute_container = self.Utility:BuildAttributeContainer(character_id)
  if nil == attribute_container then
    return attribute_container
  end
  local attr_source = _SP.DataManager.DataEnumTypeConfig.OutsideAttributeSource.Level
  for column, value in pairs(develop_attribute_cfg) do
    if "ID" ~= column and 0 ~= value and type(value) == "number" then
      local attr_enum = self.Utility:GetAttrEnum(column)
      if nil ~= attr_enum then
        attribute_container:SetAttributeModifyValue(attr_source, attr_enum, value)
      else
        self:_LogWarn("P_DevelopAttributeTable column [%s] is not Attr_Enum !", column)
      end
    end
  end
  local max_hp = attribute_container:GetAttributeValue(_SP.DataManager.DataEnumTypeConfig.Attr_Enum.MAXHP)
  attribute_container:SetAttributeModifyValue(attr_source, _SP.DataManager.DataEnumTypeConfig.Attr_Enum.HP, max_hp)
  self.Utility:FillFixedAttributeToMap(character_cfg.Fixed_Attribute_Id, attribute_container.AttributeDataMap)
  return attribute_container
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:GetAttributeContainer(character_id)
  local attribute_container = self._attribute_container_map[character_id]
  if nil == attribute_container then
    attribute_container = self:BuildAttributeContainer(character_id)
    if nil ~= attribute_container then
      self._attribute_container_map[character_id] = attribute_container
    end
  end
  return nil ~= attribute_container and attribute_container:Const() or nil
end

function s_CSM_OA_PreviewCharacterOutsideAttribute:GetAttributeData(character_id, attr_enum)
  local attribute_container = self:GetAttributeContainer(character_id)
  return nil ~= attribute_container and attribute_container.AttributeDataMap[attr_enum] or nil
end

return s_CSM_OA_PreviewCharacterOutsideAttribute
