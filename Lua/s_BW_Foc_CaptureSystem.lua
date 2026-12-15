local s_BW_Foc_CaptureSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_Foc_CaptureSystem:OnConstruct()
  self.Delegate_PickUpStateChange = _SP.DeclarationUtil.LuaDelegate()
end

function s_BW_Foc_CaptureSystem:OnInitialize(WaitingList)
  self.CapturePickUpTime = self.ParentSubModule:FindFocusConstConfig("CapturePickUpTime") or 0
  self.CaptureHoldMoveTime = self.ParentSubModule:FindFocusConstConfig("CaptureHoldMoveTime") or 0.1
  self.GrabMaxDistance = math.floor(self.ParentSubModule:FindFocusConstConfig("GrabMaxDistance") or 800)
  self.GarbFollowDistance = math.floor(self.ParentSubModule:FindFocusConstConfig("GarbFollowDistance") or 800)
  self.PickUpDistance = math.floor(self.ParentSubModule:FindFocusConstConfig("GrabDistanceFromSelf") or 600)
  self.CaptureLerpInterpSpeed = self.ParentSubModule:FindFocusConstConfig("CaptureLerpInterpSpeed") or 0
  self.CaptureLerpStiffness = self.ParentSubModule:FindFocusConstConfig("CaptureLerpStiffness") or 0
  self.CaptureLerpCriticalDamping = self.ParentSubModule:FindFocusConstConfig("CaptureLerpCriticalDamping") or 0
  self.CaptureLerpTargetVelocityAmount = self.ParentSubModule:FindFocusConstConfig("CaptureLerpTargetVelocityAmount") or 0
  self.WaitToReleaseObjectList = {}
end

function s_BW_Foc_CaptureSystem:OnUnInitialize()
  self.WaitToReleaseObjectList = {}
end

function s_BW_Foc_CaptureSystem:Log(...)
  _SP.Logger.Log(string.format(...))
end

function s_BW_Foc_CaptureSystem:CanCapture(InCaptureObjInstID)
  if not InCaptureObjInstID or InCaptureObjInstID <= 0 then
    _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:CanCapture InCaptureObjInstID <= 0, which should not happen")
    return false
  end
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.FocusOn
  local bCanFocus = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanFocus then
    return true
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_PickUp
  local bCanPick = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanPick then
    return true
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_StartPick
  local bCanStartPick = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanStartPick then
    return true
  end
  return false
end

function s_BW_Foc_CaptureSystem:CaptureTick(InCaptureObjInstID, DeltaTime)
  if not InCaptureObjInstID or InCaptureObjInstID <= 0 then
    _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:CaptureTick CurrentInteractingObject <= 0, which should not happen")
    return false, false
  end
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if not InteractingObjectSubModule then
    _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:CaptureTick InteractingObjectSubModule is nil")
    return false, false
  end
  if not self:HoldingAngleCheck(InCaptureObjInstID) then
    _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:CaptureTick HoldingAngleCheck failed")
    return false, false
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.FocusOn
  local bCanFocus = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanFocus then
    InteractingObjectSubModule:OnInteractingObjectFocusIn(InCaptureObjInstID)
    return true, false
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_PickUp
  local bCanPick = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanPick then
    local TargetPos = UE.USPGameLuaFunctionLibrary.GetInteractingObjectPickUpPosition(_SP.GetWorld(), InCaptureObjInstID, self.GrabMaxDistance, self.GarbFollowDistance, self.PickUpDistance)
    InteractingObjectSubModule:CallInteractingConditionFunction(InCaptureObjInstID, Type, "OnPickUpStart", TargetPos, self.CaptureLerpInterpSpeed, self.CaptureLerpStiffness, self.CaptureLerpCriticalDamping, self.CaptureLerpTargetVelocityAmount)
    return true, false
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_StartPick
  local bCanPick = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanPick then
    InteractingObjectSubModule:CallInteractingConditionFunction(InCaptureObjInstID, Type, "OnCaptureStartPickTimerOn")
    return true, false
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_PickUpEnd
  local bCanHolding = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanHolding then
    InteractingObjectSubModule:CallInteractingConditionFunction(InCaptureObjInstID, Type, "OnPickUpEnd")
    self.Delegate_PickUpStateChange:ExecuteIfBind(true)
    return true, true
  end
  local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_HoldingRelease
  local bCanHolding = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InCaptureObjInstID, Type)
  if true == bCanHolding then
    if UE.USPGameLuaFunctionLibrary.CheckInteractingObjectIsTraceOtherBlock(_SP.GetWorld(), InCaptureObjInstID) == false then
      _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:HoldingTick InteractingActor : %s Trace Block By Other Object", tostring(InCaptureObjInstID))
      return false, false
    end
    local TargetPos = UE.USPGameLuaFunctionLibrary.GetInteractingObjectPickUpPosition(_SP.GetWorld(), InCaptureObjInstID, self.GrabMaxDistance, self.GarbFollowDistance, self.PickUpDistance)
    InteractingObjectSubModule:CallInteractingConditionFunction(InCaptureObjInstID, Type, "OnHolding", TargetPos, self.CaptureLerpInterpSpeed, self.CaptureLerpStiffness, self.CaptureLerpCriticalDamping, self.CaptureLerpTargetVelocityAmount)
    return true, true
  end
  return false, false
end

function s_BW_Foc_CaptureSystem:HoldingAngleCheck(InCaptureObjInstID)
  local CurrentInteractingObject = InCaptureObjInstID
  if CurrentInteractingObject <= 0 then
    return false
  end
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  if nil ~= InteractingObjectSubModule then
    local Transform = InteractingObjectSubModule:GetInteractingObjectTransform(CurrentInteractingObject)
    if nil == Transform then
      return false
    end
    local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
    if nil ~= CharacterInfo then
      local bSuccess, CharacterTransform = CharacterInfo:GetCurrentCharacterTransform()
      if not bSuccess then
        _SP.Logger.LogWarn("s_BW_NPCEB_Manager:CalculateMonsterInitTransform, GetCurrentCharacterTransform failed")
        return false
      end
      local quat = _SP.TypeConversion.toLuaQuat(CharacterTransform.Rotation)
      local CharacterForward = {
        x = 1 - 2 * (quat.y * quat.y + quat.z * quat.z),
        y = 2 * (quat.x * quat.y + quat.w * quat.z),
        z = 2 * (quat.x * quat.z - quat.w * quat.y)
      }
      local DirectionToObject = _SP.TypeConversion.toLuaVector(Transform.Translation - CharacterTransform.Translation)
      
      local function Normalize(v)
        local len = math.sqrt(v.x * v.x + v.y * v.y + v.z * v.z)
        if 0 == len then
          return {
            x = 0,
            y = 0,
            z = 0
          }
        end
        return {
          x = v.x / len,
          y = v.y / len,
          z = v.z / len
        }
      end
      
      CharacterForward = Normalize(CharacterForward)
      DirectionToObject = Normalize(DirectionToObject)
      local dot = CharacterForward.x * DirectionToObject.x + CharacterForward.y * DirectionToObject.y + CharacterForward.z * DirectionToObject.z
      return dot > 0.0
    end
  end
  return false
end

function s_BW_Foc_CaptureSystem:MarkAsCaptured(InCaptureObjInstID)
  if InCaptureObjInstID <= 0 then
    _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:MarkAsCaptured InCaptureObjInstID <= 0, which should not happen")
    return
  end
end

function s_BW_Foc_CaptureSystem:StartCapture()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:StartCapture")
  self.Delegate_PickUpStateChange:ExecuteIfBind(true)
end

function s_BW_Foc_CaptureSystem:EndCapture()
  _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:EndCapture")
  self.Delegate_PickUpStateChange:ExecuteIfBind(false)
end

function s_BW_Foc_CaptureSystem:CaptureIdleTick()
  for InteractingObjectID, _ in pairs(self.WaitToReleaseObjectList) do
    if InteractingObjectID > 0 then
      local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
      if nil ~= InteractingObjectSubModule then
        if nil == InteractingObjectSubModule:GetInteractingObjectTransform(InteractingObjectID) then
          _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:CaptureIdleTick InteractingActor : %s is not valid, remove from map", tostring(InteractingObjectID))
          self.WaitToReleaseObjectList[InteractingObjectID] = nil
          return
        end
        local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_FallDown
        local bCanDrop = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InteractingObjectID, Type)
        if true == bCanDrop then
          InteractingObjectSubModule:CallInteractingConditionFunction(InteractingObjectID, Type, "OnFallDown")
          self.WaitToReleaseObjectList[InteractingObjectID] = nil
        end
        local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_StartPick
        local bHaveCondition = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InteractingObjectID, Type)
        if true == bHaveCondition then
          InteractingObjectSubModule:CallInteractingConditionFunction(InteractingObjectID, Type, "OnBreakOut")
        end
        local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_PickUp
        local bHaveCondition = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InteractingObjectID, Type)
        if true == bHaveCondition then
          _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:DropInteractingObject InteractingActor : %s, Condition: Capture_PickUp, trigger : OnBreakOut", tostring(InteractingObjectID))
          InteractingObjectSubModule:CallInteractingConditionFunction(InteractingObjectID, Type, "OnBreakOut")
        end
        local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_PickUpEnd
        local bHaveCondition = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InteractingObjectID, Type)
        if true == bHaveCondition then
          _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:DropInteractingObject InteractingActor : %s, Condition: Capture_PickUpEnd, trigger : OnBreakOut", tostring(InteractingObjectID))
          InteractingObjectSubModule:CallInteractingConditionFunction(InteractingObjectID, Type, "OnBreakOut")
        end
        local Type = InteractingObjectSubModule.SubModuleConfig.ConditionType.Capture_HoldingRelease
        local bCanDrop = InteractingObjectSubModule:CheckInteractingObjectContainsCondition(InteractingObjectID, Type)
        if true == bCanDrop then
          _SP.Logger.LogWithGFrameNumber("s_BW_Foc_CaptureSystem:DropInteractingObject InteractingActor : %s, Condition: Capture_HoldingRelease, trigger : OnHoldingRelease", tostring(InteractingObjectID))
          InteractingObjectSubModule:CallInteractingConditionFunction(InteractingObjectID, Type, "OnHoldingRelease")
        end
      end
    end
  end
end

return s_BW_Foc_CaptureSystem
