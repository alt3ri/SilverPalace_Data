local SM_HR_RaceCharacterManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_HR_RaceCharacterManager.SubModuleConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_RaceCharacterManager/SMC_HR_RaceCharacterManager"):New()
SM_HR_RaceCharacterManager.SystemListConfig = _SP.MakeClass("Module/MainModule_HorseRace/SM_HR_RaceCharacterManager/SL_HR_RaceCharacterManager"):New()

function SM_HR_RaceCharacterManager:RegisterOnCreateRaceCharacterReadyDelegate(luaobject, callback, ...)
  return self.SubSystems.RaceCharacterManagerSystem:RegisterOnCreateRaceCharacterReady(luaobject, callback, ...)
end

function SM_HR_RaceCharacterManager:UnRegisterOnCreateRaceCharacterReadyDelegate(BindID)
  return self.SubSystems.RaceCharacterManagerSystem:UnRegisterOnCreateRaceCharacterReady(BindID)
end

function SM_HR_RaceCharacterManager:RegisterOnBuffAppliedDelegate(luaobject, callback, ...)
  return self.SubSystems.RaceCharacterManagerSystem:RegisterOnBuffAppliedDelegate(luaobject, callback, ...)
end

function SM_HR_RaceCharacterManager:UnRegisterOnBuffAppliedDelegate(BindID)
  return self.SubSystems.RaceCharacterManagerSystem:UnRegisterOnBuffAppliedDelegate(BindID)
end

function SM_HR_RaceCharacterManager:RegisterOnBuffRemovedDelegate(luaobject, callback, ...)
  return self.SubSystems.RaceCharacterManagerSystem:RegisterOnBuffRemovedDelegate(luaobject, callback, ...)
end

function SM_HR_RaceCharacterManager:UnRegisterOnBuffRemovedDelegate(BindID)
  return self.SubSystems.RaceCharacterManagerSystem:UnRegisterOnBuffRemovedDelegate(BindID)
end

function SM_HR_RaceCharacterManager:CreateRaceCharacter(SpawnParam)
  local InstanceID = self.SubSystems.RaceCharacterManagerSystem:CreateRaceCharacter(SpawnParam)
  return InstanceID
end

function SM_HR_RaceCharacterManager:RecycleRaceCharacter(InstanceID)
  self.SubSystems.RaceCharacterManagerSystem:RecycleRaceCharacter(InstanceID)
end

function SM_HR_RaceCharacterManager:GetCurrentPlayerCharacterID()
  local InstanceID = self.SubSystems.RaceCharacterManagerSystem:GetCurrentPlayerCharacterID()
  return InstanceID
end

function SM_HR_RaceCharacterManager:SetRaceCharacterTransform(InstanceID, NewTransform)
  self.SubSystems.RaceCharacterManagerSystem:SetRaceCharacterTransform(InstanceID, NewTransform)
end

function SM_HR_RaceCharacterManager:GetRaceCharacterTransform(InstanceID)
  local Trans = self.SubSystems.RaceCharacterManagerSystem:GetRaceCharacterTransform(InstanceID)
  return Trans
end

function SM_HR_RaceCharacterManager:SetRaceCharacterLocation(InstanceID, NewLocation)
  self.SubSystems.RaceCharacterManagerSystem:SetRaceCharacterLocation(InstanceID, NewLocation)
end

function SM_HR_RaceCharacterManager:GetRaceCharacterLocation(InstanceID)
  local Location = self.SubSystems.RaceCharacterManagerSystem:GetRaceCharacterLocation(InstanceID)
  return Location
end

function SM_HR_RaceCharacterManager:SetRaceCharacterRotation(InstanceID, NewRotation)
  self.SubSystems.RaceCharacterManagerSystem:SetRaceCharacterRotation(InstanceID, NewRotation)
end

function SM_HR_RaceCharacterManager:GetRaceCharacterRotation(InstanceID)
  local Rotation = self.SubSystems.RaceCharacterManagerSystem:GetRaceCharacterRotation(InstanceID)
  return Rotation
end

function SM_HR_RaceCharacterManager:EnableRaceCharacterInput(InstanceID)
  self.SubSystems.RaceCharacterManagerSystem:EnableRaceCharacterInput(InstanceID)
end

function SM_HR_RaceCharacterManager:DisableRaceCharacterInput(InstanceID)
  self.SubSystems.RaceCharacterManagerSystem:DisableRaceCharacterInput(InstanceID)
end

function SM_HR_RaceCharacterManager:ResetRaceCharacterTo(InstanceID, AimingTransform)
  local Result = self.SubSystems.RaceCharacterManagerSystem:ResetRaceCharacterTo(InstanceID, AimingTransform)
  return Result
end

function SM_HR_RaceCharacterManager:ApplyBuff(InstanceID, BuffID)
  local Result = self.SubSystems.RaceCharacterManagerSystem:ApplyBuff(InstanceID, BuffID)
  return Result
end

function SM_HR_RaceCharacterManager:CancelBuff(InstanceID, BuffID)
  local Result = self.SubSystems.RaceCharacterManagerSystem:CancelBuff(InstanceID, BuffID)
  return Result
end

function SM_HR_RaceCharacterManager:GetValidBuffList(InstanceID)
  local Num, BuffList = self.SubSystems.RaceCharacterManagerSystem:GetValidBuffList(InstanceID)
  return Num, BuffList
end

function SM_HR_RaceCharacterManager:GetInstanceLastFrameRemoveBuff(InstanceID)
  local Num, BuffList = self.SubSystems.RaceCharacterManagerSystem:GetInstanceLastFrameRemoveBuff(InstanceID)
  return Num, BuffList
end

function SM_HR_RaceCharacterManager:ConsumeInstanceLastFrameRemoveBuff(InstanceID)
  self.SubSystems.RaceCharacterManagerSystem:ConsumeInstanceLastFrameRemoveBuff(InstanceID)
end

function SM_HR_RaceCharacterManager:GetHurdleCheckPoint(InstanceID)
  local Result = self.SubSystems.RaceCharacterManagerSystem:GetHurdleCheckPoint(InstanceID)
  return Result
end

function SM_HR_RaceCharacterManager:NotifyHurdleResult(InstanceID, HurdleResult)
  self.SubSystems.RaceCharacterManagerSystem:NotifyHurdleResult(InstanceID, HurdleResult)
end

function SM_HR_RaceCharacterManager:UpdateRaceCharacterSpaceState(InstanceID, NewSpaceState)
  local Result = self.SubSystems.RaceCharacterManagerSystem:UpdateRaceCharacterSpaceState(InstanceID, NewSpaceState)
  return Result
end

function SM_HR_RaceCharacterManager:SetRaceCharacterAlwaysForward(InstanceID, bEnabled)
  self.SubSystems.RaceCharacterManagerSystem:SetRaceCharacterAlwaysForward(InstanceID, bEnabled)
end

function SM_HR_RaceCharacterManager:GetCurrentRCLinearSpeed()
  local Ret_PCValid, linearSpeed = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCLinearSpeed()
  return linearSpeed
end

function SM_HR_RaceCharacterManager:GetCurrentRCIsInSprintMode()
  local Ret_PCValid, IsSprint = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCIsInSprintMode()
  return IsSprint
end

function SM_HR_RaceCharacterManager:GetCurrentRCIsInDriftMode()
  local Ret_PCValid, IsDrift = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCIsInDriftMode()
  return IsDrift
end

function SM_HR_RaceCharacterManager:GetCurrentRCCanEnterDrift()
  local Ret_PCValid, CanEnterDrift = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCCanEnterDrift()
  return CanEnterDrift
end

function SM_HR_RaceCharacterManager:GetCurrentRCStaminaInfo()
  local Ret_PCValid, CurrentStamina, MaxStamina = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCStaminaInfo()
  return CurrentStamina, MaxStamina
end

function SM_HR_RaceCharacterManager:GetCurrentRCBoostInfo()
  local Ret_PCValid, BoostBuffRank, CurrentBoostEnergy, NextLevelBoostEnergy = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCBoostInfo()
  return BoostBuffRank, CurrentBoostEnergy, NextLevelBoostEnergy
end

function SM_HR_RaceCharacterManager:GetCurrentRCManualJumpCDInfo()
  local Ret_PCValid, CurrentCD, MaxCD = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCManualJumpCDInfo()
  return CurrentCD, MaxCD
end

function SM_HR_RaceCharacterManager:GetCurrentRCIsManualJumping()
  local Ret_PCValid, IsManualJumping = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCIsManualJumping()
  return IsManualJumping
end

function SM_HR_RaceCharacterManager:GetCurrentRCCanManualJump()
  local Ret_PCValid, CanManualJump = self.SubSystems.RaceCharacterManagerSystem:GetCurrentRCCanManualJump()
  return CanManualJump
end

function SM_HR_RaceCharacterManager:OnConstruct(MainModuleConfig)
end

function SM_HR_RaceCharacterManager:OnInitialize(MainModuleConfig)
end

function SM_HR_RaceCharacterManager:OnUnInitialize()
end

return SM_HR_RaceCharacterManager
