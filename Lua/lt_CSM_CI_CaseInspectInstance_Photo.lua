local lt_CSM_CI_CaseInspectInstance_Photo = _SP.MakeClass("Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance")

function lt_CSM_CI_CaseInspectInstance_Photo:Construct()
  self.GamepadSwitchItemInterval = 0.2
  self.GamepadSwitchItemTimer = 0
  self.ObjectOrderList = {}
  for id, value in pairs(self.ObjectToClueMap) do
    value.IsPreSelected = false
    self.ObjectOrderList[#self.ObjectOrderList + 1] = id
  end
  table.sort(self.ObjectOrderList)
end

function lt_CSM_CI_CaseInspectInstance_Photo:StartInspect()
  _SP.Logger.Log(string.format("[CIS][Lifecycle] PhotoStart CI=%s Puzzle=%s Layer=%s ObjectCount=%d", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), #self.ObjectOrderList))
  self:StartInspect_Base()
  local bInitCameraSuccess = self.PuzzleInstance:ExecuteCommonFuncEvent(self.EventName.InitCamera)
  _SP.Logger.Log(string.format("[CIS][Camera] PhotoInitCamera CI=%s Puzzle=%s Result=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(bInitCameraSuccess)))
  self.CurrentHoverItem = nil
  self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
  self.AllClueCollected = false
  for _, ClueData in pairs(self.ClueDataList) do
    ClueData.bCollected = false
  end
  self.CurrentCursorX = 0
  self.CurrentCursorY = 0
end

function lt_CSM_CI_CaseInspectInstance_Photo:EndInspect(bIsSuccess)
  _SP.Logger.Log(string.format("[CIS][Lifecycle] PhotoEnd CI=%s Puzzle=%s Layer=%s Result=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(bIsSuccess)))
  self.CurrentHoverItem = nil
  self:EndInspect_Base(bIsSuccess)
  if self.bSettlementCameraApplied ~= true then
    _SP.CameraSystem:DeactiveGameplayCameraMode()
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:ApplySettlementCameraState()
  _SP.CameraSystem:DeactiveGameplayCameraMode()
  _SP.Logger.Log(string.format("[CIS][Camera] SettlementCameraSwitch CI=%s Puzzle=%s Step=DeactiveGameplayCameraMode", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
end

function lt_CSM_CI_CaseInspectInstance_Photo:FinishCaseInspectAfterGameSystemDeActive()
  _SP.Logger.Log(string.format("[CIS][Cleanup] PhotoFinishAfterDeActive CI=%s Puzzle=%s Layer=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
  self:FinishCaseInspectAfterGameSystemDeActive_Base()
  _SP.CameraSystem:DeactiveGameplayCameraMode()
end

function lt_CSM_CI_CaseInspectInstance_Photo:OnFastTick(DeltaTime)
  if self.bPuzzleInstanceReady == false then
    return
  end
  if self:IsPreFinish() then
    return
  end
  self:CheckCurrentHoverItem(DeltaTime)
end

function lt_CSM_CI_CaseInspectInstance_Photo:CheckCurrentHoverItem(DeltaTime)
  if self.CurrentLayer ~= self.LayerType.Normal then
    return
  end
  local NeedDebugDraw = false
  if 1 == self.OwnedSystem.CurrentInputDeviceType then
    local Pos = _SP.BaseType.FVector2D:new(self.OwnedSystem.CurrentMouseX, self.OwnedSystem.CurrentMouseY)
    local ret, ItemID, Transform, Distance = UE.USPGameTraceSystem.LuaFocusConstantFireFromTargetPositionTraceSingle(_SP.GetWorld(), 10000, _SP.TypeConversion.toUEVector2D(Pos), NeedDebugDraw)
    local HoverItem = self.PuzzleInstance:FindPuzzleObjectByInteractingObjectInstanceID(ItemID)
    self:UpdateHoverItem(HoverItem)
  elseif 2 == self.OwnedSystem.CurrentInputDeviceType then
    self.GamepadSwitchItemTimer = self.GamepadSwitchItemTimer + DeltaTime
    if self.GamepadSwitchItemTimer > self.GamepadSwitchItemInterval then
      self.GamepadSwitchItemTimer = 0
      local MoveThreshold = math.abs(self.OwnedSystem.MoveValue.X) > 0.2
      if true == MoveThreshold then
        local bOrder = self.OwnedSystem.MoveValue.X > 0
        local NextID = self:GetNextPreSelectItemID(bOrder)
        local NextHoverItem = self.PuzzleInstance.PuzzleObjects[NextID]
        self:UpdateHoverItem(NextHoverItem)
      end
    end
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:UpdateHoverItem(NewHoverItem)
  if self.CurrentHoverItem == NewHoverItem then
    return
  end
  local OldObjectID = self.CurrentHoverItem and self.CurrentHoverItem:GetObjectID() or nil
  local NewObjectID = NewHoverItem and NewHoverItem:GetObjectID() or nil
  if self.CurrentHoverItem ~= nil then
    local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(self.CurrentHoverItem, self.LogicKey.CancelPreSelect)
    _SP.Logger.Log(string.format("[CIS][Input] PhotoCancelPreSelect CI=%s Puzzle=%s Object=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(OldObjectID), tostring(bExist), tostring(bSuccess)))
  end
  self:UpdatePreSelectItem(NewHoverItem)
  if self.CurrentHoverItem ~= nil then
    local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(self.CurrentHoverItem, self.LogicKey.PreSelect)
    _SP.Logger.Log(string.format("[CIS][Input] PhotoPreSelect CI=%s Puzzle=%s OldObject=%s NewObject=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(OldObjectID), tostring(NewObjectID), tostring(bExist), tostring(bSuccess)))
  else
    _SP.Logger.Log(string.format("[CIS][Input] PhotoHoverCleared CI=%s Puzzle=%s OldObject=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(OldObjectID)))
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:UpdatePreSelectItem(ObjectHandle)
  self.CurrentHoverItem = ObjectHandle
  local ObjectID
  if self.CurrentHoverItem ~= nil then
    ObjectID = self.CurrentHoverItem:GetObjectID()
  end
  for id, value in pairs(self.ObjectToClueMap) do
    if id == ObjectID then
      value.IsPreSelected = true
    else
      value.IsPreSelected = false
    end
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:GetNextPreSelectItemID(bOrder)
  local CurrentPreSelectedID
  for id, value in pairs(self.ObjectToClueMap) do
    if value.IsPreSelected == true then
      CurrentPreSelectedID = id
      break
    end
  end
  if nil == CurrentPreSelectedID and #self.ObjectOrderList > 0 then
    return self.ObjectOrderList[1]
  end
  if nil ~= CurrentPreSelectedID then
    for index, value in ipairs(self.ObjectOrderList) do
      if value == CurrentPreSelectedID then
        if true == bOrder then
          if index + 1 <= #self.ObjectOrderList then
            return self.ObjectOrderList[index + 1]
          else
            return self.ObjectOrderList[1]
          end
        elseif index - 1 >= 1 then
          return self.ObjectOrderList[index - 1]
        else
          return self.ObjectOrderList[#self.ObjectOrderList]
        end
      end
    end
  end
  return nil
end

function lt_CSM_CI_CaseInspectInstance_Photo:OnClick(ItemID)
  if self:IsPreFinish() then
    _SP.Logger.Log(string.format("[CIS][Input] PhotoClickRejected CI=%s Puzzle=%s Layer=%s Reason=PreFinish", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  if 1 == self.OwnedSystem.CurrentInputDeviceType or 3 == self.OwnedSystem.CurrentInputDeviceType then
    local NeedDebugDraw = false
    local Pos
    Pos = _SP.BaseType.FVector2D:new(self.OwnedSystem.CurrentMouseX, self.OwnedSystem.CurrentMouseY)
    if nil == Pos then
      _SP.Logger.LogError(string.format("[CIS][Input] PhotoClickRejected CI=%s Puzzle=%s Layer=%s Device=%s Reason=CursorPositionNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.OwnedSystem.CurrentInputDeviceType)))
      return
    end
    local ret, ItemID, Transform, Distance = UE.USPGameTraceSystem.LuaFocusConstantFireFromTargetPositionTraceSingle(_SP.GetWorld(), 10000, _SP.TypeConversion.toUEVector2D(Pos), NeedDebugDraw)
    local ClickItem = self.PuzzleInstance:FindPuzzleObjectByInteractingObjectInstanceID(ItemID)
    _SP.Logger.Log(string.format("[CIS][Input] PhotoTrace CI=%s Puzzle=%s Layer=%s Device=%s Pos=%s Result=%s Item=%s Distance=%s ObjectFound=%s Transform=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.OwnedSystem.CurrentInputDeviceType), Pos and string.format("(%.2f,%.2f)", Pos.x, Pos.y) or "nil", tostring(ret), tostring(ItemID), tostring(Distance), tostring(nil ~= ClickItem), tostring(Transform)))
    self:TryEnterInspectMode(ClickItem)
    self:TryOperateItem(ClickItem)
    self:TryExitInspectMode(ClickItem)
  elseif 2 == self.OwnedSystem.CurrentInputDeviceType then
    _SP.Logger.Log(string.format("[CIS][Input] PhotoGamepadClick CI=%s Puzzle=%s Layer=%s HoverObject=%s InspectObject=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.CurrentHoverItem and self.CurrentHoverItem:GetObjectID() or nil), tostring(self.InspectItem and self.InspectItem:GetObjectID() or nil)))
    if self.CurrentLayer == self.LayerType.Normal then
      self:TryEnterInspectMode(self.CurrentHoverItem)
    elseif self.CurrentLayer == self.LayerType.InspectItem then
      self:TryOperateItem(self.InspectItem)
    end
  else
    _SP.Logger.LogWarn(string.format("[CIS][Input] PhotoClickRejected CI=%s Puzzle=%s Layer=%s Device=%s Reason=UnsupportedDevice", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.OwnedSystem.CurrentInputDeviceType)))
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:TryEnterInspectMode(Item)
  if self.CurrentLayer == self.LayerType.InspectItem then
    _SP.Logger.Log(string.format("[CIS][Input] PhotoEnterInspectRejected CI=%s Puzzle=%s Layer=%s Item=%s Reason=AlreadyInspecting", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(Item and Item:GetObjectID() or nil)))
    return
  end
  if nil == Item then
    _SP.Logger.LogWarn(string.format("[CIS][Input] PhotoEnterInspectRejected CI=%s Puzzle=%s Layer=%s Reason=ItemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  local OldLayer = self.CurrentLayer
  self.CurrentLayer = self.LayerType.InspectItem
  local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(Item, self.LogicKey.EnterInspectMode)
  _SP.Logger.Log(string.format("[CIS][Input] PhotoEnterInspect CI=%s Puzzle=%s Layer=%s->%s Item=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(OldLayer), tostring(self.CurrentLayer), tostring(Item:GetObjectID()), tostring(bExist), tostring(bSuccess)))
  self.InspectItem = Item
  self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
end

function lt_CSM_CI_CaseInspectInstance_Photo:TryExitInspectMode(Item)
  if self.CurrentLayer ~= self.LayerType.InspectItem then
    return
  end
  if self.InspectItem == nil then
    _SP.Logger.LogError(string.format("[CIS][Input] PhotoExitInspectRejected CI=%s Puzzle=%s Layer=%s Reason=InspectItemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  if nil == Item or Item:GetObjectID() ~= self.InspectItem:GetObjectID() then
    local InspectObjectID = self.InspectItem and self.InspectItem:GetObjectID() or nil
    local ClickObjectID = Item and Item:GetObjectID() or nil
    local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(self.InspectItem, self.LogicKey.ExitInspectMode)
    _SP.Logger.Log(string.format("[CIS][Input] PhotoExitInspect CI=%s Puzzle=%s Layer=%s InspectObject=%s ClickObject=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(InspectObjectID), tostring(ClickObjectID), tostring(bExist), tostring(bSuccess)))
    self.CurrentLayer = self.LayerType.Normal
    self.InspectItem = nil
    self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
  end
end

function lt_CSM_CI_CaseInspectInstance_Photo:TryOperateItem(Item)
  if self.CurrentLayer ~= self.LayerType.InspectItem then
    return
  end
  if self.InspectItem == nil then
    _SP.Logger.LogError(string.format("[CIS][Input] PhotoOperateRejected CI=%s Puzzle=%s Layer=%s Reason=InspectItemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  if nil == Item or Item:GetObjectID() ~= self.InspectItem:GetObjectID() then
    _SP.Logger.Log(string.format("[CIS][Input] PhotoOperateRejected CI=%s Puzzle=%s Layer=%s InspectObject=%s Item=%s Reason=ItemMismatch", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(self.InspectItem and self.InspectItem:GetObjectID() or nil), tostring(Item and Item:GetObjectID() or nil)))
    return
  end
  local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(Item, self.LogicKey.OperateItem)
  _SP.Logger.Log(string.format("[CIS][Input] PhotoOperate CI=%s Puzzle=%s Layer=%s Item=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(Item:GetObjectID()), tostring(bExist), tostring(bSuccess)))
end

function lt_CSM_CI_CaseInspectInstance_Photo:GetCurrentUIState()
  if self.CurrentLayer == self.LayerType.Normal then
    return self.UIStateType.SelectFile
  elseif self.CurrentLayer == self.LayerType.InspectItem then
    return self.UIStateType.ViewPhoto
  end
  return self.UIStateType.None
end

function lt_CSM_CI_CaseInspectInstance_Photo:AcquireClue(ClueID)
  local AllClueCollected = true
  local RemainingClueIDList = {}
  for _, ClueData in pairs(self.ClueDataList) do
    if ClueData.bCollected == false then
      AllClueCollected = false
      RemainingClueIDList[#RemainingClueIDList + 1] = tostring(ClueData.ID)
    end
  end
  table.sort(RemainingClueIDList)
  self.AllClueCollected = AllClueCollected
  _SP.Logger.Log(string.format("[CIS][ClueData] PhotoAcquireResult CI=%s Puzzle=%s Layer=%s Clue=%s AllCollected=%s Remaining=[%s]", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ClueID), tostring(self.AllClueCollected), table.concat(RemainingClueIDList, ",")))
end

function lt_CSM_CI_CaseInspectInstance_Photo:IsPreFinish()
  return self.AllClueCollected and self.CurrentLayer == self.LayerType.Normal
end

function lt_CSM_CI_CaseInspectInstance_Photo:UpdateCursorPos(Pos)
end

function lt_CSM_CI_CaseInspectInstance_Photo:TouchStart(Pos)
end

return lt_CSM_CI_CaseInspectInstance_Photo
