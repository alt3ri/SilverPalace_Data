local s_CSM_CAI_CameraActionTravel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CAI_CameraActionTravel:OnConstruct()
  self.PendingConfigID = nil
  self.MapID = nil
  self.AccTime = 0
  self.WaitTime = 0
  self.bWaitingForCameraAction = false
  self.bTravelTiming = false
  self.CameraActionStartBindID = nil
  self.CameraActionEndBindID = nil
end

function s_CSM_CAI_CameraActionTravel:OnInitialize()
  self.CameraActionModule = self.ParentSubModule
  self.TaskCameraActionManagerSystem = self.CameraActionModule.TaskCameraActionManagerSystem
  self.WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
end

function s_CSM_CAI_CameraActionTravel:OnUnInitialize()
  self:ResetTravelRequest()
end

function s_CSM_CAI_CameraActionTravel:StartWaitCameraActionToTravel(ConfigID, MapID, WaitSec)
  if not self.TaskCameraActionManagerSystem then
    _SP.Logger.LogError("s_CSM_CAI_CameraActionTravel:StartWaitCameraActionToTravel TaskCameraActionManagerSystem is nil")
    return
  end
  if not self.WorldRegionModule then
    _SP.Logger.LogError("s_CSM_CAI_CameraActionTravel:StartWaitCameraActionToTravel WorldRegionModule is nil")
    return
  end
  self:ResetTravelRequest()
  self.PendingConfigID = ConfigID
  self.MapID = MapID
  self.WaitTime = math.max(WaitSec or 0, 0)
  if self:IsCameraActionRunning(ConfigID) then
    self:BeginTravelTiming()
  else
    self.bWaitingForCameraAction = true
    self.CameraActionStartBindID = self.CameraActionModule:RegisterCameraActionStartDelegate(self, self.OnCameraActionStart)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_CameraActionTravel:StartWaitCameraActionToTravel ConfigID: %q, MapID: %q, WaitTime: %f, bWaitingForCameraAction: %s", ConfigID, MapID, self.WaitTime, tostring(self.bWaitingForCameraAction))
end

function s_CSM_CAI_CameraActionTravel:IsCameraActionRunning(ConfigID)
  return self.TaskCameraActionManagerSystem.TableConfigID == ConfigID
end

function s_CSM_CAI_CameraActionTravel:OnCameraActionStart(CameraActionConfigID)
  if not self.bWaitingForCameraAction or CameraActionConfigID ~= self.PendingConfigID then
    return
  end
  self:BeginTravelTiming()
end

function s_CSM_CAI_CameraActionTravel:BeginTravelTiming()
  if self.CameraActionStartBindID then
    self.CameraActionModule:UnRegisterCameraActionStartDelegate(self.CameraActionStartBindID)
    self.CameraActionStartBindID = nil
  end
  self.bWaitingForCameraAction = false
  self.AccTime = 0
  self.bTravelTiming = true
  self.CameraActionEndBindID = self.CameraActionModule:RegisterCameraActionEndDelegate(self, self.OnCameraActionEnd)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_CameraActionTravel:BeginTravelTiming, ConfigID: %q", self.PendingConfigID)
end

function s_CSM_CAI_CameraActionTravel:OnCameraActionEnd()
  if not self.bTravelTiming then
    return
  end
  self:TravelToTargetMap(self.MapID)
end

function s_CSM_CAI_CameraActionTravel:OnCoreTick(DeltaTime)
  if not self.bTravelTiming then
    return
  end
  self.AccTime = self.AccTime + DeltaTime
  if self.AccTime >= self.WaitTime then
    self:TravelToTargetMap(self.MapID)
  end
end

function s_CSM_CAI_CameraActionTravel:TravelToTargetMap(MapID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_CameraActionTravel:TravelToTargetMap MapID: %q, ConfigID: %q", MapID, self.PendingConfigID)
  self:ResetTravelRequest()
  self.WorldRegionModule:TravelToMap(MapID)
end

function s_CSM_CAI_CameraActionTravel:ResetTravelRequest()
  local ConfigID = self.PendingConfigID
  local MapID = self.MapID
  local AccTime = self.AccTime
  local WaitTime = self.WaitTime
  local bWasWaitingForCameraAction = self.bWaitingForCameraAction
  if self.CameraActionStartBindID and self.CameraActionModule then
    self.CameraActionModule:UnRegisterCameraActionStartDelegate(self.CameraActionStartBindID)
  end
  if self.CameraActionEndBindID and self.CameraActionModule then
    self.CameraActionModule:UnRegisterCameraActionEndDelegate(self.CameraActionEndBindID)
  end
  self.CameraActionStartBindID = nil
  self.CameraActionEndBindID = nil
  self.PendingConfigID = nil
  self.MapID = nil
  self.AccTime = 0
  self.WaitTime = 0
  self.bWaitingForCameraAction = false
  self.bTravelTiming = false
  if nil ~= ConfigID or nil ~= MapID then
    _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_CameraActionTravel:ResetTravelRequest PendingConfigID: %q, MapID: %q, AccTime: %f, WaitTime: %f, bWaitingForCameraAction: %s", ConfigID, MapID, AccTime, WaitTime, tostring(bWasWaitingForCameraAction))
  end
end

return s_CSM_CAI_CameraActionTravel
