local SM_HR_HorseRace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_HorseRace.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRace/SMC_HR_HorseRace"):New()
SM_HR_HorseRace.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_HorseRace/SL_HR_HorseRace"):New()

function SM_HR_HorseRace:OnConstruct(MainModuleConfig)
  self.bDebug = false
end

function SM_HR_HorseRace:OnInitialize(MainModuleConfig)
end

function SM_HR_HorseRace:RegisterHorseRaceGameplayStateChange(luaobject, callback, ...)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_UpdateHorseRaceState then
    return self.SubSystems.HorseRaceGameplaySystem.Delegate_UpdateHorseRaceState:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterHorseRaceGameplayStateChange(bindID)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_UpdateHorseRaceState then
    self.SubSystems.HorseRaceGameplaySystem.Delegate_UpdateHorseRaceState:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:RegisterStartCountDown(luaobject, callback, ...)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_StartCountDown then
    return self.SubSystems.HorseRaceGameplaySystem.Delegate_StartCountDown:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterStartCountDown(bindID)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_StartCountDown then
    self.SubSystems.HorseRaceGameplaySystem.Delegate_StartCountDown:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:RegisterToggleLoading(luaobject, callback, ...)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_OnToggleLoading then
    return self.SubSystems.HorseRaceGameplaySystem.Delegate_OnToggleLoading:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterToggleLoading(bindID)
  if self.SubSystems.HorseRaceGameplaySystem.Delegate_OnToggleLoading then
    self.SubSystems.HorseRaceGameplaySystem.Delegate_OnToggleLoading:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:RegisterTogglePlayerReverse(luaobject, callback, ...)
  if self.SubSystems.HorseRaceProcessSystem.Delegate_PlayerReverse then
    return self.SubSystems.HorseRaceProcessSystem.Delegate_PlayerReverse:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterTogglePlayerReverse(bindID)
  if self.SubSystems.HorseRaceProcessSystem.Delegate_PlayerReverse then
    self.SubSystems.HorseRaceProcessSystem.Delegate_PlayerReverse:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:GetCurPlayerRacePathProcess()
  if self.SubSystems.HorseRaceProcessSystem then
    return self.SubSystems.HorseRaceProcessSystem.CurPlayerRacePathProcess
  end
end

function SM_HR_HorseRace:GetAllPlayerRacePathProcess()
  if self.SubSystems.HorseRaceProcessSystem then
    return self.SubSystems.HorseRaceProcessSystem.RaceProgressData
  end
end

function SM_HR_HorseRace:GetCurProcessTime()
  if self.SubSystems.HorseRaceProcessSystem then
    return self.SubSystems.HorseRaceProcessSystem.CurProcessTime * 1000
  end
end

function SM_HR_HorseRace:OpenMenu()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem:OpenMenu()
  end
end

function SM_HR_HorseRace:ContinueRace()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem:ContinueRace()
  end
end

function SM_HR_HorseRace:ExitGame()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem:ExitGame()
  end
end

function SM_HR_HorseRace:RestartRace()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem:RestartRace()
  end
end

function SM_HR_HorseRace:RelieveStagnate()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem:RelieveStagnate()
  end
end

function SM_HR_HorseRace:GetTrackID()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem.RaceTrackID
  end
end

function SM_HR_HorseRace:GetPersonalBest()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem.PersonalBest
  end
end

function SM_HR_HorseRace:GetLastPersonalBest()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem.LastPersonalBest
  end
end

function SM_HR_HorseRace:GetCurCircle()
  if self.SubSystems.HorseRaceProcessSystem then
    return self.SubSystems.HorseRaceProcessSystem.CurLaps
  end
end

function SM_HR_HorseRace:GetGameRewardMsg()
  if self.SubSystems.HorseRaceGameplaySystem then
    return self.SubSystems.HorseRaceGameplaySystem.RewardMsg
  end
end

function SM_HR_HorseRace:ClaimReplayAward(claim_times, callback)
  local system = self.SubSystems.HorseRaceGameplaySystem
  if nil == system then
    _SP.Logger.LogError("SM_HR_HorseRace:ClaimReplayAward gameplay system not found")
    if type(callback) == "function" then
      callback(-1, nil)
    end
    return false
  end
  return system:ClaimReplayAward(claim_times, callback)
end

function SM_HR_HorseRace:RegisterPlayerApplyItem(luaobject, callback, ...)
  if self.SubSystems.HorseRaceInteractActorSystem and self.SubSystems.HorseRaceInteractActorSystem.Delegate_PlayerApplyItem then
    return self.SubSystems.HorseRaceInteractActorSystem.Delegate_PlayerApplyItem:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterPlayerApplyItem(bindID)
  if self.SubSystems.HorseRaceInteractActorSystem and self.SubSystems.HorseRaceInteractActorSystem.Delegate_PlayerApplyItem then
    self.SubSystems.HorseRaceInteractActorSystem.Delegate_PlayerApplyItem:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:RegisterHintAreaStateChanged(luaobject, callback, ...)
  if self.SubSystems.HorseRaceInteractActorSystem and self.SubSystems.HorseRaceInteractActorSystem.Delegate_HintAreaStateChanged then
    return self.SubSystems.HorseRaceInteractActorSystem.Delegate_HintAreaStateChanged:Register(luaobject, callback, ...)
  end
end

function SM_HR_HorseRace:UnRegisterHintAreaStateChanged(bindID)
  if self.SubSystems.HorseRaceInteractActorSystem and self.SubSystems.HorseRaceInteractActorSystem.Delegate_HintAreaStateChanged then
    self.SubSystems.HorseRaceInteractActorSystem.Delegate_HintAreaStateChanged:UnRegister(bindID)
  end
end

function SM_HR_HorseRace:NeedAutoTickSystem()
  return true
end

function SM_HR_HorseRace:OnUnInitialize()
end

return SM_HR_HorseRace
