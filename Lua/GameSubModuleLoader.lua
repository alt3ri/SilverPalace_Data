local LoadPhase = {
  None = 1,
  Construct = 2,
  ConstructFinished = 3,
  InitNetworkData = 4,
  InitNetworkDataFinished = 5,
  Initialize = 6,
  InitializeFinished = 7,
  Active = 8,
  ActiveFinished = 9
}
local _EventName_Start = "_OnLoaderStart"
local _EventName_PhaseChanged = "_OnLoaderPhaseChanged"
local _EventName_Finished = "_OnLoaderFinished"
local GameSubModuleLoader = {LoadPhase = LoadPhase}
GameSubModuleLoader.__metatable = false
GameSubModuleLoader.__index = GameSubModuleLoader

function GameSubModuleLoader:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleLoader] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleLoader:__tostring()
  return self:ToString()
end

function GameSubModuleLoader.New(owner_main_module)
  local instance = setmetatable({
    _main_module = owner_main_module,
    _phase = LoadPhase.None,
    _waiting_list = _SP.DeclarationUtil.WaitingList("GameSubModuleLoader"),
    _sub_module_names = {}
  }, GameSubModuleLoader)
  rawset(instance, "_const_sub_module_names", _SP.SPUtil.MakeConst(instance._sub_module_names))
  return instance
end

function GameSubModuleLoader:_StartWaiting(callback)
  self._waiting_list:BindCallBack(self, callback)
  self._waiting_list:StartCheck()
end

function GameSubModuleLoader:_StopWaiting()
  self._waiting_list:StopCheck()
  self._waiting_list:UnBindCallBack()
end

function GameSubModuleLoader:_Phase_Log(phase_name)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleLoader_%s: MainModuleType: %s, MainModulePath: %s, SubModuleNames: %s", phase_name, tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), self:GetSubModuleNamesString())
end

function GameSubModuleLoader:_ChangePhase(new_phase)
  self:_StopWaiting()
  local old_phase = self._phase
  self._phase = new_phase
  if self._phase ~= LoadPhase.None then
    self:_Phase_Log(self:GetPhaseString())
    self._main_module[_EventName_PhaseChanged](self._main_module, self, old_phase, new_phase)
  end
end

function GameSubModuleLoader:_Phase_Construct()
  if not self:IsDuringPhase(LoadPhase.None) then
    return
  end
  self._main_module[_EventName_Start](self._main_module, self)
  self:_ChangePhase(LoadPhase.Construct)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:ConstructSubModule(sub_module_name, self._waiting_list, self._system_group_switcher_handle)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_Construct_Finished)
  else
    self:_Phase_Construct_Finished()
  end
end

function GameSubModuleLoader:_Phase_Construct_Finished()
  if not self:IsDuringPhase(LoadPhase.Construct) then
    return
  end
  self:_ChangePhase(LoadPhase.ConstructFinished)
  self:_Phase_InitNetworkData()
end

function GameSubModuleLoader:_Phase_InitNetworkData()
  if not self:IsDuringPhase(LoadPhase.ConstructFinished) then
    return
  end
  self:_ChangePhase(LoadPhase.InitNetworkData)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:InitializeSubModuleNetworkData(sub_module_name, self._waiting_list)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_InitNetworkData_Finished)
  else
    self:_Phase_InitNetworkData_Finished()
  end
end

function GameSubModuleLoader:_Phase_InitNetworkData_Finished()
  if not self:IsDuringPhase(LoadPhase.InitNetworkData) then
    return
  end
  self:_ChangePhase(LoadPhase.InitNetworkDataFinished)
  self:_Phase_Initialize()
end

function GameSubModuleLoader:_Phase_Initialize()
  if not self:IsDuringPhase(LoadPhase.InitNetworkDataFinished) then
    return
  end
  self:_ChangePhase(LoadPhase.Initialize)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:InitializeSubModule(sub_module_name, self._waiting_list)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_Initialize_Finished)
  else
    self:_Phase_Initialize_Finished()
  end
end

function GameSubModuleLoader:_Phase_Initialize_Finished()
  if not self:IsDuringPhase(LoadPhase.Initialize) then
    return
  end
  self:_ChangePhase(LoadPhase.InitializeFinished)
  self:_Phase_Active()
end

function GameSubModuleLoader:_Phase_Active()
  if not self:IsDuringPhase(LoadPhase.InitializeFinished) then
    return
  end
  self:_ChangePhase(LoadPhase.Active)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:ActiveSubModule(sub_module_name, self._waiting_list)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_Active_Finished)
  else
    self:_Phase_Active_Finished()
  end
end

function GameSubModuleLoader:_Phase_Active_Finished()
  if not self:IsDuringPhase(LoadPhase.Active) then
    return
  end
  self:_ChangePhase(LoadPhase.ActiveFinished)
  self:_Reset()
end

function GameSubModuleLoader:_Reset()
  self._main_module[_EventName_Finished](self._main_module, self)
  self:_ChangePhase(LoadPhase.None)
  _SP.SPUtil.ResetTable(self._sub_module_names)
  rawset(self, "_system_group_switcher_handle", nil)
end

function GameSubModuleLoader:Load(sub_module_name, try)
  if self:IsLoading() then
    _SP.Logger.LogWarn("GameSubModuleLoader:Load: Currently loading %s, can't start another flow by %s", self:GetSubModuleNamesString(), tostring(sub_module_name))
    return false
  end
  if self._main_module:FindSubModuleConfig(sub_module_name) == nil then
    _SP.Logger.LogError("GameSubModuleLoader:Load: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), tostring(sub_module_name))
    return false
  end
  if self._main_module:IsSubModuleUnLoading(sub_module_name) then
    if not try then
      _SP.Logger.LogWarn("GameSubModuleLoader:Load: SubModule %s is unloading", sub_module_name)
    end
    return false
  end
  if self._main_module:IsSubModuleLoading(sub_module_name) then
    if not try then
      _SP.Logger.LogWarn("GameSubModuleLoader:Load: SubModule %s is loading", sub_module_name)
    end
    return false
  end
  if nil ~= self._main_module:GetSubModule(sub_module_name) then
    if not try then
      _SP.Logger.LogWarn("GameSubModuleLoader:Load: SubModule %s is loaded", sub_module_name)
    end
    return false
  end
  _SP.Logger.LogWithGFrameNumber("GameSubModuleLoader:Load: %s", tostring(sub_module_name))
  _SP.SPUtil.ResetTable(self._sub_module_names)
  self._sub_module_names[1] = sub_module_name
  self:_Phase_Construct()
  return true
end

function GameSubModuleLoader:LoadList(sub_module_names, try)
  if type(sub_module_names) ~= "table" or #sub_module_names < 1 then
    _SP.Logger.LogWarn("GameSubModuleLoader:LoadList: Invalid sub module names")
    return false
  end
  if self:IsLoading() then
    _SP.Logger.LogWarn("GameSubModuleLoader:LoadList: Currently loading %s, can't start another flow by { %s }", self:GetSubModuleNamesString(), table.concat(sub_module_names, ", "))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("GameSubModuleLoader:LoadList: { %s }", table.concat(sub_module_names, ", "))
  _SP.SPUtil.ResetTable(self._sub_module_names)
  for _, sub_module_name in ipairs(sub_module_names) do
    if self._main_module:FindSubModuleConfig(sub_module_name) ~= nil then
      local need_load = true
      if self._main_module:IsSubModuleUnLoading(sub_module_name) then
        if not try then
          _SP.Logger.LogWarn("GameSubModuleLoader:LoadList: SubModule %s is unloading", sub_module_name)
        end
        need_load = false
      elseif self._main_module:IsSubModuleLoading(sub_module_name) then
        if not try then
          _SP.Logger.LogWarn("GameSubModuleLoader:LoadList: SubModule %s is loading", sub_module_name)
        end
        need_load = false
      elseif nil ~= self._main_module:GetSubModule(sub_module_name) then
        if not try then
          _SP.Logger.LogWarn("GameSubModuleLoader:LoadList: SubModule %s is loaded", sub_module_name)
        end
        need_load = false
      end
      if need_load then
        self._sub_module_names[#self._sub_module_names + 1] = sub_module_name
      end
    else
      _SP.Logger.LogError("GameSubModuleLoader:LoadList: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), tostring(sub_module_name))
    end
  end
  if #self._sub_module_names < 1 then
    return false
  end
  self:_Phase_Construct()
  return true
end

function GameSubModuleLoader:Tick(delta_time)
  self._waiting_list:CheckAndExecuteWaitingList()
end

function GameSubModuleLoader:GetPhase()
  return self._phase
end

function GameSubModuleLoader:GetPhaseString()
  return _SP.FindValueKeyInTbl(LoadPhase, self._phase) or string.format("UnknownPhase(%s)", tostring(self._phase))
end

function GameSubModuleLoader:IsLoading()
  return self._phase ~= LoadPhase.None
end

function GameSubModuleLoader:IsDuringPhase(phase)
  return self._phase == phase
end

function GameSubModuleLoader:GetSubModuleNames(out_sub_module_names)
  if type(out_sub_module_names) == "table" then
    _SP.CopyTable(self._sub_module_names, out_sub_module_names)
    return out_sub_module_names
  end
  return self._const_sub_module_names
end

function GameSubModuleLoader:GetSubModuleNamesString()
  return string.format("{ %s }", table.concat(self._sub_module_names, ", "))
end

function GameSubModuleLoader:SetSystemGroupSwitcherHandle(switcher_handle)
  rawset(self, "_system_group_switcher_handle", switcher_handle)
end

function GameSubModuleLoader:ToString()
  return string.format("Phase: %s, MainModuleType: %s, MainModulePath: %s, SubModuleNames: %s", self:GetPhaseString(), tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), self:GetSubModuleNamesString())
end

return GameSubModuleLoader
