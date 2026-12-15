local s_CSM_SFC_SystemFunctionJump = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SFC_SystemFunctionJump:OnConstruct()
  self._jump_start_delegate_map = {}
  self._jump_before_step_delegate_map = {}
  self._jump_after_step_delegate_map = {}
  self._jump_finish_delegate_map = {}
  self._jump_input_action_map = {}
  self._jump_failed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_SFC_SystemFunctionJump:OnInitialize()
  self.SwitchController = self:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  self:_BuildJumpInputActionMap()
  self:_BindInputActionJump()
end

function s_CSM_SFC_SystemFunctionJump:OnUnInitialize()
  self:_UnBindInputActionJump()
  _SP.SPUtil.ResetTable(self._jump_input_action_map)
end

function s_CSM_SFC_SystemFunctionJump:_IsInputActionJumpEffectiveInCurrentMainModule(input_jump_cfg)
  if type(input_jump_cfg.MainModuleType) ~= "table" then
    return false
  end
  local ModuleType = _SP.CommonDefine.ModuleType
  local main_module_type = _SP.ModuleManager.CurrentModuleType
  for _, effective_module_type in pairs(input_jump_cfg.MainModuleType) do
    if main_module_type == ModuleType[effective_module_type] then
      return true
    end
  end
  return false
end

function s_CSM_SFC_SystemFunctionJump:_BuildJumpInputActionMap()
  _SP.SPUtil.ResetTable(self._jump_input_action_map)
  local C_InputActionJump = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputActionJump)
  if nil == C_InputActionJump then
    _SP.Logger.LogCfgError("C_InputActionJump", nil, nil, "[SystemFunctionController] C_InputActionJump not found !")
    return
  end
  local SystemFunctionInfoCenter = self:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  if nil == SystemFunctionInfoCenter then
    _SP.Logger.LogError("[SystemFunctionController] _BuildJumpInputActionMap: SystemFunctionInfoCenter is nil")
    return
  end
  local row_id_list = SystemFunctionInfoCenter:BorrowTempTable()
  for row_id in pairs(C_InputActionJump) do
    if type(row_id) == "number" then
      row_id_list[#row_id_list + 1] = row_id
    end
  end
  table.sort(row_id_list)
  for _, row_id in ipairs(row_id_list) do
    local input_jump_cfg = C_InputActionJump[row_id]
    if type(input_jump_cfg) == "table" and nil ~= input_jump_cfg.JumpID and nil ~= input_jump_cfg.InputAction and self:_IsInputActionJumpEffectiveInCurrentMainModule(input_jump_cfg) then
      local retained_input_action = self._jump_input_action_map[input_jump_cfg.JumpID]
      if nil == retained_input_action then
        self._jump_input_action_map[input_jump_cfg.JumpID] = input_jump_cfg.InputAction
      elseif retained_input_action ~= input_jump_cfg.InputAction then
        _SP.Logger.LogCfgError("C_InputActionJump", row_id, "InputAction", "[SystemFunctionController] Conflicting InputAction for JumpID %s: retain %s, ignore %s", tostring(input_jump_cfg.JumpID), tostring(retained_input_action), tostring(input_jump_cfg.InputAction))
      end
    end
  end
  SystemFunctionInfoCenter:ReturnTempTable(row_id_list)
end

function s_CSM_SFC_SystemFunctionJump:_BindInputActionJump()
  local C_InputActionJump = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputActionJump)
  if nil == C_InputActionJump then
    return
  end
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if nil == InputSystem then
    return
  end
  for _, input_jump_cfg in pairs(C_InputActionJump) do
    if type(input_jump_cfg) == "table" and nil ~= input_jump_cfg.JumpID and self:IsSystemJumpValid(input_jump_cfg.JumpID) and self:_IsInputActionJumpEffectiveInCurrentMainModule(input_jump_cfg) then
      InputSystem:BindInputStateAndInputActionForOtherSystem(input_jump_cfg.InputAction, true, self, function(self)
        self:OnInputStateAndInputActionForOtherSystem(input_jump_cfg, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
      end)
    end
  end
end

function s_CSM_SFC_SystemFunctionJump:OnInputStateAndInputActionForOtherSystem(input_jump_cfg, switch_reason)
  if not _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.InputActionJump) then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] System jump %s input action %s skipped", tostring(input_jump_cfg.JumpID), tostring(input_jump_cfg.InputAction))
    return
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] System jump %s input action %s triggered", tostring(input_jump_cfg.JumpID), tostring(input_jump_cfg.InputAction))
  self:ExecuteSystemJump(input_jump_cfg.JumpID, switch_reason, {
    SwitchSource = _SP.SystemFunctionController.Config.SwitchSource.InputKey
  })
end

function s_CSM_SFC_SystemFunctionJump:_UnBindInputActionJump()
  local C_InputActionJump = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputActionJump)
  if nil == C_InputActionJump then
    return
  end
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if nil == InputSystem then
    return
  end
  for _, input_jump_cfg in pairs(C_InputActionJump) do
    if type(input_jump_cfg) == "table" and self:_IsInputActionJumpEffectiveInCurrentMainModule(input_jump_cfg) then
      InputSystem:UnBindInputStateAndInputActionForOtherSystem(input_jump_cfg.InputAction, true, self)
    end
  end
end

function s_CSM_SFC_SystemFunctionJump:_OnSwitchStart(SystemFunctionGroup_From, SystemFunctionGroup_To, JumpID)
  local delegate = self._jump_start_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To)
end

function s_CSM_SFC_SystemFunctionJump:_OnSwitchBeforeStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName, JumpID)
  local delegate = self._jump_before_step_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function s_CSM_SFC_SystemFunctionJump:_OnSwitchAfterStep(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName, JumpID)
  local delegate = self._jump_after_step_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, StepName)
end

function s_CSM_SFC_SystemFunctionJump:_OnSwitchFinish(SystemFunctionGroup_From, SystemFunctionGroup_To, Result, JumpID)
  local delegate = self._jump_finish_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:Broadcast(SystemFunctionGroup_From, SystemFunctionGroup_To, Result)
end

function s_CSM_SFC_SystemFunctionJump:GetSystemJumpConfig(JumpID)
  local JumpConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable, JumpID)
  if nil == JumpConfig then
    _SP.Logger.LogCfgError("C_SystemJumpTable", JumpID, nil, "[SystemFunctionController] s_CSM_SFC_SystemFunctionJump:GetSystemJumpConfig: C_SystemJumpTable row not found by id = %s", tostring(JumpID))
    return nil, nil, nil
  end
  local TypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpType, JumpConfig.JumpTypeID)
  if nil == TypeConfig then
    _SP.Logger.LogCfgError("C_SystemJumpType", JumpConfig.JumpTypeID, nil, "[SystemFunctionController] s_CSM_SFC_SystemFunctionJump:GetSystemJumpConfig: C_SystemJumpType row not found by id = %s", tostring(JumpConfig.JumpTypeID))
    return nil, nil, nil
  end
  local SystemFunctionGroupConfig = _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[TypeConfig.SystemFunctionGroup]
  if nil == SystemFunctionGroupConfig then
    _SP.Logger.LogWarn("[SystemFunctionController] s_CSM_SFC_SystemFunctionJump:GetSystemJumpConfig: SystemFunctionGroupConfig not found by key = %s", tostring(TypeConfig.SystemFunctionGroup))
    return nil, nil, nil
  end
  return JumpConfig, TypeConfig, SystemFunctionGroupConfig
end

function s_CSM_SFC_SystemFunctionJump:_BuildSystemParams(JumpConfig, TypeConfig, SystemParams)
  SystemParams.IntArgs = JumpConfig.IntArgs
  SystemParams.StrArgs = JumpConfig.StrArgs
  self:_ExpandArgsByMapping(SystemParams, TypeConfig.IntArgsTypeMapping, JumpConfig.IntArgs, "IntArgs", JumpConfig.ID)
  self:_ExpandArgsByMapping(SystemParams, TypeConfig.StrArgsTypeMapping, JumpConfig.StrArgs, "StrArgs", JumpConfig.ID)
end

function s_CSM_SFC_SystemFunctionJump:_ExpandArgsByMapping(SystemParams, MappingArray, ArgsArray, ArgsFieldDesc, JumpID)
  if type(MappingArray) ~= "table" then
    return
  end
  local mapping_len = #MappingArray
  if 0 == mapping_len then
    return
  end
  local args_len = type(ArgsArray) == "table" and #ArgsArray or 0
  local n = math.min(mapping_len, args_len)
  for i = 1, n do
    local name = MappingArray[i]
    if type(name) == "string" and "" ~= name then
      if nil ~= SystemParams[name] then
        _SP.Logger.LogError("[SystemFunctionController] _BuildSystemParams: name conflict, JumpID=%s, %s mapping name '%s' already exists in SystemParams, skip overwrite", tostring(JumpID), tostring(ArgsFieldDesc), tostring(name))
      elseif nil ~= ArgsArray[i] then
        SystemParams[name] = ArgsArray[i]
      end
    end
  end
end

function s_CSM_SFC_SystemFunctionJump:GetSystemJumpDesc(JumpID)
  local JumpConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SystemJumpTable, JumpID)
  if nil == JumpConfig then
    _SP.Logger.LogCfgError("C_SystemJumpTable", JumpID, nil, "[SystemFunctionController] s_CSM_SFC_SystemFunctionJump:GetSystemJumpDesc: C_SystemJumpTable row not found by id = %s", tostring(JumpID))
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(JumpConfig.Desc)
end

function s_CSM_SFC_SystemFunctionJump:IsSystemJumpValid(JumpID)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return false
  end
  if nil == TypeConfig then
    return false
  end
  if nil == SystemFunctionGroupConfig then
    return false
  end
  return self.ParentSubModule:IsGroupValid(SystemFunctionGroupConfig.Name)
end

function s_CSM_SFC_SystemFunctionJump:IsSystemJumpUnlock(JumpID)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return false
  end
  if nil == TypeConfig then
    return false
  end
  if nil == SystemFunctionGroupConfig then
    return false
  end
  if not self.ParentSubModule:IsGroupValid(SystemFunctionGroupConfig.Name) then
    return false
  end
  for _, SystemFunctionType in pairs(SystemFunctionGroupConfig.EnterSystemTypeList) do
    if not self.ParentSubModule:IsSystemFunctionUnlock(SystemFunctionType) then
      return false
    end
  end
  return true
end

function s_CSM_SFC_SystemFunctionJump:IsSystemJumpEnable(JumpID)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return false
  end
  if nil == TypeConfig then
    return false
  end
  if nil == SystemFunctionGroupConfig then
    return false
  end
  if not self.ParentSubModule:IsGroupValid(SystemFunctionGroupConfig.Name) then
    return false
  end
  for _, SystemFunctionType in pairs(SystemFunctionGroupConfig.EnterSystemTypeList) do
    if not self.ParentSubModule:CheckTargetSystemFunctionEnable(SystemFunctionType) then
      return false
    end
  end
  return true
end

function s_CSM_SFC_SystemFunctionJump:IsSystemJumpParamValid(JumpID)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return false
  end
  if nil == TypeConfig then
    return false
  end
  if nil == SystemFunctionGroupConfig then
    return false
  end
  local result = true
  local message
  local SystemFunctionInfoCenter = self:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  local SystemFunctionSwitchController = self:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  local Params = SystemFunctionInfoCenter:BorrowTempTable()
  local ActiveReason = TypeConfig.JumpReason or "SystemJump"
  local ActiveParams = SystemFunctionInfoCenter:BorrowTempTable()
  local KeyValueMap = SystemFunctionInfoCenter:BorrowTempTable()
  Params.ActiveParams = ActiveParams
  ActiveParams[ActiveReason] = KeyValueMap
  self:_BuildSystemParams(JumpConfig, TypeConfig, KeyValueMap)
  for _, SystemFunctionType in pairs(SystemFunctionGroupConfig.EnterSystemTypeList) do
    local ParamValid, ParamMessage = SystemFunctionSwitchController:IsSystemParamValid(SystemFunctionType, Params, _SP.SystemFunctionController.Config.SwitchSource.None)
    if not ParamValid then
      result = false
      message = ParamMessage
      break
    end
  end
  SystemFunctionInfoCenter:ReturnTempTable(KeyValueMap)
  SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
  SystemFunctionInfoCenter:ReturnTempTable(Params)
  return result, message
end

function s_CSM_SFC_SystemFunctionJump:CanExecuteSystemJump(JumpID)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return false, nil
  end
  if nil == TypeConfig then
    return false, nil
  end
  if nil == SystemFunctionGroupConfig then
    return false, nil
  end
  if not self.ParentSubModule:IsGroupValid(SystemFunctionGroupConfig.Name) then
    _SP.Logger.LogFormat("[SystemFunctionController] Can't execute jump %s because system group %s can't switch in current module type %s !", tostring(JumpID), tostring(SystemFunctionGroupConfig.Name), tostring(_SP.ModuleManager.CurrentModuleType))
    return false, nil
  end
  local result = true
  local message
  local SystemFunctionInfoCenter = self:GetSubModuleOtherSystem("SystemFunctionInfoCenter")
  local SystemFunctionSwitchController = self:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  local Params = SystemFunctionInfoCenter:BorrowTempTable()
  local ActiveReason = TypeConfig.JumpReason or "SystemJump"
  local ActiveParams = SystemFunctionInfoCenter:BorrowTempTable()
  local KeyValueMap = SystemFunctionInfoCenter:BorrowTempTable()
  local CannotExecuteSystemType
  Params.ActiveParams = ActiveParams
  ActiveParams[ActiveReason] = KeyValueMap
  self:_BuildSystemParams(JumpConfig, TypeConfig, KeyValueMap)
  for _, SystemFunctionType in pairs(SystemFunctionGroupConfig.EnterSystemTypeList) do
    if not SystemFunctionInfoCenter:IsSystemFunctionUnlock(SystemFunctionType) then
      result = false
      message = string.format("SystemFunction is locked, SystemFunctionType: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemFunctionType) or tostring(SystemFunctionType))
      CannotExecuteSystemType = SystemFunctionType
      break
    end
    if not SystemFunctionInfoCenter:CheckSystemFunctionEnable(SystemFunctionType) then
      result = false
      message = string.format("SystemFunction is disable, SystemFunctionType: %s", _SP.SystemFunctionController:GetSystemFunctionName(SystemFunctionType) or tostring(SystemFunctionType))
      CannotExecuteSystemType = SystemFunctionType
      break
    end
    local ParamValid, ParamMessage, CannotSwitchSystemType = SystemFunctionSwitchController:IsSystemParamValid(SystemFunctionType, Params, _SP.SystemFunctionController.Config.SwitchSource.None)
    if not ParamValid then
      result = false
      message = ParamMessage
      CannotExecuteSystemType = CannotSwitchSystemType or SystemFunctionType
      break
    end
  end
  SystemFunctionInfoCenter:ReturnTempTable(KeyValueMap)
  SystemFunctionInfoCenter:ReturnTempTable(ActiveParams)
  SystemFunctionInfoCenter:ReturnTempTable(Params)
  return result, message, CannotExecuteSystemType
end

function s_CSM_SFC_SystemFunctionJump:ExecuteSystemJump(JumpID, SwitchReason, OverrideConfig)
  local JumpConfig, TypeConfig, SystemFunctionGroupConfig = self:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return nil
  end
  if nil == TypeConfig then
    return nil
  end
  if nil == SystemFunctionGroupConfig then
    return nil
  end
  local can_execute, message, CannotExecuteSystemType = self:CanExecuteSystemJump(JumpID)
  if not can_execute then
    if type(message) == "string" then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] Can't execute jump %s ! Message: %s", tostring(JumpID), message)
    end
    if self.SwitchController and CannotExecuteSystemType then
      self.SwitchController.SwitchCheckFailedDelegate:Broadcast(CannotExecuteSystemType)
    end
    self._jump_failed_delegate:Broadcast(JumpConfig, TypeConfig, SystemFunctionGroupConfig, CannotExecuteSystemType)
    return nil
  end
  _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] Execute system jump %s", tostring(JumpID))
  if type(SwitchReason) ~= "number" then
    SwitchReason = _SP.SystemFunctionController.Config.SwitchReason.UserOperation
  end
  if nil == SwitchReason then
    return nil
  end
  local SystemReason = TypeConfig.JumpReason or "SystemJump"
  local SystemParams = {}
  self:_BuildSystemParams(JumpConfig, TypeConfig, SystemParams)
  local Context_To = self.ParentSubModule:BuildSwitchContext(TypeConfig.SystemFunctionGroup, SwitchReason, SystemReason, SystemParams, OverrideConfig)
  if nil ~= Context_To then
    local jump_input_action = self._jump_input_action_map[JumpID]
    if nil ~= jump_input_action then
      Context_To:SetJumpInputAction(jump_input_action)
    end
    local handle = self.ParentSubModule:SwitchContext(Context_To)
    if nil ~= handle then
      handle:RegisterSwitchStart(self, self._OnSwitchStart, JumpID)
      handle:RegisterSwitchBeforeStep(self, self._OnSwitchBeforeStep, JumpID)
      handle:RegisterSwitchAfterStep(self, self._OnSwitchAfterStep, JumpID)
      handle:RegisterSwitchFinish(self, self._OnSwitchFinish, JumpID)
    end
    return handle
  else
    return nil
  end
end

function s_CSM_SFC_SystemFunctionJump:RegisterJumpStartDelegate(JumpID, LuaObject, Callback, ...)
  if type(JumpID) ~= "number" then
    return -1
  end
  local delegate = self._jump_start_delegate_map[JumpID]
  if nil == delegate then
    delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self._jump_start_delegate_map[JumpID] = delegate
  end
  return delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionJump:UnRegisterJumpStartDelegate(JumpID, BindID)
  if type(JumpID) ~= "number" then
    return
  end
  local delegate = self._jump_start_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionJump:RegisterJumpBeforeStepDelegate(JumpID, LuaObject, Callback, ...)
  if type(JumpID) ~= "number" then
    return -1
  end
  local delegate = self._jump_before_step_delegate_map[JumpID]
  if nil == delegate then
    delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self._jump_before_step_delegate_map[JumpID] = delegate
  end
  return delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionJump:UnRegisterJumpBeforeStepDelegate(JumpID, BindID)
  if type(JumpID) ~= "number" then
    return
  end
  local delegate = self._jump_before_step_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionJump:RegisterJumpAfterStepDelegate(JumpID, LuaObject, Callback, ...)
  if type(JumpID) ~= "number" then
    return -1
  end
  local delegate = self._jump_after_step_delegate_map[JumpID]
  if nil == delegate then
    delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self._jump_after_step_delegate_map[JumpID] = delegate
  end
  return delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionJump:UnRegisterJumpAfterStepDelegate(JumpID, BindID)
  if type(JumpID) ~= "number" then
    return
  end
  local delegate = self._jump_after_step_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionJump:RegisterJumpFinishDelegate(JumpID, LuaObject, Callback, ...)
  if type(JumpID) ~= "number" then
    return -1
  end
  local delegate = self._jump_finish_delegate_map[JumpID]
  if nil == delegate then
    delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
    self._jump_finish_delegate_map[JumpID] = delegate
  end
  return delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionJump:UnRegisterJumpFinishDelegate(JumpID, BindID)
  if type(JumpID) ~= "number" then
    return
  end
  local delegate = self._jump_finish_delegate_map[JumpID]
  if nil == delegate then
    return
  end
  delegate:UnRegister(BindID)
end

function s_CSM_SFC_SystemFunctionJump:RegisterJumpFailedDelegate(LuaObject, Callback, ...)
  return self._jump_failed_delegate:Register(LuaObject, Callback, ...)
end

function s_CSM_SFC_SystemFunctionJump:UnRegisterJumpFailedDelegate(BindID)
  self._jump_failed_delegate:UnRegister(BindID)
end

return s_CSM_SFC_SystemFunctionJump
