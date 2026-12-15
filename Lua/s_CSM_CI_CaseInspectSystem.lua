local s_CSM_CI_CaseInspectSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local StartGateWarningSeconds = 3

local function IsVisibilitySuppressionEnabled(TemplateData, FieldName)
  return nil ~= TemplateData and true == TemplateData[FieldName]
end

local function GetInstanceContext(Instance)
  if nil == Instance or nil == Instance.TemplateData then
    return "CI=nil Puzzle=nil Type=nil Layer=nil"
  end
  return string.format("CI=%s Puzzle=%s Type=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.TemplateData.PuzzleID), tostring(Instance.TemplateData.Type), tostring(Instance.CurrentLayer))
end

local function GetListString(ValueList)
  local Result = {}
  for _, Value in pairs(ValueList or {}) do
    Result[#Result + 1] = tostring(Value)
  end
  table.sort(Result)
  return table.concat(Result, ",")
end

local function GetVisibilitySuppressionDisplayName(FieldName)
  local DisplayName = string.gsub(FieldName, "^bDisable", "")
  return DisplayName
end

local function GetTableCount(Data)
  local Count = 0
  for _ in pairs(Data or {}) do
    Count = Count + 1
  end
  return Count
end

function s_CSM_CI_CaseInspectSystem:SetCaseInspectVisibilitySuppressed(bDisable, TemplateData)
  if self.bVisibilitySuppressed == bDisable then
    return
  end
  if self.SystemStateObserver == nil then
    _SP.Logger.LogWarn("[CIS][Lifecycle] SetVisibilitySuppressed failed Reason=SystemStateObserverNil")
    return
  end
  local GameFunctionalType = _SP.DataManager.DataEnumTypeConfig.GameFunctionalType
  if bDisable then
    self.VisibilitySuppressedFunctionalTypes = {}
    local SuppressedNames = {}
    
    local function SuppressFunctionalType(FunctionalType, FieldName)
      if nil == FunctionalType then
        _SP.Logger.LogError(string.format("[CIS][Lifecycle] SetVisibilitySuppressed missing FunctionalType Field=%s", FieldName))
        return
      end
      if IsVisibilitySuppressionEnabled(TemplateData, FieldName) then
        self.SystemStateObserver:UpdateSystemDisableStateDirectly(FunctionalType, true, "s_CSM_CI_CaseInspectSystem")
        self.VisibilitySuppressedFunctionalTypes[FunctionalType] = FieldName
        SuppressedNames[#SuppressedNames + 1] = GetVisibilitySuppressionDisplayName(FieldName)
      end
    end
    
    SuppressFunctionalType(GameFunctionalType.DTypeScenario, "bDisableDTypeScenario")
    SuppressFunctionalType(GameFunctionalType.NPCBubble, "bDisableNPCBubble")
    SuppressFunctionalType(GameFunctionalType.NPCFlow, "bDisableNPCFlow")
    _SP.Logger.Log(string.format("[CIS][Lifecycle] SetVisibilitySuppressed Disable=true FunctionalTypes=%s", GetListString(SuppressedNames)))
  else
    local SuppressedNames = {}
    for FunctionalType, FieldName in pairs(self.VisibilitySuppressedFunctionalTypes or {}) do
      self.SystemStateObserver:UpdateSystemDisableStateDirectly(FunctionalType, false, "s_CSM_CI_CaseInspectSystem")
      SuppressedNames[#SuppressedNames + 1] = GetVisibilitySuppressionDisplayName(FieldName)
    end
    self.VisibilitySuppressedFunctionalTypes = {}
    _SP.Logger.Log(string.format("[CIS][Lifecycle] SetVisibilitySuppressed Disable=false FunctionalTypes=%s", GetListString(SuppressedNames)))
  end
  self.bVisibilitySuppressed = bDisable
end

function s_CSM_CI_CaseInspectSystem:OnConstruct(WaitingList)
  self.CaseInspectTemplateTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectTable)
  self.CaseInspectFOVZoomTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectFOVZoomTable)
  self.CaseInspectCameraTrackTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectCameraTrackTable)
  self.CaseInspectConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig)
  if self.CaseInspectTemplateTable == nil then
    _SP.Logger.LogError("[CIS][Lifecycle] ConstructSystem TableMissing=C_CaseInspectTable")
    self.CaseInspectTemplateTable = {}
  end
  if self.CaseInspectFOVZoomTable == nil then
    _SP.Logger.LogError("[CIS][Lifecycle] ConstructSystem TableMissing=C_CaseInspectFOVZoomTable")
    self.CaseInspectFOVZoomTable = {}
  end
  if self.CaseInspectCameraTrackTable == nil then
    _SP.Logger.LogError("[CIS][Lifecycle] ConstructSystem TableMissing=C_CaseInspectCameraTrackTable")
    self.CaseInspectCameraTrackTable = {}
  end
  if self.CaseInspectConfigTable == nil then
    _SP.Logger.LogError("[CIS][Lifecycle] ConstructSystem TableMissing=C_CaseInspectConfig")
    self.CaseInspectConfigTable = {}
  end
  _SP.Logger.Log(string.format("[CIS][Lifecycle] ConstructSystem Templates=%d FOVZoomRows=%d CameraTrackRows=%d", GetTableCount(self.CaseInspectTemplateTable), GetTableCount(self.CaseInspectFOVZoomTable), GetTableCount(self.CaseInspectCameraTrackTable)))
  self.CurrentCaseInspectInstanceList = {}
  self.CurrentActiveCaseInspectInstance = nil
  self.OnUIStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnClueDataChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnClickEvent = _SP.DeclarationUtil.LuaDelegate()
  self.OnCaseInspectEnd = _SP.DeclarationUtil.LuaDelegate()
  self.OnCountdownEnd = _SP.DeclarationUtil.LuaDelegate()
  self.CaseInspectResultBroadcast = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FastTickHandle = nil
  self.PressedMoveKey = false
  self.RotValue = {X = 0, Y = 0}
  self.MoveValue = {X = 0, Y = 0}
  self.WaveValue = {X = 0, Y = 0}
  self.GamePadSensitivity = tonumber(self.CaseInspectConfigTable.GamePadSensitivity or 1)
  self.GamePadInspectExtraSensitivity = tonumber(self.CaseInspectConfigTable.GamePadInspectExtraSensitivity or 1)
  self.CountdownTime = 0
  self.bCountdownEndNotified = false
  self.StartGateStateMap = {}
  self.PendingStartCaseInspectID = nil
  self.PendingCleanupContext = nil
  self.FinishRequestTime = nil
  self.bPause = false
  self.bHasExitGameSystem = false
  self.bVisibilitySuppressed = false
  self.VisibilitySuppressedFunctionalTypes = {}
end

function s_CSM_CI_CaseInspectSystem:OnInitialize(WaitingList)
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  if self.InputSystem == nil then
    _SP.Logger.LogWarn("[CIS]:Init, InputSystem is not exist")
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if nil == self.SystemStateObserver then
    _SP.Logger.LogWarn("[CIS][Lifecycle] InitializeWarning Reason=SystemStateObserverNil")
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.CaseInspect)
    if nil ~= self.GameplaySystemHandle then
      self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
      self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
      self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
      self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
      _SP.Logger.Log("[CIS][Lifecycle] GameplaySystemPipelineRegistered")
    else
      _SP.Logger.LogError("[CIS][Lifecycle] InitializeFailed Reason=GameplaySystemHandleNil")
    end
  else
    _SP.Logger.LogError("[CIS][Lifecycle] InitializeFailed Reason=GameplaySystemDispatcherNil")
  end
end

function s_CSM_CI_CaseInspectSystem:OnClear(WaitingList)
  self:SetAlternateLightDebugEnabled(false)
  self:SetCaseInspectVisibilitySuppressed(false)
  self.CaseInspectTemplateTable = nil
  self.CaseInspectFOVZoomTable = nil
  self.CaseInspectCameraTrackTable = nil
  self.CurrentCaseInspectInstanceList = {}
  self.CurrentActiveCaseInspectInstance = nil
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  end
  self.FastTickHandle = nil
  self.CountdownTime = 0
  self.bCountdownEndNotified = false
  self.StartGateStateMap = {}
  self.PendingStartCaseInspectID = nil
  self.PendingCleanupContext = nil
  self.FinishRequestTime = nil
  self.bHasExitGameSystem = false
  if nil ~= self.OnCaseInspectUIGroupOverHandle then
    _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:UnRegister(self.OnCaseInspectUIGroupOverHandle)
    self.OnCaseInspectUIGroupOverHandle = nil
  end
end

function s_CSM_CI_CaseInspectSystem:OnUnInitialize()
  self:SetAlternateLightDebugEnabled(false)
  self:SetCaseInspectVisibilitySuppressed(false)
  self.SystemStateObserver = nil
  self.OnUIStateChange:UnBind()
end

function s_CSM_CI_CaseInspectSystem:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log(string.format("[CIS]:Game system active prepare"))
  local RealParams = Params and Params[1]
  local CaseInspectID = RealParams and RealParams.CaseInspectID
  local TemplateData = CaseInspectID and self.CaseInspectTemplateTable and self.CaseInspectTemplateTable[CaseInspectID] or nil
  self:SetCaseInspectVisibilitySuppressed(true, TemplateData)
  OutActivePrepareParams.PlayFadeIn = true
end

function s_CSM_CI_CaseInspectSystem:OnGameSystemActiveStart(Params)
  local RealParams = Params and Params[1]
  if not RealParams or RealParams.CaseInspectID == nil then
    _SP.Logger.LogWarn("[CIS][Lifecycle] GameSystemActiveStart failed Reason=MissingCaseInspectID")
    self:SetCaseInspectVisibilitySuppressed(false)
    return
  end
  local Instance = self.CurrentCaseInspectInstanceList[RealParams.CaseInspectID]
  if nil == Instance then
    _SP.Logger.LogWarn(string.format("[CIS][Lifecycle] GameSystemActiveStart failed CI=%s Reason=InstanceNotLoaded", tostring(RealParams.CaseInspectID)))
    self.PendingStartCaseInspectID = nil
    self:SetCaseInspectVisibilitySuppressed(false)
    return
  end
  self.PendingStartCaseInspectID = RealParams.CaseInspectID
  _SP.Logger.Log(string.format("[CIS][Lifecycle] GameSystemActiveStart %s", GetInstanceContext(Instance)))
  Instance:SetGameSystemStart(true)
end

function s_CSM_CI_CaseInspectSystem:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log(string.format("[CIS]:Game system deactive prepare"))
  OutDeActivePrepareParams.PlayFadeIn = true
end

function s_CSM_CI_CaseInspectSystem:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log(string.format("[CIS]:Game system deactive start"))
  if self.CurrentResult == nil then
    _SP.Logger.LogWarn(string.format("[CIS]:GameS ystem DeActive Start, Result is nil!"))
    self.CurrentResult = false
  end
  self:FinishCaseInspectAfterGameSystemDeActive(self.CurrentResult)
end

function s_CSM_CI_CaseInspectSystem:OnCoreTick(DeltaTime)
  if self.bPause then
    return
  end
  for ID, _ in pairs(self.CurrentCaseInspectInstanceList) do
    if self.CurrentCaseInspectInstanceList[ID]:IsNeedPreloadCameraConfig() == true then
      self.CurrentCaseInspectInstanceList[ID]:PreloadCameraConfig()
    end
    if true == self.CurrentCaseInspectInstanceList[ID]:GetInspectInstancePreparing() and (self.PendingStartCaseInspectID == ID or true == self.CurrentCaseInspectInstanceList[ID]:GetGameSystemStart()) then
      self:TryStartInspect(ID, DeltaTime)
    end
  end
end

function s_CSM_CI_CaseInspectSystem:OnFastTick(DeltaTime)
  if self.CurrentActiveCaseInspectInstance ~= nil and self.CurrentActiveCaseInspectInstance:GetInspectInstanceInspecting() == true then
    self.CurrentActiveCaseInspectInstance:OnFastTick(DeltaTime)
    self.CurrentActiveCaseInspectInstance:UpdateSettlementTransition(DeltaTime)
    self.RotValue.X = 0
    self.RotValue.Y = 0
    if self.PressedMoveKey == false then
      self.MoveValue.X = 0
      self.MoveValue.Y = 0
    end
    self:OnCountdownTick(DeltaTime)
  end
end

local function IsSceneCaseInspectInstance(Instance)
  if nil == Instance or nil == Instance.GetCaseInspectType or nil == Instance.TemplateData then
    return false
  end
  local CaseInspectType = _SP.DataManager.DataEnumTypeConfig.CaseInspectType
  return nil ~= CaseInspectType and Instance:GetCaseInspectType() == CaseInspectType.Scene
end

local function GetActiveSceneCaseInspectInstance(System, bRequireInspecting)
  local Instance = System.CurrentActiveCaseInspectInstance
  if not IsSceneCaseInspectInstance(Instance) then
    return nil
  end
  if bRequireInspecting and (Instance.GetInspectInstanceInspecting == nil or Instance:GetInspectInstanceInspecting() ~= true) then
    return nil
  end
  return Instance
end

local function IsCameraCanMoveBySceneInstance(Instance)
  if not IsSceneCaseInspectInstance(Instance) or Instance.GetCameraCanMoveByPointsParams == nil or nil == _SP.CameraSystem or nil == _SP.CameraSystem.IsGamePlayCameraCanMove_ByPoints then
    return false
  end
  local Params = Instance:GetCameraCanMoveByPointsParams()
  if nil == Params then
    return false
  end
  return _SP.CameraSystem:IsGamePlayCameraCanMove_ByPoints(Params.StartTransform, Params.Center, Params.PlaneNormal, Params.EndFOV, Params.VisiblePoints, Params.MarginLeft, Params.MarginRight, Params.MarginBottom, Params.MarginTop) == true
end

function s_CSM_CI_CaseInspectSystem:SetAlternateLightDebugEnabled(bEnabled)
  local AlternateLightSystem = self.ParentSubModule:GetSubModuleSystem("AlternateLightSourceSystem")
  if nil == AlternateLightSystem then
    _SP.Logger.LogWarn("[CIS][ALS] SetAlternateLightDebug ignored Reason=AlternateLightSourceSystemMissing")
    return false
  end
  AlternateLightSystem:SetDebugEnabled(bEnabled)
  _SP.Logger.Log(string.format("[CIS][ALS] SetAlternateLightDebug Enabled=%s", tostring(bEnabled)))
  return true
end

function s_CSM_CI_CaseInspectSystem:IsKeyboardMouseInput()
  return 1 == self.CurrentInputDeviceType
end

function s_CSM_CI_CaseInspectSystem:IsGamepadInput()
  return 2 == self.CurrentInputDeviceType
end

function s_CSM_CI_CaseInspectSystem:IsTouchInput()
  return 3 == self.CurrentInputDeviceType
end

function s_CSM_CI_CaseInspectSystem:OnCountdownTick(DeltaTime)
  if self.CountdownTime <= -1 or self.CurrentActiveCaseInspectInstance.TemplateData.CountdownTime <= -1 then
    return
  end
  self.CountdownTime = self.CountdownTime + DeltaTime
  if self.CurrentActiveCaseInspectInstance.bIsAllClueCollected then
    if self.CountdownTime >= self.CurrentActiveCaseInspectInstance.TemplateData.CountdownTime + 3 then
      _SP.Logger.Log(string.format("[CIS][Puzzle] CountdownFinish %s Elapsed=%.2f Result=true", GetInstanceContext(self.CurrentActiveCaseInspectInstance), self.CountdownTime))
      self.CountdownTime = -1
      self.CurrentActiveCaseInspectInstance:FinishCurrentPuzzle(true, "CountdownComplete")
    end
  elseif self.CountdownTime >= self.CurrentActiveCaseInspectInstance.TemplateData.CountdownTime and not self.bCountdownEndNotified then
    self.bCountdownEndNotified = true
    _SP.Logger.LogWarn(string.format("[CIS][Lifecycle] CountdownEnd %s Elapsed=%.2f Limit=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), self.CountdownTime, tostring(self.CurrentActiveCaseInspectInstance.TemplateData.CountdownTime)))
    self.OnCountdownEnd:ExecuteIfBind()
  end
end

function s_CSM_CI_CaseInspectSystem:NotifyClueCollectAnimationFinished(ClueID)
  local Instance = self.CurrentActiveCaseInspectInstance
  if nil == Instance then
    return
  end
  if nil == Instance.OnClueCollectAnimationFinished then
    _SP.Logger.LogWarn(string.format("[CIS][Settlement] ClueAnimNotifySkipped Clue=%s Reason=MethodMissing", tostring(ClueID)))
    return
  end
  Instance:OnClueCollectAnimationFinished(ClueID)
end

function s_CSM_CI_CaseInspectSystem:LoadCaseInspectInstance(ID)
  if self.CurrentCaseInspectInstanceList[ID] ~= nil then
    _SP.Logger.Log(string.format("[CIS][Lifecycle] LoadSkipped CI=%s Reason=AlreadyLoaded", tostring(ID)))
    return
  end
  local TemplateData = self.CaseInspectTemplateTable[ID]
  if nil == TemplateData then
    _SP.Logger.LogWarn(string.format("[CIS][Lifecycle] LoadFailed CI=%s Reason=TemplateMissing", tostring(ID)))
    return
  end
  local CaseInspectInstance
  _SP.Logger.Log(string.format("[CIS][Lifecycle] LoadInstance CI=%s Puzzle=%s Type=%s CanExit=%s Countdown=%s CameraTrack=%s FOVZoom=%s", tostring(ID), tostring(TemplateData.PuzzleID), tostring(TemplateData.Type), tostring(TemplateData.CanExit), tostring(TemplateData.CountdownTime), tostring(TemplateData.CameraTrackID), tostring(TemplateData.FOVZoomID)))
  if TemplateData.Type == _SP.DataManager.DataEnumTypeConfig.CaseInspectType.Photo then
    CaseInspectInstance = _SP.LuaClass_CustomConstruct(require(self.SubModuleConfig.CaseInspectInstancePhotoLuaPath), "OnConstruct_Base").New(TemplateData, self)
  elseif TemplateData.Type == _SP.DataManager.DataEnumTypeConfig.CaseInspectType.Scene then
    CaseInspectInstance = _SP.LuaClass_CustomConstruct(require(self.SubModuleConfig.CaseInspectInstanceSceneLuaPath), "OnConstruct_Base").New(TemplateData, self)
  elseif TemplateData.Type == _SP.DataManager.DataEnumTypeConfig.CaseInspectType.NPC then
    CaseInspectInstance = _SP.LuaClass_CustomConstruct(require(self.SubModuleConfig.CaseInspectInstanceNPCLuaPath), "OnConstruct_Base").New(TemplateData, self)
  else
    _SP.Logger.LogWarn(string.format("[CIS]:Unknown type:[%s]", TemplateData.Type))
  end
  if nil == CaseInspectInstance then
    _SP.Logger.LogWarn(string.format("[CIS][Lifecycle] LoadFailed CI=%s Puzzle=%s Type=%s Reason=ConstructReturnedNil", tostring(ID), tostring(TemplateData.PuzzleID), tostring(TemplateData.Type)))
  else
    _SP.Logger.Log(string.format("[CIS][Lifecycle] LoadComplete %s", GetInstanceContext(CaseInspectInstance)))
    self.CurrentCaseInspectInstanceList[ID] = CaseInspectInstance
  end
end

function s_CSM_CI_CaseInspectSystem:UnloadCaseInspectInstance(ID)
  if self.CurrentCaseInspectInstanceList[ID] == nil then
    _SP.Logger.Log(string.format("[CIS][Cleanup] UnloadSkipped CI=%s Reason=NotLoaded", tostring(ID)))
    return
  end
  _SP.Logger.Log(string.format("[CIS][Cleanup] UnloadInstance %s", GetInstanceContext(self.CurrentCaseInspectInstanceList[ID])))
  self.CurrentCaseInspectInstanceList[ID]:Destroy()
  self.CurrentCaseInspectInstanceList[ID] = nil
end

function s_CSM_CI_CaseInspectSystem:IsCaseInspectInstanceLoaded(ID)
  return self.CurrentCaseInspectInstanceList[ID] ~= nil
end

function s_CSM_CI_CaseInspectSystem:TryStartInspect(ID, DeltaTime)
  local Instance = self.CurrentCaseInspectInstanceList[ID]
  if nil == Instance then
    _SP.Logger.LogError(string.format("[CIS][StartGate] CI=%s Reason=InstanceMissing", tostring(ID)))
    self.StartGateStateMap[ID] = nil
    return
  end
  local bPreparing = Instance:GetInspectInstancePreparing() == true
  local bGameSystemStart = true == Instance:GetGameSystemStart()
  local bPuzzleReady = true == Instance:GetPuzzleInstanceReady()
  local GateSignature = string.format("%s|%s|%s", tostring(bPreparing), tostring(bGameSystemStart), tostring(bPuzzleReady))
  local GateState = self.StartGateStateMap[ID]
  if nil == GateState then
    GateState = {
      Signature = nil,
      WaitTime = 0,
      bTimeoutLogged = false
    }
    self.StartGateStateMap[ID] = GateState
  end
  GateState.WaitTime = GateState.WaitTime + (DeltaTime or 0)
  if GateState.Signature ~= GateSignature then
    GateState.Signature = GateSignature
    _SP.Logger.Log(string.format("[CIS][StartGate] %s Preparing=%s GameSystem=%s PuzzleReady=%s Wait=%.2f", GetInstanceContext(Instance), tostring(bPreparing), tostring(bGameSystemStart), tostring(bPuzzleReady), GateState.WaitTime))
  end
  local WaitTime = GateState.WaitTime
  if not GateState.bTimeoutLogged and WaitTime >= StartGateWarningSeconds and (not (bPreparing and bGameSystemStart) or not bPuzzleReady) then
    GateState.bTimeoutLogged = true
    _SP.Logger.LogWarn(string.format("[CIS][StartGate] WaitTimeout %s Preparing=%s GameSystem=%s PuzzleReady=%s Wait=%.2f", GetInstanceContext(Instance), tostring(bPreparing), tostring(bGameSystemStart), tostring(bPuzzleReady), WaitTime))
  end
  if bPreparing and bGameSystemStart and bPuzzleReady then
    _SP.Logger.Log(string.format("[CIS][StartGate] Passed %s Wait=%.2f", GetInstanceContext(Instance), WaitTime))
    self.StartGateStateMap[ID] = nil
    self.PendingStartCaseInspectID = nil
    self:StartInspect(ID)
  end
end

function s_CSM_CI_CaseInspectSystem:StartInspect(ID)
  self.CurrentInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self.CountdownTime = 0
  self.bCountdownEndNotified = false
  self.CurrentActiveCaseInspectInstance = self.CurrentCaseInspectInstanceList[ID]
  self.bHasExitGameSystem = false
  self.CurrentActiveCaseInspectInstance:StartInspect()
  _SP.Logger.Log(string.format("[CIS][Lifecycle] StartInspect %s Device=%s Countdown=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(self.CurrentInputDeviceType), tostring(self.CurrentActiveCaseInspectInstance.TemplateData.CountdownTime)))
  _SP.WorldStateSystem:OnLittleGameStart()
  _SP.ModuleManager:StartSwitchSubModuleGroup({
    "CaseInspectUI"
  }, {})
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.FastTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastTick)
end

function s_CSM_CI_CaseInspectSystem:OnInputDeviceChanged(DeviceType)
  local OldDeviceType = self.CurrentInputDeviceType
  self.CurrentInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  _SP.Logger.Log(string.format("[CIS][Input] DeviceChanged %s Old=%s EventValue=%s New=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(OldDeviceType), tostring(DeviceType), tostring(self.CurrentInputDeviceType)))
end

function s_CSM_CI_CaseInspectSystem:FinishCaseInspect(bIsSuccess)
  if self.GameplaySystemHandle then
    self.CurrentResult = bIsSuccess
    _SP.Logger.Log(string.format("[CIS][Cleanup] RequestFinish %s Result=%s HasRequestedExit=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(bIsSuccess), tostring(self.bHasExitGameSystem)))
    if not self.bHasExitGameSystem == true then
      self.bHasExitGameSystem = true
      self.FinishRequestTime = os.clock()
      self.GameplaySystemHandle:TryExit()
    else
      _SP.Logger.LogWarn(string.format("[CIS][Cleanup] DuplicateFinishRequest %s Result=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(bIsSuccess)))
    end
  else
    _SP.Logger.LogError(string.format("[CIS]:Finish Case Inspect, GameplaySystemHandle is nil"))
  end
end

function s_CSM_CI_CaseInspectSystem:OnCaseInspectUIGroupOver(ActiveModuleList)
  _SP.Logger.Log(string.format("[CIS][Cleanup] UIGroupClosed %s ActiveModuleList=%s", self.PendingCleanupContext or GetInstanceContext(self.CurrentActiveCaseInspectInstance), GetListString(ActiveModuleList)))
  if self.OnCaseInspectUIGroupOverHandle ~= nil then
    _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:UnRegister(self.OnCaseInspectUIGroupOverHandle)
    self.OnCaseInspectUIGroupOverHandle = nil
  end
  self:SetCaseInspectVisibilitySuppressed(false)
  if nil ~= self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  else
    _SP.Logger.LogError("[CIS][Cleanup] UIGroupClosed failed Reason=GameplaySystemHandleNil")
  end
  self.PendingCleanupContext = nil
end

function s_CSM_CI_CaseInspectSystem:FinishCaseInspectAfterGameSystemDeActive(bIsSuccess)
  if self.CurrentActiveCaseInspectInstance == nil then
    _SP.Logger.LogError(string.format("[CIS][Cleanup] FinishAfterDeActive failed Result=%s Reason=ActiveInstanceNil", tostring(bIsSuccess)))
    self:SetCaseInspectVisibilitySuppressed(false)
    return
  end
  local Instance = self.CurrentActiveCaseInspectInstance
  local Elapsed = self.FinishRequestTime and os.clock() - self.FinishRequestTime or -1
  _SP.Logger.Log(string.format("[CIS][Cleanup] FinishAfterDeActive begin %s Result=%s Elapsed=%.2f", GetInstanceContext(Instance), tostring(bIsSuccess), Elapsed))
  local PostProcessingSubModule = self:GetOtherSubModule("PostProcessing")
  if PostProcessingSubModule then
    PostProcessingSubModule:SetVignetteEffectWithParams(false)
    _SP.Logger.Log(string.format("[CIS][Cleanup] VignetteDisabled %s", GetInstanceContext(Instance)))
  else
    _SP.Logger.LogWarn(string.format("[CIS][Cleanup] PostProcessingModuleMissing %s", GetInstanceContext(Instance)))
  end
  self.OnUIStateChange:ExecuteIfBind(self.ParentSubModule.SubModuleConfig.CaseInspectState.None)
  _SP.Logger.Log(string.format("[CIS][Cleanup] UIStateChangedToNone %s", GetInstanceContext(Instance)))
  _SP.ModuleManager:StartSwitchSubModuleGroup({}, {
    "CaseInspectUI"
  })
  self.OnCaseInspectUIGroupOverHandle = _SP.ModuleManager.CurrentModule.OnSwitchModuleGroupOverDelegate:Register(self, self.OnCaseInspectUIGroupOver)
  Instance:FinishCaseInspectAfterGameSystemDeActive()
  _SP.WorldStateSystem:OnLittleGameEnd()
  self.CaseInspectResultBroadcast:Broadcast(Instance.TemplateData.ID, bIsSuccess)
  Instance:FinishCurrentPuzzle(bIsSuccess, "FinishCaseInspectAfterGameSystemDeActive")
  if bIsSuccess then
    Instance:HideCaseInspectInstance()
  end
  Instance.CurrentLayer = Instance.LayerType.Preparing
  Instance.bGameSystemStart = false
  self.PendingCleanupContext = string.format("CI=%s Puzzle=%s Type=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.TemplateData.PuzzleID), tostring(Instance.TemplateData.Type), tostring(Instance.CurrentLayer))
  self.CurrentActiveCaseInspectInstance = nil
  if nil ~= self.FastTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastTickHandle)
  end
  self.FastTickHandle = nil
  if nil ~= self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
  self.CurrentResult = nil
  self.bCountdownEndNotified = false
  self.PendingStartCaseInspectID = nil
  self.FinishRequestTime = nil
  _SP.Logger.Log(string.format("[CIS][Cleanup] FinishAfterDeActive complete CI=%s Puzzle=%s Result=%s", tostring(Instance.TemplateData.ID), tostring(Instance.TemplateData.PuzzleID), tostring(bIsSuccess)))
end

function s_CSM_CI_CaseInspectSystem:TryExitCurCaseInspectScene()
  if self.CurrentActiveCaseInspectInstance == nil then
    _SP.Logger.LogWarn("[CIS][Input] TryExitScene ignored Reason=ActiveInstanceNil")
    return
  end
  _SP.Logger.Log(string.format("[CIS][Input] TryExitScene %s", GetInstanceContext(self.CurrentActiveCaseInspectInstance)))
  self.CurrentActiveCaseInspectInstance:TryExitCurCaseInspectScene()
end

function s_CSM_CI_CaseInspectSystem:GetCurrentClueList()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:GetCurrentClueList()
  end
  return nil
end

function s_CSM_CI_CaseInspectSystem:GetCurrentObjectList()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance.ObjectToClueMap
  end
  return nil
end

function s_CSM_CI_CaseInspectSystem:GetCurrentCaseInspectCanExit()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    local Result = self.CurrentActiveCaseInspectInstance.TemplateData.CanExit
    return Result
  end
  return false
end

function s_CSM_CI_CaseInspectSystem:IsCameraCanMove()
  return IsCameraCanMoveBySceneInstance(GetActiveSceneCaseInspectInstance(self, true))
end

function s_CSM_CI_CaseInspectSystem:IsCameraCanMoveByID(ID)
  return IsCameraCanMoveBySceneInstance(self.CurrentCaseInspectInstanceList[ID])
end

function s_CSM_CI_CaseInspectSystem:IsAlternateLightEnabled()
  local Instance = self.CurrentActiveCaseInspectInstance
  if nil == Instance or nil == Instance.IsAlternateLightEnabled then
    return false
  end
  return Instance:IsAlternateLightEnabled() == true
end

function s_CSM_CI_CaseInspectSystem:OnMouseLeftClick(itemID)
  if self.bPause then
    _SP.Logger.Log(string.format("[CIS][Input] ClickRejected %s Item=%s Reason=Paused", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(itemID)))
    return
  end
  if self.CurrentActiveCaseInspectInstance == nil then
    _SP.Logger.LogWarn(string.format("[CIS][Input] ClickRejected Item=%s Reason=ActiveInstanceNil", tostring(itemID)))
    return
  end
  _SP.Logger.Log(string.format("[CIS][Input] Click %s Item=%s Device=%s", GetInstanceContext(self.CurrentActiveCaseInspectInstance), tostring(itemID), tostring(self.CurrentInputDeviceType)))
  self.CurrentActiveCaseInspectInstance:OnClick(itemID)
end

function s_CSM_CI_CaseInspectSystem:OnZoomButtonPress()
  if self.bPause then
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14302)
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:TriggerZoom(true)
  end
end

function s_CSM_CI_CaseInspectSystem:OnZoomButtonRelease()
  if self.bPause then
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14303)
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:TriggerZoom(false)
  end
end

function s_CSM_CI_CaseInspectSystem:OnHoldMoveKey(KeyValue)
  self.MoveValue.X = KeyValue.X
  self.MoveValue.Y = KeyValue.Y
end

function s_CSM_CI_CaseInspectSystem:OnPressMoveKey(KeyValue)
  self.PressedMoveKey = true
  self.MoveValue.X = KeyValue.X
  self.MoveValue.Y = KeyValue.Y
end

function s_CSM_CI_CaseInspectSystem:OnReleaseMoveKey(KeyValue)
  self.PressedMoveKey = false
  self.MoveValue.X = 0
  self.MoveValue.Y = 0
end

function s_CSM_CI_CaseInspectSystem:SetCameraWave(Vect2D)
  self.WaveValue.X = Vect2D.X
  self.WaveValue.Y = Vect2D.Y
end

function s_CSM_CI_CaseInspectSystem:SetRotVect2D(Vect2D)
  if nil == Vect2D then
    return
  end
  self.RotValue.X = Vect2D.X
  self.RotValue.Y = Vect2D.Y
end

function s_CSM_CI_CaseInspectSystem:AccumulateRotVect2D(Vect2D)
  if nil == Vect2D then
    return
  end
  self.RotValue.X = self.RotValue.X + Vect2D.X
  self.RotValue.Y = self.RotValue.Y + Vect2D.Y
end

function s_CSM_CI_CaseInspectSystem:GetShownClueIDList()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:GetShownClueIDList()
  end
  return {}
end

function s_CSM_CI_CaseInspectSystem:TryExitCurCaseInspect()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    _SP.Logger.Log(string.format("[CIS]:try exit current cast inspect"))
    self.CurrentActiveCaseInspectInstance:TryExitCurCaseInspect()
  end
end

function s_CSM_CI_CaseInspectSystem:IsCrosshairCanInteract()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:IsCrosshairCanInteract()
  end
  return false
end

function s_CSM_CI_CaseInspectSystem:GetHoveredClueID()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:GetHoveredClueID()
  end
  return nil
end

function s_CSM_CI_CaseInspectSystem:GetCurrentUIState()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:GetCurrentUIState()
  end
  return nil
end

function s_CSM_CI_CaseInspectSystem:GetCursorPos()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    return self.CurrentActiveCaseInspectInstance:GetCursorPos()
  end
  return nil
end

function s_CSM_CI_CaseInspectSystem:UpdateCursorPos(Pos)
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:UpdateCursorPos(Pos)
  end
end

function s_CSM_CI_CaseInspectSystem:TouchStart(Pos)
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:TouchStart(Pos)
  end
end

function s_CSM_CI_CaseInspectSystem:AutomaticAcquireAllItemClues()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:AutomaticAcquireAllItemClues()
  end
end

function s_CSM_CI_CaseInspectSystem:TryEnterEnjoymentMode()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:TryEnterEnjoyment()
  end
end

function s_CSM_CI_CaseInspectSystem:TryExitEnjoymentMode()
  if self.CurrentActiveCaseInspectInstance ~= nil then
    self.CurrentActiveCaseInspectInstance:TryExitEnjoyment()
  end
end

function s_CSM_CI_CaseInspectSystem:PauseGame()
  if self.bPause == true then
    return false
  end
  _SP.Logger.Log(string.format("[CIS]:Pause Game"))
  self.bPause = true
  return true
end

function s_CSM_CI_CaseInspectSystem:ResumeGame()
  if self.bPause == false then
    return false
  end
  _SP.Logger.Log(string.format("[CIS]:Resume Game"))
  self.bPause = false
  return true
end

function s_CSM_CI_CaseInspectSystem:UIStartComplete()
  _SP.Logger.Log(string.format("[CIS][Lifecycle] UIStartComplete %s", GetInstanceContext(self.CurrentActiveCaseInspectInstance)))
  if self.GameplaySystemHandle ~= nil then
    self.GameplaySystemHandle:OnSystemActiveFinished({BlinkBlackOut = false})
  else
    _SP.Logger.LogError("[CIS][Lifecycle] UIStartComplete failed Reason=GameplaySystemHandleNil")
  end
end

function s_CSM_CI_CaseInspectSystem:IsInSpecificCaseInspect(ID)
  if self.CurrentActiveCaseInspectInstance == nil then
    return false
  end
  if self.CurrentActiveCaseInspectInstance.TemplateData.ID == ID then
    return true
  end
  return false
end

function s_CSM_CI_CaseInspectSystem:RequestStartCaseInspect(ID)
  if self.CurrentActiveCaseInspectInstance then
    _SP.Logger.LogError(string.format("[CIS][Lifecycle] RequestStartFailed CI=%s ActiveCI=%s Reason=ActiveInstanceExists", tostring(ID), tostring(self.CurrentActiveCaseInspectInstance.TemplateData.ID)))
    return
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    if self.CurrentCaseInspectInstanceList[ID] == nil then
      _SP.Logger.Log(string.format("[CIS][StartGate] LazyLoad CI=%s Reason=NotPreloaded", tostring(ID)))
      self:LoadCaseInspectInstance(ID)
      if self.CurrentCaseInspectInstanceList[ID] == nil then
        _SP.Logger.LogWarn(string.format("[CIS][StartGate] LazyLoadFailed CI=%s Reason=InstanceMissingAfterLoad", tostring(ID)))
        return
      end
    end
    self.PendingStartCaseInspectID = ID
    self.StartGateStateMap[ID] = nil
    local Instance = self.CurrentCaseInspectInstanceList[ID]
    _SP.Logger.Log(string.format("[CIS][Lifecycle] RequestStart CI=%s Loaded=%s ActiveCI=%s", tostring(ID), tostring(nil ~= Instance), tostring(self.CurrentActiveCaseInspectInstance and self.CurrentActiveCaseInspectInstance.TemplateData.ID or nil)))
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.CaseInspect, {CaseInspectID = ID})
  else
    _SP.Logger.LogError(string.format("[CIS][Lifecycle] RequestStart failed CI=%s Reason=GameplaySystemDispatcherNil", tostring(ID)))
  end
end

return s_CSM_CI_CaseInspectSystem
