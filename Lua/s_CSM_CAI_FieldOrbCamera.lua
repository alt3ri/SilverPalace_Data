local s_CSM_CAI_FieldOrbCamera = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker

function s_CSM_CAI_FieldOrbCamera:OnConstruct()
  self.FieldOrbCameraType = _SP.SystemFunctionController.Config.SystemFunctionType.FieldOrbCamera
  self.SystemFunctionTypeMap = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType
  self.SPSystemFunctionController = nil
  self.AreaControl = nil
  self.AreaControlBindID = nil
  self.SystemFunctionHandle = nil
  self.LoadingMap = {}
  self.HandlingMap = {}
  self.FieldOrbStack = {}
  self.CurrentFieldOrbID = nil
  self.CurrentHandle = nil
  self.CurrentSwitchEnableFieldOrbID = nil
  self.FFieldOrbID = UE.FFieldOrbID()
end

function s_CSM_CAI_FieldOrbCamera:OnInitialize()
  self.SPSystemFunctionController = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSystemFunctionController.StaticClass())
  self.AreaControl = self:GetOtherSubModule("AreaControl")
  if self.AreaControl then
    self.AreaControlBindID = self.AreaControl:RegisterInstanceActiveChange(self.FieldOrbCameraType, self, self.OnAreaInstanceActiveChange)
  end
  self.SystemFunctionHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(self.FieldOrbCameraType)
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
    self.SystemFunctionHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
  end
  self.InputSystem = self:GetOtherSubModule("InputSystem")
end

function s_CSM_CAI_FieldOrbCamera:OnUnInitialize()
  if self.AreaControl and self.AreaControlBindID then
    self.AreaControl:UnRegisterInstanceActiveChange(self.FieldOrbCameraType, self.AreaControlBindID)
    self.AreaControlBindID = nil
  end
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionEnable()
    self.SystemFunctionHandle:UnRegisterOnSystemFunctionDisable()
    self.SystemFunctionHandle = nil
  end
  self:InternalDeactivateCurrentFieldOrb()
  for FieldOrbID in pairs(self.HandlingMap) do
    _SP.CameraSystem:UnloadFieldOrbData(self:MakeFID(FieldOrbID))
  end
  for FieldOrbID in pairs(self.LoadingMap) do
    if not self.HandlingMap[FieldOrbID] then
      _SP.CameraSystem:UnloadFieldOrbData(self:MakeFID(FieldOrbID))
    end
  end
end

function s_CSM_CAI_FieldOrbCamera:EnsureFieldOrbPreload(FieldOrbID)
  if self.LoadingMap[FieldOrbID] then
    return
  end
  self.LoadingMap[FieldOrbID] = true
  self.HandlingMap[FieldOrbID] = true
  _SP.CameraSystem:PreloadFieldOrbData(self:MakeFID(FieldOrbID), "FieldOrbCameraAreaControl")
end

function s_CSM_CAI_FieldOrbCamera:OnAreaInstanceActiveChange(InstanceID, BActive, SystemParam)
  local FieldOrbID = SystemParam.FieldOrbID
  if type(FieldOrbID) ~= "string" or "" == FieldOrbID then
    _SP.Logger.LogError("s_CSM_CAI_FieldOrbCamera:OnAreaInstanceActiveChange invalid FieldOrbID: %s", tostring(FieldOrbID))
    return
  end
  if BActive then
    self:EnsureFieldOrbPreload(FieldOrbID)
  else
    self:DeactivateFieldOrbByID(FieldOrbID)
  end
end

function s_CSM_CAI_FieldOrbCamera:OnSystemFunctionEnable(Params)
  local EnableParams = Params and Params.EnableParams or nil
  local AreaParams = EnableParams and EnableParams[Source_AreaChecker] or nil
  local SystemParam = AreaParams and AreaParams.SystemParam or nil
  local FieldOrbID = SystemParam and SystemParam.FieldOrbID or nil
  if type(FieldOrbID) ~= "string" or "" == FieldOrbID then
    _SP.Logger.LogError("s_CSM_CAI_FieldOrbCamera:OnSystemFunctionEnable invalid FieldOrbID: %s", tostring(FieldOrbID))
    return
  end
  self.CurrentSwitchEnableFieldOrbID = FieldOrbID
  self:RequestActivateFieldOrb(FieldOrbID)
end

function s_CSM_CAI_FieldOrbCamera:OnSystemFunctionDisable()
  local FieldOrbID = self.CurrentSwitchEnableFieldOrbID
  self.CurrentSwitchEnableFieldOrbID = nil
  if FieldOrbID then
    self:DeactivateFieldOrbByID(FieldOrbID)
  end
end

function s_CSM_CAI_FieldOrbCamera:CheckActivateTopFieldOrb()
  local TopFieldOrbID = self.FieldOrbStack[1]
  if TopFieldOrbID then
    if TopFieldOrbID ~= self.CurrentFieldOrbID then
      if _SP.CameraSystem:IsFieldOrbLoaded(self:MakeFID(TopFieldOrbID)) then
        self.LoadingMap[TopFieldOrbID] = nil
        self:InternalActivateFieldOrbByID(TopFieldOrbID)
      elseif not self.LoadingMap[TopFieldOrbID] then
        self:EnsureFieldOrbPreload(TopFieldOrbID)
      end
    end
  elseif self.CurrentFieldOrbID then
    self:InternalDeactivateCurrentFieldOrb()
  end
end

function s_CSM_CAI_FieldOrbCamera:OnCoreTick(DeltaTime)
  self:CheckActivateTopFieldOrb()
end

function s_CSM_CAI_FieldOrbCamera:RequestActivateFieldOrb(FieldOrbID)
  table.insert(self.FieldOrbStack, 1, FieldOrbID)
  self:CheckActivateTopFieldOrb()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_FieldOrbCamera:RequestActivateFieldOrb FieldOrbID: %s", tostring(FieldOrbID))
end

function s_CSM_CAI_FieldOrbCamera:DeactivateFieldOrbByID(FieldOrbID)
  local RemoveIndex
  for Index, StackFieldOrbID in ipairs(self.FieldOrbStack) do
    if StackFieldOrbID == FieldOrbID then
      RemoveIndex = Index
      break
    end
  end
  if RemoveIndex then
    table.remove(self.FieldOrbStack, RemoveIndex)
    self:CheckActivateTopFieldOrb()
  end
  self:TryUnloadFieldOrb(FieldOrbID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_FieldOrbCamera:DeactivateFieldOrbByID FieldOrbID: %s", tostring(FieldOrbID))
end

function s_CSM_CAI_FieldOrbCamera:InternalActivateFieldOrbByID(FieldOrbID)
  if self.FieldOrbStack[1] ~= FieldOrbID or self.CurrentFieldOrbID == FieldOrbID then
    return
  end
  local Handle = _SP.CameraSystem:ActivateFieldOrbByID(self:MakeFID(FieldOrbID))
  if not Handle or 0 == Handle then
    _SP.Logger.LogError("s_CSM_CAI_FieldOrbCamera:InternalActivateFieldOrbByID failed, FieldOrbID=%s", tostring(FieldOrbID))
    self:DeactivateFieldOrbByID(FieldOrbID)
    return
  end
  self:InternalDeactivateCurrentFieldOrb()
  self.CurrentFieldOrbID = FieldOrbID
  self.CurrentHandle = Handle
  if self.InputSystem then
    local bEnable = self.InputSystem:GetInputAssistEnable()
    if bEnable then
      self.InputSystem:SetInputAssistEnable(false)
      self.bDisableInputAssist = true
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_FieldOrbCamera:InternalActivateFieldOrbByID FieldOrbID: %s, Handle: %s", tostring(FieldOrbID), tostring(Handle))
end

function s_CSM_CAI_FieldOrbCamera:InternalDeactivateCurrentFieldOrb()
  local CurrentFieldOrbID = self.CurrentFieldOrbID
  local CurrentHandle = self.CurrentHandle
  if CurrentHandle then
    _SP.CameraSystem:DeactivateFieldOrb(CurrentHandle)
    if self.bDisableInputAssist and self.InputSystem then
      self.InputSystem:SetInputAssistEnable(true)
      self.bDisableInputAssist = false
    end
  end
  self.CurrentFieldOrbID = nil
  self.CurrentHandle = nil
  if CurrentFieldOrbID then
    self:TryUnloadFieldOrb(CurrentFieldOrbID)
    _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_FieldOrbCamera:InternalDeactivateCurrentFieldOrb FieldOrbID: %s, Handle: %s", tostring(CurrentFieldOrbID), tostring(CurrentHandle))
  end
end

function s_CSM_CAI_FieldOrbCamera:TryUnloadFieldOrb(FieldOrbID)
  self.LoadingMap[FieldOrbID] = nil
  if self.HandlingMap[FieldOrbID] then
    _SP.CameraSystem:UnloadFieldOrbData(self:MakeFID(FieldOrbID))
    self.HandlingMap[FieldOrbID] = nil
    _SP.Logger.LogWithGFrameNumber("s_CSM_CAI_FieldOrbCamera:TryUnloadFieldOrb Unload FieldOrbID: %s", tostring(FieldOrbID))
  end
end

function s_CSM_CAI_FieldOrbCamera:MakeFID(FieldOrbID)
  self.FFieldOrbID.ID = FieldOrbID
  return self.FFieldOrbID
end

return s_CSM_CAI_FieldOrbCamera
