local s_CSM_H_HomesteadCamera = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local INPUT_SOURCE = "HomesteadCamera"
local TRANSITION_STYLE_ID = 1

function s_CSM_H_HomesteadCamera:OnConstruct()
  self.bHasOwnership = false
  self.bMoving = false
  self.bReleasing = false
  self.bCurrentCharacterHidden = false
  self.CameraID = nil
  self.TransitionID = nil
  self.bTransitionEnding = false
  self.bCameraDitherIgnored = false
  self._MoveTickHandle = nil
  self.StartedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.BlackOutStartingDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_H_HomesteadCamera:OnUnInitialize()
  self.bHasOwnership = false
  self:_FinishMove(false)
  self:SetCameraIgnoreDitherStateForHomesteadButler(false)
end

function s_CSM_H_HomesteadCamera:OnClear()
  self.bHasOwnership = false
  self:_FinishMove(false)
end

function s_CSM_H_HomesteadCamera:InitHomesteadCamera()
  if self.bReleasing then
    self:_FinishMove(false)
  end
  if self.bHasOwnership then
    return false
  end
  self.bHasOwnership = true
  self:_HideCurrentCharacter()
  return true
end

function s_CSM_H_HomesteadCamera:ReleaseHomesteadCamera()
  if not self.bHasOwnership or self.bReleasing then
    return
  end
  self.bHasOwnership = false
  self:_FinishMove(false, true)
  if self.CameraID == nil or 0 == self.CameraID then
    self:_ShowCurrentCharacter()
    return
  end
  self.bReleasing = true
  self:_LockInput()
  self.TransitionID = nil ~= _SP.UIManager and _SP.UIManager:StartTransition(TRANSITION_STYLE_ID, self.SubModuleConfig.CameraBlackScreenDuration, INPUT_SOURCE) or nil
  if nil == self.TransitionID then
    self:_FinishMove(false)
    return
  end
  _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self._OnBlackIn, self._OnBlackOut)
end

function s_CSM_H_HomesteadCamera:_LockInput()
  if _SP.UIManager ~= nil then
    _SP.UIManager:DisableInput(INPUT_SOURCE)
    self.bUILocked = true
  end
  if nil ~= _SP.CameraSystem and nil ~= _SP.CameraSystem.DisableGamePlayInput then
    _SP.CameraSystem:DisableGamePlayInput(true)
    self.bGameplayLocked = true
  end
end

function s_CSM_H_HomesteadCamera:_UnlockInput()
  if self.bUILocked and _SP.UIManager ~= nil then
    _SP.UIManager:EnableInput(INPUT_SOURCE)
  end
  if self.bGameplayLocked and nil ~= _SP.CameraSystem then
    _SP.CameraSystem:DisableGamePlayInput(false)
  end
  self.bUILocked = false
  self.bGameplayLocked = false
end

function s_CSM_H_HomesteadCamera:_HideCurrentCharacter()
  if self.bCurrentCharacterHidden then
    return
  end
  local role_manager = self:GetOtherSubModule("RoleManager")
  if nil ~= role_manager then
    role_manager:HideCurrentCharacter()
    self.bCurrentCharacterHidden = true
  end
end

function s_CSM_H_HomesteadCamera:_ShowCurrentCharacter()
  if not self.bCurrentCharacterHidden then
    return
  end
  local role_manager = self:GetOtherSubModule("RoleManager")
  if nil ~= role_manager then
    role_manager:ShowCurrentCharacter()
  end
  self.bCurrentCharacterHidden = false
end

function s_CSM_H_HomesteadCamera:_FinalizeMove(bSuccess, bKeepCamera)
  local slot_id = self.MoveSlotID
  local transition_id = self.TransitionID
  self.bMoving = false
  self.bReleasing = false
  self.bTransitionEnding = false
  self.TransitionID = nil
  self.MoveSlotID = nil
  self.FinishTime = nil
  if nil ~= self._MoveTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._MoveTickHandle)
    self._MoveTickHandle = nil
  end
  if nil ~= transition_id and nil ~= _SP.UIManager then
    _SP.UIManager:SetTransitionDelegate(transition_id, self, nil, nil)
    if _SP.UIManager:HasTransition(transition_id) then
      _SP.UIManager:EndTransition(transition_id, 0, INPUT_SOURCE)
    end
  end
  if nil ~= self.CameraID and true ~= bSuccess and not bKeepCamera and nil ~= _SP.CameraSystem then
    _SP.CameraSystem:DeactivateAnimCamera(self.CameraID)
    self.CameraID = nil
  end
  if true ~= bSuccess and not bKeepCamera then
    self:_ShowCurrentCharacter()
  end
  self:_UnlockInput()
  if nil ~= slot_id then
    self.FinishedDelegate:Broadcast(slot_id, true == bSuccess)
  end
end

function s_CSM_H_HomesteadCamera:_FinishMove(bSuccess, bKeepCamera)
  if true == bSuccess and self.TransitionID ~= nil then
    if self.bTransitionEnding then
      return
    end
    self.bMoving = false
    self.FinishTime = nil
    if nil ~= self._MoveTickHandle then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self._MoveTickHandle)
      self._MoveTickHandle = nil
    end
    self.bTransitionEnding = true
    local transition_id = self.TransitionID
    self.BlackOutStartingDelegate:Broadcast(self.MoveSlotID)
    if self.TransitionID ~= transition_id or not self.bTransitionEnding then
      return
    end
    if nil == _SP.UIManager or not _SP.UIManager:EndTransition(transition_id, self.SubModuleConfig.CameraBlackScreenDuration, INPUT_SOURCE) then
      self:_FinalizeMove(false, bKeepCamera)
    end
    return
  end
  self:_FinalizeMove(bSuccess, bKeepCamera)
end

function s_CSM_H_HomesteadCamera:_SkipMove()
  _SP.Logger.LogWarn("HomesteadCamera Move skipped: camera did not start, SlotID=%s", tostring(self.MoveSlotID))
  if self.CameraID ~= nil and 0 ~= self.CameraID and nil ~= _SP.CameraSystem then
    _SP.CameraSystem:DeactivateAnimCamera(self.CameraID)
  end
  self.CameraID = nil
  self:_ShowCurrentCharacter()
  self:_FinishMove(false)
end

function s_CSM_H_HomesteadCamera:_BuildTransform(location, rotation)
  if nil == location or nil == rotation or nil == _SP.TypeConversion then
    return nil
  end
  return _SP.TypeConversion.NewTransform(location, rotation)
end

function s_CSM_H_HomesteadCamera:_Activate(config, blend_time)
  if nil == config or nil == config.CameraLocation or nil == config.CameraRotator or nil == tonumber(config.CameraFOV) or tonumber(config.CameraFOV) <= 0 then
    return 0
  end
  local target = self:_BuildTransform(config.CameraLocation, config.CameraRotator)
  if nil == target or nil == _SP.CameraSystem or nil == _SP.BaseType then
    return 0
  end
  local base_location = _SP.BaseType.FVector:new(0, 0, 0)
  local base_rotation = _SP.BaseType.FRotator:new(0, 0, 0)
  local play_location = self:_BuildTransform(base_location, base_rotation)
  return _SP.CameraSystem:ActivateAnimCameraBySinglePoint(play_location, config.CameraFOV, target, blend_time, blend_time, UE.EAnimCamViewRotMode.None)
end

function s_CSM_H_HomesteadCamera:MoveCameraToSlot(slot_id, bNeedBlackScreen)
  slot_id = tonumber(slot_id)
  if nil == slot_id or slot_id <= 0 or 0 ~= slot_id % 1 then
    return false
  end
  if not self.bHasOwnership or self.bMoving or nil ~= self.MoveSlotID then
    _SP.Logger.LogWarn("HomesteadCamera Move rejected: ownership=%s moving=%s SlotID=%s", tostring(self.bHasOwnership), tostring(self.bMoving), tostring(slot_id))
    return false
  end
  local data = nil ~= self.ParentSubModule and self.ParentSubModule.HomesteadData or nil
  local config = nil ~= data and data:GetDecorationSlotCameraConfig(slot_id) or nil
  if nil == config or nil == config.CameraLocation or nil == config.CameraRotator or nil == tonumber(config.CameraFOV) or tonumber(config.CameraFOV) <= 0 then
    _SP.Logger.LogWarn("HomesteadCamera Move skipped: camera config unavailable, SlotID=%s", tostring(slot_id))
    return false
  end
  if nil ~= self.CameraID and nil ~= _SP.CameraSystem then
    _SP.CameraSystem:DeactivateAnimCamera(self.CameraID)
    self.CameraID = nil
  end
  self.MoveSlotID = slot_id
  if true == bNeedBlackScreen then
    self.CameraID = self:_Activate(config, self.SubModuleConfig.CameraMoveDuration)
    if nil == self.CameraID or 0 == self.CameraID then
      self:_SkipMove()
      return false
    end
    self._MoveTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnMoveTick)
    if nil == self._MoveTickHandle then
      self:_SkipMove()
      return false
    end
    self.FinishTime = self.SubModuleConfig.CameraMoveDuration
    self.bMoving = true
    self:_LockInput()
    self.StartedDelegate:Broadcast(self.MoveSlotID, true)
    self.TransitionID = nil ~= _SP.UIManager and _SP.UIManager:StartTransition(TRANSITION_STYLE_ID, 0, INPUT_SOURCE) or nil
    if nil == self.TransitionID then
      self:_SkipMove()
      return false
    end
    _SP.UIManager:SetTransitionDelegate(self.TransitionID, self, self._OnBlackIn, self._OnBlackOut)
    return true
  end
  self.CameraID = self:_Activate(config, self.SubModuleConfig.CameraMoveDuration)
  if nil == self.CameraID or 0 == self.CameraID then
    self:_SkipMove()
    return false
  end
  self._MoveTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnMoveTick)
  if nil == self._MoveTickHandle then
    self:_SkipMove()
    return false
  end
  self.FinishTime = self.SubModuleConfig.CameraMoveDuration + 0.2
  self.bMoving = true
  self:_LockInput()
  self.StartedDelegate:Broadcast(self.MoveSlotID, true)
  return true
end

function s_CSM_H_HomesteadCamera:_OnBlackIn()
  if self.bReleasing and self.TransitionID ~= nil then
    if nil ~= self.CameraID and nil ~= _SP.CameraSystem then
      _SP.CameraSystem:DeactivateAnimCamera(self.CameraID)
      self.CameraID = nil
    end
    self:_ShowCurrentCharacter()
    local transition_id = self.TransitionID
    if not _SP.UIManager:EndTransition(transition_id, self.SubModuleConfig.CameraBlackScreenDuration, INPUT_SOURCE) and self.TransitionID == transition_id then
      self:_FinishMove(false)
    end
    return
  end
  if nil == self.MoveSlotID or self.TransitionID == nil then
    return
  end
end

function s_CSM_H_HomesteadCamera:_OnBlackOut()
  if self.bReleasing then
    self:_FinalizeMove(false)
  elseif self.bTransitionEnding then
    self:_FinalizeMove(true)
  elseif self.bMoving then
    self:_FinishMove(true)
  end
end

function s_CSM_H_HomesteadCamera:_OnMoveTick(delta_time)
  if self.bMoving and self.FinishTime ~= nil then
    self.FinishTime = self.FinishTime - delta_time
    if self.FinishTime <= 0 then
      self:_FinishMove(true)
      return
    end
  end
end

function s_CSM_H_HomesteadCamera:RegisterCameraMoveStartedDelegate(lua_object, callback, ...)
  return self.StartedDelegate:Register(lua_object, callback, ...)
end

function s_CSM_H_HomesteadCamera:UnRegisterCameraMoveStartedDelegate(bind_id)
  self.StartedDelegate:UnRegister(bind_id)
end

function s_CSM_H_HomesteadCamera:RegisterCameraBlackOutStartingDelegate(lua_object, callback, ...)
  return self.BlackOutStartingDelegate:Register(lua_object, callback, ...)
end

function s_CSM_H_HomesteadCamera:UnRegisterCameraBlackOutStartingDelegate(bind_id)
  self.BlackOutStartingDelegate:UnRegister(bind_id)
end

function s_CSM_H_HomesteadCamera:RegisterCameraMoveFinishedDelegate(lua_object, callback, ...)
  return self.FinishedDelegate:Register(lua_object, callback, ...)
end

function s_CSM_H_HomesteadCamera:UnRegisterCameraMoveFinishedDelegate(bind_id)
  self.FinishedDelegate:UnRegister(bind_id)
end

function s_CSM_H_HomesteadCamera:SetCameraIgnoreDitherStateForHomesteadButler(bIgnore)
  if self.bCameraDitherIgnored == bIgnore then
    return
  end
  self.bCameraDitherIgnored = bIgnore
  _SP.CameraSystem:SetIgnoreDither(bIgnore, UE.ECameraIgnoreDitherReason.HomesteadButler)
end

return s_CSM_H_HomesteadCamera
