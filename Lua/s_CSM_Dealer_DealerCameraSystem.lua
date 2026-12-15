local s_CSM_Dealer_DealerCameraSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local LogPrefixStr = "[DealerSystem][Camera]"

local function IsValidCameraID(CameraID)
  local NumberID = tonumber(CameraID)
  return nil ~= NumberID and NumberID > 0, NumberID
end

function s_CSM_Dealer_DealerCameraSystem:OnConstruct(WaitingList)
  self.ConfiguredCameraID = nil
  self.bCameraReady = false
  self.bCameraActive = false
  self.MoveValue = {X = 0, Y = 0}
  self.MoveVector = UE.FVector2D(0, 0)
  self.WaveValue = {X = 0, Y = 0}
  self.PressedMoveKey = false
  self.CurrentPitchDelta = 0
  self.CurrentYawDelta = 0
  self.FOVZoomData = nil
  self.CameraTrackData = nil
  self:Log("OnConstruct")
end

function s_CSM_Dealer_DealerCameraSystem:OnInitialize(WaitingList)
  self:Log("OnInitialize")
  self.FOVZoomData = self.SubModuleConfig.FOVZoomData
  self.CameraTrackData = self.SubModuleConfig.CameraTrackData
  local PlayerID, PlayerConfig = self:GetBalatroPlayerConfig()
  if nil == PlayerConfig then
    self:FailPrepare(string.format("player config not found, PlayerID=%s", tostring(PlayerID)))
    return
  end
  local bValid, CameraID = IsValidCameraID(PlayerConfig.CylinderCameraID)
  if not bValid then
    self:FailPrepare(string.format("invalid CylinderCameraID=%s, PlayerID=%s", tostring(PlayerConfig.CylinderCameraID), tostring(PlayerID)))
    return
  end
  self.ConfiguredCameraID = CameraID
  self.bCameraReady = true
  self:Log(string.format("OnInitialize ready CylinderCameraID=%s PlayerID=%s", tostring(CameraID), tostring(PlayerID)))
end

function s_CSM_Dealer_DealerCameraSystem:OnClear(WaitingList)
  self:Log("OnClear")
  self:ExitObserve()
  self.ConfiguredCameraID = nil
  self.bCameraReady = false
  self.bCameraActive = false
  self.FOVZoomData = nil
  self.CameraTrackData = nil
end

function s_CSM_Dealer_DealerCameraSystem:OnUnInitialize()
  self:Log("OnUnInitialize")
end

function s_CSM_Dealer_DealerCameraSystem:GetBalatroPlayerConfig()
  local MainModule = self.ParentSubModule and self.ParentSubModule.MainModule
  if nil == MainModule or type(MainModule.GetBalatroPlayerID) ~= "function" then
    self:LogError("GetBalatroPlayerConfig GetBalatroPlayerID is unavailable")
    return nil, nil
  end
  local PlayerID = MainModule:GetBalatroPlayerID()
  local PlayerConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BalatroPlayerTable, PlayerID)
  return PlayerID, PlayerConfig
end

function s_CSM_Dealer_DealerCameraSystem:FailPrepare(Reason)
  self.bCameraReady = false
  self:LogError("camera preparation failed: " .. tostring(Reason))
end

function s_CSM_Dealer_DealerCameraSystem:EnterObserve()
  if not self.bCameraReady then
    self:LogWarn("EnterObserve rejected, camera is not ready")
    return false
  end
  if self.bCameraActive then
    return true
  end
  if _SP.CameraSystem == nil then
    self:LogWarn("EnterObserve rejected, camera system unavailable")
    return false
  end
  _SP.CameraSystem:ActivateCylinderViewCameraByID(self.ConfiguredCameraID)
  self.bCameraActive = true
  self:Log(string.format("EnterObserve CylinderCameraID=%s", tostring(self.ConfiguredCameraID)))
  return true
end

function s_CSM_Dealer_DealerCameraSystem:ExitObserve()
  local bWasActive = self.bCameraActive
  self:Log(string.format("ExitObserve active=%s", tostring(bWasActive)))
  self:OnReleaseMoveKey(nil)
  self.WaveValue.X = 0
  self.WaveValue.Y = 0
  self.CurrentPitchDelta = 0
  self.CurrentYawDelta = 0
  if _SP.CameraSystem ~= nil and bWasActive then
    _SP.CameraSystem:DisableLittleGameModifyFOV()
    _SP.CameraSystem:SetLittleGamePOVDeltaRot(0, 0, 0)
    _SP.CameraSystem:DectivateCylinderViewCamera()
  end
  self.bCameraActive = false
  if bWasActive and nil ~= self.ParentSubModule then
    self.ParentSubModule:ResetCamera()
  end
  return bWasActive
end

function s_CSM_Dealer_DealerCameraSystem:SetFixedState()
  self:Log("SetFixedState")
  self:OnReleaseMoveKey(nil)
  self.WaveValue.X = 0
  self.WaveValue.Y = 0
  self.CurrentPitchDelta = 0
  self.CurrentYawDelta = 0
  if not self.bCameraActive or _SP.CameraSystem == nil then
    return
  end
  _SP.CameraSystem:SetLittleGamePOVDeltaRot(0, 0, 0)
  _SP.CameraSystem:ResetCylinderMoveCamera()
end

function s_CSM_Dealer_DealerCameraSystem:SetMoveValue(KeyValue)
  if nil == KeyValue then
    self.MoveValue.X = 0
    self.MoveValue.Y = 0
    return
  end
  self.MoveValue.X = tonumber(KeyValue.X) or 0
  self.MoveValue.Y = tonumber(KeyValue.Y) or 0
end

function s_CSM_Dealer_DealerCameraSystem:OnPressMoveKey(KeyValue)
  self.PressedMoveKey = true
  self:SetMoveValue(KeyValue)
end

function s_CSM_Dealer_DealerCameraSystem:OnHoldMoveKey(KeyValue)
  self:SetMoveValue(KeyValue)
end

function s_CSM_Dealer_DealerCameraSystem:OnReleaseMoveKey(KeyValue)
  self.PressedMoveKey = false
  self:SetMoveValue(nil)
end

function s_CSM_Dealer_DealerCameraSystem:SetCameraWave(Vect2D)
  if nil == Vect2D then
    return
  end
  self.WaveValue.X = tonumber(Vect2D.X) or 0
  self.WaveValue.Y = tonumber(Vect2D.Y) or 0
end

function s_CSM_Dealer_DealerCameraSystem:ZoomPress()
  if not self.bCameraActive then
    self:LogWarn("ZoomPress ignored, camera is not active")
    return false
  end
  if self.FOVZoomData == nil or nil == tonumber(self.FOVZoomData.DeltaFOV) then
    self:LogWarn("ZoomPress ignored, FOVZoom data unavailable")
    return false
  end
  _SP.CameraSystem:EnableLittleGameModifyFOV(-tonumber(self.FOVZoomData.DeltaFOV or 0), tonumber(self.FOVZoomData.IncreaseTime or 0), tonumber(self.FOVZoomData.DecreaseTime or 0))
  self:Log("ZoomPress")
  return true
end

function s_CSM_Dealer_DealerCameraSystem:ZoomRelease()
  if _SP.CameraSystem ~= nil then
    _SP.CameraSystem:DisableLittleGameModifyFOV()
  end
  self:Log("ZoomRelease")
  return true
end

function s_CSM_Dealer_DealerCameraSystem:OnZoomButtonPress()
  return self:ZoomPress()
end

function s_CSM_Dealer_DealerCameraSystem:OnZoomButtonRelease()
  return self:ZoomRelease()
end

function s_CSM_Dealer_DealerCameraSystem:OnCoreTick(DeltaTime)
  if not self.bCameraActive or _SP.CameraSystem == nil then
    return
  end
  local X = self.MoveValue.X
  local Y = self.MoveValue.Y
  local LengthSquared = X * X + Y * Y
  if LengthSquared > 0 then
    local Length = math.sqrt(LengthSquared)
    self.MoveVector.X = X / Length
    self.MoveVector.Y = Y / Length
    _SP.CameraSystem:AddLittleGameMoveInput(self.MoveVector)
  end
  if not self.PressedMoveKey then
    self.MoveValue.X = 0
    self.MoveValue.Y = 0
  end
  if nil == self.CameraTrackData or nil == tonumber(self.CameraTrackData.MaxDeltaYaw) or nil == tonumber(self.CameraTrackData.MaxDeltaPitch) then
    return
  end
  local WaveX = self.WaveValue.X
  local WaveY = self.WaveValue.Y
  local TargetPitch = WaveY * tonumber(self.CameraTrackData.MaxDeltaYaw or 0)
  local TargetYaw = WaveX * tonumber(self.CameraTrackData.MaxDeltaPitch or 0)
  local MaxPerSec = tonumber(self.CameraTrackData.MaxAngleDeltaPerSecond or 0)
  if MaxPerSec > 0 then
    local MaxChange = MaxPerSec * (tonumber(DeltaTime) or 0)
    local PitchDelta = TargetPitch - self.CurrentPitchDelta
    self.CurrentPitchDelta = self.CurrentPitchDelta + math.max(-MaxChange, math.min(MaxChange, PitchDelta))
    local YawDelta = TargetYaw - self.CurrentYawDelta
    self.CurrentYawDelta = self.CurrentYawDelta + math.max(-MaxChange, math.min(MaxChange, YawDelta))
  else
    self.CurrentPitchDelta = TargetPitch
    self.CurrentYawDelta = TargetYaw
  end
  _SP.CameraSystem:SetLittleGamePOVDeltaRot(self.CurrentPitchDelta, self.CurrentYawDelta, 0)
end

function s_CSM_Dealer_DealerCameraSystem:Log(LogString)
  _SP.Logger.LogWithGFrameNumber(LogPrefixStr .. " " .. LogString)
end

function s_CSM_Dealer_DealerCameraSystem:LogWarn(LogString)
  _SP.Logger.LogWarn(LogPrefixStr .. " " .. LogString)
end

function s_CSM_Dealer_DealerCameraSystem:LogError(LogString)
  _SP.Logger.LogError(LogPrefixStr .. " " .. LogString)
end

return s_CSM_Dealer_DealerCameraSystem
