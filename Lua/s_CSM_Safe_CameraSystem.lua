local s_CSM_Safe_CameraSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_Safe_CameraSystem:OnConstruct()
  self.CameraHandle = nil
end

function s_CSM_Safe_CameraSystem:LoadCameraConfig(OrbitID)
  local delegate
  _SP.CameraSystem:PreLoadCommonOrbCameraCurve(OrbitID, delegate)
end

function s_CSM_Safe_CameraSystem:UnloadCameraConfig(OrbitID)
  _SP.CameraSystem:UnLoadCommonOrbCameraCurve(OrbitID)
end

function s_CSM_Safe_CameraSystem:ActivateCamera(OrbitID, BaseTransform)
  if self.CameraHandle then
    _SP.CameraSystem:DeactivateCommonOrbCamera(self.CameraHandle)
    self.CameraHandle = nil
  end
  if nil ~= BaseTransform then
    self.CameraHandle = _SP.CameraSystem:ActivateCommonOrbCameraWithBaseTransform(OrbitID, BaseTransform)
  else
    self.CameraHandle = _SP.CameraSystem:ActivateCommonOrbCamera(OrbitID)
  end
end

function s_CSM_Safe_CameraSystem:DeactivateCamera()
  if self.CameraHandle then
    _SP.CameraSystem:DeactivateCommonOrbCamera(self.CameraHandle)
    self.CameraHandle = nil
  end
end

return s_CSM_Safe_CameraSystem
