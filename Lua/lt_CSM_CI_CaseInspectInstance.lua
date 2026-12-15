local lt_CSM_CI_CaseInspectInstance = {}
local SettlementFPreloadState = {
  None = 0,
  Loading = 1,
  Ready = 2,
  Invalid = 3
}
local AutoAcquireScenarioPlaybackSuppressionReason = "CaseInspectAutoAcquire"
local SettlementTransitionState = {
  None = 0,
  WaitingClueAnim = 1,
  FadingIn = 2,
  FadingOut = 3
}
local SettlementTransitionDefaultFadeInTime = 0.3
local SettlementTransitionDefaultFadeOutTime = 0.3
local SettlementTransitionDefaultClueAnimWaitTimeout = 2.0
local SettlementTransitionClueAnimGraceTime = 0.1
local SettlementTransitionPendingClueValidTime = 2.0

local function GetTableCount(Data)
  local Count = 0
  for _ in pairs(Data or {}) do
    Count = Count + 1
  end
  return Count
end

local function GetSortedIDString(Data, ValueIDField)
  local IDList = {}
  for Key, Value in pairs(Data or {}) do
    local ID = Key
    if nil ~= ValueIDField and nil ~= Value and nil ~= Value[ValueIDField] then
      ID = Value[ValueIDField]
    end
    IDList[#IDList + 1] = tostring(ID)
  end
  table.sort(IDList)
  return table.concat(IDList, ",")
end

local function GetInstanceContext(Instance)
  if nil == Instance or nil == Instance.TemplateData then
    return "CI=nil Puzzle=nil Type=nil Layer=nil"
  end
  return string.format("CI=%s Puzzle=%s Type=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.TemplateData.PuzzleID), tostring(Instance.TemplateData.Type), tostring(Instance.CurrentLayer))
end

local function FormatVector(Value)
  if nil == Value then
    return "nil"
  end
  local X = Value.X or Value.x
  local Y = Value.Y or Value.y
  local Z = Value.Z or Value.z
  if type(X) == "number" and type(Y) == "number" and type(Z) == "number" then
    return string.format("(%.2f,%.2f,%.2f)", X, Y, Z)
  end
  return tostring(Value)
end

local function FormatRotation(Value)
  if nil == Value then
    return "nil"
  end
  if type(Value.Pitch) == "number" and "number" == type(Value.Yaw) and "number" == type(Value.Roll) then
    return string.format("(P=%.2f,Y=%.2f,R=%.2f)", Value.Pitch, Value.Yaw, Value.Roll)
  end
  if "number" == type(Value.pitch) and "number" == type(Value.yaw) and "number" == type(Value.roll) then
    return string.format("(P=%.2f,Y=%.2f,R=%.2f)", Value.pitch, Value.yaw, Value.roll)
  end
  if "number" == type(Value.X) and "number" == type(Value.Y) and "number" == type(Value.Z) and "number" == type(Value.W) then
    return string.format("(X=%.3f,Y=%.3f,Z=%.3f,W=%.3f)", Value.X, Value.Y, Value.Z, Value.W)
  end
  return tostring(Value)
end

local function GetCollectedClueCount(Instance)
  local Count = 0
  for _, ClueData in pairs(Instance.ClueDataList or {}) do
    if ClueData.bCollected then
      Count = Count + 1
    end
  end
  return Count
end

local function GetRemainingClueIDString(Instance)
  local IDList = {}
  for ClueID, ClueData in pairs(Instance.ClueDataList or {}) do
    if not ClueData.bCollected then
      IDList[#IDList + 1] = tostring(ClueID)
    end
  end
  table.sort(IDList)
  return table.concat(IDList, ",")
end

local function LogTransformErrorOnce(Instance, Key, Message)
  if Instance.ClueTransformErrorMap[Key] then
    return
  end
  Instance.ClueTransformErrorMap[Key] = true
  _SP.Logger.LogError(Message)
end

lt_CSM_CI_CaseInspectInstance.LogicKey = {
  PreSelect = "PreSelect",
  CancelPreSelect = "CancelPreSelect",
  EnterInspectMode = "EnterInspectMode",
  OperateItem = "OperateItem",
  ExitInspectMode = "ExitInspectMode"
}
lt_CSM_CI_CaseInspectInstance.EventName = {
  InitCamera = "InitCamera",
  BlackScreen = "BlackScreen",
  AcquireClue = "AcquireClue"
}
lt_CSM_CI_CaseInspectInstance.LayerType = {
  Preparing = 1,
  Normal = 2,
  InspectItem = 3,
  Settlement = 4,
  Fail = 5,
  Enjoyment = 6
}

function lt_CSM_CI_CaseInspectInstance:OnConstruct_Base(Data, System)
  self.CameraMoveVec2D = UE.FVector2D(0, 0)
  self.TemplateData = Data
  self.OwnedSystem = System
  self.PuzzleModule = self.OwnedSystem.ParentSubModule:GetOtherSubModule("PuzzleModule")
  local ScenarioModule = self.OwnedSystem.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if nil ~= ScenarioModule then
    self.ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  end
  self.SettlementFPreloadState = SettlementFPreloadState.None
  self.SettlementFPreparedHandle = nil
  self.bSettlementFHandedOff = false
  self.UIStateType = self.OwnedSystem.SubModuleConfig.CaseInspectState
  self.ThresholdCosValue = math.cos(3.14 * self.OwnedSystem.ParentSubModule.SubModuleConfig.ThresholdAngle / 180)
  self.bPuzzleInstanceReady = false
  self.bGameSystemStart = false
  self.ClueTransformLogState = {}
  self.ClueTransformErrorMap = {}
  _SP.Logger.Log(string.format("[CIS][Lifecycle] ConstructInstance begin CI=%s Puzzle=%s Type=%s", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID), tostring(self.TemplateData.Type)))
  if self.PuzzleModule ~= nil then
    self.PuzzleModule:CreatePuzzleInstance(self.TemplateData.PuzzleID)
    self.PuzzleInstance = self.PuzzleModule:GetPuzzleInstance(self.TemplateData.PuzzleID)
    if nil == self.PuzzleInstance then
      _SP.Logger.LogError(string.format("[CIS][Puzzle] CreateInstance failed CI=%s Puzzle=%s Reason=PuzzleInstanceNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
    elseif self.PuzzleInstance:IsPuzzleObjectsReady() then
      self:OnPuzzleObjectReady()
    elseif not self.PuzzleInstance.OnPuzzleObjectsReady:IsBinded() then
      self.PuzzleInstance.OnPuzzleObjectsReady:Bind(self, self.OnPuzzleObjectReady)
      _SP.Logger.Log(string.format("[CIS][Puzzle] ReadyDelegateBound %s", GetInstanceContext(self)))
    else
      _SP.Logger.LogWarn(string.format("[CIS][Puzzle] ReadyDelegateAlreadyBound %s", GetInstanceContext(self)))
    end
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] CreateInstance failed CI=%s Puzzle=%s Reason=PuzzleModuleNil", tostring(self.TemplateData.ID), tostring(self.TemplateData.PuzzleID)))
  end
  local ClueSheetName = self.OwnedSystem.SubModuleConfig.ClueSheetNamePrefix .. self.TemplateData.ID
  local ClueUISheetName = self.OwnedSystem.SubModuleConfig.ClueUISheetNamePrefix .. self.TemplateData.ID
  self.ClueSheet = _SP.DataManager:GetTable(ClueSheetName)
  self.ClueUISheet = _SP.DataManager:GetTable(ClueUISheetName)
  if nil == self.ClueSheet then
    _SP.Logger.LogError(string.format("[CIS][ClueData] TableMissing %s Table=%s", GetInstanceContext(self), tostring(ClueSheetName)))
    self.ClueSheet = {}
  end
  if nil == self.ClueUISheet then
    _SP.Logger.LogError(string.format("[CIS][ClueData] TableMissing %s Table=%s", GetInstanceContext(self), tostring(ClueUISheetName)))
    self.ClueUISheet = {}
  end
  _SP.Logger.Log(string.format("[CIS][ClueData] TablesLoaded %s ClueTable=%s ClueRows=%d ClueUITable=%s ClueUIRows=%d", GetInstanceContext(self), tostring(ClueSheetName), GetTableCount(self.ClueSheet), tostring(ClueUISheetName), GetTableCount(self.ClueUISheet)))
  self.ClueIDList = {}
  self.ClueDataList = {}
  self.ObjectToClueMap = {}
  self.ClueDataListForUI = {}
  for id, value in pairs(self.ClueSheet) do
    local ClueData = {}
    ClueData.ID = id
    ClueData.PuzzleObjectID = value.PuzzleObjectID
    ClueData.Offset = value.Offset
    ClueData.Rotation = value.Rotation
    local ClueUIData = self.ClueUISheet[id]
    if nil ~= ClueUIData then
      ClueData.ClueDescID = ClueUIData.ClueDesc
      ClueData.ClueUIType = ClueUIData.Type
      if nil == ClueUIData.ClueDesc then
        _SP.Logger.LogWarn(string.format("[CIS][ClueData] ClueDescMissing %s Clue=%s", GetInstanceContext(self), tostring(id)))
      end
    else
      _SP.Logger.LogWarn(string.format("[CIS][ClueData] ClueUIRowMissing %s Clue=%s Table=%s", GetInstanceContext(self), tostring(id), tostring(ClueUISheetName)))
    end
    ClueData.bCollected = false
    ClueData.LogicObjectID = value.LogicObjectID
    ClueData.RotateType = value.RotateType
    ClueData.bInitialHide = value.bInitialHide == true
    ClueData.ShowType = value.ShowType
    self.ClueDataList[id] = ClueData
    self.ClueIDList[#self.ClueIDList + 1] = id
    self.ClueDataListForUI[#self.ClueDataListForUI + 1] = ClueData
    if nil == value.PuzzleObjectID then
      _SP.Logger.LogError(string.format("[CIS][ClueData] InvalidClue %s Clue=%s Reason=PuzzleObjectIDNil LogicObject=%s", GetInstanceContext(self), tostring(id), tostring(value.LogicObjectID)))
    else
      local ObjectData = self.ObjectToClueMap[value.PuzzleObjectID]
      if nil == ObjectData then
        ObjectData = {}
        ObjectData.ID = value.PuzzleObjectID
        ObjectData.ClueList = {}
      end
      ObjectData.ClueList[#ObjectData.ClueList + 1] = id
      self.ObjectToClueMap[value.PuzzleObjectID] = ObjectData
    end
    _SP.Logger.Log(string.format("[CIS][ClueData] ClueMapping %s Clue=%s PuzzleObject=%s LogicObject=%s Offset=%s Rotation=%s RotateType=%s InitialHide=%s ShowType=%s Desc=%s", GetInstanceContext(self), tostring(id), tostring(value.PuzzleObjectID), tostring(value.LogicObjectID), FormatVector(value.Offset), FormatRotation(value.Rotation), tostring(value.RotateType), tostring(value.bInitialHide), tostring(value.ShowType), tostring(ClueData.ClueDescID)))
  end
  table.sort(self.ClueDataListForUI, function(a, b)
    return a.ID < b.ID
  end)
  table.sort(self.ClueIDList)
  self.FOVZoomData = self.OwnedSystem.CaseInspectFOVZoomTable[self.TemplateData.FOVZoomID]
  self.CameraTrackData = self.OwnedSystem.CaseInspectCameraTrackTable[self.TemplateData.CameraTrackID]
  if nil ~= self.TemplateData.FOVZoomID and nil == self.FOVZoomData then
    _SP.Logger.LogWarn(string.format("[CIS][Camera] ConfigMissing %s Config=FOVZoom ID=%s", GetInstanceContext(self), tostring(self.TemplateData.FOVZoomID)))
  end
  if nil ~= self.TemplateData.CameraTrackID and nil == self.CameraTrackData then
    _SP.Logger.LogWarn(string.format("[CIS][Camera] ConfigMissing %s Config=CameraTrack ID=%s", GetInstanceContext(self), tostring(self.TemplateData.CameraTrackID)))
  end
  self.CurrentLayer = self.LayerType.Preparing
  self.Active = false
  self.bEndSuccess = false
  self.CurrentPitchDelta = 0
  self.CurrentYawDelta = 0
  self.CurrentPitchSpeed = 0
  self.CurrentYawSpeed = 0
  self.bIsAutomaticAcquireAllItemClues = false
  self.bIsAllClueCollected = false
  self.SettlementTransitionState = SettlementTransitionState.None
  self.SettlementTransitionID = nil
  self.SettlementPendingClueID = nil
  self.SettlementPendingClueTime = 0
  self.SettlementWaitElapsed = 0
  self.bSettlementCameraApplied = false
  self.PuzzleCustomEventHandle = nil
  self.PuzzleStateChangeHandle = nil
  self:PrepareSettlementF()
  self:Construct()
  _SP.Logger.Log(string.format("[CIS][Lifecycle] ConstructInstance complete %s Clues=%d Objects=%d ClueIDs=[%s]", GetInstanceContext(self), GetTableCount(self.ClueDataList), GetTableCount(self.ObjectToClueMap), GetSortedIDString(self.ClueDataList)))
end

function lt_CSM_CI_CaseInspectInstance:Construct()
end

function lt_CSM_CI_CaseInspectInstance:Destroy_Base()
  _SP.Logger.Log(string.format("[CIS][Cleanup] DestroyInstance %s PuzzleStateHandle=%s CustomEventHandle=%s", GetInstanceContext(self), tostring(self.PuzzleStateChangeHandle), tostring(self.PuzzleCustomEventHandle)))
  local PuzzleRuleProcessor = self.PuzzleInstance and self.PuzzleInstance.ParentSubModule and self.PuzzleInstance.ParentSubModule.SubSystems and self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
  if nil ~= PuzzleRuleProcessor then
    PuzzleRuleProcessor:EndScenarioPlaybackSuppression(self.PuzzleInstance.InstanceUID, AutoAcquireScenarioPlaybackSuppressionReason)
  end
  self:CancelSettlementTransition("Destroy")
  self:UnregisterSettlementFPreparedHandle()
  self.ScenarioSys = nil
  self.OwnedSystem = nil
  if nil ~= self.PuzzleModule then
    self.PuzzleModule:DestroyPuzzleInstance(self.TemplateData.PuzzleID)
  end
end

function lt_CSM_CI_CaseInspectInstance:Destroy()
  self:Destroy_Base()
end

function lt_CSM_CI_CaseInspectInstance:StartInspect_Base()
  _SP.Logger.Log(string.format("[CIS][Lifecycle] StartInstance begin %s", GetInstanceContext(self)))
  self.bSettlementFHandedOff = false
  self.SettlementTransitionState = SettlementTransitionState.None
  self.SettlementTransitionID = nil
  self.SettlementPendingClueID = nil
  self.SettlementPendingClueTime = 0
  self.SettlementWaitElapsed = 0
  self.bSettlementCameraApplied = false
  UE.USilverUtility.SetCameraDitherState(false, UE.ECameraIgnoreUpdateDitherMPCReason.CaseInspect)
  _SP.Logger.Log(string.format("[CIS][Camera] DitherState Enabled=false %s", GetInstanceContext(self)))
  if nil ~= self.PuzzleModule then
    self.PuzzleStateChangeHandle = self.PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
    self.PuzzleCustomEventHandle = self.PuzzleModule:RegisterPuzzleCustomEventBroadcast(self, self.OnPuzzleCustomEvent)
    _SP.Logger.Log(string.format("[CIS][Puzzle] EventHandlesRegistered %s StateHandle=%s CustomHandle=%s", GetInstanceContext(self), tostring(self.PuzzleStateChangeHandle), tostring(self.PuzzleCustomEventHandle)))
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] StartInstance failed %s Reason=PuzzleModuleNil", GetInstanceContext(self)))
  end
  self.Active = true
  self.CurrentLayer = self.LayerType.Normal
  self.bEndSuccess = false
  self:ActivatePuzzle()
  if nil ~= self.PuzzleInstance then
    self.PuzzleInstance:ShowPuzzle()
    _SP.Logger.Log(string.format("[CIS][Puzzle] ShowPuzzle %s", GetInstanceContext(self)))
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] ShowPuzzle failed %s Reason=PuzzleInstanceNil", GetInstanceContext(self)))
  end
  self.CurrentHoverItem = nil
  _SP.Logger.Log(string.format("[CIS][Lifecycle] StartInstance complete %s", GetInstanceContext(self)))
end

function lt_CSM_CI_CaseInspectInstance:StartInspect()
  self:StartInspect_Base()
end

function lt_CSM_CI_CaseInspectInstance:HideCaseInspectInstance()
  if self.PuzzleInstance ~= nil then
    self.PuzzleInstance:HidePuzzle()
    _SP.Logger.Log(string.format("[CIS][Puzzle] HidePuzzle %s", GetInstanceContext(self)))
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] HidePuzzle failed %s Reason=PuzzleInstanceNil", GetInstanceContext(self)))
  end
end

function lt_CSM_CI_CaseInspectInstance:EndInspect_Base(bIsSuccess)
  local OldLayer = self.CurrentLayer
  _SP.Logger.Log(string.format("[CIS][Lifecycle] EndInstance begin %s OldLayer=%s Result=%s", GetInstanceContext(self), tostring(OldLayer), tostring(bIsSuccess)))
  self:CancelSettlementTransition("EndInspect")
  self.Active = false
  if bIsSuccess then
    self.CurrentLayer = self.LayerType.Settlement
  else
    self.CurrentLayer = self.LayerType.Fail
  end
  self.bEndSuccess = bIsSuccess
  if bIsSuccess then
    self:TryPlaySettlementF()
  end
  local PuzzleRuleProcessor = self.PuzzleInstance and self.PuzzleInstance.ParentSubModule and self.PuzzleInstance.ParentSubModule.SubSystems and self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
  if nil ~= PuzzleRuleProcessor then
    PuzzleRuleProcessor:EndScenarioPlaybackSuppression(self.PuzzleInstance.InstanceUID, AutoAcquireScenarioPlaybackSuppressionReason)
  end
  self.bIsAutomaticAcquireAllItemClues = false
  self.bIsAllClueCollected = false
  self.OwnedSystem.OnCaseInspectEnd:ExecuteIfBind(bIsSuccess)
  if nil ~= self.PuzzleCustomEventHandle then
    self.PuzzleModule:UnregisterPuzzleCustomEventBroadcast(self.PuzzleCustomEventHandle)
  end
  if nil ~= self.PuzzleStateChangeHandle then
    self.PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangeHandle)
  end
  self.PuzzleCustomEventHandle = nil
  _SP.CameraSystem:DisableLittleGameModifyFOV()
  if nil ~= self.CameraTrackData then
    _SP.CameraSystem:DisableDeltaRotationWithMouse()
  end
  if self.BlackBoardTransitionID then
    _SP.Logger.Log(string.format("[CIS][Lifecycle] EndBlackScreenTransition %s TransitionID=%s", GetInstanceContext(self), tostring(self.BlackBoardTransitionID)))
    _SP.UIManager:EndTransition(self.BlackBoardTransitionID, 0, "lt_CSM_CI_CaseInspectInstance:EndInspect_Base")
    self.BlackBoardTransitionID = nil
  end
  _SP.Logger.Log(string.format("[CIS][Lifecycle] EndInstance complete %s Result=%s", GetInstanceContext(self), tostring(bIsSuccess)))
end

function lt_CSM_CI_CaseInspectInstance:EndInspect(bIsSuccess)
  self:EndInspect_Base(bIsSuccess)
end

function lt_CSM_CI_CaseInspectInstance:FinishCaseInspectAfterGameSystemDeActive_Base()
  UE.USilverUtility.SetCameraDitherState(true, UE.ECameraIgnoreUpdateDitherMPCReason.CaseInspect)
  _SP.Logger.Log(string.format("[CIS][Camera] DitherState Enabled=true %s", GetInstanceContext(self)))
end

function lt_CSM_CI_CaseInspectInstance:GetSettlementFID()
  return tonumber(self.TemplateData and self.TemplateData.SettlementF) or 0
end

function lt_CSM_CI_CaseInspectInstance:UnregisterSettlementFPreparedHandle()
  if self.SettlementFPreparedHandle ~= nil and nil ~= self.ScenarioSys and nil ~= self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared then
    self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.SettlementFPreparedHandle)
  end
  self.SettlementFPreparedHandle = nil
end

function lt_CSM_CI_CaseInspectInstance:PrepareSettlementF()
  local SettlementF = self:GetSettlementFID()
  if SettlementF <= 0 then
    return
  end
  if self.ScenarioSys == nil then
    self.SettlementFPreloadState = SettlementFPreloadState.Invalid
    _SP.Logger.LogWarn(string.format("[CIS][SettlementF] PreloadSkipped %s SettlementF=%s Reason=ScenarioSysNil", GetInstanceContext(self), tostring(SettlementF)))
    return
  end
  if self.ScenarioSys:GetScenarioType(SettlementF) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    self.SettlementFPreloadState = SettlementFPreloadState.Invalid
    _SP.Logger.LogWarn(string.format("[CIS][SettlementF] PreloadSkipped %s SettlementF=%s Reason=ScenarioTypeIsNotF", GetInstanceContext(self), tostring(SettlementF)))
    return
  end
  self.SettlementFPreloadState = SettlementFPreloadState.Loading
  self.SettlementFPreparedHandle = self.ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnSettlementFAssetsPrepared)
  local PlayerParams = self.ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceID = SettlementF
  PlayerParams.bPrepareCPPAssets = true
  self.ScenarioSys:PrepareAssets(PlayerParams)
end

function lt_CSM_CI_CaseInspectInstance:OnSettlementFAssetsPrepared(ScenarioInstanceID)
  if tonumber(ScenarioInstanceID) ~= self:GetSettlementFID() then
    return
  end
  self.SettlementFPreloadState = SettlementFPreloadState.Ready
  self:UnregisterSettlementFPreparedHandle()
  _SP.Logger.Log(string.format("[CIS][SettlementF] PreloadReady %s SettlementF=%s", GetInstanceContext(self), tostring(ScenarioInstanceID)))
  if self.bEndSuccess then
    self:TryPlaySettlementF()
  end
end

function lt_CSM_CI_CaseInspectInstance:TryPlaySettlementF()
  local SettlementF = self:GetSettlementFID()
  if SettlementF <= 0 or self.bSettlementFHandedOff then
    return
  end
  if self.SettlementFPreloadState ~= SettlementFPreloadState.Ready then
    _SP.Logger.LogWarn(string.format("[CIS][SettlementF] PlaySkipped %s SettlementF=%s Reason=PreloadNotReady State=%s", GetInstanceContext(self), tostring(SettlementF), tostring(self.SettlementFPreloadState)))
    return
  end
  if self.ScenarioSys == nil or self.ScenarioSys:GetScenarioType(SettlementF) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    self.SettlementFPreloadState = SettlementFPreloadState.Invalid
    _SP.Logger.LogWarn(string.format("[CIS][SettlementF] PlaySkipped %s SettlementF=%s Reason=RuntimeValidationFailed", GetInstanceContext(self), tostring(SettlementF)))
    return
  end
  local Params = self.ScenarioSys:GetPlayerParams()
  Params.ScenarioInstanceIDs = {SettlementF}
  Params.PlayReason = "CaseInspectSettlement"
  Params.LuaObj = self
  self.bSettlementFHandedOff = true
  self.ScenarioSys:ControllerPlay(Params)
  _SP.Logger.Log(string.format("[CIS][SettlementF] PlayRequested %s SettlementF=%s", GetInstanceContext(self), tostring(SettlementF)))
end

function lt_CSM_CI_CaseInspectInstance:UpdateClueLocationAndRotation()
  if self.bPuzzleInstanceReady == false then
    return
  end
  if self.PuzzleInstance == nil then
    LogTransformErrorOnce(self, "PuzzleInstanceNil", string.format("[CIS][ClueTransform] UpdateFailed %s Reason=PuzzleInstanceNil", GetInstanceContext(self)))
    return
  end
  for _, CaseInspectObjectData in pairs(self.ObjectToClueMap) do
    local PuzzleObject = self.PuzzleInstance.PuzzleObjects[CaseInspectObjectData.ID]
    if nil == PuzzleObject then
      LogTransformErrorOnce(self, "PuzzleObjectNil:" .. tostring(CaseInspectObjectData.ID), string.format("[CIS][ClueTransform] UpdateFailed %s PuzzleObject=%s Reason=PuzzleObjectNil", GetInstanceContext(self), tostring(CaseInspectObjectData.ID)))
    else
      local PuzzleObjectTransformUE = PuzzleObject:GetTransform()
      if nil == PuzzleObjectTransformUE then
        LogTransformErrorOnce(self, "ActorTransformNil:" .. tostring(CaseInspectObjectData.ID), string.format("[CIS][ClueTransform] UpdateFailed %s PuzzleObject=%s Reason=ActorTransformNil", GetInstanceContext(self), tostring(CaseInspectObjectData.ID)))
      else
        local PuzzleObjectRotationUE = PuzzleObjectTransformUE.Rotation
        local PuzzleObjectLocationUE = PuzzleObjectTransformUE.Translation
        for _, ClueID in pairs(CaseInspectObjectData.ClueList) do
          local ClueData = self.ClueDataList[ClueID]
          if nil ~= ClueData then
            local ClueOffsetUE = _SP.TypeConversion.toUEVector(ClueData.Offset)
            local ClueLocationUE = PuzzleObjectLocationUE + PuzzleObjectRotationUE:RotateVector(ClueOffsetUE)
            ClueData.ClueLocation = _SP.TypeConversion.toLuaVector(ClueLocationUE)
            if nil ~= ClueData.Rotation then
              local RotatorUE = _SP.TypeConversion.toUERotator(ClueData.Rotation)
              local Quat = UE.UKismetMathLibrary.Conv_RotatorToQuaternion(RotatorUE)
              local ClueQuat = PuzzleObjectRotationUE * Quat
              ClueData.ClueForwardVector = _SP.TypeConversion.toLuaVector(ClueQuat:GetForwardVector()):normalize()
            end
          else
            LogTransformErrorOnce(self, "ClueDataNil:" .. tostring(ClueID), string.format("[CIS][ClueTransform] UpdateFailed %s Clue=%s PuzzleObject=%s Reason=ClueDataNil", GetInstanceContext(self), tostring(ClueID), tostring(CaseInspectObjectData.ID)))
          end
        end
      end
    end
  end
end

function lt_CSM_CI_CaseInspectInstance:OnFastTick(DeltaTime)
end

local function StepCameraWaveDelta(CurrentDelta, CurrentSpeed, TargetDelta, MaxSpeed, Accel, DeltaTime)
  local Remaining = TargetDelta - CurrentDelta
  local Dir = Remaining >= 0 and 1 or -1
  local StopSpeed = math.sqrt(2 * Accel * math.abs(Remaining))
  local TargetSpeed = math.min(MaxSpeed, StopSpeed) * Dir
  local MaxSpeedChange = Accel * DeltaTime
  CurrentSpeed = CurrentSpeed + math.max(-MaxSpeedChange, math.min(MaxSpeedChange, TargetSpeed - CurrentSpeed))
  CurrentDelta = CurrentDelta + CurrentSpeed * DeltaTime
  if Dir > 0 and TargetDelta <= CurrentDelta or Dir < 0 and TargetDelta >= CurrentDelta then
    return TargetDelta, 0
  end
  return CurrentDelta, CurrentSpeed
end

function lt_CSM_CI_CaseInspectInstance:UpdateCameraWave(DeltaTime)
  if self.CurrentLayer == self.LayerType.InspectItem then
    return
  end
  if not self.OwnedSystem:IsTouchInput() and self.CameraTrackData ~= nil then
    local X, Y = self.OwnedSystem.WaveValue.X, self.OwnedSystem.WaveValue.Y
    local TargetPitch = Y * self.CameraTrackData.MaxDeltaYaw
    local TargetYaw = self.CameraTrackData.MaxDeltaPitch * X
    local MaxPerSec = tonumber(self.CameraTrackData.MaxAngleDeltaPerSecond or 0)
    local MaxAccel = tonumber(self.CameraTrackData.MaxAngleAccelPerSecond or 0)
    if MaxAccel > 0 then
      local MaxSpeed = MaxPerSec > 0 and MaxPerSec or math.huge
      self.CurrentPitchDelta, self.CurrentPitchSpeed = StepCameraWaveDelta(self.CurrentPitchDelta, self.CurrentPitchSpeed, TargetPitch, MaxSpeed, MaxAccel, DeltaTime)
      self.CurrentYawDelta, self.CurrentYawSpeed = StepCameraWaveDelta(self.CurrentYawDelta, self.CurrentYawSpeed, TargetYaw, MaxSpeed, MaxAccel, DeltaTime)
    elseif MaxPerSec > 0 then
      local maxChange = MaxPerSec * DeltaTime
      local pitchDelta = TargetPitch - self.CurrentPitchDelta
      self.CurrentPitchDelta = self.CurrentPitchDelta + math.max(-maxChange, math.min(maxChange, pitchDelta))
      local yawDelta = TargetYaw - self.CurrentYawDelta
      self.CurrentYawDelta = self.CurrentYawDelta + math.max(-maxChange, math.min(maxChange, yawDelta))
    else
      self.CurrentPitchDelta = TargetPitch
      self.CurrentYawDelta = TargetYaw
    end
    _SP.CameraSystem:SetLittleGamePOVDeltaRot(self.CurrentPitchDelta, self.CurrentYawDelta, 0)
  end
end

function lt_CSM_CI_CaseInspectInstance:SetGameSystemStart(bGameSystemStart)
  self.bGameSystemStart = bGameSystemStart
  _SP.Logger.Log(string.format("[CIS][StartGate] GameSystemFlagChanged %s Value=%s", GetInstanceContext(self), tostring(bGameSystemStart)))
end

function lt_CSM_CI_CaseInspectInstance:GetGameSystemStart()
  return self.bGameSystemStart
end

function lt_CSM_CI_CaseInspectInstance:GetPuzzleInstanceReady()
  return self.bPuzzleInstanceReady
end

function lt_CSM_CI_CaseInspectInstance:GetInspectInstancePreparing()
  return self.CurrentLayer == self.LayerType.Preparing
end

function lt_CSM_CI_CaseInspectInstance:GetInspectInstanceInspecting()
  return self.CurrentLayer == self.LayerType.Normal or self.CurrentLayer == self.LayerType.InspectItem or self.CurrentLayer == self.LayerType.Enjoyment
end

function lt_CSM_CI_CaseInspectInstance:OnPuzzleObjectReady()
  self.bPuzzleInstanceReady = true
  local PuzzleObjects = self.PuzzleInstance and self.PuzzleInstance.PuzzleObjects or nil
  _SP.Logger.Log(string.format("[CIS][Puzzle] ObjectsReady %s PuzzleObjectCount=%d PuzzleObjectIDs=[%s]", GetInstanceContext(self), GetTableCount(PuzzleObjects), GetSortedIDString(PuzzleObjects)))
  for PuzzleObjectID in pairs(self.ObjectToClueMap or {}) do
    if nil == PuzzleObjects or nil == PuzzleObjects[PuzzleObjectID] then
      _SP.Logger.LogError(string.format("[CIS][ClueData] ReferencedPuzzleObjectMissing %s PuzzleObject=%s Available=[%s]", GetInstanceContext(self), tostring(PuzzleObjectID), GetSortedIDString(PuzzleObjects)))
    end
  end
  for ClueID, ClueData in pairs(self.ClueDataList or {}) do
    if nil ~= ClueData.LogicObjectID and ClueData.LogicObjectID > 0 and (nil == PuzzleObjects or nil == PuzzleObjects[ClueData.LogicObjectID]) then
      _SP.Logger.LogError(string.format("[CIS][ClueData] ReferencedLogicObjectMissing %s Clue=%s LogicObject=%s Available=[%s]", GetInstanceContext(self), tostring(ClueID), tostring(ClueData.LogicObjectID), GetSortedIDString(PuzzleObjects)))
    end
  end
end

function lt_CSM_CI_CaseInspectInstance:IsNeedPreloadCameraConfig()
  return false
end

function lt_CSM_CI_CaseInspectInstance:PreloadCameraConfig()
end

function lt_CSM_CI_CaseInspectInstance:CheckCurrentHoverItem()
end

function lt_CSM_CI_CaseInspectInstance:UpdateHoverItem(NewHoverItem)
end

function lt_CSM_CI_CaseInspectInstance:OnClick_Base(ItemID)
end

function lt_CSM_CI_CaseInspectInstance:OnClick(ItemID)
  self:OnClick_Base(ItemID)
end

function lt_CSM_CI_CaseInspectInstance:TryEnterInspectMode(Item)
end

function lt_CSM_CI_CaseInspectInstance:TryExitInspectMode(Item)
end

function lt_CSM_CI_CaseInspectInstance:TryOperateItem(Item)
end

function lt_CSM_CI_CaseInspectInstance:OnPuzzleCustomEvent(EventName, EventParam)
  _SP.Logger.Log(string.format("[CIS][Puzzle] CustomEvent %s Event=%s Param=%s", GetInstanceContext(self), tostring(EventName), tostring(EventParam)))
  if EventName == self.EventName.AcquireClue then
    local ClueID = tonumber(EventParam)
    local ClueData = self.ClueDataList[ClueID]
    if nil ~= ClueData then
      local bWasCollected = ClueData.bCollected == true
      local BeforeCount = GetCollectedClueCount(self)
      ClueData.bCollected = true
      self:AcquireClue(ClueID)
      self.OwnedSystem.OnClueDataChange:ExecuteIfBind(ClueID)
      self:TryCheckAutomaticAcquireClueResult()
      if self:IsAllClueDataCollected() then
        self:MarkSettlementPendingClue(ClueID)
      end
      self:TryFinishSelf()
      local AfterCount = GetCollectedClueCount(self)
      if bWasCollected then
        _SP.Logger.LogWarn(string.format("[CIS][ClueData] DuplicateAcquire %s Clue=%s Collected=%d/%d Remaining=[%s]", GetInstanceContext(self), tostring(ClueID), AfterCount, GetTableCount(self.ClueDataList), GetRemainingClueIDString(self)))
      else
        _SP.Logger.Log(string.format("[CIS][ClueData] Acquired %s Clue=%s Collected=%d->%d/%d Remaining=[%s]", GetInstanceContext(self), tostring(ClueID), BeforeCount, AfterCount, GetTableCount(self.ClueDataList), GetRemainingClueIDString(self)))
      end
    else
      _SP.Logger.LogError(string.format("[CIS][ClueData] AcquireFailed %s Clue=%s RawParam=%s Reason=ClueNotFound Available=[%s]", GetInstanceContext(self), tostring(ClueID), tostring(EventParam), GetSortedIDString(self.ClueDataList)))
    end
  elseif EventName == self.EventName.BlackScreen then
    _SP.Logger.LogWarn(string.format("[CIS][Settlement] BlackScreenEventIgnored %s Param=%s Reason=CodeDrivenSettlement", GetInstanceContext(self), tostring(EventParam)))
  end
end

function lt_CSM_CI_CaseInspectInstance:AcquireClue(ClueID)
end

function lt_CSM_CI_CaseInspectInstance:GetCaseInspectType()
  return self.TemplateData.Type
end

function lt_CSM_CI_CaseInspectInstance:ActivatePuzzle()
  if self.PuzzleModule ~= nil then
    _SP.Logger.Log(string.format("[CIS][Puzzle] ActivatePuzzle %s", GetInstanceContext(self)))
    self.PuzzleModule:ActivatePuzzle(self.TemplateData.PuzzleID)
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] ActivatePuzzle failed %s Reason=PuzzleModuleNil", GetInstanceContext(self)))
  end
end

function lt_CSM_CI_CaseInspectInstance:FinishCurrentPuzzle(bSuccess, Source)
  if self.PuzzleModule ~= nil then
    _SP.Logger.Log(string.format("[CIS][Puzzle] FinishPuzzle %s Result=%s Source=%s", GetInstanceContext(self), tostring(bSuccess), tostring(Source or "Unknown")))
    self.PuzzleModule:FinishPuzzle(self.TemplateData.PuzzleID, bSuccess)
  else
    _SP.Logger.LogError(string.format("[CIS][Puzzle] FinishPuzzle failed %s Result=%s Source=%s Reason=PuzzleModuleNil", GetInstanceContext(self), tostring(bSuccess), tostring(Source or "Unknown")))
  end
end

function lt_CSM_CI_CaseInspectInstance:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if PuzzleID ~= self.TemplateData.PuzzleID then
    return
  end
  _SP.Logger.Log(string.format("[CIS][Puzzle] StateChanged %s State=%s", GetInstanceContext(self), tostring(PuzzleState)))
  if self.PuzzleModule.SubModuleConfig.PuzzleState.FinishSuccess == PuzzleState then
    self:TryBeginSettlementTransition()
  elseif self.PuzzleModule.SubModuleConfig.PuzzleState.FinishFailure == PuzzleState then
    self:EndInspect(false)
  end
end

function lt_CSM_CI_CaseInspectInstance:GetSettlementTransitionConfig(Key, DefaultValue)
  local ConfigTable = self.OwnedSystem and self.OwnedSystem.CaseInspectConfigTable or nil
  local Value = ConfigTable and tonumber(ConfigTable[Key]) or nil
  if nil == Value then
    return DefaultValue
  end
  return Value
end

function lt_CSM_CI_CaseInspectInstance:IsAllClueDataCollected()
  local ClueCount = 0
  for _, ClueData in pairs(self.ClueDataList or {}) do
    ClueCount = ClueCount + 1
    if ClueData.bCollected ~= true then
      return false
    end
  end
  return ClueCount > 0
end

function lt_CSM_CI_CaseInspectInstance:MarkSettlementPendingClue(ClueID)
  self.SettlementPendingClueID = ClueID
  self.SettlementPendingClueTime = os.clock()
  _SP.Logger.Log(string.format("[CIS][Settlement] MarkPendingClue %s Clue=%s State=%s", GetInstanceContext(self), tostring(ClueID), tostring(self.SettlementTransitionState)))
end

function lt_CSM_CI_CaseInspectInstance:TryBeginSettlementTransition()
  if self.SettlementTransitionState ~= SettlementTransitionState.None then
    _SP.Logger.LogWarn(string.format("[CIS][Settlement] TryBeginSkipped %s State=%s Reason=AlreadyRunning", GetInstanceContext(self), tostring(self.SettlementTransitionState)))
    return
  end
  self.SettlementTransitionState = SettlementTransitionState.WaitingClueAnim
  self.SettlementWaitElapsed = 0
  local PendingClueID = self.SettlementPendingClueID
  if nil ~= PendingClueID and os.clock() - (self.SettlementPendingClueTime or 0) > SettlementTransitionPendingClueValidTime then
    PendingClueID = nil
    self.SettlementPendingClueID = nil
  end
  _SP.Logger.Log(string.format("[CIS][Settlement] WaitClueAnim %s Layer=%s PendingClue=%s WaitTimeout=%.2f", GetInstanceContext(self), tostring(self.CurrentLayer), tostring(PendingClueID), self:GetSettlementTransitionConfig("SettlementClueAnimWaitTimeout", SettlementTransitionDefaultClueAnimWaitTimeout)))
end

function lt_CSM_CI_CaseInspectInstance:UpdateSettlementTransition(DeltaTime)
  if self.SettlementTransitionState ~= SettlementTransitionState.WaitingClueAnim then
    return
  end
  self.SettlementWaitElapsed = self.SettlementWaitElapsed + DeltaTime
  if self.SettlementPendingClueID ~= nil then
    local WaitTimeout = self:GetSettlementTransitionConfig("SettlementClueAnimWaitTimeout", SettlementTransitionDefaultClueAnimWaitTimeout)
    if WaitTimeout <= self.SettlementWaitElapsed then
      _SP.Logger.LogWarn(string.format("[CIS][Settlement] ClueAnimWaitTimeout %s Clue=%s Elapsed=%.2f Timeout=%.2f", GetInstanceContext(self), tostring(self.SettlementPendingClueID), self.SettlementWaitElapsed, WaitTimeout))
      self.SettlementPendingClueID = nil
      self:BeginSettlementBlackScreenIn()
    end
    return
  end
  if self.SettlementWaitElapsed >= SettlementTransitionClueAnimGraceTime then
    self:BeginSettlementBlackScreenIn()
  end
end

function lt_CSM_CI_CaseInspectInstance:OnClueCollectAnimationFinished(ClueID)
  local bPendingMatch = self.SettlementPendingClueID ~= nil and self.SettlementPendingClueID == ClueID
  if bPendingMatch then
    self.SettlementPendingClueID = nil
  end
  if self.SettlementTransitionState ~= SettlementTransitionState.WaitingClueAnim then
    if bPendingMatch then
      _SP.Logger.Log(string.format("[CIS][Settlement] ClueAnimFinishedEarly %s Clue=%s State=%s", GetInstanceContext(self), tostring(ClueID), tostring(self.SettlementTransitionState)))
    end
    return
  end
  if bPendingMatch then
    _SP.Logger.Log(string.format("[CIS][Settlement] ClueAnimFinished %s Clue=%s Elapsed=%.2f", GetInstanceContext(self), tostring(ClueID), self.SettlementWaitElapsed))
    self:BeginSettlementBlackScreenIn()
  else
    _SP.Logger.Log(string.format("[CIS][Settlement] ClueAnimFinishedIgnored %s Clue=%s PendingClue=%s Reason=NotPendingClue", GetInstanceContext(self), tostring(ClueID), tostring(self.SettlementPendingClueID)))
  end
end

function lt_CSM_CI_CaseInspectInstance:BeginSettlementBlackScreenIn()
  if self.SettlementTransitionState ~= SettlementTransitionState.WaitingClueAnim then
    return
  end
  local FadeInTime = self:GetSettlementTransitionConfig("SettlementBlackScreenFadeInTime", SettlementTransitionDefaultFadeInTime)
  self.SettlementTransitionState = SettlementTransitionState.FadingIn
  self.SettlementTransitionID = _SP.UIManager:StartTransition(_SP.DataManager.DataEnumTypeConfig.ETransitionWidgetStyle.BlackBoard, FadeInTime, "lt_CSM_CI_CaseInspectInstance:BeginSettlementBlackScreenIn")
  _SP.Logger.Log(string.format("[CIS][Settlement] BlackScreenIn %s FadeIn=%.2f TransitionID=%s", GetInstanceContext(self), FadeInTime, tostring(self.SettlementTransitionID)))
  if self.SettlementTransitionID == nil then
    _SP.Logger.LogWarn(string.format("[CIS][Settlement] BlackScreenInFailed %s Reason=StartTransitionNil Fallback=DirectSettlement", GetInstanceContext(self)))
    self:ApplySettlementCameraState()
    self.bSettlementCameraApplied = true
    self:FinishSettlementTransition("BlackScreenUnavailable")
    return
  end
  _SP.UIManager:SetTransitionDelegate(self.SettlementTransitionID, self, self.OnSettlementBlackScreenInEnd, self.OnSettlementBlackScreenOutEnd)
end

function lt_CSM_CI_CaseInspectInstance:OnSettlementBlackScreenInEnd()
  if self.SettlementTransitionState ~= SettlementTransitionState.FadingIn then
    return
  end
  self.SettlementTransitionState = SettlementTransitionState.FadingOut
  self:ApplySettlementCameraState()
  self.bSettlementCameraApplied = true
  local FadeOutTime = self:GetSettlementTransitionConfig("SettlementBlackScreenFadeOutTime", SettlementTransitionDefaultFadeOutTime)
  _SP.Logger.Log(string.format("[CIS][Settlement] BlackScreenInEnd %s FadeOut=%.2f TransitionID=%s", GetInstanceContext(self), FadeOutTime, tostring(self.SettlementTransitionID)))
  if true ~= _SP.UIManager:EndTransition(self.SettlementTransitionID, FadeOutTime, "lt_CSM_CI_CaseInspectInstance:OnSettlementBlackScreenInEnd") then
    _SP.Logger.LogWarn(string.format("[CIS][Settlement] BlackScreenOutFailed %s TransitionID=%s Fallback=FinishTransition", GetInstanceContext(self), tostring(self.SettlementTransitionID)))
    self:OnSettlementBlackScreenOutEnd()
  end
end

function lt_CSM_CI_CaseInspectInstance:OnSettlementBlackScreenOutEnd()
  if self.SettlementTransitionState ~= SettlementTransitionState.FadingOut then
    return
  end
  _SP.Logger.Log(string.format("[CIS][Settlement] BlackScreenOutEnd %s", GetInstanceContext(self)))
  self:FinishSettlementTransition("BlackScreenOutEnd")
end

function lt_CSM_CI_CaseInspectInstance:FinishSettlementTransition(Source)
  self.SettlementTransitionState = SettlementTransitionState.None
  self.SettlementTransitionID = nil
  self.SettlementPendingClueID = nil
  _SP.Logger.Log(string.format("[CIS][Settlement] FinishTransition %s Source=%s CameraApplied=%s", GetInstanceContext(self), tostring(Source), tostring(self.bSettlementCameraApplied)))
  self:EndInspect(true)
end

function lt_CSM_CI_CaseInspectInstance:CancelSettlementTransition(Reason)
  local TransitionID = self.SettlementTransitionID
  local OldState = self.SettlementTransitionState
  if nil == TransitionID and OldState == SettlementTransitionState.None then
    return
  end
  self.SettlementTransitionState = SettlementTransitionState.None
  self.SettlementTransitionID = nil
  self.SettlementPendingClueID = nil
  if nil ~= TransitionID then
    _SP.UIManager:SetTransitionDelegate(TransitionID, self, nil, nil)
    _SP.UIManager:EndTransition(TransitionID, 0, "lt_CSM_CI_CaseInspectInstance:CancelSettlementTransition")
  end
  _SP.Logger.LogWarn(string.format("[CIS][Settlement] TransitionCancelled %s OldState=%s Reason=%s TransitionID=%s", GetInstanceContext(self), tostring(OldState), tostring(Reason), tostring(TransitionID)))
end

function lt_CSM_CI_CaseInspectInstance:ApplySettlementCameraState()
end

function lt_CSM_CI_CaseInspectInstance:GetShownClueIDList()
  return {}
end

function lt_CSM_CI_CaseInspectInstance:TryExitCurCaseInspectScene()
  _SP.Logger.Log(string.format("[CIS][Input] EvaluateExit %s CanExit=%s Result=%s", GetInstanceContext(self), tostring(self.TemplateData.CanExit), tostring(self.bEndSuccess)))
  if self.SettlementTransitionState ~= SettlementTransitionState.None then
    _SP.Logger.Log(string.format("[CIS][Input] ExitDuringSettlement %s State=%s CanExit=%s Result=SkipTransition", GetInstanceContext(self), tostring(self.SettlementTransitionState), tostring(self.TemplateData.CanExit)))
    self:EndInspect(true)
    self.OwnedSystem:FinishCaseInspect(true)
    return
  end
  if self.CurrentLayer == self.LayerType.InspectItem then
    self:TryExitInspectMode(nil)
  elseif self.CurrentLayer == self.LayerType.Normal then
    if self.TemplateData.CanExit then
      self:EndInspect(false)
      self.OwnedSystem:FinishCaseInspect(false)
    else
      _SP.Logger.Log(string.format("[CIS][Input] ExitRejected %s Reason=CanExitFalse", GetInstanceContext(self)))
    end
  elseif self.CurrentLayer == self.LayerType.Settlement then
    self.OwnedSystem:FinishCaseInspect(self.bEndSuccess)
  end
end

function lt_CSM_CI_CaseInspectInstance:GetCurrentUIState()
  _SP.Logger.LogError(string.format("lt_CSM_CI_CaseInspectInstance:GetCurrentUIState, need implemented"))
  return nil
end

function lt_CSM_CI_CaseInspectInstance:IsCrosshairCanInteract()
  return false
end

function lt_CSM_CI_CaseInspectInstance:GetHoveredClueID()
  if self.CurrentHoverItem == nil then
    return nil
  end
  local ObjectID = self.CurrentHoverItem:GetObjectID()
  local ClueObject = self.ObjectToClueMap[ObjectID]
  return ClueObject and ClueObject.ID or nil
end

function lt_CSM_CI_CaseInspectInstance:GetCurrentClueList()
  if self.CurrentLayer == self.LayerType.Normal or self.CurrentLayer == self.LayerType.Settlement then
    return self.ClueDataListForUI
  elseif self.CurrentLayer == self.LayerType.InspectItem then
    local CaseInspectObjectData = self.ObjectToClueMap[self.InspectItem:GetObjectID()]
    if nil == CaseInspectObjectData then
      return {}
    end
    local Result = {}
    for index, id in pairs(CaseInspectObjectData.ClueList) do
      table.insert(Result, self.ClueDataList[id])
    end
    table.sort(Result, function(a, b)
      return a.ID < b.ID
    end)
    return Result
  end
  return {}
end

function lt_CSM_CI_CaseInspectInstance:UpdateCursorPos(Pos)
end

function lt_CSM_CI_CaseInspectInstance:TouchStart(Pos)
end

function lt_CSM_CI_CaseInspectInstance:IsObjectClueAllCollected(ObjectID)
  local ObjectClueData = self.ObjectToClueMap[ObjectID]
  if nil ~= ObjectClueData then
    for _, ClueID in pairs(ObjectClueData.ClueList) do
      local ClueData = self.ClueDataList[ClueID]
      if nil ~= ClueData and ClueData.bCollected == false and ClueData.ID ~= ObjectClueData.ID then
        return false
      end
    end
    return true
  end
  return false
end

function lt_CSM_CI_CaseInspectInstance:AutomaticAcquireAllItemClues()
  self.bIsAutomaticAcquireAllItemClues = true
  if self.PuzzleInstance == nil or nil == self.PuzzleInstance.PuzzleObjects then
    _SP.Logger.LogError(string.format("[CIS][ClueData] AutoAcquireFailed %s Reason=PuzzleObjectsUnavailable", GetInstanceContext(self)))
    return
  end
  local PuzzleRuleProcessor = self.PuzzleInstance.ParentSubModule and self.PuzzleInstance.ParentSubModule.SubSystems and self.PuzzleInstance.ParentSubModule.SubSystems.PuzzleRuleProcessor
  if nil ~= PuzzleRuleProcessor then
    PuzzleRuleProcessor:BeginScenarioPlaybackSuppression(self.PuzzleInstance.InstanceUID, AutoAcquireScenarioPlaybackSuppressionReason)
  end
  _SP.Logger.Log(string.format("[CIS][ClueData] AutoAcquireBegin %s ObjectCount=%d ObjectIDs=[%s]", GetInstanceContext(self), GetTableCount(self.PuzzleInstance.PuzzleObjects), GetSortedIDString(self.PuzzleInstance.PuzzleObjects)))
  for _, Object in pairs(self.PuzzleInstance.PuzzleObjects) do
    local bExist, bSuccess = self.PuzzleInstance:ExecuteLogicEventKeyAction(Object, self.LogicKey.OperateItem)
    _SP.Logger.Log(string.format("[CIS][ClueData] AutoAcquireObject %s Object=%s EventExists=%s Success=%s", GetInstanceContext(self), tostring(Object:GetObjectID()), tostring(bExist), tostring(bSuccess)))
  end
end

function lt_CSM_CI_CaseInspectInstance:FinishCaseInspectInternal()
end

function lt_CSM_CI_CaseInspectInstance:TryCheckAutomaticAcquireClueResult()
  if not self.bIsAutomaticAcquireAllItemClues then
    return
  end
  for _, Object in pairs(self.PuzzleInstance.PuzzleObjects) do
    local InspectObjectID = Object:GetObjectID()
    local ObjectClueData = self.ObjectToClueMap[InspectObjectID]
    if nil ~= ObjectClueData then
      local AllCollected = self:IsObjectClueAllCollected(InspectObjectID)
      local ClueObject = self.ClueDataList[InspectObjectID]
      if nil ~= ClueObject and ClueObject.bCollected ~= AllCollected then
        ClueObject.bCollected = AllCollected
        self:AcquireClue(InspectObjectID)
        self.OwnedSystem.OnClueDataChange:ExecuteIfBind(InspectObjectID)
      end
    end
  end
  self.bIsAllClueCollected = self:IsAllClueDataCollected()
end

function lt_CSM_CI_CaseInspectInstance:TryFinishSelf()
  if not self.bIsAutomaticAcquireAllItemClues then
    return
  end
  if self.bIsAllClueCollected and self.CurrentLayer ~= self.LayerType.InspectItem then
    _SP.Logger.Log(string.format("[CIS][Puzzle] FinishDeferred %s Result=true Source=AutoAcquire", GetInstanceContext(self)))
    self.PuzzleInstance:FinishDeferred(true)
  end
end

function lt_CSM_CI_CaseInspectInstance:TryEnterEnjoyment()
end

function lt_CSM_CI_CaseInspectInstance:TryExitEnjoyment()
end

function lt_CSM_CI_CaseInspectInstance:TriggerZoom(InOrOut)
  if self.FOVZoomData == nil then
    _SP.Logger.LogWarn(string.format("[CIS][Camera] ZoomRejected %s In=%s Reason=ZoomDataNil", GetInstanceContext(self), tostring(InOrOut)))
    return
  end
  if self.CurrentLayer == self.LayerType.Settlement or self.CurrentLayer == self.LayerType.InspectItem then
    _SP.Logger.Log(string.format("[CIS][Camera] ZoomRejected %s In=%s Reason=LayerBlocked", GetInstanceContext(self), tostring(InOrOut)))
    return
  end
  _SP.Logger.Log(string.format("[CIS][Camera] Zoom %s In=%s DeltaFOV=%s IncreaseTime=%s DecreaseTime=%s", GetInstanceContext(self), tostring(InOrOut), tostring(self.FOVZoomData.DeltaFOV), tostring(self.FOVZoomData.IncreaseTime), tostring(self.FOVZoomData.DecreaseTime)))
  if true == InOrOut then
    _SP.CameraSystem:EnableLittleGameModifyFOV(-self.FOVZoomData.DeltaFOV, self.FOVZoomData.IncreaseTime, self.FOVZoomData.DecreaseTime)
  else
    _SP.CameraSystem:DisableLittleGameModifyFOV()
  end
end

return lt_CSM_CI_CaseInspectInstance
