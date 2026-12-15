local UnLoadPhase = {
  None = 1,
  Clear = 2,
  ClearFinished = 3,
  UnInitialize = 4,
  UnInitializeFinished = 5
}
local _EventName_Start = "_OnUnLoaderStart"
local _EventName_PhaseChanged = "_OnUnLoaderPhaseChanged"
local _EventName_Finished = "_OnUnLoaderFinished"
local GameSubModuleUnLoader = {UnLoadPhase = UnLoadPhase}
GameSubModuleUnLoader.__metatable = false
GameSubModuleUnLoader.__index = GameSubModuleUnLoader

function GameSubModuleUnLoader:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleUnLoader] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleUnLoader:__tostring()
  return self:ToString()
end

function GameSubModuleUnLoader.New(owner_main_module)
  local instance = setmetatable({
    _main_module = owner_main_module,
    _phase = UnLoadPhase.None,
    _waiting_list = _SP.DeclarationUtil.WaitingList("GameSubModuleUnLoader"),
    _sub_module_names = {}
  }, GameSubModuleUnLoader)
  rawset(instance, "_const_sub_module_names", _SP.SPUtil.MakeConst(instance._sub_module_names))
  return instance
end

function GameSubModuleUnLoader:_StartWaiting(callback)
  self._waiting_list:BindCallBack(self, callback)
  self._waiting_list:StartCheck()
end

function GameSubModuleUnLoader:_StopWaiting()
  self._waiting_list:StopCheck()
  self._waiting_list:UnBindCallBack()
end

function GameSubModuleUnLoader:_Phase_Log(phase_name)
  _SP.Logger.LogWithGFrameNumber("GameSubModuleUnLoader_%s: MainModuleType: %s, MainModulePath: %s, SubModuleNames: %s", phase_name, tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), self:GetSubModuleNamesString())
end

function GameSubModuleUnLoader:_ChangePhase(new_phase)
  self:_StopWaiting()
  local old_phase = self._phase
  self._phase = new_phase
  if self._phase ~= UnLoadPhase.None then
    self:_Phase_Log(self:GetPhaseString())
    self._main_module[_EventName_PhaseChanged](self._main_module, self, old_phase, new_phase)
  end
end

function GameSubModuleUnLoader:_Phase_Clear()
  if not self:IsDuringPhase(UnLoadPhase.None) then
    return
  end
  self._main_module[_EventName_Start](self._main_module, self)
  self:_ChangePhase(UnLoadPhase.Clear)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:ClearSubModule(sub_module_name, self._waiting_list)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_Clear_Finished)
  else
    self:_Phase_Clear_Finished()
  end
end

function GameSubModuleUnLoader:_Phase_Clear_Finished()
  if not self:IsDuringPhase(UnLoadPhase.Clear) then
    return
  end
  self:_ChangePhase(UnLoadPhase.ClearFinished)
  self:_Phase_UnInitialize()
end

function GameSubModuleUnLoader:_Phase_UnInitialize()
  if not self:IsDuringPhase(UnLoadPhase.ClearFinished) then
    return
  end
  self:_ChangePhase(UnLoadPhase.UnInitialize)
  for _, sub_module_name in ipairs(self._sub_module_names) do
    self._main_module:UnInitializeSubModule(sub_module_name, self._waiting_list)
  end
  if not self._waiting_list:CheckWaitingListIsEmpty() then
    self:_StartWaiting(self._Phase_UnInitialize_Finished)
  else
    self:_Phase_UnInitialize_Finished()
  end
end

function GameSubModuleUnLoader:_Phase_UnInitialize_Finished()
  if not self:IsDuringPhase(UnLoadPhase.UnInitialize) then
    return
  end
  self:_ChangePhase(UnLoadPhase.UnInitializeFinished)
  self:_Reset()
end

function GameSubModuleUnLoader:_Reset()
  self._main_module[_EventName_Finished](self._main_module, self)
  self:_ChangePhase(UnLoadPhase.None)
  _SP.SPUtil.ResetTable(self._sub_module_names)
end

function GameSubModuleUnLoader:UnLoad(sub_module_name)
  if self:IsUnLoading() then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoad: Currently unloading %s, can't start another flow by %s", self:GetSubModuleNamesString(), tostring(sub_module_name))
    return false
  end
  if self._main_module:IsSubModuleUnLoading(sub_module_name) then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoad: SubModule %s is unloading", sub_module_name)
    return false
  end
  if self._main_module:IsSubModuleLoading(sub_module_name) then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoad: SubModule %s is loading", sub_module_name)
    return false
  end
  if self._main_module:GetSubModule(sub_module_name) == nil then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoad: SubModule %s is not loaded", sub_module_name)
    return false
  end
  _SP.Logger.LogWithGFrameNumber("GameSubModuleUnLoader:UnLoad: %s", tostring(sub_module_name))
  _SP.SPUtil.ResetTable(self._sub_module_names)
  self._sub_module_names[1] = sub_module_name
  self:_Phase_Clear()
  return true
end

function GameSubModuleUnLoader:UnLoadList(sub_module_names)
  if type(sub_module_names) ~= "table" or #sub_module_names < 1 then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: Invalid sub module names")
    return false
  end
  if self:IsUnLoading() then
    _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: Currently unloading %s, can't start another flow by { %s }", self:GetSubModuleNamesString(), table.concat(sub_module_names, ", "))
    return false
  end
  _SP.Logger.LogWithGFrameNumber("GameSubModuleUnLoader:UnLoadList: { %s }", table.concat(sub_module_names, ", "))
  _SP.SPUtil.ResetTable(self._sub_module_names)
  for _, sub_module_name in ipairs(sub_module_names) do
    local sub_module_cfg = self._main_module:FindSubModuleConfig(sub_module_name)
    if nil ~= sub_module_cfg then
      local need_unload = true
      if self._main_module:IsSubModuleUnLoading(sub_module_name) then
        _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: SubModule %s is unloading", sub_module_name)
        need_unload = false
      elseif self._main_module:IsSubModuleLoading(sub_module_name) then
        _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: SubModule %s is loading", sub_module_name)
        need_unload = false
      elseif nil == self._main_module:GetSubModule(sub_module_name) then
        _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: SubModule %s is not loaded", sub_module_name)
        need_unload = false
      end
      if need_unload then
        self._sub_module_names[#self._sub_module_names + 1] = sub_module_name
      end
    else
      _SP.Logger.LogWarn("GameSubModuleUnLoader:UnLoadList: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), tostring(sub_module_name))
    end
  end
  if #self._sub_module_names < 1 then
    return false
  end
  self:_Phase_Clear()
  return true
end

function GameSubModuleUnLoader:Tick(delta_time)
  self._waiting_list:CheckAndExecuteWaitingList()
end

function GameSubModuleUnLoader:GetPhase()
  return self._phase
end

function GameSubModuleUnLoader:GetPhaseString()
  return _SP.FindValueKeyInTbl(UnLoadPhase, self._phase) or string.format("UnknownPhase(%s)", tostring(self._phase))
end

function GameSubModuleUnLoader:IsUnLoading()
  return self._phase ~= UnLoadPhase.None
end

function GameSubModuleUnLoader:IsDuringPhase(phase)
  return self._phase == phase
end

function GameSubModuleUnLoader:GetSubModuleNames(out_sub_module_names)
  if type(out_sub_module_names) == "table" then
    _SP.CopyTable(self._sub_module_names, out_sub_module_names)
    return out_sub_module_names
  end
  return self._const_sub_module_names
end

function GameSubModuleUnLoader:GetSubModuleNamesString()
  return string.format("{ %s }", table.concat(self._sub_module_names, ", "))
end

function GameSubModuleUnLoader:ToString()
  return string.format("Phase: %s, MainModuleType: %s, MainModulePath: %s, SubModuleNames: %s", self:GetPhaseString(), tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), self:GetSubModuleNamesString())
end

return GameSubModuleUnLoader
