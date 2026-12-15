local s_BW_SpecialMove_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local InteractingObjectSMC = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function s_BW_SpecialMove_Manager:OnConstruct()
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:OnConstruct:"))
  self.InteractingObjects = {}
  self.WaitDestroyInteractingObjects = {}
  self.WaitUpdateInteractingObjects = {}
  self.InteractingObjectMetas = {}
  self.ModuleName = "SpecialMoveEditMode_"
  self.SystemFunction2SpecialMoveMap = {}
  self.SpecialMoveSystemFunctionMap = {}
  self.SystemFunctionTrigger2SpecialMoveMap = {}
  self.SpecialMoveTriggerSystemFunctionMap = {}
  self.SystemFunctionObserverMap = {}
  self.SpecialMoveInteractingStateHandle = nil
  self.bSpecialMoveInteractingHidden = false
end

function s_BW_SpecialMove_Manager:OnInitialize()
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:OnInitialize:"))
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  self:InitializeSpecialMoveDebugPanel()
  self.SettingChangeHandle = _SP.GameSettingSystem:RegisterGameSettingChangedDelegate(self, self.OnSettingChanged)
  self:ProcessSettingChanged(160001)
  self.OffLedgeProtectHintEnable = true
  self.OffLedgeProtectHintTimer = _SP.DeclarationUtil:LuaTimerEvent()
  self.OffLedgeProtectHintTimer:Bind(self, self.OnOffLedgeProtectHintTimerEnd)
  self:BuildSystemFunction2SpecialMoveMap()
  self:RegisterSystemFunctionObservers()
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.SpecialMoveInteractingStateHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.SpecialMoveInteracting, self, self.OnSpecialMoveInteractingStateChanged)
  end
end

function s_BW_SpecialMove_Manager:OnCoreTick(DeltaTime)
  for i = #self.WaitDestroyInteractingObjects, 1, -1 do
    local WaitDestroyInteractingObject = self.WaitDestroyInteractingObjects[i]
    if nil ~= WaitDestroyInteractingObject then
      if WaitDestroyInteractingObject:IsInteractingObjectCreated() then
        WaitDestroyInteractingObject:DestroyInteractingObject()
        table.remove(self.WaitDestroyInteractingObjects, i)
        break
      end
    else
      table.remove(self.WaitDestroyInteractingObjects, i)
    end
  end
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    return
  end
  for Key, SetupID in pairs(self.WaitUpdateInteractingObjects) do
    self:UpdateInteractingObjectParams(self.InteractingObjects[SetupID])
  end
  while true do
    local bSuccess, SetupID, Active, InteractingObjectInfo = SpecialMoveManager:PopActivateInteractingObjectID_CPP()
    if not bSuccess then
      break
    end
    self:ProcessInteractingObject(SetupID, Active, InteractingObjectInfo)
    if not Active then
    else
      break
    end
  end
  while true do
    local bSuccess, SetupID, Event = SpecialMoveManager:PopInteractingObjectEvent_CPP()
    if bSuccess then
      self:SendInteractingObjectLogicEvent(self.InteractingObjects[SetupID], tonumber(Event))
    end
    break
  end
  if nil ~= self.OffLedgeProtectHintTimer then
    if self.OffLedgeProtectHintEnable then
      local bOffLedgeProtected = SpecialMoveManager:GetOffLedgeProtected()
      if bOffLedgeProtected then
        self.OffLedgeProtectHintEnable = false
        self.OffLedgeProtectHintTimer:Start(false, 5.0)
        local popup = self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem")
        if popup then
          popup:ShowToastWidgetByID(1000012171)
        else
          _SP.Logger.LogError("s_BW_SpecialMove_Manager:OnCoreTick: PopupSystem is nil.")
        end
      end
    end
    self.OffLedgeProtectHintTimer:TickEvent(DeltaTime)
  end
end

function s_BW_SpecialMove_Manager:OnUnInitialize()
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:OnUnInitialize:"))
  self:UnRegisterSystemFunctionObservers()
  _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
  self.DynamicScaleChangeEventID = nil
  if self.SystemStateObserver and nil ~= self.SpecialMoveInteractingStateHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.SpecialMoveInteractingStateHandle)
    self.SpecialMoveInteractingStateHandle = nil
  end
  for Key, InteractingObject in pairs(self.InteractingObjects) do
    if nil ~= InteractingObject and nil ~= InteractingObject.ObjectHandle and nil ~= InteractingObject.ObjectHandle.Delegate_OnInteractingCreateOver then
      InteractingObject.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    end
  end
  self.InteractingObjects = {}
  for Key, Meta in pairs(self.InteractingObjectMetas) do
    if nil ~= Meta.LoadingHandle then
      Meta.LoadingHandle.OnLoadingOver:UnBind()
      Meta.LoadingHandle:OnUnInitialize()
    end
  end
  self.InteractingObjectMetas = {}
  if nil ~= self.SettingChangeHandle then
    _SP.GameSettingSystem:UnRegisterGameSettingChangedDelegate(self.SettingChangeHandle)
    self.SettingChangeHandle = nil
  end
  if self.OffLedgeProtectHintTimer then
    self.OffLedgeProtectHintTimer:Reset()
    self.OffLedgeProtectHintTimer:UnBind()
    self.OffLedgeProtectHintTimer = nil
  end
  self.SystemFunction2SpecialMoveMap = {}
  self.SpecialMoveSystemFunctionMap = {}
  self.SystemFunctionTrigger2SpecialMoveMap = {}
  self.SpecialMoveTriggerSystemFunctionMap = {}
end

function s_BW_SpecialMove_Manager:BuildSystemFunction2SpecialMoveMap()
  self.SystemFunction2SpecialMoveMap = {}
  self.SpecialMoveSystemFunctionMap = {}
  self.SystemFunctionTrigger2SpecialMoveMap = {}
  self.SpecialMoveTriggerSystemFunctionMap = {}
  local AllowedSpecialMoveTypeSet = self.ParentSubModule.SubModuleConfig.AllowedSpecialMoveTypeSet or {}
  self:BuildSpecialMoveControlMap(self.ParentSubModule.SubModuleConfig.SystemFunction2SpecialMoveMap or {}, AllowedSpecialMoveTypeSet, "SystemFunction2SpecialMoveMap", "SpecialMoveSystemFunctionMap", "Enabled")
  self:BuildSpecialMoveControlMap(self.ParentSubModule.SubModuleConfig.SystemFunctionTrigger2SpecialMoveMap or {}, AllowedSpecialMoveTypeSet, "SystemFunctionTrigger2SpecialMoveMap", "SpecialMoveTriggerSystemFunctionMap", "Intercept")
end

function s_BW_SpecialMove_Manager:BuildSpecialMoveControlMap(ConfigMap, AllowedSpecialMoveTypeSet, TargetMapName, ReverseMapName, ControlName)
  local TargetMap = self[TargetMapName]
  local ReverseMap = self[ReverseMapName]
  local InvalidSystemFunctionSet = {}
  local SpecialMoveOwnerCount = {}
  for SystemFunctionType, SpecialMoveTypeList in pairs(ConfigMap) do
    if type(SystemFunctionType) ~= "number" or type(SpecialMoveTypeList) ~= "table" or 0 == #SpecialMoveTypeList then
      InvalidSystemFunctionSet[SystemFunctionType] = true
      _SP.Logger.LogError("s_BW_SpecialMove_Manager:BuildSpecialMoveControlMap invalid %s system function config: %s", ControlName, tostring(SystemFunctionType))
    else
      local CurrentGroupTypeSet = {}
      for _, SpecialMoveType in ipairs(SpecialMoveTypeList) do
        if not AllowedSpecialMoveTypeSet[SpecialMoveType] or CurrentGroupTypeSet[SpecialMoveType] then
          InvalidSystemFunctionSet[SystemFunctionType] = true
          _SP.Logger.LogError("s_BW_SpecialMove_Manager:BuildSpecialMoveControlMap invalid %s special move type: %s", ControlName, tostring(SpecialMoveType))
        else
          CurrentGroupTypeSet[SpecialMoveType] = true
          SpecialMoveOwnerCount[SpecialMoveType] = (SpecialMoveOwnerCount[SpecialMoveType] or 0) + 1
        end
      end
    end
  end
  for SystemFunctionType, SpecialMoveTypeList in pairs(ConfigMap) do
    local bValidGroup = not InvalidSystemFunctionSet[SystemFunctionType]
    if bValidGroup then
      for _, SpecialMoveType in ipairs(SpecialMoveTypeList) do
        if 1 ~= SpecialMoveOwnerCount[SpecialMoveType] then
          bValidGroup = false
          _SP.Logger.LogError("s_BW_SpecialMove_Manager:BuildSpecialMoveControlMap duplicate %s special move owner: %s", ControlName, tostring(SpecialMoveType))
          break
        end
      end
    end
    if bValidGroup then
      local ValidSpecialMoveTypeList = {}
      TargetMap[SystemFunctionType] = ValidSpecialMoveTypeList
      for _, SpecialMoveType in ipairs(SpecialMoveTypeList) do
        ValidSpecialMoveTypeList[#ValidSpecialMoveTypeList + 1] = SpecialMoveType
        ReverseMap[SpecialMoveType] = SystemFunctionType
      end
    end
  end
end

function s_BW_SpecialMove_Manager:RegisterSystemFunctionObservers()
  self.SystemFunctionObserverMap = {}
  local SystemFunctionSet = {}
  for SystemFunctionType in pairs(self.SystemFunction2SpecialMoveMap) do
    SystemFunctionSet[SystemFunctionType] = true
  end
  for SystemFunctionType in pairs(self.SystemFunctionTrigger2SpecialMoveMap) do
    SystemFunctionSet[SystemFunctionType] = true
  end
  for SystemFunctionType in pairs(SystemFunctionSet) do
    local ObserverHandle = _SP.SystemFunctionController:RequestSystemObserverHandle(SystemFunctionType)
    if not ObserverHandle then
      _SP.Logger.LogError("s_BW_SpecialMove_Manager:RegisterSystemFunctionObservers observer handle is nil: %s", tostring(SystemFunctionType))
    else
      local EnableBindID = ObserverHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
      local DisableBindID = ObserverHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
      if type(EnableBindID) ~= "number" or EnableBindID < 0 or type(DisableBindID) ~= "number" or DisableBindID < 0 then
        if type(EnableBindID) == "number" and EnableBindID >= 0 then
          ObserverHandle:UnRegisterOnSystemFunctionEnable(EnableBindID)
        end
        if type(DisableBindID) == "number" and DisableBindID >= 0 then
          ObserverHandle:UnRegisterOnSystemFunctionDisable(DisableBindID)
        end
        _SP.Logger.LogError("s_BW_SpecialMove_Manager:RegisterSystemFunctionObservers register failed: %s", tostring(SystemFunctionType))
      else
        self.SystemFunctionObserverMap[SystemFunctionType] = {
          Handle = ObserverHandle,
          EnableBindID = EnableBindID,
          DisableBindID = DisableBindID
        }
        local bSystemFunctionValid = _SP.SystemFunctionController:IsSystemFunctionValid(SystemFunctionType)
        local bSystemFunctionEnable = not bSystemFunctionValid or _SP.SystemFunctionController:IsSystemFunctionEnable(SystemFunctionType) ~= false
        self:ApplySystemFunctionEnableState(SystemFunctionType, bSystemFunctionEnable)
      end
    end
  end
end

function s_BW_SpecialMove_Manager:UnRegisterSystemFunctionObservers()
  for SystemFunctionType, ObserverInfo in pairs(self.SystemFunctionObserverMap) do
    self:ApplySystemFunctionEnableState(SystemFunctionType, true)
    ObserverInfo.Handle:UnRegisterOnSystemFunctionEnable(ObserverInfo.EnableBindID)
    ObserverInfo.Handle:UnRegisterOnSystemFunctionDisable(ObserverInfo.DisableBindID)
  end
  self.SystemFunctionObserverMap = {}
end

function s_BW_SpecialMove_Manager:OnSystemFunctionEnable(SystemFunctionType)
  self:ApplySystemFunctionEnableState(SystemFunctionType, true)
end

function s_BW_SpecialMove_Manager:OnSystemFunctionDisable(SystemFunctionType)
  self:ApplySystemFunctionEnableState(SystemFunctionType, false)
end

function s_BW_SpecialMove_Manager:ApplySystemFunctionEnableState(SystemFunctionType, bEnable)
  local SpecialMoveTypeList = self.SystemFunction2SpecialMoveMap[SystemFunctionType]
  if SpecialMoveTypeList then
    for _, SpecialMoveType in ipairs(SpecialMoveTypeList) do
      self:SetSpecialMoveEnabled(SpecialMoveType, bEnable)
    end
  end
  local TriggerSpecialMoveTypeList = self.SystemFunctionTrigger2SpecialMoveMap[SystemFunctionType]
  if TriggerSpecialMoveTypeList then
    for _, SpecialMoveType in ipairs(TriggerSpecialMoveTypeList) do
      self:SetSpecialMoveIntercept(SpecialMoveType, not bEnable)
    end
  end
end

function s_BW_SpecialMove_Manager:SetSpecialMoveEnabled(SpecialMoveType, bEnable)
  local SPSpecialMoveManager = self:GetSPSpecialMoveManager()
  if not SPSpecialMoveManager then
    return false
  end
  SPSpecialMoveManager:SetSpecialMoveEnabled(SpecialMoveType, bEnable)
  return true
end

function s_BW_SpecialMove_Manager:SetSpecialMoveIntercept(SpecialMoveType, bIntercept)
  local SPSpecialMoveManager = self:GetSPSpecialMoveManager()
  if not SPSpecialMoveManager then
    return false
  end
  SPSpecialMoveManager:SetSpecialMoveIntercept(SpecialMoveType, bIntercept)
  return true
end

function s_BW_SpecialMove_Manager:GetSPSpecialMoveManager()
  local SpecialMoveManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSpecialMoveManager.StaticClass())
  if nil == SpecialMoveManager then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:GetSPSpecialMoveManager:: SpecialMoveManager is nil."))
  end
  return SpecialMoveManager
end

function s_BW_SpecialMove_Manager:ProcessInteractingObject(InSetupID, bInActive, Info)
  local InteractingObjectSubModule = self:GetOtherSubModule("InteractingObjectSubModule")
  local InteractingObjectLoader = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
  if bInActive then
    if nil == Info then
      return
    end
    local InInteractingObjectID = tonumber(Info.SMIO_InteractingObjectID)
    local InSpawnRotator = _SP.TypeConversion.toLuaQuat(Info.SMIO_SpawnTransform.Rotation):ToRotator()
    local InSpawnTranslation = _SP.TypeConversion.toLuaVector(Info.SMIO_SpawnTransform.Translation)
    local InSpawnTransform = _SP.TypeConversion.NewTransform(InSpawnTranslation, InSpawnRotator)
    local InNeedTick = Info.SMIO_NeedTick
    self.InteractingObjects[InSetupID] = {
      SetupID = InSetupID,
      InteractingObjectID = InInteractingObjectID,
      Transform = InSpawnTransform,
      NeedTick = InNeedTick,
      IsCreated = false,
      LogicEvent = 0
    }
    if nil == self.InteractingObjectMetas[InInteractingObjectID] then
      local LoadingHandle = InteractingObjectLoader:LoadInteractingObject(InInteractingObjectID, self.ModuleName)
      LoadingHandle.OnLoadingOver:Bind(self, self.OnInteractingObjectLoadOver)
      self.InteractingObjectMetas[InInteractingObjectID] = {
        LoadingHandle = LoadingHandle,
        IsLoaded = false,
        WaitSpawnList = {InSetupID}
      }
    elseif self.InteractingObjectMetas[InInteractingObjectID].IsLoaded then
      local LoadingHandle = self.InteractingObjectMetas[InInteractingObjectID].LoadingHandle
      if nil ~= LoadingHandle then
        self.InteractingObjects[InSetupID].ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(InSpawnTransform, 0)
        self.InteractingObjects[InSetupID].ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, InSetupID)
      end
    else
      table.insert(self.InteractingObjectMetas[InInteractingObjectID].WaitSpawnList, InSetupID)
    end
  else
    if nil == self.InteractingObjects[InSetupID] then
      return
    end
    local InteractingObject = self.InteractingObjects[InSetupID]
    if nil ~= InteractingObject and nil ~= InteractingObject.ObjectHandle then
      InteractingObject.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
      table.insert(self.WaitDestroyInteractingObjects, InteractingObject.ObjectHandle)
    end
    self.InteractingObjects[InSetupID] = nil
    self.WaitUpdateInteractingObjects[InSetupID] = nil
  end
end

function s_BW_SpecialMove_Manager:OnInteractingObjectLoadOver(InteractingObjectID)
  local Meta = self.InteractingObjectMetas[InteractingObjectID]
  if nil ~= Meta then
    Meta.IsLoaded = true
    for Key, SetupID in ipairs(Meta.WaitSpawnList) do
      local InteractingObject = self.InteractingObjects[SetupID]
      if nil ~= InteractingObject and nil ~= Meta.LoadingHandle then
        InteractingObject.ObjectHandle = Meta.LoadingHandle:CreateLoadedInteractingObject(InteractingObject.Transform, 0)
        InteractingObject.ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnInteractingObjectCreateOver, SetupID)
      end
    end
    Meta.WaitSpawnList = {}
  end
end

function s_BW_SpecialMove_Manager:OnInteractingObjectCreateOver(InteractingObjectInstanceID, SetupID)
  local InteractingObject = self.InteractingObjects[SetupID]
  if nil == InteractingObject then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:OnInteractingObjectCreateOver:: [%d] " .. "InteractingObject is nil. SetupID:[%s], InteractingObjectInstanceID:[%s]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter()), tostring(SetupID), tostring(InteractingObjectInstanceID)))
    return
  end
  InteractingObject.IsCreated = true
  if true == self.bSpecialMoveInteractingHidden and nil ~= InteractingObject.ObjectHandle then
    InteractingObject.ObjectHandle:SetHideInGame(true, false)
  end
  if InteractingObject.NeedTick == false and nil ~= InteractingObject.ObjectHandle then
    InteractingObject.ObjectHandle:SetInteractingObjectDeActive()
  end
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil ~= SpecialMoveManager then
    SpecialMoveManager:CallInteractingObjectCreateOver(SetupID, InteractingObjectInstanceID)
  end
end

function s_BW_SpecialMove_Manager:OnSpecialMoveInteractingStateChanged(bDisable)
  self.bSpecialMoveInteractingHidden = bDisable
  for Key, InteractingObject in pairs(self.InteractingObjects) do
    if nil ~= InteractingObject and InteractingObject.IsCreated == true and nil ~= InteractingObject.ObjectHandle then
      InteractingObject.ObjectHandle:SetHideInGame(bDisable, false)
    end
  end
end

function s_BW_SpecialMove_Manager:SendInteractingObjectLogicEvent(InteractingObject, InLogicEvent)
  local bNeedUpdate = false
  local bIntercepted = false
  local InterceptSpecialMoveType
  local LogicEventKey = ""
  if InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_HookExecuteIntercept then
    LogicEventKey = "LogicEvent_HookExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.HookMove
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_JumpUpIntercept then
    LogicEventKey = "LogicEvent_JumpUpIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.SM_JumpUp
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_CrouchingExecuteIntercept then
    LogicEventKey = "LogicEvent_CrouchingExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.Crouching
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_ShortCrouchingExecuteIntercept then
    LogicEventKey = "LogicEvent_ShortCrouchingExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.ShortCrouching
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_NarrowWalkingExecuteIntercept then
    LogicEventKey = "LogicEvent_NarrowWalkingExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.NarrowWalking
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_StartFlightTrackPositive then
    LogicEventKey = "LogicEvent_StartFlightTrackPositive"
    bNeedUpdate = true
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_EndFlightTrackPositive then
    LogicEventKey = "LogicEvent_EndFlightTrackPositive"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_StartFlightTrackNegative then
    LogicEventKey = "LogicEvent_StartFlightTrackNegative"
    bNeedUpdate = true
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_EndFlightTrackNegative then
    LogicEventKey = "LogicEvent_EndFlightTrackNegative"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidAscentValid then
    LogicEventKey = "LogicEvent_RapidAscentValid"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidAscentExecute then
    LogicEventKey = "LogicEvent_RapidAscentExecute"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidAscentExecuteIntercept then
    LogicEventKey = "LogicEvent_RapidAscentExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.SM_RapidAscent
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidAscentExit then
    LogicEventKey = "LogicEvent_RapidAscentExit"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidAscentInvalid then
    LogicEventKey = "LogicEvent_RapidAscentInvalid"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidDescentValid then
    LogicEventKey = "LogicEvent_RapidDescentValid"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidDescentExecute then
    LogicEventKey = "LogicEvent_RapidDescentExecute"
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidDescentExecuteIntercept then
    LogicEventKey = "LogicEvent_RapidDescentExecuteIntercept"
    bIntercepted = true
    InterceptSpecialMoveType = UE.ESPSpecialMoveFunction.SM_RapidDescent
  elseif InLogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_RapidDescentInvalid then
    LogicEventKey = "LogicEvent_RapidDescentInvalid"
  else
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:SendInteractingObjectLogicEvent:: [%d] Invalid LogicEvent:[%d]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter()), InLogicEvent))
    return
  end
  if bIntercepted then
    _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:SendInteractingObjectLogicEvent:: [%d] Intercepted LogicEvent:[%d]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter()), InLogicEvent))
    self:TryShowSpecialMoveInterceptToast(InterceptSpecialMoveType)
  end
  if nil == InteractingObject or InteractingObject.IsCreated == false then
    return
  end
  InteractingObject.LogicEvent = InLogicEvent
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:SendInteractingObjectLogicEvent:: [%d] SetupID:[%d] [%d]:[%s]", tonumber(UE.USPGlobalTimeSystem:GetSPFrameCounter()), InteractingObject.SetupID, InLogicEvent, LogicEventKey))
  InteractingObject.ObjectHandle.StateFlowItem:SendConditionLogicEvent(LogicEventKey)
  InteractingObject.ObjectHandle.StateFlowItem:TryCallStateConditionFunction(InteractingObjectSMC.ConditionType.SpecialMoveAction, "OnReceiveLogicEvent", LogicEventKey)
  if bNeedUpdate then
    self.WaitUpdateInteractingObjects[InteractingObject.SetupID] = InteractingObject.SetupID
  else
    self.WaitUpdateInteractingObjects[InteractingObject.SetupID] = nil
  end
  self:UpdateInteractingObjectParams(InteractingObject)
end

function s_BW_SpecialMove_Manager:TryShowSpecialMoveInterceptToast(SpecialMoveType)
  local SystemFunctionType = self.SpecialMoveTriggerSystemFunctionMap[SpecialMoveType]
  if not SystemFunctionType then
    return false
  end
  local SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if not SystemStateObserver then
    return false
  end
  return SystemStateObserver:TryShowSystemFunctionDisableToast(SystemFunctionType)
end

function s_BW_SpecialMove_Manager:UpdateInteractingObjectParams(InteractingObject)
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    return
  end
  if nil ~= InteractingObject and InteractingObject.IsCreated then
    local LocationLua
    if InteractingObject.LogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_StartFlightTrackPositive or InteractingObject.LogicEvent == UE.ESPSpecialMoveInteractingEvent.LogicEvent_StartFlightTrackNegative then
      local LocationUE = SpecialMoveManager:GetLocationByCurrentSpecialMove()
      LocationLua = _SP.BaseType.FVector:new(LocationUE.X, LocationUE.Y, LocationUE.Z)
    else
      LocationLua = _SP.BaseType.FVector:Zero()
    end
    InteractingObject.ObjectHandle.StateFlowItem:SetParamValue(LocationLua)
  end
end

function s_BW_SpecialMove_Manager:CallSpecialMoveAction(InInteractingInstanceID, InAction)
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    return
  end
  return SpecialMoveManager:CallSpecialMoveAction(InInteractingInstanceID, InAction)
end

function s_BW_SpecialMove_Manager:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:OnDynamicScaleChange: SpecialMoveManager is nil"))
    return
  end
  SpecialMoveManager:SetDynamicScale(ScalePlatform, ScaleLevel)
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil == PlatformConfig then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:OnDynamicScaleChange: Not found [%d] scale platform config, Use default config ", ScalePlatform))
    return
  end
  local LevelConfig = PlatformConfig[ScaleLevel]
  if nil == LevelConfig then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:OnDynamicScaleChange: Not found [%d] scale level config, Use default config ", ScaleLevel))
    return
  end
  local MaxActivatableDistance = LevelConfig.MaxActivatableDistance
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:OnDynamicScaleChange: ScaleLevel:[%s], ScalePlatform:[%s], MaxActivatableDistance:[%.2f]", ScaleLevel, ScalePlatform, MaxActivatableDistance))
  SpecialMoveManager:SetMaxActivatableDistance(MaxActivatableDistance)
end

function s_BW_SpecialMove_Manager:InitializeSpecialMoveDebugPanel()
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:InitializeSpecialMoveDebugPanel: SpecialMoveManager is nil"))
    return
  end
  local MaxActivatableDistanceData = {
    type = "input",
    hinttext = "input max activatable distance",
    width = 500,
    value = SpecialMoveManager:GetMaxActivatableDistance()
  }
end

function s_BW_SpecialMove_Manager:SetMaxActivatableDistance(InDistance)
  _SP.Logger.Log(string.format("s_BW_SpecialMove_Manager:SetMaxActivatableDistance: InDistance:[%d]", tonumber(InDistance)))
  local SpecialMoveManager = self:GetSPSpecialMoveManager()
  if nil == SpecialMoveManager then
    _SP.Logger.LogError(string.format("s_BW_SpecialMove_Manager:SetMaxActivatableDistance: SpecialMoveManager is nil"))
    return
  end
  SpecialMoveManager:SetMaxActivatableDistance(tonumber(InDistance))
end

function s_BW_SpecialMove_Manager:ShowMaxActivatableDistance()
  local Command = "SP.SpecialMove.ShowMaxActivatableDistance"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:SpecialMoveEnableVaulting()
  local Command = "SP.SpecialMove.EnableVaulting"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:SpecialMoveEnableCrouching()
  local Command = "SP.SpecialMove.EnableCrouching"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:SpecialMoveEnableNarrowWalking()
  local Command = "SP.SpecialMove.EnableNarrowWalking"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:SpecialMoveEnableEnterFall()
  local Command = "SP.SpecialMove.EnableEnterFall"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:SpecialMoveEnableMantle()
  local Command = "SP.SpecialMove.EnableMantle"
  local bValue = UE.UKismetSystemLibrary.GetConsoleVariableBoolValue(Command)
  UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), Command .. " " .. tostring(not bValue))
end

function s_BW_SpecialMove_Manager:ToggleInteractingObjectHide()
  self:OnSpecialMoveInteractingStateChanged(not self.bSpecialMoveInteractingHidden)
end

function s_BW_SpecialMove_Manager:OnSettingChanged(ChangedSettingId)
  for k, v in pairs(ChangedSettingId) do
    if true == v then
      self:ProcessSettingChanged(k)
    end
  end
end

function s_BW_SpecialMove_Manager:ProcessSettingChanged(InKey)
  if InKey == _SP.DataManager.DataEnumTypeConfig.ESettingID.Edgeprotection then
    local SettingValue = _SP.GameSettingSystem:GetSettingValue(InKey)
    local SpecialMoveManager = self:GetSPSpecialMoveManager()
    if nil ~= SpecialMoveManager then
      SpecialMoveManager:SetOffLedgeProtect(1 == SettingValue and true or false)
    end
  end
end

function s_BW_SpecialMove_Manager:OnOffLedgeProtectHintTimerEnd()
  self.OffLedgeProtectHintEnable = true
end

return s_BW_SpecialMove_Manager
