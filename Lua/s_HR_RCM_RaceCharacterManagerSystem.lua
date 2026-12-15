local WaitingList = require("Global.Common.WaitingList")
local s_HR_RCM_RaceCharacterManagerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterCppSystem()
  local RCM = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRaceCharacterManagerSystem.StaticClass())
  if nil == RCM then
    _SP.Logger.Log(string.format("s_HR_RCM_RaceCharacterManagerSystem USPRaceCharacterManagerSystem is nil"))
    return
  end
  return RCM
end

function s_HR_RCM_RaceCharacterManagerSystem:OnConstruct()
  self.RaceCharacterMgr = self:GetRaceCharacterCppSystem()
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:OnConstruct() RaceCharacterMgr is nil"))
    return
  end
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self._OnCreateRaceCharacterReady = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._OnPlayerBuffApplied = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._OnPlayerBuffRemoved = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PendingInstanceList = {}
  self.WaitingListHandle_UTCharacter = nil
  self.RaceCharacterMgr:AsyncLoadSystemConfig()
end

function s_HR_RCM_RaceCharacterManagerSystem:OnInitialize(waitingList)
  self.RaceCharacterMgr = self:GetRaceCharacterCppSystem()
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:OnInitialize() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:AsyncLoadSystemConfig()
  if nil == self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_HR_RCM_RaceCharacterManagerSystem:OnUnInitialize()
  self.RaceCharacterMgr = self:GetRaceCharacterCppSystem()
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:OnUnInitialize() RaceCharacterMgr is nil"))
    return
  else
    self.RaceCharacterMgr:ClearSystemData()
  end
  if nil ~= self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
end

function s_HR_RCM_RaceCharacterManagerSystem:OnCoreTick(DeltaTime)
  if self.RaceCharacterMgr == nil then
    return
  end
  for index = #self.PendingInstanceList, 1, -1 do
    local value = self.PendingInstanceList[index]
    if self.RaceCharacterMgr:IsRaceCharacterInstanceValid(value) then
      _SP.Logger.LogWithGFrameNumber("s_HR_RCM_RaceCharacterManagerSystem:OnCoreTick() Instance[%d] Create Success", value)
      self._OnCreateRaceCharacterReady:Broadcast(value)
      table.remove(self.PendingInstanceList, index)
    end
  end
  if nil ~= self.WaitingListHandle_UTCharacter and self.RaceCharacterMgr:UTF_GetValidMainCharacter() then
    self.WaitingListHandle_UTCharacter:OnWaitingOver()
    self.RaceCharacterMgr:UTF_PossessUTCharacter()
    self.WaitingListHandle_UTCharacter = nil
  end
  if self:GetCurrentPlayerCharacterID() > 0 then
    local Num, Buffs = self:GetInstanceLastFrameRemoveBuff(self:GetCurrentPlayerCharacterID())
    if Num > 0 then
      local BuffsCopy = {}
      for Index = 1, Num do
        BuffsCopy[Index] = Buffs[Index]
      end
      self:ConsumeInstanceLastFrameRemoveBuff(self:GetCurrentPlayerCharacterID())
      for Index, BuffID in ipairs(BuffsCopy) do
        local BuffTypeID = self:GetBuffTypeIDFromBuffID(BuffID)
        self._OnPlayerBuffRemoved:Broadcast(BuffID, BuffTypeID)
      end
    end
  end
end

function s_HR_RCM_RaceCharacterManagerSystem:RegisterOnCreateRaceCharacterReady(luaobject, callback, ...)
  return self._OnCreateRaceCharacterReady:Register(luaobject, callback, ...)
end

function s_HR_RCM_RaceCharacterManagerSystem:UnRegisterOnCreateRaceCharacterReady(BindID)
  return self._OnCreateRaceCharacterReady:UnRegister(BindID)
end

function s_HR_RCM_RaceCharacterManagerSystem:RegisterOnBuffAppliedDelegate(luaobject, callback, ...)
  return self._OnPlayerBuffApplied:Register(luaobject, callback, ...)
end

function s_HR_RCM_RaceCharacterManagerSystem:UnRegisterOnBuffAppliedDelegate(BindID)
  return self._OnPlayerBuffApplied:UnRegister(BindID)
end

function s_HR_RCM_RaceCharacterManagerSystem:RegisterOnBuffRemovedDelegate(luaobject, callback, ...)
  return self._OnPlayerBuffRemoved:Register(luaobject, callback, ...)
end

function s_HR_RCM_RaceCharacterManagerSystem:UnRegisterOnBuffRemovedDelegate(BindID)
  return self._OnPlayerBuffRemoved:UnRegister(BindID)
end

function s_HR_RCM_RaceCharacterManagerSystem:CreateRaceCharacter(SpawnParam)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:CreateRaceCharacter() RaceCharacterMgr is nil"))
    return
  end
  local InstanceID = self.RaceCharacterMgr:CreateRaceCharacter(SpawnParam)
  _SP.Logger.LogWithGFrameNumber("s_HR_RCM_RaceCharacterManagerSystem:CreateRaceCharacter Instance[%d] Start Assemble RC", InstanceID)
  table.insert(self.PendingInstanceList, InstanceID)
  return InstanceID
end

function s_HR_RCM_RaceCharacterManagerSystem:RecycleRaceCharacter(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:RecycleRaceCharacter() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:RecycleRaceCharacter(InstanceID)
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentPlayerCharacterID()
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetCurrentPlayerCharacterID() RaceCharacterMgr is nil"))
    return
  end
  local InstanceID = self.RaceCharacterMgr:GetCurrentPlayerCharacterID()
  return InstanceID
end

function s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterTransform(InstanceID, NewTransform)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterTransform() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:SetRaceCharacterTransform(InstanceID, NewTransform)
end

function s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterTransform(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterTransform() RaceCharacterMgr is nil"))
    return
  end
  local Trans = self.RaceCharacterMgr:GetRaceCharacterTransform(InstanceID)
  return Trans
end

function s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterLocation(InstanceID, NewLocation)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterLocation() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:SetRaceCharacterLocation(InstanceID, NewLocation)
end

function s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterLocation(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterLocation() RaceCharacterMgr is nil"))
    return
  end
  local Location = self.RaceCharacterMgr:GetRaceCharacterLocation(InstanceID)
  return Location
end

function s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterRotation(InstanceID, NewRotation)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterRotation() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:SetRaceCharacterRotation(InstanceID, NewRotation)
end

function s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterRotation(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetRaceCharacterRotation() RaceCharacterMgr is nil"))
    return
  end
  local Rotation = self.RaceCharacterMgr:GetRaceCharacterRotation(InstanceID)
  return Rotation
end

function s_HR_RCM_RaceCharacterManagerSystem:EnableRaceCharacterInput(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:EnableRaceCharacterInput() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:EnableRaceCharacterInput(InstanceID)
end

function s_HR_RCM_RaceCharacterManagerSystem:DisableRaceCharacterInput(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:DisableRaceCharacterInput() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:DisableRaceCharacterInput(InstanceID)
end

function s_HR_RCM_RaceCharacterManagerSystem:ResetRaceCharacterTo(InstanceID, AimingTransform)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:ResetRaceCharacterTo() RaceCharacterMgr is nil"))
    return
  end
  local Result = self.RaceCharacterMgr:ResetRaceCharacterTo(InstanceID, AimingTransform)
  return Result
end

function s_HR_RCM_RaceCharacterManagerSystem:ApplyBuff(InstanceID, BuffID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:ApplyBuff() RaceCharacterMgr is nil"))
    return
  end
  local Result = self.RaceCharacterMgr:ApplyBuffToRC(InstanceID, BuffID)
  if Result and self:GetCurrentPlayerCharacterID() == InstanceID then
    local BuffTypeID = self:GetBuffTypeIDFromBuffID(BuffID)
    self._OnPlayerBuffApplied:Broadcast(BuffID, BuffTypeID)
  end
  return Result
end

function s_HR_RCM_RaceCharacterManagerSystem:CancelBuff(InstanceID, BuffID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:CancelBuff() RaceCharacterMgr is nil"))
    return
  end
  local Result = self.RaceCharacterMgr:CancelBuffToRC(InstanceID, BuffID)
  return Result
end

function s_HR_RCM_RaceCharacterManagerSystem:GetBuffTypeIDFromBuffID(BuffID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetBuffTypeIDFromBuffID() RaceCharacterMgr is nil"))
    return
  end
  local Result = self.RaceCharacterMgr:GetBuffTypeIDFromBuffID(BuffID)
  return Result
end

function s_HR_RCM_RaceCharacterManagerSystem:GetInstanceLastFrameRemoveBuff(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetInstanceLastFrameRemoveBuff() RaceCharacterMgr is nil"))
    return
  end
  local Num, OutBuffList = self.RaceCharacterMgr:GetInstanceLastFrameRemoveBuff(InstanceID)
  return Num, OutBuffList
end

function s_HR_RCM_RaceCharacterManagerSystem:ConsumeInstanceLastFrameRemoveBuff(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:ConsumeInstanceLastFrameRemoveBuff() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:ConsumeInstanceLastFrameRemoveBuff(InstanceID)
end

function s_HR_RCM_RaceCharacterManagerSystem:GetValidBuffList(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetValidBuffList() RaceCharacterMgr is nil"))
    return
  end
  local Num, OutBuffList = self.RaceCharacterMgr:GetValidBuffList(InstanceID)
  return Num, OutBuffList
end

function s_HR_RCM_RaceCharacterManagerSystem:GetHurdleCheckPoint(InstanceID)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:GetHurdleCheckPoint() RaceCharacterMgr is nil"))
    return
  end
  local CheckLoc = self.RaceCharacterMgr:GetRaceCharacterSocketPoint(InstanceID, "HurdleCheckPoint")
  return CheckLoc
end

function s_HR_RCM_RaceCharacterManagerSystem:NotifyHurdleResult(InstanceID, HurdleResult)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:NotifyHurdleResult() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:NotifyHurdleResult(InstanceID, HurdleResult)
end

function s_HR_RCM_RaceCharacterManagerSystem:UpdateRaceCharacterSpaceState(InstanceID, NewSpaceState)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:UpdateRaceCharacterSpaceState() RaceCharacterMgr is nil"))
    return false
  end
  local Result = self.RaceCharacterMgr:UpdateRaceCharacterSpaceState(InstanceID, NewSpaceState)
  return Result
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCLinearSpeed()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, linearSpeed = self.RaceCharacterMgr:GetCurrentRCLinearSpeed()
  return Ret_PCValid, linearSpeed
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCIsInSprintMode()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, IsSprint = self.RaceCharacterMgr:GetCurrentRCIsInSprintMode()
  return Ret_PCValid, IsSprint
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCIsInDriftMode()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, IsDrift = self.RaceCharacterMgr:GetCurrentRCIsInDriftMode()
  return Ret_PCValid, IsDrift
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCCanEnterDrift()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, CanEnterDrift = self.RaceCharacterMgr:GetCurrentRCCanEnterDrift()
  return Ret_PCValid, CanEnterDrift
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCStaminaInfo()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, CurrentStamina, MaxStamina = self.RaceCharacterMgr:GetCurrentRCStaminaInfo()
  return Ret_PCValid, CurrentStamina, MaxStamina
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCBoostInfo()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, BoostBuffRank, CurrentBoostEnergy, NextLevelBoostEnergy = self.RaceCharacterMgr:GetCurrentRCBoostInfo()
  return Ret_PCValid, BoostBuffRank, CurrentBoostEnergy, NextLevelBoostEnergy
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCManualJumpCDInfo()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, CurrentCD, MaxCD = self.RaceCharacterMgr:GetCurrentRCManualJumpCDInfo()
  return Ret_PCValid, CurrentCD, MaxCD
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCIsManualJumping()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, IsManualJumping = self.RaceCharacterMgr:GetCurrentRCIsManualJumping()
  return Ret_PCValid, IsManualJumping
end

function s_HR_RCM_RaceCharacterManagerSystem:GetCurrentRCCanManualJump()
  if self.RaceCharacterMgr == nil then
    return
  end
  local Ret_PCValid, CanManualJump = self.RaceCharacterMgr:GetCurrentRCCanManualJump()
  return Ret_PCValid, CanManualJump
end

function s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterAlwaysForward(InstanceID, bEnabled)
  if self.RaceCharacterMgr == nil then
    _SP.Logger.LogError(string.format("s_HR_RCM_RaceCharacterManagerSystem:SetRaceCharacterAlwaysForward() RaceCharacterMgr is nil"))
    return
  end
  self.RaceCharacterMgr:SetRaceCharacterAlwaysForward(InstanceID, bEnabled)
end

return s_HR_RCM_RaceCharacterManagerSystem
