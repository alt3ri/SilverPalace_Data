local gsd_Dispatcher_Handle = {}
local State = {
  None = 0,
  ActivePrepare = 1,
  ActiveStart = 2,
  Active = 3,
  DeActivePrepare = 4,
  DeActiveStart = 5
}

function gsd_Dispatcher_Handle:OnConstruct(MainDispatcher, SystemType)
  self.ParentModule = MainDispatcher
  self.ExecuteParams = {}
  self.SystemType = SystemType
  self.Exclusivity = _SP.SystemFunctionController.Config.GameplayExclusivity.None
  self.State = State.None
  self.CurrentJobs = {}
  self.CacheUpdateParams = {}
  self._on_active_prepare = _SP.DeclarationUtil.LuaDelegate()
  self._on_active_start = _SP.DeclarationUtil.LuaDelegate()
  self._on_update = _SP.DeclarationUtil.LuaDelegate()
  self._on_deactive_prepare = _SP.DeclarationUtil.LuaDelegate()
  self._on_deactive_start = _SP.DeclarationUtil.LuaDelegate()
end

function gsd_Dispatcher_Handle:CacheUpdateParamWhenNoActived(Param)
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] CacheUpdateParamWhenNoActived %s", _SP.SystemFunctionController:GetSystemFunctionName(self.SystemType))
  self.CacheUpdateParams[#self.CacheUpdateParams + 1] = Param
end

function gsd_Dispatcher_Handle:OnUnInitialize()
  self._on_active_prepare:UnBind()
  self._on_active_start:UnBind()
  self._on_update:UnBind()
  self._on_deactive_prepare:UnBind()
  self._on_deactive_start:UnBind()
  self.State = State.None
  self:ClearJobs()
end

function gsd_Dispatcher_Handle:GetExecuteParams()
  return self.ExecuteParams
end

function gsd_Dispatcher_Handle:AddSwitchJob(Job)
  if nil == Job then
    return
  end
  local ShowString = Job:GetShowString()
  if nil == ShowString or "" == ShowString then
    ShowString = "Anonymous"
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] AddSwitchJob: %s, %s, %s", _SP.SystemFunctionController:GetSystemFunctionName(self.SystemType), ShowString, Job:IsFinished() and "Already finished !" or "Start waiting ...")
  self.CurrentJobs[#self.CurrentJobs + 1] = Job
end

function gsd_Dispatcher_Handle:IsPrepared()
  local Prepared = true
  for _, value in pairs(self.CurrentJobs) do
    if not value:IsFinished() then
      Prepared = false
      break
    end
  end
  return Prepared
end

function gsd_Dispatcher_Handle:IsActivePrepared()
  return self.State == State.ActivePrepare and self:IsPrepared()
end

function gsd_Dispatcher_Handle:IsDeActivePrepared()
  return self.State == State.DeActivePrepare and self:IsPrepared()
end

function gsd_Dispatcher_Handle:ClearJobs()
  for _, value in pairs(self.CurrentJobs) do
    value:OnUnInitialize()
  end
  _SP.SPUtil.ResetTable(self.CurrentJobs)
end

function gsd_Dispatcher_Handle:RegistSystemActivePrepare(LuaObject, Callback)
  self._on_active_prepare:Bind(LuaObject, Callback)
end

function gsd_Dispatcher_Handle:RegistSystemActiveStart(LuaObject, Callback)
  self._on_active_start:Bind(LuaObject, Callback)
end

function gsd_Dispatcher_Handle:RegistSystemUpdate(LuaObject, Callback)
  self._on_update:Bind(LuaObject, Callback)
end

function gsd_Dispatcher_Handle:RegistSystemDeActivePrepare(LuaObject, Callback)
  self._on_deactive_prepare:Bind(LuaObject, Callback)
end

function gsd_Dispatcher_Handle:RegistSystemDeActiveStart(LuaObject, Callback)
  self._on_deactive_start:Bind(LuaObject, Callback)
end

function gsd_Dispatcher_Handle:CallSystemActivePrepare(OutActivePrepareParams)
  if self.State ~= State.None then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] CallSystemActivePrepare failed, State is not None, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.ActivePrepare
  self._on_active_prepare:ExecuteIfBind(self.ExecuteParams, OutActivePrepareParams)
end

function gsd_Dispatcher_Handle:CallSystemActiveStart()
  if self.State ~= State.ActivePrepare then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] CallSystemActiveStart failed, State is not ActivePrepare, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.ActiveStart
  self:ClearJobs()
  self._on_active_start:ExecuteIfBind(self.ExecuteParams)
end

function gsd_Dispatcher_Handle:CallSystemUpdateWithCache()
  if 0 == #self.CacheUpdateParams then
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] CallSystemUpdateWithCache %s", _SP.SystemFunctionController:GetSystemFunctionName(self.SystemType))
  self._on_update:ExecuteIfBind(self.CacheUpdateParams)
  self.CacheUpdateParams = {}
end

function gsd_Dispatcher_Handle:CallSystemUpdate(param)
  self._on_update:ExecuteIfBind({param})
end

function gsd_Dispatcher_Handle:CallSystemDeActivePrepare(OutDeActivePrepareParams)
  if self.State ~= State.Active then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] CallSystemDeActivePrepare failed, State is not Active, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.DeActivePrepare
  self._on_deactive_prepare:ExecuteIfBind(self.ExecuteParams, OutDeActivePrepareParams)
  return OutDeActivePrepareParams
end

function gsd_Dispatcher_Handle:CallSystemDeActiveStart()
  if self.State ~= State.DeActivePrepare then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] CallSystemDeActiveStart failed, State is not DeActivePrepare, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.DeActiveStart
  self:ClearJobs()
  self._on_deactive_start:ExecuteIfBind(self.ExecuteParams)
end

function gsd_Dispatcher_Handle:TryExit()
  if self.State ~= State.Active then
    if self.State < State.Active then
      _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] TryExit failed, State is not Active, CurrentState: %s", tostring(self.State)), debug.traceback())
    end
    return
  end
  _SP.Logger.LogWithGFrameNumber("[GameplaySystemDispatcher] TryExit %s", _SP.SystemFunctionController:GetSystemFunctionName(self.SystemType))
  self.ParentModule:OnSystemExit(self)
end

local default_active_finish_params = {BlinkBlackOut = false}

function gsd_Dispatcher_Handle:OnSystemActiveFinished(active_finish_params)
  if self.State ~= State.ActiveStart then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] OnSystemActiveFinished failed, State is not ActiveStart, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.Active
  if nil == active_finish_params then
    active_finish_params = default_active_finish_params
  end
  self.ParentModule:OnActiveFinished(self, active_finish_params)
end

local default_deactive_finish_params = {BlinkBlackOut = false}

function gsd_Dispatcher_Handle:OnSystemDeActiveFinished(deactive_finish_param)
  if self.State ~= State.DeActiveStart then
    _SP.UIManager:ShowErrorPanel(string.format("[GameplaySystemDispatcher] OnSystemDeActiveFinished failed, State is not DeActiveStart, CurrentState: %s", tostring(self.State)), debug.traceback())
    return
  end
  self.State = State.None
  if nil == deactive_finish_param then
    deactive_finish_param = default_deactive_finish_params
  end
  self.ParentModule:OnDeActiveFinished(self, deactive_finish_param)
end

function gsd_Dispatcher_Handle:IsProcessing()
  return self.State ~= State.None
end

return gsd_Dispatcher_Handle
