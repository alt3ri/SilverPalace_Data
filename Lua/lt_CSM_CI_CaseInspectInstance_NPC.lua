local lt_CSM_CI_CaseInspectInstance_NPC = _SP.MakeClass("Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance")

function lt_CSM_CI_CaseInspectInstance_NPC:Construct()
  self.InspectCameraType = self.TemplateData.InspectCameraType
  self.InspectCameraID = self.TemplateData.InspectCameraID
  self.EnjoymentCameraType = self.TemplateData.EnjoymentCameraType
  self.EnjoymentCameraID = self.TemplateData.EnjoymentCameraID
  self.CameraControlSystem = self.OwnedSystem.ParentSubModule:GetSubModuleSystem("CaseInspectCameraSystem")
  self.LastClueShownState = {}
  self.ClueVisibilityErrorMap = {}
  self.bCameraPreloadWarningLogged = false
  self.bCaseInspectCameraActivated = false
  if self.CameraControlSystem == nil then
    _SP.Logger.LogError(string.format("[CIS][Camera] NPCConfigInvalid CI=%s Puzzle=%s Reason=CameraControlSystemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
  end
  _SP.Logger.Log(string.format("[CIS][Camera] NPCConfig CI=%s Puzzle=%s InspectType=%s InspectID=%s EnjoymentType=%s EnjoymentID=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.InspectCameraType), tostring(self.InspectCameraID), tostring(self.EnjoymentCameraType), tostring(self.EnjoymentCameraID)))
end

function lt_CSM_CI_CaseInspectInstance_NPC:IsNeedPreloadCameraConfig()
  if self.CameraOrbitID == nil then
    return true
  else
    return false
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:PreloadCameraConfig()
  if self.CameraControlSystem == nil then
    return
  end
  if nil == self.PuzzleInstance then
    if not self.bCameraPreloadWarningLogged then
      self.bCameraPreloadWarningLogged = true
      _SP.Logger.LogError(string.format("[CIS][Camera] NPCPreloadFailed CI=%s Puzzle=%s Reason=PuzzleInstanceNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
    end
    return
  end
  if self.InspectCameraType ~= _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None and self.EnjoymentCameraType ~= _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None then
    if self.InspectCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.CameraControlSystem:LoadCurveCameraConfig(self.InspectCameraID, self.TemplateData.ID)
    end
    if self.EnjoymentCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.CameraControlSystem:LoadCurveCameraConfig(self.EnjoymentCameraID, self.TemplateData.ID)
    end
    self.CameraOrbitID = -1
    _SP.Logger.Log(string.format("[CIS][Camera] NPCPreload CI=%s Branch=Configured InspectType=%s InspectID=%s EnjoymentType=%s EnjoymentID=%s", tostring(self.TemplateData.ID), tostring(self.InspectCameraType), tostring(self.InspectCameraID), tostring(self.EnjoymentCameraType), tostring(self.EnjoymentCameraID)))
    return
  end
  local EventData = self.PuzzleInstance:GetCommonFuncEvent(self.EventName.InitCamera)
  if nil ~= EventData then
    local OrbitID = self:GetCameraOrbitID(EventData.parameter)
    if nil ~= OrbitID then
      self.CameraOrbitID = OrbitID
    end
  elseif not self.bCameraPreloadWarningLogged then
    self.bCameraPreloadWarningLogged = true
    _SP.Logger.LogWarn(string.format("[CIS][Camera] NPCPreloadPending CI=%s Puzzle=%s Branch=Legacy Reason=InitCameraEventMissing", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
  end
  if nil ~= self.CameraOrbitID then
    _SP.Logger.Log(string.format("[CIS][Camera] NPCPreload CI=%s Branch=Legacy CameraID=%s", tostring(self.TemplateData.ID), tostring(self.CameraOrbitID)))
    self.CameraControlSystem:LoadCurveCameraConfig(self.CameraOrbitID, self.TemplateData.ID)
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:StartInspect()
  self:StartInspect_Base()
  self.LastClueShownState = {}
  _SP.Logger.Log(string.format("[CIS][Lifecycle] NPCStart CI=%s Puzzle=%s Layer=%s InspectType=%s InspectID=%s EnjoymentType=%s EnjoymentID=%s LegacyOrbitID=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.InspectCameraType), tostring(self.InspectCameraID), tostring(self.EnjoymentCameraType), tostring(self.EnjoymentCameraID), tostring(self.CameraOrbitID)))
  if self.CameraControlSystem == nil then
    _SP.Logger.LogError(string.format("[CIS][Camera] NPCActivateFailed CI=%s Puzzle=%s Reason=CameraControlSystemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
  elseif self.InspectCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
    self.CameraControlSystem:ActivateCurveViewCameraByID(self.InspectCameraID, self.TemplateData.ID)
    self.bCaseInspectCameraActivated = true
  elseif self.InspectCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera then
    self.CameraControlSystem:ActivateCylinderViewCameraByID(self.InspectCameraID, self.TemplateData.ID)
    self.bCaseInspectCameraActivated = true
  elseif self.InspectCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None then
    self.CameraControlSystem:ActivateCurveViewCameraByID(self.CameraOrbitID, self.TemplateData.ID)
    self.bCaseInspectCameraActivated = true
  end
  _SP.MusicManager:Acquire("CaseInspect", {
    State = {
      self.OwnedSystem.ParentSubModule.SubModuleConfig.ObserveNPCAudioID
    }
  })
  self:UpdateClueLocationAndRotation()
end

function lt_CSM_CI_CaseInspectInstance_NPC:EndInspect(bIsSuccess)
  _SP.Logger.Log(string.format("[CIS][Lifecycle] NPCEnd CI=%s Puzzle=%s Layer=%s Result=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(bIsSuccess)))
  if self.bSettlementCameraApplied ~= true and self.CameraControlSystem ~= nil then
    self.CameraControlSystem:SetFixedState(self.TemplateData.ID)
  end
  self:EndInspect_Base(bIsSuccess)
  self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
end

function lt_CSM_CI_CaseInspectInstance_NPC:ApplySettlementCameraState()
  if self.CameraControlSystem ~= nil then
    self.CameraControlSystem:SetFixedState(self.TemplateData.ID)
    _SP.Logger.Log(string.format("[CIS][Camera] SettlementCameraSwitch CI=%s Puzzle=%s Step=SetFixedState", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:FinishCaseInspectAfterGameSystemDeActive()
  _SP.Logger.Log(string.format("[CIS][Cleanup] NPCFinishAfterDeActive CI=%s Puzzle=%s Layer=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
  self:FinishCaseInspectAfterGameSystemDeActive_Base()
  _SP.MusicManager:Release("CaseInspect")
  if self.CameraControlSystem ~= nil then
    if self.bCaseInspectCameraActivated == true then
      self.CameraControlSystem:ExitCaseInspectNPC(self.TemplateData.ID)
      self.bCaseInspectCameraActivated = false
    else
      _SP.Logger.Log(string.format("[CIS][Camera] NPCFinishCameraExitSkipped CI=%s Reason=CameraNotActivated", tostring(self.TemplateData.ID)))
    end
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:Destroy()
  self:Destroy_Base()
  if self.CameraControlSystem == nil then
    return
  end
  if self.bCaseInspectCameraActivated == true then
    self.CameraControlSystem:ExitCaseInspectNPC(self.TemplateData.ID)
    self.bCaseInspectCameraActivated = false
  else
    _SP.Logger.Log(string.format("[CIS][Camera] NPCDestroyCameraExitSkipped CI=%s Reason=CameraNotActivated", tostring(self.TemplateData.ID)))
  end
  if self.InspectCameraType ~= _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None and self.EnjoymentCameraType ~= _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None then
    if self.InspectCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.CameraControlSystem:UnloadCurveCameraConfig(self.InspectCameraID, self.TemplateData.ID)
    end
    if self.EnjoymentCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.CameraControlSystem:UnloadCurveCameraConfig(self.EnjoymentCameraID, self.TemplateData.ID)
    end
    return
  end
  if nil ~= self.CameraOrbitID then
    self.CameraControlSystem:UnloadCurveCameraConfig(self.CameraOrbitID, self.TemplateData.ID)
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:OnFastTick(DeltaTime)
  if self.bPuzzleInstanceReady == false then
    return
  end
  self:UpdateCameraMove()
  self:UpdateCameraWave(DeltaTime)
end

function lt_CSM_CI_CaseInspectInstance_NPC:UpdateCameraMove()
  local X, Y = self.OwnedSystem.MoveValue.X, self.OwnedSystem.MoveValue.Y
  local LengthSquared = X * X + Y * Y
  if LengthSquared > 0 then
    local Length = math.sqrt(LengthSquared)
    self.CameraMoveVec2D.X = X / Length
    self.CameraMoveVec2D.Y = Y / Length
  else
    self.CameraMoveVec2D.X = 0
    self.CameraMoveVec2D.Y = 0
  end
  _SP.CameraSystem:AddLittleGameMoveInput(self.CameraMoveVec2D)
end

function lt_CSM_CI_CaseInspectInstance_NPC:OnClick(ItemID)
  self:TryAcquireItemClue(ItemID)
end

function lt_CSM_CI_CaseInspectInstance_NPC:TryAcquireItemClue(ItemID)
  if self.PuzzleInstance == nil or nil == self.PuzzleInstance.PuzzleObjects then
    _SP.Logger.LogError(string.format("[CIS][Input] NPCAcquireRejected CI=%s Puzzle=%s Clue=%s Reason=PuzzleObjectsUnavailable", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(ItemID)))
    return
  end
  local AvailableObjectIDList = {}
  for _, PuzzleObject in pairs(self.PuzzleInstance.PuzzleObjects) do
    local ObjectID = PuzzleObject:GetObjectID()
    AvailableObjectIDList[#AvailableObjectIDList + 1] = tostring(ObjectID)
    if ObjectID == ItemID then
      local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(PuzzleObject, self.LogicKey.OperateItem)
      _SP.Logger.Log(string.format("[CIS][Input] NPCAcquire CI=%s Puzzle=%s Layer=%s Clue=%s Object=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), tostring(ObjectID), tostring(bExist), tostring(bSuccess)))
      return
    end
  end
  table.sort(AvailableObjectIDList)
  _SP.Logger.LogWarn(string.format("[CIS][Input] NPCAcquireRejected CI=%s Puzzle=%s Layer=%s Clue=%s Reason=ObjectNotFound Available=[%s]", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), table.concat(AvailableObjectIDList, ",")))
end

function lt_CSM_CI_CaseInspectInstance_NPC:GetCurrentUIState()
  if self.CurrentLayer == self.LayerType.Settlement then
    return self.UIStateType.Settlement
  elseif self.CurrentLayer == self.LayerType.Enjoyment then
    return self.UIStateType.Enjoyment
  end
  return self.UIStateType.ObserveNPC
end

function lt_CSM_CI_CaseInspectInstance_NPC:GetShownClueIDList()
  local CurrentClueList = self:GetCurrentClueList()
  local ShownIDList = {}
  for _, ClueData in pairs(CurrentClueList) do
    local bShown = false
    local Reason = "FacingAway"
    local DotValue, CameraLoc
    if ClueData.ClueForwardVector == nil then
      bShown = true
      Reason = "NoForwardVector"
    elseif nil == ClueData.ClueLocation then
      Reason = "ClueLocationNil"
      if not self.ClueVisibilityErrorMap[ClueData.ID] then
        self.ClueVisibilityErrorMap[ClueData.ID] = true
        _SP.Logger.LogError(string.format("[CIS][ClueVisibility] EvaluateFailed CI=%s Puzzle=%s Layer=%s Clue=%s Reason=ClueLocationNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ClueData.ID)))
      end
    else
      local ClueLoc = ClueData.ClueLocation
      local X, Y, Z, _ = _SP.CameraSystem:GetCameraLocationRotation()
      CameraLoc = _SP.BaseType.FVector:new(X, Y, Z)
      local ClueToCameraVector = (CameraLoc - ClueLoc):normalize()
      DotValue = ClueToCameraVector:dot(ClueData.ClueForwardVector)
      if DotValue >= self.ThresholdCosValue then
        bShown = true
        Reason = "FacingCamera"
      end
    end
    if bShown then
      table.insert(ShownIDList, ClueData.ID)
    end
    if self.LastClueShownState[ClueData.ID] ~= bShown then
      self.LastClueShownState[ClueData.ID] = bShown
      _SP.Logger.Log(string.format("[CIS][ClueVisibility] Changed CI=%s Puzzle=%s Layer=%s Clue=%s Shown=%s Reason=%s Dot=%s Threshold=%.4f Camera=%s ClueLocation=%s Forward=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ClueData.ID), tostring(bShown), Reason, DotValue and string.format("%.4f", DotValue) or "nil", self.ThresholdCosValue, CameraLoc and string.format("(%.2f,%.2f,%.2f)", CameraLoc.x, CameraLoc.y, CameraLoc.z) or "nil", ClueData.ClueLocation and string.format("(%.2f,%.2f,%.2f)", ClueData.ClueLocation.x, ClueData.ClueLocation.y, ClueData.ClueLocation.z) or "nil", ClueData.ClueForwardVector and string.format("(%.3f,%.3f,%.3f)", ClueData.ClueForwardVector.x, ClueData.ClueForwardVector.y, ClueData.ClueForwardVector.z) or "nil"))
    end
  end
  return ShownIDList
end

function lt_CSM_CI_CaseInspectInstance_NPC:UpdateCursorPos(Pos)
  if 3 == self.OwnedSystem.CurrentInputDeviceType then
    self.CurrentCursorX = Pos.X
    self.CurrentCursorY = Pos.Y
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:TryEnterEnjoyment()
  _SP.Logger.Log(string.format("[CIS][Input] TryEnterEnjoyment CI=%s Puzzle=%s Layer=%s CameraType=%s CameraID=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.EnjoymentCameraType), tostring(self.EnjoymentCameraID)))
  if self.CurrentLayer == self.LayerType.Settlement then
    self.CurrentLayer = self.LayerType.Enjoyment
    if self.CameraControlSystem == nil then
      _SP.Logger.LogError(string.format("[CIS][Camera] EnjoymentActivateFailed CI=%s Puzzle=%s Reason=CameraControlSystemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
    elseif self.EnjoymentCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera then
      self.CameraControlSystem:ActivateCurveViewCameraByID(self.EnjoymentCameraID, self.TemplateData.ID)
      self.bCaseInspectCameraActivated = true
    elseif self.EnjoymentCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera then
      self.CameraControlSystem:ActivateCylinderViewCameraByID(self.EnjoymentCameraID, self.TemplateData.ID)
      self.bCaseInspectCameraActivated = true
    elseif self.EnjoymentCameraType == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None then
    end
    self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
  else
    _SP.Logger.Log(string.format("[CIS][Input] EnterEnjoymentRejected CI=%s Layer=%s Reason=NotSettlement", tostring(self.TemplateData.ID), tostring(self.CurrentLayer)))
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:TryExitEnjoyment()
  _SP.Logger.Log(string.format("[CIS][Input] TryExitEnjoyment CI=%s Puzzle=%s Layer=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
  if self.CurrentLayer == self.LayerType.Enjoyment then
    self.CurrentLayer = self.LayerType.Settlement
    self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
    if self.CameraControlSystem ~= nil then
      self.CameraControlSystem:SetFixedState(self.TemplateData.ID)
    end
    self.CurrentPitchDelta = 0
    self.CurrentYawDelta = 0
    self.CurrentPitchSpeed = 0
    self.CurrentYawSpeed = 0
    _SP.CameraSystem:SetLittleGamePOVDeltaRot(0, 0, 0)
    self.OwnedSystem.ExitEnjoymentCameraLogTicks = 180
  else
    _SP.Logger.Log(string.format("[CIS][Input] ExitEnjoymentRejected CI=%s Layer=%s Reason=NotEnjoyment", tostring(self.TemplateData.ID), tostring(self.CurrentLayer)))
  end
end

function lt_CSM_CI_CaseInspectInstance_NPC:GetCameraOrbitID(EventParameter)
  if nil == EventParameter then
    _SP.Logger.LogWarn(string.format("[CIS][Camera] LegacyCameraConfigInvalid CI=%s Puzzle=%s Reason=ParameterNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
    return nil
  end
  local ParameterList = _SP.SPUtil.split(EventParameter, "#")
  if nil == ParameterList[1] then
    _SP.Logger.LogError(string.format("[CIS][Camera] LegacyCameraConfigInvalid CI=%s Puzzle=%s Parameter=%s Reason=ModeMissing", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(EventParameter)))
    return nil
  end
  local CameraModeType = tonumber(ParameterList[1])
  if CameraModeType == UE.ESPPuzzleCameraMode.EnterOrbit then
    if 2 ~= #ParameterList then
      _SP.Logger.LogError(string.format("[CIS][Camera] LegacyCameraConfigInvalid CI=%s Puzzle=%s Parameter=%s Reason=ArgumentCount", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(EventParameter)))
      return nil
    end
    return tonumber(ParameterList[2])
  end
  return nil
end

return lt_CSM_CI_CaseInspectInstance_NPC
