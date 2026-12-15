local s_CSM_CI_CaseInspectCameraSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CI_CaseInspectCameraSystem:OnConstruct(WaitingList)
  self.CameraMode = nil
  self.CurrenTCameraID = -1
end

function s_CSM_CI_CaseInspectCameraSystem:LoadCurveCameraConfig(CameraOrbitID, CaseInspectID)
  _SP.Logger.Log(string.format("[CIS][Camera] LoadCurveConfig CI=%s CameraID=%s CurrentMode=%s CurrentCameraID=%s", tostring(CaseInspectID), tostring(CameraOrbitID), tostring(self.CameraMode), tostring(self.CurrenTCameraID)))
  _SP.CameraSystem:PreLoadControllableOrbCameraCurve(CameraOrbitID)
end

function s_CSM_CI_CaseInspectCameraSystem:UnloadCurveCameraConfig(CameraOrbitID, CaseInspectID)
  _SP.Logger.Log(string.format("[CIS][Camera] UnloadCurveConfig CI=%s CameraID=%s CurrentMode=%s CurrentCameraID=%s", tostring(CaseInspectID), tostring(CameraOrbitID), tostring(self.CameraMode), tostring(self.CurrenTCameraID)))
  _SP.CameraSystem:UnLoadControllableOrbCameraCurve(CameraOrbitID)
end

function s_CSM_CI_CaseInspectCameraSystem:ActivateCurveViewCameraByID(CameraOrbitID, CaseInspectID)
  if self.CameraMode == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera and self.CurrenTCameraID == CameraOrbitID then
    _SP.Logger.Log(string.format("[CIS][Camera] ActivateSkipped CI=%s Mode=Orbit CameraID=%s Reason=AlreadyActive", tostring(CaseInspectID), tostring(CameraOrbitID)))
    return
  end
  local OldMode = self.CameraMode
  local OldCameraID = self.CurrenTCameraID
  self.CurrenTCameraID = CameraOrbitID
  self.CameraMode = _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.OrbitCamera
  _SP.Logger.Log(string.format("[CIS][Camera] Activate CI=%s OldMode=%s OldCameraID=%s NewMode=Orbit NewCameraID=%s", tostring(CaseInspectID), tostring(OldMode), tostring(OldCameraID), tostring(CameraOrbitID)))
  _SP.CameraSystem:ActivateControllableOrbCamera(CameraOrbitID)
end

function s_CSM_CI_CaseInspectCameraSystem:SetFixedState(CaseInspectID)
  _SP.Logger.Log(string.format("[CIS][Camera] SetFixedState CI=%s Mode=%s CameraID=%s", tostring(CaseInspectID), tostring(self.CameraMode), tostring(self.CurrenTCameraID)))
  _SP.CameraSystem:ForceSetControllableOrbLocation(0)
  _SP.CameraSystem:ResetCylinderMoveCamera()
  _SP.CameraSystem:DisableLittleGameModifyFOV()
end

function s_CSM_CI_CaseInspectCameraSystem:ActivateCylinderViewCameraByID(CylinderCameraID, CaseInspectID)
  if self.CameraMode == _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera and self.CurrenTCameraID == CylinderCameraID then
    _SP.Logger.Log(string.format("[CIS][Camera] ActivateSkipped CI=%s Mode=Cylinder CameraID=%s Reason=AlreadyActive", tostring(CaseInspectID), tostring(CylinderCameraID)))
    return
  end
  local OldMode = self.CameraMode
  local OldCameraID = self.CurrenTCameraID
  self.CameraMode = _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.CylinderCamera
  self.CurrenTCameraID = CylinderCameraID
  _SP.Logger.Log(string.format("[CIS][Camera] Activate CI=%s OldMode=%s OldCameraID=%s NewMode=Cylinder NewCameraID=%s", tostring(CaseInspectID), tostring(OldMode), tostring(OldCameraID), tostring(CylinderCameraID)))
  _SP.CameraSystem:ActivateCylinderViewCameraByID(CylinderCameraID)
end

function s_CSM_CI_CaseInspectCameraSystem:ExitCaseInspectNPC(CaseInspectID)
  _SP.Logger.Log(string.format("[CIS][Camera] ExitNPC CI=%s OldMode=%s OldCameraID=%s", tostring(CaseInspectID), tostring(self.CameraMode), tostring(self.CurrenTCameraID)))
  self.CameraMode = _SP.DataManager.DataEnumTypeConfig.CaseInspectCameraType.None
  self.CurrenTCameraID = -1
  _SP.CameraSystem:DeactivateControllableOrbCamera()
  _SP.CameraSystem:DectivateCylinderViewCamera()
  _SP.CameraSystem:DisableLittleGameModifyFOV()
  _SP.CameraSystem:DisableGamePlayInput(false)
end

function s_CSM_CI_CaseInspectCameraSystem:GetCameraMode()
  return self.CameraMode
end

return s_CSM_CI_CaseInspectCameraSystem
