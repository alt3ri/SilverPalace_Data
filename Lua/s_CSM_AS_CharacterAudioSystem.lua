local s_CSM_AS_CharacterAudioSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RTPC_HORSE_FLY_SPEED_HORI = "Item_Vehicle_Horse_Fly_Speed_Hori"
local RTPC_HORSE_FLY_SPEED_SUM = "Item_Vehicle_Horse_Fly_Speed_Sum"
local HORSE_FLY_SPEED_UPDATE_INTERVAL = 0.1
local HORSE_FLY_SPEED_LOG_INTERVAL = 1.0
local FLYING_HORSE_VEHICLE_TYPE = 3

function s_CSM_AS_CharacterAudioSystem:OnConstruct(waitingList)
  self.CoreTickHandle = nil
  self.HorseFlySpeedAccTime = 0
  self.HorseFlySpeedLogAccTime = 0
  self.LastHorseFlySpeedHori = nil
  self.LastHorseFlySpeedSum = nil
  self.CPPRoleManager = nil
  self.bHorseFlySpeedFlying = false
  self.bHorseFlySpeedActive = false
end

function s_CSM_AS_CharacterAudioSystem:OnInitialize(waitingList)
  self:TryInitializeRoleManager()
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_AS_CharacterAudioSystem:TryInitializeRoleManager()
  if self.CPPRoleManager ~= nil then
    return true
  end
  local gameSystemManager
  if nil ~= _SP.OwningGameInstance then
    gameSystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  end
  if nil ~= gameSystemManager then
    self.CPPRoleManager = gameSystemManager:GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  end
  return self.CPPRoleManager ~= nil
end

function s_CSM_AS_CharacterAudioSystem:OnActive()
  self.bHorseFlySpeedActive = true
  self:ResetHorseFlySpeedRTPC()
end

function s_CSM_AS_CharacterAudioSystem:OnClear(waitingList)
  self.bHorseFlySpeedActive = false
  self:ResetHorseFlySpeedRTPC()
end

function s_CSM_AS_CharacterAudioSystem:OnUnInitialize()
  self.bHorseFlySpeedActive = false
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self:ResetHorseFlySpeedRTPC()
end

function s_CSM_AS_CharacterAudioSystem:OnCoreTick(DeltaTime)
  self:UpdateHorseFlySpeedRTPC(DeltaTime)
end

function s_CSM_AS_CharacterAudioSystem:ResetHorseFlySpeedRTPC()
  self.HorseFlySpeedAccTime = 0
  self.HorseFlySpeedLogAccTime = 0
  _SP.AudioUtil.SetRTPCValue(0, RTPC_HORSE_FLY_SPEED_HORI)
  _SP.AudioUtil.SetRTPCValue(0, RTPC_HORSE_FLY_SPEED_SUM)
  self.LastHorseFlySpeedHori = 0
  self.LastHorseFlySpeedSum = 0
  self.bHorseFlySpeedFlying = false
end

function s_CSM_AS_CharacterAudioSystem:UpdateHorseFlySpeedRTPC(DeltaTime)
  if not self.bHorseFlySpeedActive then
    return
  end
  self:TryInitializeRoleManager()
  self.HorseFlySpeedAccTime = self.HorseFlySpeedAccTime + DeltaTime
  self.HorseFlySpeedLogAccTime = self.HorseFlySpeedLogAccTime + DeltaTime
  if self.HorseFlySpeedAccTime < HORSE_FLY_SPEED_UPDATE_INTERVAL then
    return
  end
  self.HorseFlySpeedAccTime = 0
  local speedHori = 0
  local speedSum = 0
  local bIsRiding = false
  local bIsFlying = false
  local vehicleMoveType = 0
  local dataExchangeSubsystem = UE.USubsystemBlueprintLibrary.GetWorldSubsystem(_SP.GetWorld(), UE.UGameDataExchangeSubSystem.StaticClass())
  local playerStateData = dataExchangeSubsystem and dataExchangeSubsystem:GetPlayerStateData()
  if nil ~= playerStateData then
    bIsRiding = playerStateData.bIsPlayerRidingFlyingHorse == true
    vehicleMoveType = playerStateData.VehicleMoveType or 0
    bIsFlying = bIsRiding and vehicleMoveType == FLYING_HORSE_VEHICLE_TYPE
  end
  if not bIsFlying then
    if self.bHorseFlySpeedFlying then
      self:ResetHorseFlySpeedRTPC()
    end
    return
  end
  self.bHorseFlySpeedFlying = true
  speedSum = playerStateData.PlayerMoveSpeed or 0
  local velocity = self.CPPRoleManager and self.CPPRoleManager:Sq_GetCurrentCharacterVelocity() or nil
  if nil ~= velocity then
    local velocityX = velocity.X or 0
    local velocityY = velocity.Y or 0
    speedHori = math.sqrt(velocityX * velocityX + velocityY * velocityY)
  end
  if speedHori ~= self.LastHorseFlySpeedHori then
    _SP.AudioUtil.SetRTPCValue(speedHori, RTPC_HORSE_FLY_SPEED_HORI)
    self.LastHorseFlySpeedHori = speedHori
  end
  if speedSum ~= self.LastHorseFlySpeedSum then
    _SP.AudioUtil.SetRTPCValue(speedSum, RTPC_HORSE_FLY_SPEED_SUM)
    self.LastHorseFlySpeedSum = speedSum
  end
end

return s_CSM_AS_CharacterAudioSystem
