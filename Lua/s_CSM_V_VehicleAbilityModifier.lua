local s_CSM_V_VehicleAbilityModifier = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local WorldSkillEffectType = _SP.DataManager.DataEnumTypeConfig.WorldSkillEffectType

function s_CSM_V_VehicleAbilityModifier:OnConstruct(waitingList)
  self._WorldSkillTreeModule = nil
  self._TreeDataChangedBindID = nil
  self._DuctEnterEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDuctEnter, self, self.OnDuctEnter)
  self._NodeLevelRowIndex = self:_BuildNodeLevelRowIndex()
  self._SnapshotData = self:_BuildDefaultSnapshotData()
  self._ExternalSnapshotModifierMap = {}
  self._bSnapshotSubmitted = false
end

function s_CSM_V_VehicleAbilityModifier:OnInitialize(waitingList)
  self._WorldSkillTreeModule = self:GetOtherSubModule("WorldSkillTree")
  if self._WorldSkillTreeModule == nil then
    return
  end
  self._TreeDataChangedBindID = self._WorldSkillTreeModule:RegisterTreeDataChangedDelegate(self, self.OnTreeDataChanged)
  self:_RebuildSnapshotFromTree()
end

function s_CSM_V_VehicleAbilityModifier:OnInitializeNetworkData(waitingList)
end

function s_CSM_V_VehicleAbilityModifier:OnActive()
  self:_RebuildSnapshotFromTree()
end

function s_CSM_V_VehicleAbilityModifier:OnClear(waitingList)
end

function s_CSM_V_VehicleAbilityModifier:OnUnInitialize()
  if self._DuctEnterEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self._DuctEnterEventID)
  end
  self._DuctEnterEventID = nil
  if nil ~= self._WorldSkillTreeModule and nil ~= self._TreeDataChangedBindID then
    self._WorldSkillTreeModule:UnRegisterTreeDataChangedDelegate(self._TreeDataChangedBindID)
  end
  self._TreeDataChangedBindID = nil
  self._WorldSkillTreeModule = nil
  self._NodeLevelRowIndex = nil
  self._SnapshotData = nil
  self._ExternalSnapshotModifierMap = nil
  self._bSnapshotSubmitted = false
end

function s_CSM_V_VehicleAbilityModifier:OnDuctEnter(InstanceID)
  if self.ParentSubModule:IsHorseMountSkillAvailable(WorldSkillEffectType.HorseUnlockWindDuct) then
    return
  end
  local PopupModule = self:GetOtherSubModule("Popup")
  local PopupSystem = nil ~= PopupModule and PopupModule:GetSubModuleSystem("PopupSystem") or nil
  if nil == PopupSystem then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:OnDuctEnter PopupSystem is nil")
    return
  end
  PopupSystem:ShowToastWidgetByID(self.ParentSubModule.SubModuleConfig.DuctEnterLockedToastID)
end

function s_CSM_V_VehicleAbilityModifier:_BuildNodeLevelRowIndex()
  local TableType = _SP.DataManager.DBConfig.TableType.P_WorldSkillTreeNodeLevelTable
  local NodeLevelTable = _SP.DataManager:GetTable(TableType)
  if nil == NodeLevelTable then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_BuildNodeLevelRowIndex node level table is nil")
    return nil
  end
  local NodeLevelRowIndex = {}
  for _, Row in pairs(NodeLevelTable) do
    if type(Row) == "table" and type(Row.NodeID) == "number" and "number" == type(Row.Level) then
      local LevelRowMap = NodeLevelRowIndex[Row.NodeID]
      if nil == LevelRowMap then
        LevelRowMap = {}
        NodeLevelRowIndex[Row.NodeID] = LevelRowMap
      end
      LevelRowMap[Row.Level] = Row
    end
  end
  return NodeLevelRowIndex
end

function s_CSM_V_VehicleAbilityModifier:_BuildDefaultSnapshotData()
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  if nil == Config or type(Config.Defaults) ~= "table" or "table" ~= type(Config.FieldTypes) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_BuildDefaultSnapshotData snapshot config is invalid")
    return nil
  end
  local SnapshotData = {}
  for Field, Value in pairs(Config.Defaults) do
    local ExpectedType = Config.FieldTypes[Field]
    if type(Field) ~= "string" or "boolean" ~= ExpectedType and "number" ~= ExpectedType or type(Value) ~= ExpectedType then
      _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_BuildDefaultSnapshotData invalid default field: %s", tostring(Field))
      return nil
    end
    SnapshotData[Field] = Value
  end
  return SnapshotData
end

function s_CSM_V_VehicleAbilityModifier:_ResolveRuleValue(Rule, NodeLevel, EffectParamGroup)
  local RuleSource = self.SubModuleConfig.HorseMountSkillSnapshotRuleSource
  if Rule.Source == RuleSource.NodeLevel then
    return NodeLevel
  end
  if Rule.Source ~= RuleSource.EffectParam or nil == EffectParamGroup then
    return nil
  end
  local ParamList = _SP.SPUtil.split(tostring(EffectParamGroup), "$", true)
  local ParamIndex = Rule.ParamIndex or 1
  return nil ~= ParamList and tonumber(ParamList[ParamIndex]) or nil
end

function s_CSM_V_VehicleAbilityModifier:_ApplyRule(SnapshotData, Rule, Value)
  if type(Rule.Field) ~= "string" or SnapshotData[Rule.Field] == nil then
    return false
  end
  local FieldType = self.SubModuleConfig.HorseMountSkillSnapshotConfig.FieldTypes[Rule.Field]
  local RuleOperator = self.SubModuleConfig.HorseMountSkillSnapshotRuleOperator
  if type(Value) ~= "number" or "boolean" ~= FieldType and "number" ~= FieldType or type(SnapshotData[Rule.Field]) ~= FieldType then
    return false
  end
  if "boolean" == FieldType then
    if Rule.Operator ~= RuleOperator.Max then
      return false
    end
    SnapshotData[Rule.Field] = SnapshotData[Rule.Field] or 0 ~= Value
    return true
  end
  if Rule.Operator == RuleOperator.Add then
    SnapshotData[Rule.Field] = SnapshotData[Rule.Field] + Value
    return true
  end
  if Rule.Operator == RuleOperator.Max then
    SnapshotData[Rule.Field] = math.max(SnapshotData[Rule.Field], Value)
    return true
  end
  return false
end

function s_CSM_V_VehicleAbilityModifier:_BuildSnapshotData(TreeInfo)
  if type(TreeInfo) ~= "table" or "table" ~= type(TreeInfo.nodes) then
    return nil
  end
  if self._NodeLevelRowIndex == nil then
    self._NodeLevelRowIndex = self:_BuildNodeLevelRowIndex()
  end
  if self._NodeLevelRowIndex == nil then
    return nil
  end
  local SnapshotData = self:_BuildDefaultSnapshotData()
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  if nil == SnapshotData or "table" ~= type(Config.EffectRules) then
    return nil
  end
  for _, NodeInfo in ipairs(TreeInfo.nodes) do
    if type(NodeInfo) == "table" and type(NodeInfo.node_id) == "number" and "number" == type(NodeInfo.level) and NodeInfo.level > 0 then
      local LevelRowMap = self._NodeLevelRowIndex[NodeInfo.node_id]
      local Row = nil ~= LevelRowMap and LevelRowMap[NodeInfo.level] or nil
      if nil == Row or "table" ~= type(Row.EffectType) or "table" ~= type(Row.EffectParams) or #Row.EffectType ~= #Row.EffectParams then
        _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_BuildSnapshotData invalid node level row, node: %s, level: %s", tostring(NodeInfo.node_id), tostring(NodeInfo.level))
        return nil
      end
      for EffectIndex, EffectType in ipairs(Row.EffectType) do
        local RuleList = Config.EffectRules[EffectType]
        if nil ~= RuleList then
          for _, Rule in ipairs(RuleList) do
            local Value = self:_ResolveRuleValue(Rule, NodeInfo.level, Row.EffectParams[EffectIndex])
            if nil == Value or not self:_ApplyRule(SnapshotData, Rule, Value) then
              _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_BuildSnapshotData invalid rule, node: %s, effect: %s, field: %s", tostring(NodeInfo.node_id), tostring(EffectType), tostring(Rule.Field))
              return nil
            end
          end
        end
      end
    end
  end
  return SnapshotData
end

function s_CSM_V_VehicleAbilityModifier:_ApplyExternalSnapshotModifiers(SnapshotData)
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  if type(Config) ~= "table" or "table" ~= type(Config.FieldTypes) or type(SnapshotData) ~= "table" or "table" ~= type(self._ExternalSnapshotModifierMap) then
    return false
  end
  local GMOverrideMap = {}
  for SystemName, ModifierMap in pairs(self._ExternalSnapshotModifierMap) do
    if type(ModifierMap) ~= "table" then
      return false
    end
    local bGMOverride = type(SystemName) == "string" and string.sub(SystemName, 1, 23) == "GM_HorseSkill_Temporary"
    if bGMOverride then
      GMOverrideMap[SystemName] = ModifierMap
    else
      for Variable, Value in pairs(ModifierMap) do
        local Field = Variable
        local FieldType = type(Field) == "string" and Config.FieldTypes[Field] or nil
        if nil == FieldType or type(Value) ~= FieldType or type(SnapshotData[Field]) ~= FieldType then
          _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_ApplyExternalSnapshotModifiers invalid modifier, variable: %s", tostring(Variable))
          return false
        end
        if "boolean" == FieldType then
          SnapshotData[Field] = SnapshotData[Field] or Value
        else
          SnapshotData[Field] = SnapshotData[Field] + Value
        end
      end
    end
  end
  for _, ModifierMap in pairs(GMOverrideMap) do
    for Variable, Value in pairs(ModifierMap) do
      SnapshotData[Variable] = Value
    end
  end
  return true
end

function s_CSM_V_VehicleAbilityModifier:_BuildMergedSnapshotData(TreeInfo)
  local SnapshotData = self:_BuildSnapshotData(TreeInfo)
  if nil == SnapshotData or not self:_ApplyExternalSnapshotModifiers(SnapshotData) then
    return nil
  end
  return SnapshotData
end

function s_CSM_V_VehicleAbilityModifier:_IsSnapshotDataEqual(Left, Right)
  if type(Left) ~= "table" or type(Right) ~= "table" then
    return false
  end
  for Field, Value in pairs(Left) do
    if Right[Field] ~= Value then
      return false
    end
  end
  for Field, Value in pairs(Right) do
    if Left[Field] ~= Value then
      return false
    end
  end
  return true
end

function s_CSM_V_VehicleAbilityModifier:_SubmitSnapshot(SnapshotData)
  if type(SnapshotData) ~= "table" then
    return false
  end
  if _SP.OwningGameInstance == nil then
    return false
  end
  local GameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  local RoleManagerSystem = nil ~= GameSystemManager and GameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass()) or nil
  if nil == RoleManagerSystem then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_SubmitSnapshot RoleManagerSystem is nil")
    return false
  end
  local Snapshot = UE.FHorseMountSkillRuntimeSnapshot()
  if nil == Snapshot then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_SubmitSnapshot Snapshot is nil")
    return false
  end
  for Field, Value in pairs(SnapshotData) do
    Snapshot[Field] = Value
  end
  local bSucceeded = RoleManagerSystem:RebuildHorseMountSkillRuntimeSnapshot(Snapshot) == true
  if not bSucceeded then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:_SubmitSnapshot rebuild failed, keep last snapshot")
    return false
  end
  self._SnapshotData = SnapshotData
  self._bSnapshotSubmitted = true
  return true
end

function s_CSM_V_VehicleAbilityModifier:_RebuildSnapshotFromTree()
  if self._WorldSkillTreeModule == nil then
    return false
  end
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  local TreeInfo = self._WorldSkillTreeModule:GetTreeInfo(Config.TreeType)
  if nil == TreeInfo then
    if not self._WorldSkillTreeModule:IsTreeDataReady() then
      return false
    end
    TreeInfo = {
      tree_type = Config.TreeType,
      nodes = {}
    }
  end
  local SnapshotData = self:_BuildMergedSnapshotData(TreeInfo)
  if nil == SnapshotData then
    return false
  end
  if self._bSnapshotSubmitted and self:_IsSnapshotDataEqual(self._SnapshotData, SnapshotData) then
    return true
  end
  return self:_SubmitSnapshot(SnapshotData)
end

function s_CSM_V_VehicleAbilityModifier:RebuildSnapshotFromTree()
  return self:_RebuildSnapshotFromTree()
end

function s_CSM_V_VehicleAbilityModifier:SetHorseMountSkillExternalValue(SystemName, Variable, Value)
  local FieldTypes = self.SubModuleConfig.HorseMountSkillSnapshotConfig.FieldTypes
  if type(FieldTypes) ~= "table" or "table" ~= type(self._ExternalSnapshotModifierMap) or type(SystemName) ~= "string" or "" == SystemName or type(Variable) ~= "string" or nil == FieldTypes[Variable] or type(Value) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:SetHorseMountSkillExternalValue invalid input, system: %s, variable: %s", tostring(SystemName), tostring(Variable))
    return false
  end
  local ModifierMap = self._ExternalSnapshotModifierMap[SystemName]
  if nil == ModifierMap then
    ModifierMap = {}
    self._ExternalSnapshotModifierMap[SystemName] = ModifierMap
  end
  if ModifierMap[Variable] == Value then
    return true
  end
  ModifierMap[Variable] = Value
  self:_RebuildSnapshotFromTree()
  return true
end

function s_CSM_V_VehicleAbilityModifier:SetHorseMountSkillExternalValues(SystemName, KeyValueTable)
  local FieldTypes = self.SubModuleConfig.HorseMountSkillSnapshotConfig.FieldTypes
  if type(FieldTypes) ~= "table" or "table" ~= type(self._ExternalSnapshotModifierMap) or type(SystemName) ~= "string" or "" == SystemName or type(KeyValueTable) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:SetHorseMountSkillExternalValues invalid input, system: %s", tostring(SystemName))
    return false
  end
  local ValidatedValues = {}
  for Variable, Value in pairs(KeyValueTable) do
    local FieldType = type(Variable) == "string" and FieldTypes[Variable] or nil
    if nil == FieldType or type(Value) ~= FieldType then
      _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:SetHorseMountSkillExternalValues invalid item, variable: %s", tostring(Variable))
      return false
    end
    ValidatedValues[Variable] = Value
  end
  if nil == next(KeyValueTable) then
    self._ExternalSnapshotModifierMap[SystemName] = nil
    self:_RebuildSnapshotFromTree()
    return true
  end
  local ModifierMap = self._ExternalSnapshotModifierMap[SystemName]
  if nil == ModifierMap then
    ModifierMap = {}
    self._ExternalSnapshotModifierMap[SystemName] = ModifierMap
  end
  local bChanged = false
  for Variable, Value in pairs(ValidatedValues) do
    if ModifierMap[Variable] ~= Value then
      bChanged = true
      break
    end
  end
  if not bChanged then
    return true
  end
  for Variable, Value in pairs(ValidatedValues) do
    ModifierMap[Variable] = Value
  end
  self:_RebuildSnapshotFromTree()
  return true
end

function s_CSM_V_VehicleAbilityModifier:GetHorseMountSkillLevel(EffectTypeName)
  local EffectType = type(EffectTypeName) == "string" and WorldSkillEffectType[EffectTypeName] or nil
  if nil == EffectType then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:GetHorseMountSkillLevel invalid effect type: %s", tostring(EffectTypeName))
    return nil
  end
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  local RuleList = nil ~= Config and nil ~= Config.EffectRules and Config.EffectRules[EffectType] or nil
  local Rule = type(RuleList) == "table" and RuleList[1] or nil
  local Field = type(Rule) == "table" and Rule.Field or nil
  if type(Field) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:GetHorseMountSkillLevel unmapped effect type: %s", tostring(EffectTypeName))
    return nil
  end
  local SnapshotData = self._SnapshotData
  if nil ~= SnapshotData and nil ~= SnapshotData[Field] then
    local Value = SnapshotData[Field]
    return type(Value) == "boolean" and (Value and 1 or 0) or Value
  end
  local Defaults = Config.Defaults
  local Value = type(Defaults) == "table" and Defaults[Field] or nil
  return type(Value) == "boolean" and (Value and 1 or 0) or Value
end

function s_CSM_V_VehicleAbilityModifier:IsHorseMountSkillAvailable(EffectTypeID)
  if type(EffectTypeID) ~= "number" or 0 ~= EffectTypeID % 1 then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:IsHorseMountSkillAvailable invalid effect type: %s", tostring(EffectTypeID))
    return false
  end
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  local RuleList = nil ~= Config and nil ~= Config.EffectRules and Config.EffectRules[EffectTypeID] or nil
  local Rule = type(RuleList) == "table" and RuleList[1] or nil
  local Field = type(Rule) == "table" and Rule.Field or nil
  local FieldType = type(Config) == "table" and "table" == type(Config.FieldTypes) and Config.FieldTypes[Field] or nil
  if type(Field) ~= "string" or "boolean" ~= FieldType and "number" ~= FieldType then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:IsHorseMountSkillAvailable unmapped effect type: %s", tostring(EffectTypeID))
    return false
  end
  local SnapshotData = self._SnapshotData
  local Value = nil ~= SnapshotData and SnapshotData[Field] or nil
  if nil == Value then
    local Defaults = Config.Defaults
    Value = type(Defaults) == "table" and Defaults[Field] or nil
  end
  if type(Value) ~= FieldType then
    _SP.Logger.LogWarn("s_CSM_V_VehicleAbilityModifier:IsHorseMountSkillAvailable invalid value for field: %s", tostring(Field))
    return false
  end
  if "boolean" == FieldType then
    return Value
  end
  return Value > 0
end

function s_CSM_V_VehicleAbilityModifier:OnTreeDataChanged(TreeType, Reason)
  local Config = self.SubModuleConfig.HorseMountSkillSnapshotConfig
  if "DataInvalidated" == Reason then
    local SnapshotData = self:_BuildDefaultSnapshotData()
    if nil ~= SnapshotData then
      self:_SubmitSnapshot(SnapshotData)
    end
    return
  end
  if "FullData" == Reason or TreeType == Config.TreeType then
    self:_RebuildSnapshotFromTree()
  end
end

return s_CSM_V_VehicleAbilityModifier
