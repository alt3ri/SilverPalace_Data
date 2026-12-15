local SystemFunctionControllerConfig = {}
SystemFunctionControllerConfig.SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
SystemFunctionControllerConfig.SystemConfigClass = require("Global/GlobalSystem/SystemFunctionController/SystemFunctionConfig")
SystemFunctionControllerConfig.SystemFunctionConfig = nil
SystemFunctionControllerConfig.CharacterSwitchInRules = nil
SystemFunctionControllerConfig.SystemCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionCategory
SystemFunctionControllerConfig.GroupConfigClass = require("Global/GlobalSystem/SystemFunctionController/SystemFunctionGroupConfig")
SystemFunctionControllerConfig.SystemFunctionGroupConfig = nil
SystemFunctionControllerConfig.GroupCategory = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory
SystemFunctionControllerConfig.SwitcherType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitcherType
SystemFunctionControllerConfig.SwitchReason = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason
SystemFunctionControllerConfig.SwitchState = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchState
SystemFunctionControllerConfig.SwitchResult = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchResult
SystemFunctionControllerConfig.ActiveLimitType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupActiveLimitType
SystemFunctionControllerConfig.UpdateReason = _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupUpdateReason
SystemFunctionControllerConfig.GameplayExclusivity = {
  None = 1,
  Weak = 2,
  Strong = 3
}
SystemFunctionControllerConfig.UserOperationLimitWorldStateMap = {}
SystemFunctionControllerConfig.DequeueLimitWorldStateMap = {
  [UE.EWorldState.EWS_Fight] = true
}
SystemFunctionControllerConfig.SwitchSource = {
  None = 0,
  SwitchContext = 1,
  SystemJump = 2,
  InputKey = 3
}

function SystemFunctionControllerConfig:BuildCharacterSwitchInRules()
  local restrictionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterSwitchInTable)
  if not restrictionTable then
    self.CharacterSwitchInRules = nil
    return
  end
  local map = {}
  for _, row in pairs(restrictionTable) do
    if row.CharacterIDList then
      for _, characterID in pairs(row.CharacterIDList) do
        local rules = map[characterID]
        if not rules then
          rules = {}
          map[characterID] = rules
        end
        rules[#rules + 1] = row
      end
    end
  end
  self.CharacterSwitchInRules = _SP.SPUtil.MakeDeepConst(map)
end

function SystemFunctionControllerConfig:BuildSystemConfigMap()
  self:BuildCharacterSwitchInRules()
  local C_SystemIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemIDTable)
  if nil == C_SystemIDTable then
    _SP.Logger.LogCfgError("C_SystemIDTable", nil, nil, "C_SystemIDTable not found !")
    return
  end
  local map = {}
  for _, row in pairs(C_SystemIDTable) do
    map[row.SystemFunctionType] = self.SystemConfigClass.New(row)
  end
  self.SystemFunctionConfig = _SP.SPUtil.MakeDeepConst(map)
  self.SystemID2Name = {}
  for Name, ID in pairs(self.SystemFunctionType) do
    self.SystemID2Name[ID] = Name
  end
  self.DisableSourceID2Name = {}
  for Name, ID in pairs(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource) do
    self.DisableSourceID2Name[ID] = Name
  end
end

function SystemFunctionControllerConfig:BuildGroupConfigMap()
  local C_SystemGroupTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemGroupTable)
  if nil == C_SystemGroupTable then
    _SP.Logger.LogCfgError("C_SystemGroupTable", nil, nil, "C_SystemGroupTable not found !")
    return
  end
  local C_SystemGroupSwitch = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemGroupSwitch)
  if nil == C_SystemGroupSwitch then
    _SP.Logger.LogCfgError("C_SystemGroupSwitch", nil, nil, "C_SystemGroupSwitch not found !")
    return
  end
  local C_SystemGroupSwitcher_UI_Normal = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemGroupSwitcher_UI_Normal)
  if nil == C_SystemGroupSwitcher_UI_Normal then
    _SP.Logger.LogCfgError("C_SystemGroupSwitcher_UI_Normal", nil, nil, "C_SystemGroupSwitcher_UI_Normal not found !")
    return
  end
  local HUDSystemGroupMap = self:InitHUDSystemGroupMap()
  local ModuleType = _SP.CommonDefine.ModuleType
  
  local function GetModuleTypeList(module_type_name_list)
    local module_type_list = {}
    for _, module_type_name in ipairs(module_type_name_list) do
      module_type_list[#module_type_list + 1] = ModuleType[module_type_name]
    end
    return #module_type_list > 0 and module_type_list or nil
  end
  
  local function GetSystemFunctionType(sys_name)
    if type(sys_name) ~= "string" then
      return nil
    end
    return self.SystemFunctionType[sys_name]
  end
  
  local function GetSystemFunctionTypeList(sys_name_list)
    if type(sys_name_list) ~= "table" then
      return nil
    end
    local sys_type_list = {}
    for _, sys_name in ipairs(sys_name_list) do
      sys_type_list[#sys_type_list + 1] = GetSystemFunctionType(sys_name)
    end
    return #sys_type_list > 0 and sys_type_list or nil
  end
  
  local function GetWorldState(world_state_name)
    if type(world_state_name) ~= "string" then
      return nil
    end
    return UE.EWorldState[world_state_name]
  end
  
  local world_state_list_cache = {}
  
  local function GetWorldStateList(world_state_name_list)
    if type(world_state_name_list) ~= "table" then
      return nil
    end
    local cache_key = table.concat(world_state_name_list, "#")
    local world_state_list = world_state_list_cache[cache_key]
    if nil ~= world_state_list then
      return world_state_list
    end
    world_state_list = {}
    for _, world_state_name in ipairs(world_state_name_list) do
      world_state_list[#world_state_list + 1] = GetWorldState(world_state_name)
    end
    return #world_state_list > 0 and world_state_list or nil
  end
  
  local map = {}
  for _, sys_group_cfg in pairs(C_SystemGroupTable) do
    local override_table = {
      Name = sys_group_cfg.SystemFunctionGroup,
      Category = sys_group_cfg.SystemFunctionGroupCategory,
      SystemTypeList = GetSystemFunctionTypeList(sys_group_cfg.SystemFunctionTypeList),
      EnterSystemTypeList = GetSystemFunctionTypeList(sys_group_cfg.SystemFunctionTypeActiveList),
      DependentGroups = _SP.CopyTable(sys_group_cfg.DependentGroups, {}),
      Irreversible = not not sys_group_cfg.Irreversible,
      TransitionStyleID = sys_group_cfg.TransitionStyleID,
      IsNeedBlur = sys_group_cfg.bNeedBlur,
      CloseOnDisconnect = sys_group_cfg.CloseOnDisconnect
    }
    local switch_cfg = C_SystemGroupSwitch[sys_group_cfg.SwitchID]
    if nil ~= switch_cfg then
      override_table.SwitcherType = switch_cfg.SystemFunctionGroupSwitcherType
      override_table.TargetWorldState = GetWorldState(switch_cfg.TargetWorldState)
      override_table.RequireWorldStates = GetWorldStateList(switch_cfg.RequireWorldStates)
      override_table.RejectWorldStates = GetWorldStateList(switch_cfg.RejectWorldStates)
      override_table.IsCritical = not not switch_cfg.IsCritical
      override_table.NotChangeWorldState = nil == override_table.TargetWorldState
      override_table.PauseGameReason = switch_cfg.PauseGameReason
      override_table.PauseType = switch_cfg.PauseType
    else
      _SP.Logger.LogWarn("C_SystemGroupSwitch row not found by id = %s !", tostring(sys_group_cfg.SwitchID))
    end
    if type(sys_group_cfg.SwitchParamID) == "number" and (override_table.SwitcherType == self.SwitcherType.UI_Normal or override_table.SwitcherType == self.SwitcherType.UI_HUD or override_table.SwitcherType == self.SwitcherType.SYS_Normal) then
      local switcher_cfg = C_SystemGroupSwitcher_UI_Normal[sys_group_cfg.SwitchParamID]
      if nil ~= switcher_cfg then
        override_table.PlayFade = switcher_cfg.PlayFade
        override_table.ActiveTimeoutSeconds = switcher_cfg.ActiveTimeoutSeconds
        override_table.DeActiveTimeoutSeconds = switcher_cfg.DeActiveTimeoutSeconds
      else
        _SP.Logger.LogWarn("C_SystemGroupSwitcher_UI_Normal row not found by id = %s !", tostring(sys_group_cfg.SwitchParamID))
      end
    end
    self:OverrideHUDGroupConfig(override_table, HUDSystemGroupMap, sys_group_cfg)
    map[sys_group_cfg.SystemFunctionGroup] = self.GroupConfigClass.New(sys_group_cfg.SystemFunctionGroupCategory, sys_group_cfg.SystemFunctionGroup, override_table)
  end
  self.SystemFunctionGroupConfig = _SP.SPUtil.MakeDeepConst(map)
end

function SystemFunctionControllerConfig:InitHUDSystemGroupMap()
  local C_HUDSystemGroup = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HUDSystemGroup)
  if nil == C_HUDSystemGroup then
    _SP.Logger.LogWarn("SystemFunctionControllerConfig:InitHUDSystemGroupMap, C_HUDSystemGroup not found")
    return
  end
  local HUDSystemGroupMap = {}
  for _, Config in pairs(C_HUDSystemGroup) do
    if Config.HUDSystemGroup then
      local Sheet = Config.Sheet
      if not Sheet then
        _SP.Logger.LogWarn("SystemFunctionControllerConfig:InitHUDSystemGroupMap, HUDSystemGroupMap sheet not found, HUDSystemGroup is %s", tostring(Config.HUDSystemGroup))
      else
        local HUDFunctionCfgTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType[Sheet])
        if not HUDFunctionCfgTable then
          _SP.Logger.LogWarn("SystemFunctionControllerConfig:InitHUDSystemGroupMap, HUDSystemGroupMap sheet not found,sheet is %s", Sheet)
        else
          local Info = {
            _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UIController
          }
          for _, Row in pairs(HUDFunctionCfgTable) do
            if Row.SystemFunctionType then
              Info[#Info + 1] = Row.SystemFunctionType
            end
          end
          HUDSystemGroupMap[Config.HUDSystemGroup] = Info
        end
      end
    end
  end
  return HUDSystemGroupMap
end

function SystemFunctionControllerConfig:OverrideHUDGroupConfig(override_table, HUDSystemGroupMap, SystemFunctionGroupConfig)
  if not override_table or override_table.Category ~= _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupCategory.Background then
    return
  end
  if not HUDSystemGroupMap then
    return
  end
  local SystemTypeList = HUDSystemGroupMap[override_table.Name]
  if not SystemTypeList then
    return
  end
  override_table.SystemTypeList = SystemTypeList
  local EnterSystemTypeList = {}
  local EnterSystemTypeMap = {}
  if SystemFunctionGroupConfig and SystemFunctionGroupConfig.SystemFunctionTypeActiveList then
    for _, SystemFunctionTypeName in ipairs(SystemFunctionGroupConfig.SystemFunctionTypeActiveList) do
      local SystemFunctionType = self.SystemFunctionType[SystemFunctionTypeName]
      if SystemFunctionType and nil == EnterSystemTypeMap[SystemFunctionType] then
        EnterSystemTypeMap[SystemFunctionType] = true
        EnterSystemTypeList[#EnterSystemTypeList + 1] = SystemFunctionType
      end
    end
  end
  if not EnterSystemTypeMap[_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UIController] then
    EnterSystemTypeList[#EnterSystemTypeList + 1] = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.UIController
  end
  override_table.EnterSystemTypeList = EnterSystemTypeList
end

SystemFunctionControllerConfig.SystemParamKey = {
  CaseCurrentID = "CaseCurrentID",
  UserMapFilterType = "UserMapFilterType"
}
SystemFunctionControllerConfig.DevTempSystemNotExistWhiteList = {}
return SystemFunctionControllerConfig
