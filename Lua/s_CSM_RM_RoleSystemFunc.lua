local s_CSM_RM_RoleSystemFunc = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RM_RoleSystemFunc:OnConstruct()
  self.SystemHandleMap = {}
end

function s_CSM_RM_RoleSystemFunc:OnInitialize()
  self.CharacterOperatorSystem = self.ParentSubModule:GetSubModuleSystem("CharacterOperatorSystem")
  if self.CharacterOperatorSystem == nil then
    _SP.Logger.LogError("s_CSM_RM_RoleSystemFunc:OnInitialize CharacterOperatorSystem is nil")
  end
  self.RoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  if nil == self.RoleManager then
    _SP.Logger.LogError("s_CSM_RM_RoleSystemFunc:OnInitialize RoleManager is nil")
  end
  self:BindCharacterOperatorEvents()
  self:RegisterSystemFunctionHandles()
end

function s_CSM_RM_RoleSystemFunc:BindCharacterOperatorEvents()
  self.Bind_CurrentCharacterChanged = self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:Register(self, self.OnCharacterChangeToHandleSystemFunction)
end

function s_CSM_RM_RoleSystemFunc:RegisterSystemFunctionHandles()
  local SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType
  self:RegisterSystemHandle(SystemFunctionType.IndoorCamera, self, self.OnIndoorCameraFunctionEnable, self.OnIndoorCameraFunctionDisable)
  self:RegisterSystemHandle(SystemFunctionType.SwitchCharacter, self, self.OnSwitchCharacterEnable, self.OnSwitchCharacterDisable)
  self:RegisterSystemHandle(SystemFunctionType.SwitchToWalk, self, self.OnSwitchToWalkEnable, self.OnSwitchToWalkDisable)
  self:RegisterSystemHandle(SystemFunctionType.MoveCharacter, self, self.OnMoveCharacterEnable, self.OnMoveCharacterDisable)
  self:RegisterSystemHandle(SystemFunctionType.Jump, self, self.OnJumpEnable, self.OnJumpDisable)
  self:RegisterSystemHandle(SystemFunctionType.LedgeLock, self, self.OnLedgeLockEnable, self.OnLedgeLockDisable)
end

function s_CSM_RM_RoleSystemFunc:RegisterSystemHandle(EnumType, LuaObject, OnEnableFunc, OnDisableFunc)
  if not EnumType then
    _SP.Logger.LogError("s_CSM_RM_RoleSystemFunc:RegisterSystemHandle EnumType is nil")
    return
  end
  self.SystemHandleMap[EnumType] = _SP.SystemFunctionController:RequestSystemFunctionHandle(EnumType)
  local SystemHandle = self.SystemHandleMap[EnumType]
  if nil ~= SystemHandle then
    SystemHandle:RegisterOnSystemFunctionEnable(LuaObject, OnEnableFunc)
    SystemHandle:RegisterOnSystemFunctionDisable(LuaObject, OnDisableFunc)
  end
  return SystemHandle
end

function s_CSM_RM_RoleSystemFunc:OnUnInitialize()
  for SystemFunctionType, SystemHandle in pairs(self.SystemHandleMap) do
    if nil ~= SystemHandle then
      SystemHandle:UnRegisterOnSystemFunctionEnable()
      SystemHandle:UnRegisterOnSystemFunctionDisable()
    end
  end
  if nil ~= self.CharacterOperatorSystem and nil ~= self.Bind_CurrentCharacterChanged then
    self.CharacterOperatorSystem.onCurrentCharacterChangedEvent:UnRegister(self.Bind_CurrentCharacterChanged)
    self.Bind_CurrentCharacterChanged = nil
  end
  self:ResetFunctionState()
end

function s_CSM_RM_RoleSystemFunc:ResetFunctionState()
  self.CharacterOperatorSystem:SetSwitchCharacterDisabled(false)
  self.RoleManager:DeactivateIndoorCamera()
  self:OnJumpEnable()
  self:OnLedgeLockEnable()
  self:OnSwitchToWalkDisable()
end

function s_CSM_RM_RoleSystemFunc:OnCharacterChangeToHandleSystemFunction()
  if self.bLedgeLocked ~= nil then
    self.RoleManager:SetSuppressLedgeLock(not self.bLedgeLocked, true)
    _SP.Logger.LogFormat("s_CSM_RoleManager_CharacterOperator:OnCharacterChangeToHandleSystemFunction bLedgeLocked: %q", self.bLedgeLocked)
  end
end

function s_CSM_RM_RoleSystemFunc:OnIndoorCameraFunctionEnable(Params)
  self.RoleManager:ActivateIndoorCamera()
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnIndoorCameraFunctionEnable")
end

function s_CSM_RM_RoleSystemFunc:OnIndoorCameraFunctionDisable(Params)
  self.RoleManager:DeactivateIndoorCamera()
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnIndoorCameraFunctionDisable")
end

function s_CSM_RM_RoleSystemFunc:OnSwitchCharacterEnable(Params)
  local IsChanged = self.CharacterOperatorSystem:SetSwitchCharacterDisabled(false)
  if not IsChanged then
    return
  end
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnSwitchCharacterEnable")
end

function s_CSM_RM_RoleSystemFunc:OnSwitchCharacterDisable(Params)
  local IsChanged = self.CharacterOperatorSystem:SetSwitchCharacterDisabled(true)
  if not IsChanged then
    return
  end
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnSwitchCharacterDisable")
end

function s_CSM_RM_RoleSystemFunc:OnMoveCharacterEnable(Params)
  self.RoleManager:SetCharacterSwitchDisabled(false, "SystemFunctionType.MoveCharacter")
  self.RoleManager:SetCharacterInoperable(false, "SystemFunctionType.MoveCharacter")
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnMoveCharacterEnable")
end

function s_CSM_RM_RoleSystemFunc:OnMoveCharacterDisable(Params)
  self.RoleManager:SetCharacterSwitchDisabled(true, "SystemFunctionType.MoveCharacter")
  self.RoleManager:SetCharacterInoperable(true, "SystemFunctionType.MoveCharacter")
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnMoveCharacterDisable")
end

function s_CSM_RM_RoleSystemFunc:OnJumpEnable(Params)
  self.RoleManager:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_JumpUp, true)
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnJumpEnable")
end

function s_CSM_RM_RoleSystemFunc:OnJumpDisable(Params)
  self.RoleManager:SetSpecialMoveEnable(UE.ESPSpecialMoveFunction.SM_JumpUp, false)
  _SP.Logger.Log("s_CSM_RoleManager_CharacterOperator:OnJumpDisable")
end

function s_CSM_RM_RoleSystemFunc:OnLedgeLockEnable(Params)
  self.bLedgeLocked = true
  self.RoleManager:SetSuppressLedgeLock(not self.bLedgeLocked, true)
end

function s_CSM_RM_RoleSystemFunc:OnLedgeLockDisable(Params)
  self.bLedgeLocked = false
  self.RoleManager:SetSuppressLedgeLock(not self.bLedgeLocked, true)
end

function s_CSM_RM_RoleSystemFunc:IsAutomaticWalkDisabled()
  local PlayerControl = self:GetOtherSubModule("PlayerControl")
  local InputIntentSystem = PlayerControl and PlayerControl:GetSubModuleSystem("InputIntentSystem")
  return nil ~= InputIntentSystem and InputIntentSystem.bAutomaticWalkDisabled == true
end

function s_CSM_RM_RoleSystemFunc:OnSwitchToWalkEnable(Params)
  if self:IsAutomaticWalkDisabled() then
    return
  end
  local InputSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
  if nil ~= InputSystem then
    InputSystem:SelectWalk()
  end
end

function s_CSM_RM_RoleSystemFunc:OnSwitchToWalkDisable(Params)
  local InputSystem = _SP.GetSPGameSystem(UE.USPPostureInputBehaviorSystem.StaticClass())
  if nil ~= InputSystem then
    InputSystem:ClearSelectedWalk()
  end
end

return s_CSM_RM_RoleSystemFunc
