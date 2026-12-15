local SM_DT_FlowController = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_DT_FlowController.SubModuleConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/SMC_DT_FlowController"):New()
SM_DT_FlowController.SystemListConfig = _SP.MakeClass("Module/MainModule_DungeonTest/SM_DT_FlowController/SL_DT_FlowController"):New()

function SM_DT_FlowController:OnConstruct(MainModuleConfig)
  self._main_system = self:GetSubModuleSystem("Main")
end

function SM_DT_FlowController:OnInitialize(MainModuleConfig)
end

function SM_DT_FlowController:OnUnInitialize()
end

function SM_DT_FlowController:NeedAutoTickSystem()
  return true
end

function SM_DT_FlowController:GetPhase(name, try)
  return self._main_system:GetPhase(name, try)
end

function SM_DT_FlowController:GetPhaseIndex(name)
  return self._main_system:GetPhaseIndex(name)
end

function SM_DT_FlowController:GetCurrentPhase()
  return self._main_system:GetCurrentPhase()
end

function SM_DT_FlowController:GetCurrentPhaseIndex()
  return self._main_system:GetCurrentPhaseIndex()
end

function SM_DT_FlowController:IsCurrentPhase(name)
  return self._main_system:IsCurrentPhase(name)
end

function SM_DT_FlowController:SetCurrentPhase(name, ...)
  return self._main_system:SetCurrentPhase(name, ...)
end

function SM_DT_FlowController:ProceedNextPhase()
  return self._main_system:ProceedNextPhase()
end

function SM_DT_FlowController:RequestPause()
  if self._main_system == nil then
    _SP.Logger.LogError("[DungeonTestHUDQuit] Pause request failed: Main flow system is unavailable.")
    return false
  end
  if not self._main_system:IsCurrentPhase("Fight") then
    _SP.Logger.LogWithGFrameNumber("[DungeonTestHUDQuit] Pause request ignored: current phase is not Fight, PhaseIndex=%s.", tostring(self._main_system:GetCurrentPhaseIndex()))
    return false
  end
  local phase = self._main_system:GetCurrentPhase()
  if nil == phase then
    _SP.Logger.LogError("[DungeonTestHUDQuit] Pause request failed: Fight phase is unavailable.")
    return false
  end
  return phase:RequestPause()
end

function SM_DT_FlowController:GetCurrentDungeonID()
  return self._main_system:GetCurrentDungeonID()
end

function SM_DT_FlowController:GetCurrentTeamMemberList()
  return self._main_system:GetCurrentTeamMemberList()
end

function SM_DT_FlowController:GetFightTotalTime()
  return self._main_system:GetFightTotalTime()
end

function SM_DT_FlowController:GetFormattedFightTotalTime()
  return self._main_system:GetFormattedFightTotalTime()
end

return SM_DT_FlowController
