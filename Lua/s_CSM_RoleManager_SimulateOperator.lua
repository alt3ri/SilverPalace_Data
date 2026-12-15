local s_CSM_RoleManager_SimulateOperator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RoleMoveState = {None = 0, SimulateMove = 1}

function s_CSM_RoleManager_SimulateOperator:OnConstruct(WaitingList)
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:OnConstruct")
  self.CurrentRoleMoveState = RoleMoveState.None
  self.SimulateMoveDuration = 3
  self.CurrentSimulateMoveDuration = 0
  self.CurrentSimulateMove = {x = 1, y = 1}
  self.FastTickHandle = nil
end

function s_CSM_RoleManager_SimulateOperator:OnInitialize(WaitingList)
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:OnInitialize")
  self.InputSystem = _SP.ModuleManager:GetSubModule("InputSystem")
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnCoreTick)
end

function s_CSM_RoleManager_SimulateOperator:OnUnInitialize()
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:OnUnInitialize")
  if self.FastTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
    self.FastTickHandle = nil
  end
  self.CurrentRoleMoveState = RoleMoveState.None
  self.CurrentSimulateMoveDuration = 0
end

function s_CSM_RoleManager_SimulateOperator:OnCoreTick(DeltaTime)
  if self.CurrentRoleMoveState == RoleMoveState.SimulateMove and self.InputSystem then
    self:SimulateMoveInput(DeltaTime)
  end
end

function s_CSM_RoleManager_SimulateOperator:GetViewDirection()
  local CameraManager = UE.UGameplayStatics.GetPlayerCameraManager(_SP.GetWorld(), 0)
  if nil == CameraManager then
    _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:GetViewDirection is nil")
    return nil
  end
  local CameraForward = CameraManager:GetActorForwardVector()
  return _SP.BaseType.FVector:new(CameraForward.x, CameraForward.y, CameraForward.z)
end

function s_CSM_RoleManager_SimulateOperator:GetMoveDirection(Direction)
  local ViewDirection = self:GetViewDirection()
  if nil == ViewDirection then
    return nil
  end
  local MoveDirection = _SP.BaseType.FVector:new(Direction.x, Direction.y, 0)
  ViewDirection.z = 0
  local NormalView = ViewDirection:GetNormalized()
  local NormalDirection = MoveDirection:GetNormalized()
  local CameraRight = _SP.BaseType.FVector:new(-NormalView.y, NormalView.x, 0)
  local moveX = NormalDirection:dot(CameraRight)
  local moveY = NormalDirection:dot(NormalView)
  local Move = _SP.BaseType.FVector:new(moveX, moveY, 0)
  local FinalMove = Move:GetNormalized()
  return FinalMove
end

function s_CSM_RoleManager_SimulateOperator:SimulateMoveInput(DeltaTime)
  if self.CurrentSimulateMoveDuration < self.SimulateMoveDuration then
    self.CurrentSimulateMoveDuration = self.CurrentSimulateMoveDuration + DeltaTime
    local MoveDirection = self:GetMoveDirection({
      x = self.CurrentSimulateMove.x,
      y = self.CurrentSimulateMove.y,
      z = 0
    })
    self.InputSystem:SimulateMoveInput(MoveDirection.x, MoveDirection.y, true)
  else
    local CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
    if nil == CPPInputHubSystem then
      return
    end
    CPPInputHubSystem:SetAllInputActionEnable(true)
    self.CurrentRoleMoveState = RoleMoveState.None
    self.CurrentSimulateMoveDuration = 0
  end
end

function s_CSM_RoleManager_SimulateOperator:ResetPlayerState()
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:ResetPlayerState")
  local FocusModule = self:GetOtherSubModule("FocusSubModule")
  if FocusModule then
    FocusModule:StopFocus()
  end
end

function s_CSM_RoleManager_SimulateOperator:SetSimulateMove(Direction, Duration)
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:SetSimulateMove")
  self:ResetPlayerState()
  local CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if nil == CPPInputHubSystem then
    return
  end
  CPPInputHubSystem:SetAllInputActionEnable(false)
  self.CurrentRoleMoveState = RoleMoveState.SimulateMove
  self.CurrentSimulateMove = Direction or {x = 1, y = 1}
  self.SimulateMoveDuration = Duration or 99999
end

function s_CSM_RoleManager_SimulateOperator:StopSimulateMove()
  _SP.Logger.Log("s_CSM_RoleManager_SimulateOperator:StopSimulateMove")
  self.CurrentRoleMoveState = RoleMoveState.None
  self.CurrentSimulateMoveDuration = 0
  local CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if nil == CPPInputHubSystem then
    return
  end
  CPPInputHubSystem:SetAllInputActionEnable(true)
end

return s_CSM_RoleManager_SimulateOperator
