local SM_Common_LockPickingGameplay = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_LockPickingGameplay.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockPickingGameplay/SMC_Common_LockPickingGameplay"):New()
SM_Common_LockPickingGameplay.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_LockPickingGameplay/SL_Common_LockPickingGameplay"):New()

function SM_Common_LockPickingGameplay:OnInitialize(MainModuleConfig)
end

function SM_Common_LockPickingGameplay:OnUnInitialize()
end

function SM_Common_LockPickingGameplay:NeedAutoTickSystem()
  return false
end

function SM_Common_LockPickingGameplay:SetEnableDebug(bEnable)
  local bResult = false
  return bResult
end

function SM_Common_LockPickingGameplay:LoadLockPickingGameplaySystem(Params, WaitingList)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):LoadLockPickingGameplaySystem(Params, WaitingList)
end

function SM_Common_LockPickingGameplay:StartLockPickingGameplay(LockPickingInfo)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):StartLockPickingGameplay(LockPickingInfo)
end

function SM_Common_LockPickingGameplay:ApplyAuthoritativePinInfo(LockPickingInfo, bContinue)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):ApplyAuthoritativePinInfo(LockPickingInfo, bContinue)
end

function SM_Common_LockPickingGameplay:CompleteSession()
  self:GetSubModuleSystem("LockPickingGameplaySystem"):CompleteSession()
end

function SM_Common_LockPickingGameplay:FinishLockPickingGameplay()
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):FinishLockPickingGameplay()
end

function SM_Common_LockPickingGameplay:SetInputEnable(bEnabled)
  self:GetSubModuleSystem("LockPickingGameplaySystem"):SetInputEnable(bEnabled)
end

function SM_Common_LockPickingGameplay:SetMobile(bMobile)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetMobile(bMobile)
end

function SM_Common_LockPickingGameplay:OnMouseDrag(PositionX, PositionY, bMobile)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):OnMouseDrag(PositionX, PositionY, bMobile)
end

function SM_Common_LockPickingGameplay:OnMobileDragEnd()
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):OnMobileDragEnd()
end

function SM_Common_LockPickingGameplay:OnControllerPush(PushRatio)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):OnControllerPush(PushRatio)
end

function SM_Common_LockPickingGameplay:RotateCylinderPressed()
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):RotateCylinder(true)
end

function SM_Common_LockPickingGameplay:RotateCylinderReleased()
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):RotateCylinder(false)
end

function SM_Common_LockPickingGameplay:RegisterOnGameplayResultChange(LuaObject, Callback, ...)
  return self:GetSubModuleSystem("LockPickingGameplaySystem").OnGameplayResultChange:Register(LuaObject, Callback, ...)
end

function SM_Common_LockPickingGameplay:UnRegisterOnGameplayResultChange(BindID)
  self:GetSubModuleSystem("LockPickingGameplaySystem").OnGameplayResultChange:UnRegister(BindID)
end

function SM_Common_LockPickingGameplay:RegisterOnLockPickingRuntimeDataChange(LuaObject, Callback, ...)
  return self:GetSubModuleSystem("LockPickingGameplaySystem").OnLockPickingRuntimeDataChange:Register(LuaObject, Callback, ...)
end

function SM_Common_LockPickingGameplay:UnRegisterOnLockPickingRuntimeDataChange(BindID)
  self:GetSubModuleSystem("LockPickingGameplaySystem").OnLockPickingRuntimeDataChange:UnRegister(BindID)
end

function SM_Common_LockPickingGameplay:SetLockPickDebugDrawEnabled(bEnabled)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockPickDebugDrawEnabled(bEnabled)
end

function SM_Common_LockPickingGameplay:SetLockpickMaxRotationSpeedPC(Speed)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockpickMaxRotationSpeedPC(Speed)
end

function SM_Common_LockPickingGameplay:SetLockpickMaxRotationSpeedMobile(Speed)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockpickMaxRotationSpeedMobile(Speed)
end

function SM_Common_LockPickingGameplay:SetLockpickMaxRotationSpeedController(Speed)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockpickMaxRotationSpeedController(Speed)
end

function SM_Common_LockPickingGameplay:SetLockViberateMaxAngle(Angle)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockViberateMaxAngle(Angle)
end

function SM_Common_LockPickingGameplay:SetLockViberateFrequency(Frequency)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockViberateFrequency(Frequency)
end

function SM_Common_LockPickingGameplay:SetLockpickViberateMaxAngle(Angle)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockpickViberateMaxAngle(Angle)
end

function SM_Common_LockPickingGameplay:SetLockpickViberateFrequency(Frequency)
  return self:GetSubModuleSystem("LockPickingGameplaySystem"):SetLockpickViberateFrequency(Frequency)
end

return SM_Common_LockPickingGameplay
