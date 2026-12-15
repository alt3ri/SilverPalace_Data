local s_CSM_CI_ItemMoveAndReboundSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ReboundStandardTime = 0.3
local ReboundMaxDegree = 15
local UnlimitDegree = 370

function s_CSM_CI_ItemMoveAndReboundSystem:OnConstruct(WaitingList)
  self.CurrentInstance = nil
  self:ResetMoveAndReboundData()
end

function s_CSM_CI_ItemMoveAndReboundSystem:OnInitialize(WaitingList)
end

function s_CSM_CI_ItemMoveAndReboundSystem:OnClear(WaitingList)
end

function s_CSM_CI_ItemMoveAndReboundSystem:OnUnInitialize()
  self.CurrentInstance = nil
end

function s_CSM_CI_ItemMoveAndReboundSystem:AddMoveItem(LuaInstance)
  self.CurrentInstance = LuaInstance
  _SP.Logger.Log(string.format("[CIS][Rotation] InstanceAdded CI=%s Puzzle=%s", tostring(LuaInstance and LuaInstance.TemplateData and LuaInstance.TemplateData.ID or nil), tostring(LuaInstance and LuaInstance.TemplateData and LuaInstance.TemplateData.PuzzleID or nil)))
end

function s_CSM_CI_ItemMoveAndReboundSystem:RemoveMoveItem(LuaInstance)
  if LuaInstance ~= self.CurrentInstance then
    _SP.Logger.LogWarn(string.format("[CIS][Rotation] RemoveInstanceMismatch RequestedCI=%s CurrentCI=%s", tostring(LuaInstance and LuaInstance.TemplateData and LuaInstance.TemplateData.ID or nil), tostring(self.CurrentInstance and self.CurrentInstance.TemplateData and self.CurrentInstance.TemplateData.ID or nil)))
  end
  _SP.Logger.Log(string.format("[CIS][Rotation] InstanceRemoved CI=%s Puzzle=%s", tostring(self.CurrentInstance and self.CurrentInstance.TemplateData and self.CurrentInstance.TemplateData.ID or nil), tostring(self.CurrentInstance and self.CurrentInstance.TemplateData and self.CurrentInstance.TemplateData.PuzzleID or nil)))
  self.CurrentInstance = nil
  self:ResetMoveAndReboundData()
end

function s_CSM_CI_ItemMoveAndReboundSystem:ResetMoveAndReboundData()
  self.bMoving = false
  self.bRebounding = false
  self.CurrentReboundTime = 0
  self.ReboundTime = 0.3
  self.ReboundMaxDegree = 45
  self.ActorInitialQua = nil
  self.ActorLastQua = nil
  self.bLogicHandleErrorLogged = false
  self.bRotateConfigErrorLogged = false
  self.bActorErrorLogged = false
  self.bRotationLimitLogged = false
  self.bCalculateRotationFailedLogged = false
end

function s_CSM_CI_ItemMoveAndReboundSystem:CheckStateAndVariables()
  if self.CurrentInstance == nil or nil == self.CurrentInstance.InspectItem or nil == self.CurrentInstance.ClueSheet then
    if not self.bRotateConfigErrorLogged then
      self.bRotateConfigErrorLogged = true
      _SP.Logger.LogError("[CIS][Rotation] ConfigMissing Reason=InstanceInspectItemOrClueSheetNil")
    end
    return 0
  end
  local ObjectID = self.CurrentInstance.InspectItem:GetObjectID()
  local ClueConfig = self.CurrentInstance.ClueSheet[ObjectID]
  if nil == ClueConfig then
    if not self.bRotateConfigErrorLogged then
      self.bRotateConfigErrorLogged = true
      _SP.Logger.LogError(string.format("[CIS][Rotation] ConfigMissing CI=%s Puzzle=%s Object=%s Reason=ClueRowMissing", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(ObjectID)))
    end
    return 0
  end
  self.bRotateConfigErrorLogged = false
  return ClueConfig.RotateType
end

function s_CSM_CI_ItemMoveAndReboundSystem:GetIsRotatable()
  if self.CurrentInstance == nil then
    return false
  end
  if nil == self.CurrentInstance.InspectItem or nil == self.CurrentInstance.ClueSheet then
    return false
  end
  local ClueConfig = self.CurrentInstance.ClueSheet[self.CurrentInstance.InspectItem:GetObjectID()]
  return nil ~= ClueConfig and ClueConfig.RotateType == _SP.DataManager.DataEnumTypeConfig.CaseInspectRotateType.Rotatable
end

function s_CSM_CI_ItemMoveAndReboundSystem:UpdateInspectItem(DeltaTime)
  if self.CurrentInstance == nil or self.CurrentInstance.CurrentLayer ~= self.CurrentInstance.LayerType.InspectItem then
    return
  end
  if self:GetIsRotatable() == false then
    return
  end
  if nil == self.CurrentInstance.InspectItemLogicKeyHandle then
    local Handle = self.CurrentInstance.InspectItem:GetHandle()
    if nil == Handle then
      return
    end
    self.CurrentInstance.InspectItemLogicKeyHandle = Handle:RequestLogicKeyEventHandle(self.CurrentInstance.LogicKey.OperateItem)
  end
  if nil == self.CurrentInstance.InspectItemLogicKeyHandle then
    if not self.bLogicHandleErrorLogged then
      self.bLogicHandleErrorLogged = true
      _SP.Logger.Log(string.format("[CIS][Rotation] LogicHandleFailed CI=%s Puzzle=%s Object=%s LogicKey=%s", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID()), tostring(self.CurrentInstance.LogicKey.OperateItem)))
    end
    return
  end
  self.bLogicHandleErrorLogged = false
  local MoveState = self:CheckStateAndVariables()
  if MoveState == _SP.DataManager.DataEnumTypeConfig.CaseInspectRotateType.NonRotatable then
    return
  elseif MoveState == _SP.DataManager.DataEnumTypeConfig.CaseInspectRotateType.Rotatable then
    self.ReboundMaxDegree = UnlimitDegree
    if 0 == self.CurrentInstance.OwnedSystem.RotValue.X and 0 == self.CurrentInstance.OwnedSystem.RotValue.Y then
      return
    else
      self:MoveInspectItem(DeltaTime)
    end
  elseif MoveState == _SP.DataManager.DataEnumTypeConfig.CaseInspectRotateType.Rebounding then
    self.ReboundMaxDegree = ReboundMaxDegree
    if 0 == self.CurrentInstance.OwnedSystem.RotValue.X and 0 == self.CurrentInstance.OwnedSystem.RotValue.Y then
      self:ReboundInspectItem(DeltaTime)
    else
      self:MoveInspectItem(DeltaTime)
    end
  end
end

function s_CSM_CI_ItemMoveAndReboundSystem:MoveInspectItem(DeltaTime)
  local bWasMoving = self.bMoving
  self.bRebounding = false
  local Handle = self.CurrentInstance.InspectItem:GetHandle()
  if nil == Handle then
    return
  end
  if nil == self.ActorInitialQua then
    local Actor = Handle:GetInteractingObjectActor()
    if nil == Actor then
      if not self.bActorErrorLogged then
        self.bActorErrorLogged = true
        _SP.Logger.LogError(string.format("[CIS][Rotation] MoveFailed CI=%s Puzzle=%s Object=%s Reason=ActorNil", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID())))
      end
      return
    end
    local RotatorUE = Actor:K2_GetActorRotation()
    self.ActorInitialQua = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(RotatorUE)
    self.bActorErrorLogged = false
  end
  local Sensitivity = self.CurrentInstance.TemplateData.Sensitivity
  local DeltaX = -self.CurrentInstance.OwnedSystem.RotValue.X * Sensitivity
  local DeltaY = self.CurrentInstance.OwnedSystem.RotValue.Y * Sensitivity
  local DeltaVec2D = _SP.BaseType.FVector2D:new(DeltaX, DeltaY)
  local Actor = Handle:GetInteractingObjectActor()
  if nil == Actor then
    if not self.bActorErrorLogged then
      self.bActorErrorLogged = true
      _SP.Logger.LogError(string.format("[CIS][Rotation] MoveFailed CI=%s Puzzle=%s Object=%s Reason=ActorNil", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID())))
    end
    return
  end
  local Result, QuatUE = UE.USPPuzzleSystem.CalculateDiffQuatFromDeltaXY(_SP.GetWorld(), _SP.TypeConversion.toUEVector2D(DeltaVec2D), Actor)
  local DiffAngleInRadians = UE.UKismetMathLibrary.Quat_AngularDistance(self.ActorInitialQua, UE.UKismetMathLibrary.Conv_RotatorToQuaternion(Actor:K2_GetActorRotation()))
  local DiffAngle = UE.UKismetMathLibrary.RadiansToDegrees(DiffAngleInRadians)
  if DiffAngle > self.ReboundMaxDegree then
    if not self.bRotationLimitLogged then
      self.bRotationLimitLogged = true
      _SP.Logger.LogWarn(string.format("[CIS][Rotation] LimitReached CI=%s Puzzle=%s Object=%s Angle=%.2f Limit=%.2f", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID()), DiffAngle, self.ReboundMaxDegree))
    end
    return
  end
  self.bRotationLimitLogged = false
  if Result then
    self.bMoving = true
    if not bWasMoving then
      local ActorRot = Actor:K2_GetActorRotation()
      _SP.Logger.Log(string.format("[CIS][Rotation] MoveBegin CI=%s Puzzle=%s Object=%s Rotation=(%.2f,%.2f,%.2f) Input=(%.2f,%.2f) Sensitivity=%s", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID()), ActorRot.Pitch, ActorRot.Yaw, ActorRot.Roll, DeltaX, DeltaY, tostring(Sensitivity)))
    end
    self.CurrentInstance.InspectItemLogicKeyHandle:StartLerpActorRotationByTimer_ApplyQuaternion(QuatUE, DeltaTime)
    self.bCalculateRotationFailedLogged = false
  elseif not self.bCalculateRotationFailedLogged then
    self.bCalculateRotationFailedLogged = true
    _SP.Logger.LogWarn(string.format("[CIS][Rotation] CalculateFailed CI=%s Puzzle=%s Object=%s Input=(%.2f,%.2f)", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID()), DeltaX, DeltaY))
  end
end

function s_CSM_CI_ItemMoveAndReboundSystem:ReboundInspectItem(DeltaTime)
  if self.bRebounding == false then
    if self.ActorInitialQua == nil then
      return
    end
    local Handle = self.CurrentInstance.InspectItem:GetHandle()
    if nil == Handle then
      return
    end
    local Actor = Handle:GetInteractingObjectActor()
    if nil == Actor then
      if not self.bActorErrorLogged then
        self.bActorErrorLogged = true
        _SP.Logger.LogError(string.format("[CIS][Rotation] ReboundFailed CI=%s Puzzle=%s Object=%s Reason=ActorNil", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID())))
      end
      return
    end
    local RotatorUE = Actor:K2_GetActorRotation()
    self.ActorLastQua = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(RotatorUE)
    local DiffAngleInRadians = UE.UKismetMathLibrary.Quat_AngularDistance(self.ActorInitialQua, self.ActorLastQua)
    local DiffAngle = UE.UKismetMathLibrary.RadiansToDegrees(DiffAngleInRadians)
    if DiffAngle < 0.1 then
      return
    end
    self.bMoving = false
    self.bRebounding = true
    self.ReboundTime = ReboundStandardTime * DiffAngle / ReboundMaxDegree
    if self.ReboundTime > ReboundStandardTime then
      self.ReboundTime = ReboundStandardTime
    end
    self.CurrentReboundTime = 0
    _SP.Logger.Log(string.format("[CIS][Rotation] ReboundBegin CI=%s Puzzle=%s Object=%s Angle=%.2f Duration=%.3f", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID()), DiffAngle, self.ReboundTime))
  else
    self.CurrentReboundTime = self.CurrentReboundTime + DeltaTime
    local percent = self.CurrentReboundTime / self.ReboundTime
    if percent >= 1 then
      _SP.Logger.Log(string.format("[CIS][Rotation] ReboundComplete CI=%s Puzzle=%s Object=%s", tostring(self.CurrentInstance.TemplateData.ID), tostring(self.CurrentInstance.TemplateData.PuzzleID), tostring(self.CurrentInstance.InspectItem:GetObjectID())))
      self:ResetMoveAndReboundData()
      return
    end
    if nil ~= self.ActorLastQua and self.ActorInitialQua ~= nil then
      local QuatUE = UE.UKismetMathLibrary.Quat_Slerp(self.ActorLastQua, self.ActorInitialQua, percent)
      self.CurrentInstance.InspectItemLogicKeyHandle:StartLerpActorRotationByTimer_ApplyQuaternion(QuatUE, DeltaTime)
    end
  end
end

return s_CSM_CI_ItemMoveAndReboundSystem
