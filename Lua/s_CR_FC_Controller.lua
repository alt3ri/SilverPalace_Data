local s_CR_FC_Controller = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CR_FC_Controller:OnConstruct()
  self._phase_data_map = {}
  self._current_phase_data = nil
  self._flow_start_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._phase_changed_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._flow_stop_delegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._widget_timer = _SP.DeclarationUtil.LuaTimerEvent()
  self._widget_timer:Bind(self, self._OnWidgetTimer)
  local CreateRolePhaseDataClass = require("Module/MainModule_CreateRole/SM_CR_FlowControl/ModuleSystem/CreateRolePhaseData")
  local CreateRolePhase = _SP.DataManager.DataEnumTypeConfig.CreateRolePhase
  local C_CreateRolePhaseTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CreateRolePhaseTable)
  if nil ~= C_CreateRolePhaseTable then
    local count = 0
    for _, row in pairs(C_CreateRolePhaseTable) do
      local phase_name = _SP.FindValueKeyInTbl(CreateRolePhase, row.Phase)
      if nil ~= phase_name and nil ~= row.PuzzleEvent then
        count = count + 1
        self._phase_data_map[row.Phase] = CreateRolePhaseDataClass.New(phase_name, row)
      else
        _SP.Logger.LogWarn("s_CR_FC_Controller:OnConstruct: C_CreateRolePhaseTable row %s is invalid", tostring(row.ID))
      end
    end
    if count > 0 then
      _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:OnConstruct: Build phase data finished: %s", tostring(count))
    else
      _SP.Logger.LogError("s_CR_FC_Controller:OnConstruct: No valid phase data found in C_CreateRolePhaseTable")
    end
  else
    _SP.Logger.LogCfgError("C_CreateRolePhaseTable", nil, nil, "s_CR_FC_Controller:OnConstruct: C_CreateRolePhaseTable not found")
  end
end

function s_CR_FC_Controller:OnInitialize(waiting_list)
  self._create_role_ui_module = self:GetOtherSubModule("CreateRoleUI")
  self._puzzle_module = self:GetOtherSubModule("PuzzleModule")
  self._puzzle_id = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "PuzzleID"))
  self._puzzle_id = math.ceil(self._puzzle_id)
  local create_role_module = self:GetOtherSubModule("CreateRole")
  if nil ~= create_role_module and create_role_module:NeedCreateRole() then
    self:_InitializePuzzle(waiting_list)
  end
end

function s_CR_FC_Controller:OnCoreTick(delta_time)
  self._widget_timer:TickEvent(delta_time)
end

function s_CR_FC_Controller:OnUnInitialize()
  self:_ResetData()
  self:_UnInitializePuzzle()
end

function s_CR_FC_Controller:_InitializePuzzle(waiting_list)
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_InitializePuzzle")
  if self._puzzle_module == nil then
    _SP.Logger.LogError("s_CR_FC_Controller:_InitializePuzzle: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_id then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_InitializePuzzle: Invalid const PuzzleID in C_CreateRoleConfig")
    return
  end
  self._puzzle_module:CreatePuzzleInstance(self._puzzle_id)
  self._puzzle_module:RegisterPuzzleCreateFinish(self._puzzle_id, self, self._OnPuzzleInitialized)
  self._waiting_puzzle_initialization_handle = waiting_list:RegisterWaitingList("s_CR_FC_Controller:_InitializePuzzle")
end

function s_CR_FC_Controller:_OnPuzzleInitialized()
  if self._waiting_puzzle_initialization_handle ~= nil then
    self._waiting_puzzle_initialization_handle:OnWaitingOver()
    self._waiting_puzzle_initialization_handle = nil
  end
  if nil == self._puzzle_module then
    _SP.Logger.LogError("s_CR_FC_Controller:_OnPuzzleInitialized: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_id then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_OnPuzzleInitialized: Invalid const PuzzleID in C_CreateRoleConfig")
    return
  end
  self._puzzle_module:UnRegisterPuzzleCreateFinish(self._puzzle_id)
  self._puzzle_instance = self._puzzle_module:GetPuzzleInstance(self._puzzle_id)
  if nil ~= self._puzzle_instance then
    _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_OnPuzzleInitialized: %s", tostring(self._puzzle_instance))
    self._puzzle_custom_event_bind_id = self._puzzle_module:RegisterPuzzleCustomEventBroadcast(self, self._OnPuzzleCustomEvent)
  else
    _SP.Logger.LogWarn("s_CR_FC_Controller:_OnPuzzleInitialized: Can't find puzzle instance by id = %s", tostring(self._puzzle_id))
  end
end

function s_CR_FC_Controller:_StartPuzzle()
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_StartPuzzle")
  if self._puzzle_module == nil then
    _SP.Logger.LogError("s_CR_FC_Controller:_StartPuzzle: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_id then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_StartPuzzle: Invalid const PuzzleID in C_CreateRoleConfig")
    return
  end
  if nil == self._puzzle_instance then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_StartPuzzle: Puzzle has not been initialized")
    return
  end
  self._puzzle_module:ActivatePuzzle(self._puzzle_id)
end

function s_CR_FC_Controller:_NotifyPuzzleMessage(message)
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_NotifyPuzzleMessage: %s", tostring(message))
  if self._puzzle_module == nil then
    _SP.Logger.LogError("s_CR_FC_Controller:_NotifyPuzzleMessage: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_instance then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_NotifyPuzzleMessage: Puzzle has not been initialized")
    return
  end
  self._puzzle_module:NotifyPuzzleMessage(message)
end

function s_CR_FC_Controller:_OnPuzzleCustomEvent(event_name, event_param, puzzle_instance, interacting_object_handle)
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_OnPuzzleCustomEvent: event_name: %s, event_param: %s, puzzle_instance: %s, interacting_object_handle: %s", tostring(event_name), tostring(event_param), tostring(puzzle_instance), tostring(interacting_object_handle))
  if self._current_phase_data == nil then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_OnPuzzleCustomEvent: Current phase data not found")
    return
  end
  if self._current_phase_data.PuzzleEvent ~= event_name then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_OnPuzzleCustomEvent: Event %s not match current phase %s", tostring(event_name), tostring(self._current_phase_data.PuzzleEvent))
    return
  end
  if self._current_phase_data:IsEndPhase() then
    self:StopFlow()
  elseif nil ~= self._current_phase_data.WidgetName then
    self:_OpenWidget(self._current_phase_data.WidgetName)
    self:_StopWidgetTimer()
  end
end

function s_CR_FC_Controller:_StopPuzzle()
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_StopPuzzle")
  if self._puzzle_id == nil then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_StartPuzzle: Invalid const PuzzleID in C_CreateRoleConfig")
    return
  end
  if nil == self._puzzle_module then
    _SP.Logger.LogError("s_CR_FC_Controller:_StopPuzzle: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_instance then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_StopPuzzle: Puzzle has not been initialized")
    return
  end
  self._puzzle_module:FinishPuzzle(self._puzzle_id, true)
end

function s_CR_FC_Controller:_UnInitializePuzzle()
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_UnInitializePuzzle")
  if self._waiting_puzzle_initialization_handle ~= nil then
    self._waiting_puzzle_initialization_handle:OnWaitingOver()
    self._waiting_puzzle_initialization_handle = nil
  end
  if nil == self._puzzle_instance then
    return
  end
  if nil == self._puzzle_module then
    _SP.Logger.LogError("s_CR_FC_Controller:_UnInitializePuzzle: Puzzle module not found !")
    return
  end
  if nil == self._puzzle_id then
    _SP.Logger.LogWarn("s_CR_FC_Controller:_UnInitializePuzzle: Invalid const PuzzleID in C_CreateRoleConfig")
    return
  end
  if nil ~= self._puzzle_custom_event_bind_id then
    self._puzzle_module:UnregisterPuzzleCustomEventBroadcast(self._puzzle_custom_event_bind_id)
    self._puzzle_custom_event_bind_id = nil
  end
  self._puzzle_instance = nil
  self._puzzle_module:DestroyPuzzleInstance(self._puzzle_id)
  _SP.SPUtil.ShowMouseCursor(false, "CreateRoleFlowControl")
end

function s_CR_FC_Controller:_StartWidgetTimer(seconds)
  self._widget_timer:Start(false, seconds)
end

function s_CR_FC_Controller:_StopWidgetTimer()
  self._widget_timer:Reset()
end

function s_CR_FC_Controller:_OnWidgetTimer()
  if self._current_phase_data == nil then
    return
  end
  if nil == self._current_phase_data.WidgetName then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_OnWidgetTimer: phase: %s, puzzle event: %s", tostring(self._current_phase_data.Name), tostring(self._current_phase_data.PuzzleEvent))
  self:_OpenWidget(self._current_phase_data.WidgetName)
end

function s_CR_FC_Controller:_OpenWidget(widget_name)
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_OpenWidget: %s", tostring(widget_name))
  if self._create_role_ui_module == nil then
    _SP.Logger.LogError("s_CR_FC_Controller:_OpenWidget: Create role ui module not found !")
    return
  end
  self._create_role_ui_module:OpenWidget(widget_name)
  _SP.SPUtil.ShowMouseCursor(true, "CreateRoleFlowControl")
end

function s_CR_FC_Controller:_CloseWidget(widget_name)
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:_CloseWidget: %s", tostring(widget_name))
  if self._create_role_ui_module == nil then
    _SP.Logger.LogError("s_CR_FC_Controller:_CloseWidget: Create role ui module not found !")
    return
  end
  self._create_role_ui_module:CloseWidget(widget_name)
  _SP.SPUtil.ShowMouseCursor(false, "CreateRoleFlowControl")
end

function s_CR_FC_Controller:IsFlowActive()
  return self._current_phase_data ~= nil
end

function s_CR_FC_Controller:GetPhaseName(phase, try)
  local phase_name = _SP.FindValueKeyInTbl(_SP.DataManager.DataEnumTypeConfig.CreateRolePhase, phase)
  if nil == phase_name and not try then
    _SP.Logger.LogWarn("s_CR_FC_Controller:GetPhaseName: Invalid phase = %s", tostring(phase))
  end
  return phase_name
end

function s_CR_FC_Controller:GetPhaseData(phase, try)
  local phase_data = self._phase_data_map[phase]
  if nil == phase_data and not try then
    _SP.Logger.LogWarn("s_CR_FC_Controller:GetPhaseData: Phase data not found by phase = %s", tostring(phase))
  end
  return phase_data
end

function s_CR_FC_Controller:GetInitialPhaseData()
  local initial_phase_key = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_CreateRoleConfig, "InitialPhase")
  local initial_phase = nil ~= initial_phase_key and _SP.DataManager.DataEnumTypeConfig.CreateRolePhase[initial_phase_key] or nil
  return nil ~= initial_phase and self._phase_data_map[initial_phase] or nil
end

function s_CR_FC_Controller:GetPhaseDataList(out_phase_data_list)
  if type(out_phase_data_list) ~= "table" then
    out_phase_data_list = {}
  end
  for _, phase_data in pairs(self._phase_data_map) do
    out_phase_data_list[#out_phase_data_list + 1] = phase_data
  end
  table.sort(out_phase_data_list, function(left, right)
    return left.Phase < right.Phase
  end)
  return out_phase_data_list
end

function s_CR_FC_Controller:GetCurrentPhaseData()
  return self._current_phase_data
end

function s_CR_FC_Controller:IsCurrentEndPhase()
  return self._current_phase_data ~= nil and self._current_phase_data:IsEndPhase()
end

function s_CR_FC_Controller:IsDuringPhase(phase)
  return self._current_phase_data ~= nil and self._current_phase_data.Phase == phase
end

function s_CR_FC_Controller:IsNextPhase(phase)
  return self._current_phase_data ~= nil and self._current_phase_data:IsNextPhase(phase)
end

function s_CR_FC_Controller:_ResetData()
  self._current_phase_data = nil
  self:_StopWidgetTimer()
end

function s_CR_FC_Controller:StartFlow()
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:StartFlow")
  if self:IsFlowActive() then
    _SP.Logger.LogWarn("s_CR_FC_Controller:StartFlow: Flow has already started")
    return false
  end
  self._current_phase_data = self:GetInitialPhaseData()
  if self._current_phase_data == nil then
    return false
  end
  self:_StartPuzzle()
  local MusicDefine = require("Global/GlobalSystem/MusicManager/MusicDefine")
  _SP.MusicManager:Acquire("CreateRole", {
    State = {
      MusicDefine.Event.AKE_Set_State_Process_Select
    }
  })
  if nil ~= self._current_phase_data.WidgetName and nil ~= self._current_phase_data.WidgetTiming then
    self:_StartWidgetTimer(self._current_phase_data.WidgetTiming)
  end
  if nil ~= self._current_phase_data.AudioID then
    self._phase_playing_id = _SP.AudioUtil.PlayAudioAt2DSync(self._current_phase_data.AudioID)
  end
  self._flow_start_delegate:Broadcast(self._current_phase_data)
  return true
end

function s_CR_FC_Controller:ChangePhase(phase, force)
  local phase_name = self:GetPhaseName(phase)
  if nil == phase_name then
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:ChangePhase: phase: %s, force: %s", phase_name, tostring(force))
  local current_phase_data = self._current_phase_data
  if nil == current_phase_data then
    _SP.Logger.LogWarn("s_CR_FC_Controller:ChangePhase: Can't change phase before flow has started")
    return false
  end
  if not force and not self:IsNextPhase(phase) then
    _SP.Logger.LogWarn("s_CR_FC_Controller:ChangePhase: Can't change phase %s during phase %s", phase_name, tostring(current_phase_data.Name))
    return false
  end
  local next_phase_data = self:GetPhaseData(phase)
  if nil == next_phase_data then
    return false
  end
  if nil ~= current_phase_data.WidgetName then
    self:_CloseWidget(current_phase_data.WidgetName)
  end
  if nil ~= self._phase_playing_id then
    _SP.AudioUtil.StopPlayAudio(self._phase_playing_id)
    self._phase_playing_id = nil
  end
  if nil ~= next_phase_data.WidgetName and nil ~= next_phase_data.WidgetTiming then
    self:_StartWidgetTimer(next_phase_data.WidgetTiming)
  end
  if nil ~= next_phase_data.AudioID then
    self._phase_playing_id = _SP.AudioUtil.PlayAudioAt2DSync(next_phase_data.AudioID)
  end
  self._current_phase_data = next_phase_data
  self:_NotifyPuzzleMessage(next_phase_data.PuzzleEvent)
  self._phase_changed_delegate:Broadcast(current_phase_data, next_phase_data)
  return true
end

function s_CR_FC_Controller:StopFlow()
  _SP.Logger.LogWithGFrameNumber("s_CR_FC_Controller:StopFlow")
  if not self:IsFlowActive() then
    _SP.Logger.LogWarn("s_CR_FC_Controller:StopFlow: Flow has not started yet")
    return false
  end
  local last_phase_data = self._current_phase_data
  if nil ~= last_phase_data and nil ~= last_phase_data.WidgetName then
    self:_CloseWidget(last_phase_data.WidgetName)
  end
  if nil ~= self._phase_playing_id then
    _SP.AudioUtil.StopPlayAudio(self._phase_playing_id)
    self._phase_playing_id = nil
  end
  self:_StopPuzzle()
  self:_ResetData()
  _SP.MusicManager:Release("CreateRole")
  self._flow_stop_delegate:Broadcast(last_phase_data)
  return true
end

function s_CR_FC_Controller:RegisterFlowStartDelegate(lua_object, callback, ...)
  return self._flow_start_delegate:Register(lua_object, callback, ...)
end

function s_CR_FC_Controller:UnRegisterFlowStartDelegate(bind_id)
  self._flow_start_delegate:UnRegister(bind_id)
end

function s_CR_FC_Controller:RegisterPhaseChangedDelegate(lua_object, callback, ...)
  return self._phase_changed_delegate:Register(lua_object, callback, ...)
end

function s_CR_FC_Controller:UnRegisterPhaseChangedDelegate(bind_id)
  self._phase_changed_delegate:UnRegister(bind_id)
end

function s_CR_FC_Controller:RegisterFlowStopDelegate(lua_object, callback, ...)
  return self._flow_stop_delegate:Register(lua_object, callback, ...)
end

function s_CR_FC_Controller:UnRegisterFlowStopDelegate(bind_id)
  self._flow_stop_delegate:UnRegister(bind_id)
end

return s_CR_FC_Controller
