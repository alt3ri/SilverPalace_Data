local DragStrategy_DragCamera = _SP.MakeClass("Module/CommonSubModule/SubModule_Scenario/Controller/DragStrategy/DragStrategyBase")
local MAX_DISTANCE = 15
local MAX_TIME = 0.2

function DragStrategy_DragCamera:OnConstruct()
  self.bDragInputActive = false
  self.StartDrag = false
  self.DragStartTime = 0
  self.DragStartX = 0
  self.DragStartY = 0
  self.CurrentX = 0
  self.CurrentY = 0
  self.MaxDragDistance = 0
  self._ActiveDragReason = nil
  self._InputDeviceType = nil
  self._PointerInputDeviceType = nil
  self.CameraLookVec2D = UE.FVector2D(0, 0)
end

function DragStrategy_DragCamera:OnInit()
  self.bUsePointerDragEvents = true
  self.bDragInputActive = true
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetZoomInputActive(true)
end

function DragStrategy_DragCamera:_CancelPointerDrag()
  self.StartDrag = false
  self._ActiveDragReason = nil
  self._PointerInputDeviceType = nil
  self.DragStartTime = 0
  self.DragStartX = 0
  self.DragStartY = 0
  self.CurrentX = 0
  self.CurrentY = 0
  self.MaxDragDistance = 0
end

function DragStrategy_DragCamera:OnInputDeviceChanged(InputDeviceType)
  if self._InputDeviceType == InputDeviceType then
    return
  end
  self._InputDeviceType = InputDeviceType
  if self._PointerInputDeviceType ~= InputDeviceType then
    self:_CancelPointerDrag()
  end
end

function DragStrategy_DragCamera:OnDragStart(DelegateID, X, Y, Type)
  if not self.bDragInputActive then
    return
  end
  if Type ~= self.EDragReason.LeftMouse and Type ~= self.EDragReason.Touch then
    return
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self._ActiveDragReason = Type
  self._PointerInputDeviceType = self._InputDeviceType
  self.StartDrag = true
  self.DragStartTime = UE.USPFunctionLibrary.GetPlatformTime()
  self.DragStartX = X
  self.DragStartY = Y
  self.CurrentX = X
  self.CurrentY = Y
  self.MaxDragDistance = 0
end

function DragStrategy_DragCamera:OnDrag(DelegateID, X, Y, Type)
  if not self.bDragInputActive then
    return
  end
  local inputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:OnInputDeviceChanged(inputDeviceType)
  if Type == self.EDragReason.Key then
    if inputDeviceType ~= UE.EHardwareDevicePrimaryType.Gamepad then
      return
    end
    self:_ApplyCameraLookInput(X, Y)
    return
  end
  if not self.StartDrag or Type ~= self._ActiveDragReason then
    return
  end
  self.CurrentX = self.CurrentX + X
  self.CurrentY = self.CurrentY + Y
  local dx = self.CurrentX - self.DragStartX
  local dy = self.CurrentY - self.DragStartY
  local distance = math.sqrt(dx * dx + dy * dy)
  if distance > self.MaxDragDistance then
    self.MaxDragDistance = distance
  end
  self:_ApplyCameraLookInput(X, Y)
end

function DragStrategy_DragCamera:_ApplyCameraLookInput(X, Y)
  local scenarioSys = self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager then
    return
  end
  if nil == scenarioSys.OnlyPlayingPlayer then
    return
  end
  self.CameraLookVec2D.X = X * 0.1
  self.CameraLookVec2D.Y = Y * -0.1
  playerManager:ManualAddLookInput(scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, self.CameraLookVec2D)
end

function DragStrategy_DragCamera:OnDragEnd(DelegateID, X, Y, Type)
  if not self.bDragInputActive then
    return
  end
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  if not self.StartDrag or Type ~= self._ActiveDragReason then
    return
  end
  local dragTime = UE.USPFunctionLibrary.GetPlatformTime() - self.DragStartTime
  local bShouldClick = self.MaxDragDistance < MAX_DISTANCE and dragTime < MAX_TIME
  self:_CancelPointerDrag()
  if bShouldClick then
    self:OnButtonClicked()
  end
end

function DragStrategy_DragCamera:OnReset()
  self.bDragInputActive = false
  self:_CancelPointerDrag()
end

function DragStrategy_DragCamera:OnProactiveReset()
  self.bDragInputActive = false
  self:_CancelPointerDrag()
end

function DragStrategy_DragCamera:OnButtonClicked()
end

function DragStrategy_DragCamera:SetZoomInputActive(enable)
  local scenarioSys = self._dialogue.ParentSubModule.SubSystems.ScenarioSys
  if nil == scenarioSys then
    return
  end
  local playerManager = scenarioSys:GetScenarioPlayerManager()
  if nil == playerManager then
    return
  end
  if nil == scenarioSys.OnlyPlayingPlayer then
    return
  end
  playerManager:SetPlayerZoomInputActive(scenarioSys.OnlyPlayingPlayer.ScenarioInstanceID, enable)
end

return DragStrategy_DragCamera
