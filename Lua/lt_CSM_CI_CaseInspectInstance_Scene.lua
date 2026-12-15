local lt_CSM_CI_CaseInspectInstance_Scene = _SP.MakeClass("Module/CommonSubModule/SubModule_CaseInspect/ModuleSystem/Instance/lt_CSM_CI_CaseInspectInstance")

local function GetTableCount(Data)
  local Count = 0
  for _ in pairs(Data or {}) do
    Count = Count + 1
  end
  return Count
end

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value > -math.huge and Value < math.huge
end

local function IsFiniteCameraTransform(Transform)
  return nil ~= Transform and IsFiniteNumber(Transform.Translation.X) and IsFiniteNumber(Transform.Translation.Y) and IsFiniteNumber(Transform.Translation.Z) and IsFiniteNumber(Transform.Rotation.X) and IsFiniteNumber(Transform.Rotation.Y) and IsFiniteNumber(Transform.Rotation.Z) and IsFiniteNumber(Transform.Rotation.W)
end

local function GetSceneContext(Instance)
  if nil == Instance or nil == Instance.TemplateData then
    return "CI=nil Layer=nil"
  end
  return string.format("CI=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.CurrentLayer))
end

function lt_CSM_CI_CaseInspectInstance_Scene:Construct()
  self.AlternateLightSourceSystem = nil
  self.bAlternateLightStarted = false
  self.EnterPlaneSettlementCameraState = nil
  self.NormalModeClueList = {}
  self.LastClueShownState = {}
  self.bClueListErrorLogged = false
  self.InspectItemClueMap = {}
  for ObjectID, ObjectClueData in pairs(self.ObjectToClueMap) do
    if 1 == #ObjectClueData.ClueList then
      local ClueData = self.ClueDataList[ObjectClueData.ClueList[1]]
      self.InspectItemClueMap[ObjectID] = {}
      if nil ~= ClueData then
        self.NormalModeClueList[#self.NormalModeClueList + 1] = ClueData
        self.InspectItemClueMap[ObjectID][1] = ClueData
      else
        _SP.Logger.LogError(string.format("[CIIS][ClueData] SceneClueMissing CI=%s Puzzle=%s Object=%s Clue=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(ObjectID), tostring(ObjectClueData.ClueList[1])))
      end
    elseif #ObjectClueData.ClueList > 1 then
      local ObjectClueDataForUI = self.ClueDataList[ObjectID]
      if nil ~= ObjectClueDataForUI then
        self.NormalModeClueList[#self.NormalModeClueList + 1] = ObjectClueDataForUI
      else
        _SP.Logger.LogError(string.format("[CIIS][ClueData] SceneObjectClueMissing CI=%s Puzzle=%s Object=%s ChildClueCount=%d", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(ObjectID), #ObjectClueData.ClueList))
      end
      self.InspectItemClueMap[ObjectID] = {}
      for _, ClueID in pairs(ObjectClueData.ClueList) do
        if ClueID ~= ObjectClueData.ID then
          local ClueData = self.ClueDataList[ClueID]
          if nil ~= ClueData then
            self.InspectItemClueMap[ObjectID][#self.InspectItemClueMap[ObjectID] + 1] = ClueData
          else
            _SP.Logger.LogError(string.format("[CIIS][ClueData] SceneChildClueMissing CI=%s Puzzle=%s Object=%s Clue=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(ObjectID), tostring(ClueID)))
          end
        end
      end
    end
  end
  
  local function SortByID(a, b)
    return a.ID < b.ID
  end
  
  table.sort(self.NormalModeClueList, SortByID)
  for _, ClueList in pairs(self.InspectItemClueMap) do
    table.sort(ClueList, SortByID)
  end
  self.InspectItem = nil
  self.InspectItemLogicKeyHandle = nil
  self.PuzzleObjectStateChangeHandle = nil
  self.PendingExitPuzzleObjectID = nil
  self.PendingExitObjectState = nil
  _SP.Logger.Log(string.format("[CIIS][ClueData] SceneListsBuilt CI=%s Puzzle=%s NormalClues=%d InspectObjects=%d", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), #self.NormalModeClueList, GetTableCount(self.InspectItemClueMap)))
end

function lt_CSM_CI_CaseInspectInstance_Scene:CaptureEnterPlaneCameraState()
  self.EnterPlaneSettlementCameraState = nil
  if nil == self.PuzzleInstance or nil == self.PuzzleInstance.GetCommonFuncEvent then
    _SP.Logger.LogWarn(string.format("[CIIS][Camera] Capture enter plane camera state skipped %s Reason=PuzzleInstanceMissing", GetSceneContext(self)))
    return false
  end
  local EventData = self.PuzzleInstance:GetCommonFuncEvent(self.EventName.InitCamera)
  if nil == EventData or EventData.type ~= UE.ESPPuzzleCommonFuncType.SetCamera then
    _SP.Logger.LogWarn(string.format("[CIIS][Camera] Capture enter plane camera state skipped %s Reason=InitCameraEventMissing", GetSceneContext(self)))
    return false
  end
  local ParameterList = _SP.SPUtil.split(EventData.parameter or "", "#")
  if 7 ~= #ParameterList or tonumber(ParameterList[1]) ~= UE.ESPPuzzleCameraMode.EnterPlane then
    _SP.Logger.LogWarn(string.format("[CIIS][Camera] Capture enter plane camera state skipped %s Reason=InitCameraIsNotEnterPlane", GetSceneContext(self)))
    return false
  end
  local PuzzleCommonFunc = self.PuzzleInstance.ParentSubModule and self.PuzzleInstance.ParentSubModule.SubSystems and self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleCommonFunc
  if nil == PuzzleCommonFunc or nil == PuzzleCommonFunc.GetTransformFromParameter then
    _SP.Logger.LogWarn(string.format("[CIIS][Camera] Capture enter plane camera state skipped %s Reason=PuzzleCommonFuncMissing", GetSceneContext(self)))
    return false
  end
  local bParsed, EndTransform = pcall(PuzzleCommonFunc.GetTransformFromParameter, PuzzleCommonFunc, self.PuzzleInstance, ParameterList[3])
  local EndFOV = tonumber(ParameterList[5])
  if not (bParsed and IsFiniteCameraTransform(EndTransform)) or not IsFiniteNumber(EndFOV) then
    _SP.Logger.LogWarn(string.format("[CIIS][Camera] Capture enter plane camera state skipped %s Reason=EndCameraDataInvalid", GetSceneContext(self)))
    return false
  end
  self.EnterPlaneSettlementCameraState = {Transform = EndTransform, FOV = EndFOV}
  _SP.Logger.Log(string.format("[CIIS][Camera] Capture enter plane camera state %s EndFOV=%s", GetSceneContext(self), tostring(EndFOV)))
  return true, ParameterList, PuzzleCommonFunc
end

function lt_CSM_CI_CaseInspectInstance_Scene:BuildCameraByPointsParams(ParameterList, PuzzleCommonFunc)
  local bParsed, StartTransform = pcall(PuzzleCommonFunc.GetTransformFromParameter, PuzzleCommonFunc, self.PuzzleInstance, ParameterList[2])
  local StartFOV = tonumber(ParameterList[4])
  local MoveTime = tonumber(ParameterList[6])
  if not (bParsed and IsFiniteCameraTransform(StartTransform) and IsFiniteNumber(StartFOV) and not (StartFOV <= 0) and not (StartFOV >= 180) and IsFiniteNumber(MoveTime)) or MoveTime < 0 then
    return false, "StartCameraDataInvalid"
  end
  local CameraState = self.EnterPlaneSettlementCameraState
  local Center = CameraState.Transform.Translation
  local PlaneNormal = CameraState.Transform.Rotation:GetForwardVector()
  local EndFOV = math.max(5, math.min(170, CameraState.FOV))
  if not (IsFiniteNumber(PlaneNormal.X) and IsFiniteNumber(PlaneNormal.Y) and IsFiniteNumber(PlaneNormal.Z)) or PlaneNormal.X * PlaneNormal.X + PlaneNormal.Y * PlaneNormal.Y + PlaneNormal.Z * PlaneNormal.Z <= 1.0E-8 then
    return false, "PlaneNormalInvalid"
  end
  local ConfigTable = self.OwnedSystem and self.OwnedSystem.CaseInspectConfigTable
  local MarginKeys = {
    "CameraMoveRangeMarginL",
    "CameraMoveRangeMarginR",
    "CameraMoveRangeMarginB",
    "CameraMoveRangeMarginT"
  }
  local Margins = {}
  for Index, Key in ipairs(MarginKeys) do
    local Value = ConfigTable and tonumber(ConfigTable[Key])
    if not IsFiniteNumber(Value) or Value < 0 or Value > 0.5 then
      return false, "MarginInvalid:" .. Key
    end
    Margins[Index] = Value
  end
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  if not (nil ~= ViewportSize and IsFiniteNumber(ViewportSize.X) and IsFiniteNumber(ViewportSize.Y)) or ViewportSize.X <= 0 or ViewportSize.Y <= 0 then
    return false, "ViewportInvalid"
  end
  if self.bPuzzleInstanceReady == false or nil == self.PuzzleInstance.PuzzleObjects then
    return false, "PuzzleObjectsNotReady"
  end
  for _, ObjectData in pairs(self.ObjectToClueMap) do
    local PuzzleObject = self.PuzzleInstance.PuzzleObjects[ObjectData.ID]
    if nil == PuzzleObject or nil == PuzzleObject:GetTransform() then
      return false, "ClueObjectTransformMissing:" .. tostring(ObjectData.ID)
    end
  end
  self:UpdateClueLocationAndRotation()
  local VisiblePoints = UE.TArray(UE.FVector(0, 0, 0))
  local PointCount, FrontPointCount = 0, 0
  for _, ClueData in pairs(self.ClueDataList) do
    local Location = ClueData.ClueLocation
    if not (nil ~= Location and IsFiniteNumber(Location.x) and IsFiniteNumber(Location.y)) or not IsFiniteNumber(Location.z) then
      return false, "ClueLocationInvalid:" .. tostring(ClueData.ID)
    end
    VisiblePoints:Add(_SP.TypeConversion.toUEVector(Location))
    PointCount = PointCount + 1
    local Depth = (Location.x - Center.X) * PlaneNormal.X + (Location.y - Center.Y) * PlaneNormal.Y + (Location.z - Center.Z) * PlaneNormal.Z
    if IsFiniteNumber(Depth) and Depth > 0 then
      FrontPointCount = FrontPointCount + 1
    end
  end
  if 0 == FrontPointCount then
    return false, "NoFrontCluePoints"
  end
  local EndRotation = UE.UKismetMathLibrary.MakeRotFromXZ(PlaneNormal, UE.FVector(0, 0, 1))
  local SettlementTransform = _SP.TypeConversion.NewTransformX(Center, EndRotation)
  return {
    StartTransform = StartTransform,
    StartFOV = StartFOV,
    Center = Center,
    PlaneNormal = PlaneNormal,
    EndFOV = EndFOV,
    MoveTime = MoveTime,
    VisiblePoints = VisiblePoints,
    MarginLeft = Margins[1],
    MarginRight = Margins[2],
    MarginBottom = Margins[3],
    MarginTop = Margins[4],
    SettlementTransform = SettlementTransform,
    PointCount = PointCount,
    FrontPointCount = FrontPointCount
  }
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetCameraCanMoveByPointsParams()
  local PreviousCameraState = self.EnterPlaneSettlementCameraState
  local bCaptured, ParameterList, PuzzleCommonFunc = self:CaptureEnterPlaneCameraState()
  if not bCaptured then
    self.EnterPlaneSettlementCameraState = PreviousCameraState
    return nil
  end
  local Params = self:BuildCameraByPointsParams(ParameterList, PuzzleCommonFunc)
  self.EnterPlaneSettlementCameraState = PreviousCameraState
  if nil == Params or false == Params then
    return nil
  end
  return Params
end

function lt_CSM_CI_CaseInspectInstance_Scene:TryInitializeCameraByPoints(ParameterList, PuzzleCommonFunc)
  local Params, Reason = self:BuildCameraByPointsParams(ParameterList, PuzzleCommonFunc)
  if nil == Params or false == Params then
    return false, Reason
  end
  _SP.CameraSystem:ActiveGameplayCameraMode_ByPoints(Params.StartTransform, Params.StartFOV, Params.Center, Params.PlaneNormal, Params.EndFOV, Params.MoveTime, Params.VisiblePoints, Params.MarginLeft, Params.MarginRight, Params.MarginBottom, Params.MarginTop, 100, 1, 0.5, false)
  self.EnterPlaneSettlementCameraState = {
    Transform = Params.SettlementTransform,
    FOV = Params.EndFOV
  }
  _SP.Logger.Log(string.format("[CIIS]:Try initialize camera by points requested %s Points=%d FrontPoints=%d MarginsL/R/B/T=%s/%s/%s/%s", GetSceneContext(self), Params.PointCount, Params.FrontPointCount, tostring(Params.MarginLeft), tostring(Params.MarginRight), tostring(Params.MarginBottom), tostring(Params.MarginTop)))
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:IsAlternateLightEnabled()
  if self.TemplateData == nil or self.TemplateData.bUseAlternateLightSource ~= true then
    return false
  end
  local CaseInspectType = _SP.DataManager.DataEnumTypeConfig.CaseInspectType
  if nil == CaseInspectType or self:GetCaseInspectType() ~= CaseInspectType.Scene then
    return false
  end
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetAlternateLightSourceSystem()
  if self.AlternateLightSourceSystem ~= nil then
    return self.AlternateLightSourceSystem
  end
  local OwnedSystem = self.OwnedSystem
  if nil ~= OwnedSystem and nil ~= OwnedSystem.ParentSubModule and nil ~= OwnedSystem.ParentSubModule.GetSubModuleSystem then
    self.AlternateLightSourceSystem = OwnedSystem.ParentSubModule:GetSubModuleSystem("AlternateLightSourceSystem")
  end
  return self.AlternateLightSourceSystem
end

function lt_CSM_CI_CaseInspectInstance_Scene:BeginAlternateLight()
  if self:IsAlternateLightEnabled() ~= true then
    _SP.Logger.Log("[CIIS]:als is not allowed")
    return false
  end
  local AlternateLightSystem = self:GetAlternateLightSourceSystem()
  if nil == AlternateLightSystem then
    _SP.Logger.LogWarn(string.format("[CIIS][ALS] SceneBegin ignored %s Reason=AlternateLightSourceSystemMissing", GetSceneContext(self)))
    return false
  end
  self.bAlternateLightStarted = true
  AlternateLightSystem:BeginInspectInstance(self)
  _SP.Logger.Log(string.format("[CIIS][ALS] SceneBegin %s", GetSceneContext(self)))
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:EndAlternateLight()
  if self.bAlternateLightStarted ~= true then
    return false
  end
  self.bAlternateLightStarted = false
  local AlternateLightSystem = self:GetAlternateLightSourceSystem()
  if nil ~= AlternateLightSystem then
    AlternateLightSystem:EndInspectInstance(self)
  end
  _SP.Logger.Log(string.format("[CIIS][ALS] SceneEnd %s", GetSceneContext(self)))
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:IsObjectLightEnabled()
  if self.TemplateData == nil or self.TemplateData.bUseObjectLight ~= true then
    return false
  end
  local CaseInspectType = _SP.DataManager.DataEnumTypeConfig.CaseInspectType
  if nil == CaseInspectType or self:GetCaseInspectType() ~= CaseInspectType.Scene then
    return false
  end
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetObjectLightSystem()
  if self.ObjectLightSystem ~= nil then
    return self.ObjectLightSystem
  end
  local OwnedSystem = self.OwnedSystem
  if nil ~= OwnedSystem and nil ~= OwnedSystem.ParentSubModule and nil ~= OwnedSystem.ParentSubModule.GetSubModuleSystem then
    self.ObjectLightSystem = OwnedSystem.ParentSubModule:GetSubModuleSystem("ObjectLightSystem")
  end
  return self.ObjectLightSystem
end

function lt_CSM_CI_CaseInspectInstance_Scene:BeginObjectLight()
  if self:IsObjectLightEnabled() ~= true then
    _SP.Logger.Log("[CIIS]:object light is not allowed")
    return false
  end
  local ObjectLightSystem = self:GetObjectLightSystem()
  if nil == ObjectLightSystem then
    _SP.Logger.LogWarn(string.format("[CIIS][OL] SceneBegin ignored %s Reason=ObjectLightSystemMissing", GetSceneContext(self)))
    return false
  end
  self.bObjectLightStarted = true
  ObjectLightSystem:BeginInspectInstance(self)
  _SP.Logger.Log(string.format("[CIIS][OL] SceneBegin %s", GetSceneContext(self)))
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:EndObjectLight()
  if self.bObjectLightStarted ~= true then
    return false
  end
  self.bObjectLightStarted = false
  local ObjectLightSystem = self:GetObjectLightSystem()
  if nil ~= ObjectLightSystem then
    ObjectLightSystem:EndInspectInstance(self)
  end
  _SP.Logger.Log(string.format("[CIIS][OL] SceneEnd %s", GetSceneContext(self)))
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:OpenObjectLight()
  if self.bObjectLightStarted ~= true then
    return false
  end
  local ObjectLightSystem = self:GetObjectLightSystem()
  if nil == ObjectLightSystem then
    return false
  end
  return ObjectLightSystem:OpenLight()
end

function lt_CSM_CI_CaseInspectInstance_Scene:CloseObjectLight()
  if self.bObjectLightStarted ~= true then
    return false
  end
  local ObjectLightSystem = self:GetObjectLightSystem()
  if nil == ObjectLightSystem then
    return false
  end
  return ObjectLightSystem:CloseLight()
end

function lt_CSM_CI_CaseInspectInstance_Scene:SwitchAlternateLight()
  if self.bAlternateLightStarted ~= true then
    return false
  end
  local AlternateLightSystem = self:GetAlternateLightSourceSystem()
  if nil == AlternateLightSystem then
    return false
  end
  return AlternateLightSystem:SwitchALS(self.CurrentLayer)
end

function lt_CSM_CI_CaseInspectInstance_Scene:IsHiddenClueNotRevealed(ClueData)
  if self.bAlternateLightStarted ~= true or nil == ClueData or self.bIsAutomaticAcquireAllItemClues then
    return false
  end
  local AlternateLightSystem = self:GetAlternateLightSourceSystem()
  if nil == AlternateLightSystem then
    return false
  end
  if true ~= AlternateLightSystem:IsHiddenAlternateLightClue(ClueData) then
    return false
  end
  if true ~= AlternateLightSystem:IsClueRevealCompleted(ClueData.ID) then
    return true
  end
  return true ~= AlternateLightSystem:IsClueInteractReady(ClueData.ID)
end

function lt_CSM_CI_CaseInspectInstance_Scene:StartInspect()
  _SP.Logger.Log(string.format("[CIIS][Lifecycle] SceneStart CI=%s Puzzle=%s Layer=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
  self:StartInspect_Base()
  self.InspectItem = nil
  self.InspectItemLogicKeyHandle = nil
  self.LastClueShownState = {}
  if nil == self.PuzzleObjectStateChangeHandle then
    self.PuzzleObjectStateChangeHandle = self.PuzzleModule:RegisterPuzzleObjectStateChange(self, self.OnPuzzleObjectStateChange)
  end
  local bCaptured, ParameterList, PuzzleCommonFunc = self:CaptureEnterPlaneCameraState()
  local bCameraRequested, Reason = false, "InitCameraIsNotEnterPlane"
  if bCaptured then
    bCameraRequested, Reason = self:TryInitializeCameraByPoints(ParameterList, PuzzleCommonFunc)
  end
  if not bCameraRequested then
    _SP.Logger.LogWarn(string.format("[CIIS]:Start inspect camera by points fallback %s Reason=%s", GetSceneContext(self), tostring(Reason)))
    self.PuzzleInstance:ExecuteCommonFuncEvent(self.EventName.InitCamera)
  end
  self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
  self.AllClueCollected = false
  for _, ClueData in pairs(self.ClueDataList) do
    ClueData.bCollected = false
  end
  self.ItemMoveAndReboundSystem = self.OwnedSystem.ParentSubModule:GetSubModuleSystem("ItemMoveAndReboundSystem")
  if nil ~= self.ItemMoveAndReboundSystem then
    self.ItemMoveAndReboundSystem:AddMoveItem(self)
  end
  self:BeginAlternateLight()
  self:BeginObjectLight()
end

function lt_CSM_CI_CaseInspectInstance_Scene:EndInspect(bIsSuccess)
  _SP.Logger.Log(string.format("[CIIS][Lifecycle] SceneEnd CI=%s Puzzle=%s Layer=%s Result=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(bIsSuccess)))
  _SP.CameraSystem:DisableGamePlayInput(false)
  if bIsSuccess and self.bSettlementCameraApplied ~= true then
    self:ApplySettlementCameraState()
  end
  self:EndAlternateLight()
  self:EndObjectLight()
  self:UnregisterPuzzleObjectStateChange()
  self:EndInspect_Base(bIsSuccess)
  self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
  if self.ItemMoveAndReboundSystem ~= nil then
    self.ItemMoveAndReboundSystem:RemoveMoveItem(self)
  end
  self.InspectItem = nil
  self.InspectItemLogicKeyHandle = nil
end

function lt_CSM_CI_CaseInspectInstance_Scene:RestoreEnterPlaneCameraState()
  local CameraState = self.EnterPlaneSettlementCameraState
  if nil == CameraState then
    return false
  end
  _SP.CameraSystem:ActiveGameplayCameraModeSimple(CameraState.Transform, CameraState.FOV)
  _SP.CameraSystem:DisableGamePlayInput(false)
  self.CurrentPitchDelta = 0
  self.CurrentYawDelta = 0
  self.CurrentPitchSpeed = 0
  self.CurrentYawSpeed = 0
  _SP.CameraSystem:SetLittleGamePOVDeltaRot(0, 0, 0)
  self.bSettlementCameraApplied = true
  return true
end

function lt_CSM_CI_CaseInspectInstance_Scene:ApplySettlementCameraState()
  if self:RestoreEnterPlaneCameraState() then
    _SP.Logger.Log(string.format("[CIIS][Camera] Restore settlement enter plane camera %s Step=EndTransform", GetSceneContext(self)))
    return
  end
  _SP.CameraSystem:ForceSetControllableOrbLocation(0)
  self.bSettlementCameraApplied = true
  _SP.Logger.LogWarn(string.format("[CIIS][Camera] Restore settlement enter plane camera fallback %s Step=ForceSetOrbLocation0", GetSceneContext(self)))
end

function lt_CSM_CI_CaseInspectInstance_Scene:Destroy()
  self:EndAlternateLight()
  self:EndObjectLight()
  self:UnregisterPuzzleObjectStateChange()
  self:Destroy_Base()
end

function lt_CSM_CI_CaseInspectInstance_Scene:FinishCaseInspectAfterGameSystemDeActive()
  _SP.Logger.Log(string.format("[CIIS][Cleanup] SceneFinishAfterDeActive CI=%s Puzzle=%s Layer=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
  self:EndAlternateLight()
  self:EndObjectLight()
  self:FinishCaseInspectAfterGameSystemDeActive_Base()
  _SP.CameraSystem:DeactiveGameplayCameraMode()
end

function lt_CSM_CI_CaseInspectInstance_Scene:OnFastTick(DeltaTime)
  if self.bPuzzleInstanceReady == false then
    return
  end
  self:UpdateClueLocationAndRotation()
  if self.bAlternateLightStarted == true then
    local AlternateLightSystem = self:GetAlternateLightSourceSystem()
    if nil ~= AlternateLightSystem then
      AlternateLightSystem:Update(self, DeltaTime)
    end
  end
  if true ~= self.bSettlementCameraApplied then
    self:UpdateCameraMove()
    self:UpdateCameraWave(DeltaTime)
  end
  if nil ~= self.ItemMoveAndReboundSystem then
    self.ItemMoveAndReboundSystem:UpdateInspectItem(DeltaTime)
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:UpdateCameraMove()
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

function lt_CSM_CI_CaseInspectInstance_Scene:OnClick(ItemID)
  _SP.Logger.Log(string.format("[CIIS][Input] SceneClick CI=%s Puzzle=%s Layer=%s Item=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID)))
  if self.CurrentLayer == self.LayerType.InspectItem then
    self:TryAcquireItemClue(ItemID)
  else
    self:TryEnterInspectMode(ItemID)
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:TryEnterInspectMode(ItemID)
  if self.CurrentLayer ~= self.LayerType.Normal then
    _SP.Logger.Log(string.format("[CIIS][Input] SceneEnterInspectRejected CI=%s Puzzle=%s Layer=%s Item=%s Reason=WrongLayer", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID)))
    return
  end
  local ClueData = self.ClueDataList[ItemID]
  if nil == ClueData then
    _SP.Logger.LogWarn(string.format("[CIIS][Input] SceneEnterInspectRejected CI=%s Puzzle=%s Layer=%s Item=%s Reason=ClueNotFound", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID)))
    return
  end
  local LogicObject = self.PuzzleInstance.PuzzleObjects[ClueData.PuzzleObjectID]
  if nil == LogicObject then
    _SP.Logger.LogError(string.format("[CIIS][Input] SceneEnterInspectRejected CI=%s Puzzle=%s Layer=%s Item=%s PuzzleObject=%s Reason=LogicObjectNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), tostring(ClueData.PuzzleObjectID)))
    return
  end
  local bExistEnterInspectMode, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(LogicObject, self.LogicKey.EnterInspectMode)
  _SP.Logger.Log(string.format("[CIIS][Input] SceneEnterInspect CI=%s Puzzle=%s Layer=%s Item=%s PuzzleObject=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), tostring(ClueData.PuzzleObjectID), tostring(bExistEnterInspectMode), tostring(bSuccess)))
  if true == bExistEnterInspectMode and true == bSuccess then
    self.InspectItemLogicKeyHandle = nil
    if nil ~= self.ItemMoveAndReboundSystem then
      self.ItemMoveAndReboundSystem:ResetMoveAndReboundData()
    end
    self.CurrentLayer = self.LayerType.InspectItem
    self.InspectItem = LogicObject
    self:OpenObjectLight()
    self:SwitchAlternateLight()
    self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
    _SP.CameraSystem:DisableGamePlayInput(false)
    _SP.CameraSystem:DisableLittleGameModifyFOV()
    _SP.AudioUtil.PlayAudioAt2DSync(14053)
  elseif false == bExistEnterInspectMode then
    local bExistOperate, bOperateSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(LogicObject, self.LogicKey.OperateItem)
    _SP.Logger.Log(string.format("[CIIS][Input] SceneDirectAcquire CI=%s Puzzle=%s Item=%s PuzzleObject=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(ItemID), tostring(ClueData.PuzzleObjectID), tostring(bExistOperate), tostring(bOperateSuccess)))
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:TryAcquireItemClue(ItemID)
  if self.CurrentLayer ~= self.LayerType.InspectItem then
    return
  end
  local ClueData = self.ClueDataList[ItemID]
  if nil ~= ClueData and ClueData.bCollected ~= true then
    local LogicObject = self.PuzzleInstance.PuzzleObjects[ClueData.LogicObjectID]
    if nil ~= LogicObject then
      local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(LogicObject, self.LogicKey.OperateItem)
      _SP.Logger.Log(string.format("[CIIS][Input] SceneAcquire CI=%s Puzzle=%s Layer=%s Clue=%s LogicObject=%s EventExists=%s Success=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), tostring(ClueData.LogicObjectID), tostring(bExist), tostring(bSuccess)))
      return
    end
    _SP.Logger.LogError(string.format("[CIIS][Input] SceneAcquireRejected CI=%s Puzzle=%s Layer=%s Clue=%s LogicObject=%s Reason=LogicObjectNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID), tostring(ClueData.LogicObjectID)))
  elseif nil == ClueData then
    _SP.Logger.LogWarn(string.format("[CIIS][Input] SceneAcquireRejected CI=%s Puzzle=%s Layer=%s Clue=%s Reason=ClueNotFound", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID)))
  else
    _SP.Logger.Log(string.format("[CIIS][Input] SceneAcquireRejected CI=%s Puzzle=%s Layer=%s Clue=%s Reason=AlreadyCollected", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ItemID)))
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:TryExitInspectMode(ItemID)
  if self.CurrentLayer ~= self.LayerType.InspectItem then
    _SP.Logger.Log(string.format("[CIIS][Input] SceneExitInspectRejected CI=%s Puzzle=%s Layer=%s Reason=WrongLayer", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  if self.InspectItem == nil then
    _SP.Logger.LogError(string.format("[CIIS][Input] SceneExitInspectRejected CI=%s Puzzle=%s Layer=%s Reason=InspectItemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
    return
  end
  local ExitObject = self.InspectItem
  self.PendingExitPuzzleObjectID = ExitObject:GetObjectID()
  self.PendingExitObjectState = ExitObject:GetState()
  local bExistExitMode, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(ExitObject, self.LogicKey.ExitInspectMode)
  _SP.Logger.Log(string.format("[CIIS][Input] SceneExitInspect CI=%s Puzzle=%s Layer=%s Object=%s EventExists=%s Success=%s ObjectState=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ExitObject:GetObjectID()), tostring(bExistExitMode), tostring(bSuccess), tostring(self.PendingExitObjectState)))
  if true ~= bExistExitMode or true ~= bSuccess then
    self.PendingExitPuzzleObjectID = nil
    self.PendingExitObjectState = nil
  else
    self.CurrentLayer = self.LayerType.Normal
    self:CloseObjectLight()
    self:SwitchAlternateLight()
    _SP.AudioUtil.PlayAudioAt2DSync(14054)
    self.InspectItemLogicKeyHandle = nil
    if nil ~= self.ItemMoveAndReboundSystem then
      self.ItemMoveAndReboundSystem:ResetMoveAndReboundData()
    end
    _SP.CameraSystem:DisableGamePlayInput(true)
    self.OwnedSystem.OnUIStateChange:ExecuteIfBind(self:GetCurrentUIState())
    local InspectObjectID = ExitObject:GetObjectID()
    local AllCollected = self:IsObjectClueAllCollected(InspectObjectID)
    local ClueObject = self.ClueDataList[InspectObjectID]
    if nil ~= ClueObject and ClueObject.bCollected ~= AllCollected then
      ClueObject.bCollected = AllCollected
      self:AcquireClue(InspectObjectID)
      self.OwnedSystem.OnClueDataChange:ExecuteIfBind(InspectObjectID)
    end
    self.InspectItem = nil
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:OnPuzzleObjectStateChange(PuzzleID, PuzzleObjectID, InstanceID, LastState, CurrentState)
  if self.PendingExitPuzzleObjectID == nil then
    return
  end
  if nil == self.PuzzleInstance or PuzzleID ~= self.PuzzleInstance.PuzzleID or PuzzleObjectID ~= self.PendingExitPuzzleObjectID then
    return
  end
  if LastState ~= self.PendingExitObjectState or CurrentState == self.PendingExitObjectState then
    return
  end
  _SP.Logger.Log(string.format("[CIIS][Puzzle] SceneObjectStateChanged CI=%s Puzzle=%s Object=%s Instance=%s State=%s->%s Action=DeactivateDOF", tostring(self.TemplateData.ID), tostring(PuzzleID), tostring(PuzzleObjectID), tostring(InstanceID), tostring(LastState), tostring(CurrentState)))
  self.PuzzleModule:DeactivateDepthOfField()
  self.PendingExitPuzzleObjectID = nil
  self.PendingExitObjectState = nil
end

function lt_CSM_CI_CaseInspectInstance_Scene:UnregisterPuzzleObjectStateChange()
  if self.PuzzleObjectStateChangeHandle ~= nil and nil ~= self.PuzzleModule then
    self.PuzzleModule:UnregisterPuzzleObjectStateChange(self.PuzzleObjectStateChangeHandle)
    self.PuzzleObjectStateChangeHandle = nil
  end
  self.PendingExitPuzzleObjectID = nil
  self.PendingExitObjectState = nil
end

function lt_CSM_CI_CaseInspectInstance_Scene:AcquireClue(ClueID)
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
  _SP.Logger.Log(string.format("[CIIS][ClueData] SceneAcquireResult CI=%s Puzzle=%s Layer=%s Clue=%s AllCollected=%s Remaining=[%s]", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ClueID), tostring(self.AllClueCollected), table.concat(RemainingClueIDList, ",")))
  if self.AllClueCollected then
    _SP.CameraSystem:DisableGamePlayInput(false)
  end
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetCurrentUIState()
  if self.CurrentLayer == self.LayerType.Normal then
    return self.UIStateType.InvestigateScene
  elseif self.CurrentLayer == self.LayerType.InspectItem then
    return self.UIStateType.InspectItem
  elseif self.CurrentLayer == self.LayerType.Settlement then
    return self.UIStateType.Settlement
  end
  return self.UIStateType.None
end

function lt_CSM_CI_CaseInspectInstance_Scene:IsCrosshairCanInteract()
  return false
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetShownClueIDList()
  local ShownIDList = {}
  local CurrentClueList = self:GetCurrentClueList()
  for _, ClueData in pairs(CurrentClueList) do
    local bShown = false
    local Reason = "FacingAway"
    local DotValue
    if self:IsHiddenClueNotRevealed(ClueData) then
      bShown = false
      Reason = "HiddenAlternateLight"
    elseif ClueData.ClueForwardVector == nil then
      bShown = true
      Reason = "NoForwardVector"
    elseif self.CurrentLayer == self.LayerType.Normal or self.CurrentLayer == self.LayerType.Settlement then
      bShown = true
      Reason = "LayerDefault"
    elseif nil == ClueData.ClueLocation then
      Reason = "ClueLocationNil"
    else
      local ClueLoc = ClueData.ClueLocation
      local X, Y, Z, _ = _SP.CameraSystem:GetCameraLocationRotation()
      local CameraLoc = _SP.BaseType.FVector:new(X, Y, Z)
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
      _SP.Logger.Log(string.format("[CIIS][ClueVisibility] Changed CI=%s Puzzle=%s Layer=%s Clue=%s Shown=%s Reason=%s Dot=%s Threshold=%.4f Location=%s Forward=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ClueData.ID), tostring(bShown), Reason, DotValue and string.format("%.4f", DotValue) or "nil", self.ThresholdCosValue, ClueData.ClueLocation and string.format("(%.2f,%.2f,%.2f)", ClueData.ClueLocation.x, ClueData.ClueLocation.y, ClueData.ClueLocation.z) or "nil", ClueData.ClueForwardVector and string.format("(%.3f,%.3f,%.3f)", ClueData.ClueForwardVector.x, ClueData.ClueForwardVector.y, ClueData.ClueForwardVector.z) or "nil"))
    end
  end
  return ShownIDList
end

function lt_CSM_CI_CaseInspectInstance_Scene:GetCurrentClueList()
  if self.CurrentLayer == self.LayerType.Normal or self.CurrentLayer == self.LayerType.Settlement then
    return self.NormalModeClueList
  elseif self.CurrentLayer == self.LayerType.InspectItem then
    if self.InspectItem == nil then
      if not self.bClueListErrorLogged then
        self.bClueListErrorLogged = true
        _SP.Logger.LogError(string.format("[CIIS][ClueData] SceneGetClueListFailed CI=%s Puzzle=%s Layer=%s Reason=InspectItemNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer)))
      end
      return {}
    end
    local ObjectID = self.InspectItem:GetObjectID()
    local ClueList = self.InspectItemClueMap[ObjectID]
    if nil == ClueList then
      if not self.bClueListErrorLogged then
        self.bClueListErrorLogged = true
        _SP.Logger.LogError(string.format("[CIIS][ClueData] SceneGetClueListFailed CI=%s Puzzle=%s Layer=%s Object=%s Reason=ObjectMappingMissing", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.CurrentLayer), tostring(ObjectID)))
      end
      return {}
    end
    self.bClueListErrorLogged = false
    return ClueList
  end
  return {}
end

return lt_CSM_CI_CaseInspectInstance_Scene
