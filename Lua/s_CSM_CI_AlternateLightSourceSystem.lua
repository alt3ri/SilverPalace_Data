local s_CSM_CI_AlternateLightSourceSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function IsFiniteNumber(Value)
  return type(Value) == "number" and Value == Value and Value ~= math.huge and Value ~= -math.huge
end

local function ValidateOptionValue(RawValue, Limit, DefaultValue, Context, KeyName, FallbackLogMap)
  local Value = tonumber(RawValue)
  local bValid = IsFiniteNumber(Value)
  if bValid and nil ~= Limit then
    if nil ~= Limit.Min and Value < Limit.Min then
      bValid = false
    end
    if nil ~= Limit.Max and Value > Limit.Max then
      bValid = false
    end
  end
  if bValid then
    return Value
  end
  if nil ~= FallbackLogMap and true ~= FallbackLogMap[KeyName] then
    FallbackLogMap[KeyName] = true
    _SP.Logger.LogError(string.format("[CIS][ALS]:read option value invalid %s Key=%s Raw=%s Fallback=%s", Context, tostring(KeyName), tostring(RawValue), tostring(DefaultValue)))
  end
  return DefaultValue
end

local function BuildIndexSet(Array)
  local Set = {}
  if nil == Array then
    return Set
  end
  if nil ~= Array.Length then
    for i = 1, Array:Length() do
      local Value = Array:Get(i)
      if nil ~= Value then
        Set[Value] = true
      end
    end
    return Set
  end
  for i = 1, #Array do
    Set[Array[i]] = true
  end
  return Set
end

function s_CSM_CI_AlternateLightSourceSystem:OnConstruct(waitingList)
  local SubModuleConfig = self.SubModuleConfig
  self.AlternateLightObjectID = SubModuleConfig.AlternateLightObjectID
  self.AlternateLightModuleName = SubModuleConfig.AlternateLightModuleName
  self.AlternateLightStartState = SubModuleConfig.AlternateLightStartState
  self.AlternateLightLogicEventKey = SubModuleConfig.AlternateLightLogicEventKey
  self.AlternateLightMode = SubModuleConfig.AlternateLightMode
  self.SampleRingCount = SubModuleConfig.AlternateLightSampleRingCount
  self.DefaultNormalOuterConeAngle = SubModuleConfig.AlternateLightDefaultNormalOuterConeAngle
  self.DefaultNormalInnerConeAngle = SubModuleConfig.AlternateLightDefaultNormalInnerConeAngle
  self.DefaultInspectOuterConeAngle = SubModuleConfig.AlternateLightDefaultInspectOuterConeAngle
  self.DefaultInspectInnerConeAngle = SubModuleConfig.AlternateLightDefaultInspectInnerConeAngle
  self.DefaultNormalIntensity = SubModuleConfig.AlternateLightDefaultNormalIntensity
  self.DefaultNormalAttenuationRadius = SubModuleConfig.AlternateLightDefaultNormalAttenuationRadius
  self.DefaultInspectIntensity = SubModuleConfig.AlternateLightDefaultInspectIntensity
  self.DefaultInspectAttenuationRadius = SubModuleConfig.AlternateLightDefaultInspectAttenuationRadius
  self.FacingGateCosValue = math.cos(math.rad(SubModuleConfig.ThresholdAngle))
  local ClueShowType
  if _SP.DataManager ~= nil and nil ~= _SP.DataManager.DataEnumTypeConfig then
    ClueShowType = _SP.DataManager.DataEnumTypeConfig.CaseInspectClueShowType
  end
  local EnumClueShowType
  if nil ~= ClueShowType then
    EnumClueShowType = ClueShowType[SubModuleConfig.AlternateLightClueShowType]
  end
  self.AlternateLightClueShowTypeValue = nil ~= EnumClueShowType and EnumClueShowType or SubModuleConfig.AlternateLightClueShowTypeDefaultValue
  self.OnLightOpenBroadcast = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnLightCloseBroadcast = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FallbackLogMap = {}
  self.Instance = nil
  self.LoadingHandle = nil
  self.ObjectHandle = nil
  self.InteractingObjectLoaderSystem = nil
  self.NativeSystem = nil
  self.bSessionActive = false
  self.bLightOn = false
  self.CurrentLightState = nil
  self.bTargetsCreated = false
  self.bDebugEnabled = false
  self.CurrentMode = nil
  self.OperateItemPose = nil
  self.HiddenClueDataList = {}
  self.ClueDataByID = {}
  self.ClueLayerByID = {}
  self.TargetClueIDList = {}
  self.ExposureTime = {}
  self.RevealedClue = {}
  self.InteractReadyClue = {}
end

function s_CSM_CI_AlternateLightSourceSystem:OnInitialize(waitingList)
  self.NativeSystem = _SP.GetSPGameSystem(UE.USPCaseInspectAlternateLightSystem.StaticClass())
  if self.NativeSystem == nil then
    _SP.Logger.LogWarn("[CIS][ALS]:initialize native system failed Reason=USPCaseInspectAlternateLightSystemMissing")
    return
  end
  local KeyConfig = self.SubModuleConfig.CaseInspectConfigKey
  local CaseInspectConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CaseInspectConfig)
  if nil == CaseInspectConfigTable then
    _SP.Logger.LogError("[CIS][ALS]:get case inspect config failed TableMissing=C_CaseInspectConfig")
    return
  end
  self.RevealTimeSeconds = CaseInspectConfigTable[KeyConfig.RevealTime] / 1000
  self.HiddenClueBoxSide = CaseInspectConfigTable[KeyConfig.HiddenClueCollisionBoxSide]
end

function s_CSM_CI_AlternateLightSourceSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CI_AlternateLightSourceSystem:OnActive()
end

function s_CSM_CI_AlternateLightSourceSystem:OnClear(waitingList)
  self:EndInspectInstance(self.Instance)
end

function s_CSM_CI_AlternateLightSourceSystem:OnUnInitialize()
  self:EndInspectInstance(self.Instance)
  self.OnLightOpenBroadcast:RemoveAll()
  self.OnLightCloseBroadcast:RemoveAll()
  self.NativeSystem = nil
end

function s_CSM_CI_AlternateLightSourceSystem:RegisterLightOpenBroadcast(luaobject, callback, ...)
  return self.OnLightOpenBroadcast:Register(luaobject, callback, ...)
end

function s_CSM_CI_AlternateLightSourceSystem:UnregisterLightOpenBroadcast(bindID)
  self.OnLightOpenBroadcast:UnRegister(bindID)
end

function s_CSM_CI_AlternateLightSourceSystem:RegisterLightCloseBroadcast(luaobject, callback, ...)
  return self.OnLightCloseBroadcast:Register(luaobject, callback, ...)
end

function s_CSM_CI_AlternateLightSourceSystem:UnregisterLightCloseBroadcast(bindID)
  self.OnLightCloseBroadcast:UnRegister(bindID)
end

function s_CSM_CI_AlternateLightSourceSystem:GetInstanceContext()
  local Instance = self.Instance
  if nil == Instance or nil == Instance.TemplateData then
    return "CI=nil Layer=nil"
  end
  return string.format("CI=%s Layer=%s", tostring(Instance.TemplateData.ID), tostring(Instance.CurrentLayer))
end

function s_CSM_CI_AlternateLightSourceSystem:IsAvailable()
  return self.bSessionActive == true
end

function s_CSM_CI_AlternateLightSourceSystem:UpdateAimByScreenPosition(ScreenPosition)
  if self.bSessionActive ~= true or true ~= self.bLightOn or self.ObjectHandle == nil then
    return false
  end
  local Instance = self.Instance
  if nil == Instance or self:GetModeByLayer(Instance.CurrentLayer) == self.AlternateLightMode.InspectItem then
    return false
  end
  if not (nil ~= ScreenPosition and IsFiniteNumber(ScreenPosition.X)) or not IsFiniteNumber(ScreenPosition.Y) then
    return false
  end
  local NativeSystem = self.NativeSystem
  local X, Y, Z = _SP.CameraSystem:GetCameraLocationRotation()
  if nil == NativeSystem or nil == X or nil == Y or nil == Z then
    return false
  end
  local Direction = NativeSystem:GetWorldDirectionByScreenPosition(_SP.GetWorld(), ScreenPosition)
  if not (nil ~= Direction and IsFiniteNumber(Direction.X) and IsFiniteNumber(Direction.Y)) or not IsFiniteNumber(Direction.Z) then
    return false
  end
  if Direction.X * Direction.X + Direction.Y * Direction.Y + Direction.Z * Direction.Z <= 1.0E-6 then
    return false
  end
  return true == NativeSystem:UpdateLightPose(UE.FVector(X, Y, Z), UE.UKismetMathLibrary.Conv_VectorToRotator(Direction))
end

function s_CSM_CI_AlternateLightSourceSystem:IsClueRevealCompleted(ClueID)
  return self.RevealedClue[ClueID] == true
end

function s_CSM_CI_AlternateLightSourceSystem:IsClueInteractReady(ClueID)
  return self.InteractReadyClue[ClueID] == true
end

function s_CSM_CI_AlternateLightSourceSystem:IsHiddenAlternateLightClue(ClueData)
  if nil == ClueData or ClueData.bInitialHide ~= true then
    return false
  end
  if nil == ClueData.ShowType then
    return true
  end
  local ShowType = tonumber(ClueData.ShowType)
  if nil == ShowType then
    return true
  end
  return ShowType == self.AlternateLightClueShowTypeValue
end

function s_CSM_CI_AlternateLightSourceSystem:GetModeByLayer(Layer)
  local Instance = self.Instance
  if nil ~= Instance and Layer == Instance.LayerType.InspectItem then
    return self.AlternateLightMode.InspectItem
  end
  return self.AlternateLightMode.Normal
end

function s_CSM_CI_AlternateLightSourceSystem:BeginInspectInstance(Instance)
  if nil == Instance then
    return
  end
  self:EndInspectInstance(self.Instance)
  self.Instance = Instance
  self.bSessionActive = true
  self.bLightOn = false
  self.CurrentLightState = self.SubModuleConfig.AlternateLightStartState
  self.bTargetsCreated = false
  self.CurrentMode = nil
  self.OperateItemPose = nil
  self.ExposureTime = {}
  self.RevealedClue = {}
  self.InteractReadyClue = {}
  self.FallbackLogMap = {}
  local Config = self.SubModuleConfig
  local KeyConfig = Config.AlternateLightConfigKey
  local CaseInspectID = Instance.TemplateData and Instance.TemplateData.ID
  local SheetName = Config.AlternateLightConfigSheetPrefix .. tostring(CaseInspectID)
  local Context = string.format("CI=%s Sheet=%s", tostring(CaseInspectID), tostring(SheetName))
  local ALSConfig = {}
  local Sheet = _SP.DataManager:GetTable(SheetName)
  if nil == Sheet then
    _SP.Logger.LogError(string.format("[CIS][ALS]:read alternate light params failed TableMissing=%s", tostring(SheetName)))
    return
  else
    for _, Row in pairs(Sheet) do
      if nil ~= Row.Key then
        ALSConfig[Row.Key] = Row.Value
      end
    end
  end
  self.NormalOuterConeAngle = ValidateOptionValue(ALSConfig[KeyConfig.NormalOuterConeAngle], Config.AlternateLightNormalOuterConeAngleLimit, self.DefaultNormalOuterConeAngle, Context, KeyConfig.NormalOuterConeAngle, self.FallbackLogMap)
  self.NormalInnerConeAngle = ValidateOptionValue(ALSConfig[KeyConfig.NormalInnerConeAngle], Config.AlternateLightNormalInnerConeAngleLimit, self.DefaultNormalInnerConeAngle, Context, KeyConfig.NormalInnerConeAngle, self.FallbackLogMap)
  self.InspectOuterConeAngle = ValidateOptionValue(ALSConfig[KeyConfig.InspectOuterConeAngle], Config.AlternateLightInspectOuterConeAngleLimit, self.DefaultInspectOuterConeAngle, Context, KeyConfig.InspectOuterConeAngle, self.FallbackLogMap)
  self.InspectInnerConeAngle = ValidateOptionValue(ALSConfig[KeyConfig.InspectInnerConeAngle], Config.AlternateLightInspectInnerConeAngleLimit, self.DefaultInspectInnerConeAngle, Context, KeyConfig.InspectInnerConeAngle, self.FallbackLogMap)
  self.NormalIntensity = ValidateOptionValue(ALSConfig[KeyConfig.NormalIntensity], Config.AlternateLightNormalIntensityLimit, self.DefaultNormalIntensity, Context, KeyConfig.NormalIntensity, self.FallbackLogMap)
  self.NormalAttenuationRadius = ValidateOptionValue(ALSConfig[KeyConfig.NormalAttenuationRadius], Config.AlternateLightNormalAttenuationRadiusLimit, self.DefaultNormalAttenuationRadius, Context, KeyConfig.NormalAttenuationRadius, self.FallbackLogMap)
  self.InspectIntensity = ValidateOptionValue(ALSConfig[KeyConfig.InspectIntensity], Config.AlternateLightInspectIntensityLimit, self.DefaultInspectIntensity, Context, KeyConfig.InspectIntensity, self.FallbackLogMap)
  self.InspectAttenuationRadius = ValidateOptionValue(ALSConfig[KeyConfig.InspectAttenuationRadius], Config.AlternateLightInspectAttenuationRadiusLimit, self.DefaultInspectAttenuationRadius, Context, KeyConfig.InspectAttenuationRadius, self.FallbackLogMap)
  if self.NormalInnerConeAngle > self.NormalOuterConeAngle then
    _SP.Logger.LogError(string.format("[CIS][ALS]:inner cone angle clamped %s Key=%s Inner=%s Outer=%s", Context, tostring(KeyConfig.NormalInnerConeAngle), tostring(self.NormalInnerConeAngle), tostring(self.NormalOuterConeAngle)))
    self.NormalInnerConeAngle = self.NormalOuterConeAngle
  end
  if self.InspectInnerConeAngle > self.InspectOuterConeAngle then
    _SP.Logger.LogError(string.format("[CIS][ALS]:inner cone angle clamped %s Key=%s Inner=%s Outer=%s", Context, tostring(KeyConfig.InspectInnerConeAngle), tostring(self.InspectInnerConeAngle), tostring(self.InspectOuterConeAngle)))
    self.InspectInnerConeAngle = self.InspectOuterConeAngle
  end
  self.HiddenClueDataList = {}
  self.ClueDataByID = {}
  self.ClueLayerByID = {}
  self.TargetClueIDList = {}
  for ClueID, ClueData in pairs(Instance.ClueDataList or {}) do
    if self:IsHiddenAlternateLightClue(ClueData) then
      self.HiddenClueDataList[#self.HiddenClueDataList + 1] = ClueData
      self.ClueDataByID[ClueID] = ClueData
    end
  end
  table.sort(self.HiddenClueDataList, function(Left, Right)
    return Left.ID < Right.ID
  end)
  for _, ClueData in ipairs(self.HiddenClueDataList) do
    self.TargetClueIDList[#self.TargetClueIDList + 1] = ClueData.ID
    self.ExposureTime[ClueData.ID] = 0
  end
  local bHasLayerList = false
  for _, ClueData in ipairs(Instance.NormalModeClueList or {}) do
    if nil ~= ClueData and nil ~= ClueData.ID then
      bHasLayerList = true
      local Layer = self.ClueLayerByID[ClueData.ID]
      if nil == Layer then
        Layer = {}
        self.ClueLayerByID[ClueData.ID] = Layer
      end
      Layer.bNormal = true
    end
  end
  for _, ClueList in pairs(Instance.InspectItemClueMap or {}) do
    for _, ClueData in ipairs(ClueList) do
      if nil ~= ClueData and nil ~= ClueData.ID then
        bHasLayerList = true
        local Layer = self.ClueLayerByID[ClueData.ID]
        if nil == Layer then
          Layer = {}
          self.ClueLayerByID[ClueData.ID] = Layer
        end
        Layer.bInspectItem = true
      end
    end
  end
  if true ~= bHasLayerList then
    _SP.Logger.LogError(string.format("[CIS][ALS]:collect hidden clue layer failed %s Reason=LayerListMissing", self:GetInstanceContext()))
    return
  end
  for _, ClueID in ipairs(self.TargetClueIDList) do
    if nil == self.ClueLayerByID[ClueID] then
      _SP.Logger.LogWarn(string.format("[CIS][ALS]:collect hidden clue layer unmapped %s Clue=%s Layer=All", self:GetInstanceContext(), tostring(ClueID)))
    end
  end
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    _SP.Logger.LogError(string.format("[CIS][ALS]:begin inspect instance failed %s Reason=NativeSystemMissing", self:GetInstanceContext()))
  else
    NativeSystem:BeginSession()
    NativeSystem:SetSampleRingCount(self.SampleRingCount)
    NativeSystem:SetDebugEnabled(self.bDebugEnabled)
    self:StopDetection()
    self:ApplyDetectionModeParams(self:GetModeByLayer(Instance.CurrentLayer))
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:begin inspect instance %s HiddenClueCount=%d BoxSide=%s RevealTime=%sms RingCount=%s", self:GetInstanceContext(), #self.TargetClueIDList, tostring(self.HiddenClueBoxSide), tostring(self.RevealTimeSeconds * 1000), tostring(self.SampleRingCount)))
  local LoaderSystem = self.InteractingObjectLoaderSystem
  if nil == LoaderSystem then
    local InteractingObjectSubModule = _SP.ModuleManager:GetSubModule("InteractingObjectSubModule")
    if nil ~= InteractingObjectSubModule then
      LoaderSystem = InteractingObjectSubModule:GetSubModuleSystem("ObjectLoaderSystem")
      self.InteractingObjectLoaderSystem = LoaderSystem
    end
  end
  local LoadingHandle = LoaderSystem:LoadInteractingObject(self.AlternateLightObjectID, self.AlternateLightModuleName)
  LoadingHandle.OnLoadingOver:Bind(self, self.OnLightObjectLoadOver)
  self.LoadingHandle = LoadingHandle
  _SP.Logger.Log(string.format("[CIS][ALS]:request create light object %s ObjectID=%s Module=%s", self:GetInstanceContext(), tostring(self.AlternateLightObjectID), tostring(self.AlternateLightModuleName)))
end

function s_CSM_CI_AlternateLightSourceSystem:EndInspectInstance(Instance)
  if self.bSessionActive ~= true and self.Instance == nil then
    return
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:end inspect instance %s LightOn=%s TargetsCreated=%s", self:GetInstanceContext(), tostring(self.bLightOn), tostring(self.bTargetsCreated)))
  self.bSessionActive = false
  self.bLightOn = false
  self.CurrentLightState = nil
  self.bTargetsCreated = false
  self.CurrentMode = nil
  self.OperateItemPose = nil
  if nil ~= self.LoadingHandle then
    self.LoadingHandle.OnLoadingOver:UnBind()
    self.LoadingHandle:Cancel()
    self.LoadingHandle:OnUnInitialize()
    self.LoadingHandle = nil
  end
  if nil ~= self.ObjectHandle then
    self.ObjectHandle.Delegate_OnInteractingStateChange:UnBind()
    self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
    self.ObjectHandle:DestroyInteractingObject()
    self.ObjectHandle = nil
  end
  local NativeSystem = self.NativeSystem
  if nil ~= NativeSystem then
    self:StopDetection()
    NativeSystem:SetAlternateLightActor(nil)
    NativeSystem:EndSession()
  end
  self.Instance = nil
  self.HiddenClueDataList = {}
  self.ClueDataByID = {}
  self.ClueLayerByID = {}
  self.TargetClueIDList = {}
  self.ExposureTime = {}
  self.RevealedClue = {}
  self.InteractReadyClue = {}
end

function s_CSM_CI_AlternateLightSourceSystem:OnLightObjectLoadOver(InteractingObjectID)
  if self.bSessionActive ~= true or self.LoadingHandle == nil then
    return
  end
  self.LoadingHandle.OnLoadingOver:UnBind()
  local LoadingHandle = self.LoadingHandle
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(0, 0, 0), _SP.BaseType.FRotator:new(0, 0, 0))
  local ObjectHandle = LoadingHandle:CreateLoadedInteractingObject(Transform, self.AlternateLightStartState, true)
  ObjectHandle.Delegate_OnInteractingCreateOver:Bind(self, self.OnLightObjectCreateOver)
  ObjectHandle.Delegate_OnInteractingStateChange:Bind(self, self.OnInteractingStateChange)
  self.ObjectHandle = ObjectHandle
end

function s_CSM_CI_AlternateLightSourceSystem:OnLightObjectCreateOver(InstanceID)
  if self.bSessionActive ~= true or self.ObjectHandle == nil then
    return
  end
  self.ObjectHandle.Delegate_OnInteractingCreateOver:UnBind()
  local Actor = self.ObjectHandle:GetInteractingObjectActor()
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    _SP.Logger.LogError(string.format("[CIS][ALS]:create light object failed %s Reason=NativeSystemMissing", self:GetInstanceContext()))
    return
  end
  NativeSystem:SetAlternateLightActor(Actor)
  if true ~= NativeSystem:SetLightParams(self.NormalOuterConeAngle, self.NormalInnerConeAngle, self.InspectOuterConeAngle, self.InspectInnerConeAngle, self.NormalIntensity, self.NormalAttenuationRadius, self.InspectIntensity, self.InspectAttenuationRadius) then
    _SP.Logger.LogError(string.format("[CIS][ALS]:set light params rejected %s NormalOuter=%s NormalInner=%s InspectOuter=%s InspectInner=%s NormalIntensity=%s NormalRadius=%s InspectIntensity=%s InspectRadius=%s", self:GetInstanceContext(), tostring(self.NormalOuterConeAngle), tostring(self.NormalInnerConeAngle), tostring(self.InspectOuterConeAngle), tostring(self.InspectInnerConeAngle), tostring(self.NormalIntensity), tostring(self.NormalAttenuationRadius), tostring(self.InspectIntensity), tostring(self.InspectAttenuationRadius)))
  end
  self:TryCreateHiddenClueTargets()
  if nil ~= self.Instance and self:GetModeByLayer(self.Instance.CurrentLayer) == self.AlternateLightMode.InspectItem then
    self:ApplyOperateItemPose(NativeSystem)
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:light object created %s", self:GetInstanceContext()))
end

function s_CSM_CI_AlternateLightSourceSystem:OnInteractingStateChange(InstanceID, LastState, CurrentState)
  _SP.Logger.Log(string.format("[CIS][ALS]:light state change,[%d]->[%d]", LastState, CurrentState))
  if self.bSessionActive ~= true then
    return
  end
  self.CurrentLightState = CurrentState
  local DetectionMode = self:GetDetectionModeByLightState(CurrentState)
  if nil ~= DetectionMode then
    self:StartDetection(DetectionMode)
  else
    self:StopDetection()
  end
  self:SyncLightStateByMachineState(LastState, CurrentState)
  _SP.Logger.Log(string.format("[CIS][ALS]:light state changed %s LastState=%s CurrentState=%s Detection=%s Mode=%s", self:GetInstanceContext(), tostring(LastState), tostring(CurrentState), tostring(self.bDetectionActive), tostring(DetectionMode or self.CurrentMode)))
end

function s_CSM_CI_AlternateLightSourceSystem:SyncLightStateByMachineState(LastState, CurrentState)
  local LightStates = self.SubModuleConfig.AlternateLightState
  local bMachineLightOn
  if CurrentState == LightStates.LightOff then
    bMachineLightOn = false
  elseif CurrentState == LightStates.NormalLightOpened or CurrentState == LightStates.ItemLightOpened then
    bMachineLightOn = true
  end
  if nil == bMachineLightOn or bMachineLightOn == self.bLightOn then
    return false
  end
  self.bLightOn = bMachineLightOn
  if true == bMachineLightOn then
    self.OnLightOpenBroadcast:Broadcast()
  else
    self.OnLightCloseBroadcast:Broadcast()
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:sync light state by machine state %s LastState=%s CurrentState=%s LightOn=%s", self:GetInstanceContext(), tostring(LastState), tostring(CurrentState), tostring(self.bLightOn)))
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:GetDetectionModeByLightState(LightState)
  local LightStates = self.SubModuleConfig.AlternateLightState
  if LightState == LightStates.NormalLightOpened then
    return self.AlternateLightMode.Normal
  end
  if LightState == LightStates.ItemLightOpened then
    return self.AlternateLightMode.InspectItem
  end
  return nil
end

function s_CSM_CI_AlternateLightSourceSystem:StartDetection(Mode)
  local NativeSystem = self.NativeSystem
  if self.bSessionActive ~= true or nil == NativeSystem then
    return false
  end
  self:ApplyDetectionModeParams(Mode)
  self:RefreshLayerTargetDetection(Mode)
  NativeSystem:SetDetectionEnabled(true)
  self.bDetectionActive = true
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:StopDetection()
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    self.bDetectionActive = false
    return false
  end
  NativeSystem:SetDetectionEnabled(false)
  self.bDetectionActive = false
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:TryCreateHiddenClueTargets()
  if self.bTargetsCreated == true or true ~= self.bSessionActive or self.ObjectHandle == nil then
    return false
  end
  local Instance = self.Instance
  if nil == Instance or true ~= Instance.bPuzzleInstanceReady then
    return false
  end
  self.bTargetsCreated = true
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    _SP.Logger.LogError(string.format("[CIS][ALS]:create hidden clue targets failed %s Reason=NativeSystemMissing", self:GetInstanceContext()))
    return
  end
  local PuzzleObjects = Instance.PuzzleInstance and Instance.PuzzleInstance.PuzzleObjects or nil
  for _, ClueData in ipairs(self.HiddenClueDataList) do
    local PuzzleObject = PuzzleObjects and PuzzleObjects[ClueData.PuzzleObjectID] or nil
    local Handle = nil ~= PuzzleObject and PuzzleObject:GetHandle() or nil
    local OwnerActor = nil ~= Handle and Handle:GetInteractingObjectActor() or nil
    if nil == OwnerActor or nil == ClueData.Offset or nil == ClueData.Rotation then
      _SP.Logger.LogError(string.format("[CIS][ALS]:create hidden clue target failed %s Clue=%s PuzzleObject=%s Reason=%s", self:GetInstanceContext(), tostring(ClueData.ID), tostring(ClueData.PuzzleObjectID), nil == OwnerActor and "OwnerActorMissing" or "ClueTransformMissing"))
    else
      local bSuccess = NativeSystem:AddHiddenClueTarget(ClueData.ID, OwnerActor, _SP.TypeConversion.toUEVector(ClueData.Offset), _SP.TypeConversion.toUERotator(ClueData.Rotation), self.HiddenClueBoxSide)
      if true ~= bSuccess then
        _SP.Logger.LogError(string.format("[CIS][ALS]:create hidden clue target rejected %s Clue=%s PuzzleObject=%s", self:GetInstanceContext(), tostring(ClueData.ID), tostring(ClueData.PuzzleObjectID)))
      end
    end
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:create hidden clue targets done %s Count=%d BoxSide=%s", self:GetInstanceContext(), #self.HiddenClueDataList, tostring(self.HiddenClueBoxSide)))
  self:RefreshLayerTargetDetection(self.CurrentMode or self:GetModeByLayer(Instance.CurrentLayer))
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:OpenALS(bBroadcast)
  if self.CurrentLightState == self.SubModuleConfig.AlternateLightState.SwitchingToItemLight or self.CurrentLightState == self.SubModuleConfig.AlternateLightState.SwitchingToNormalLight then
    _SP.Logger.Log("[CIS][ALS]:reject open when switching")
    return
  end
  if nil == bBroadcast then
    bBroadcast = true
  end
  if self.bSessionActive ~= true or nil == self.ObjectHandle then
    return false
  end
  local Instance = self.Instance
  local Layer = nil ~= Instance and Instance.CurrentLayer or nil
  local Mode = self:GetModeByLayer(Layer)
  local LogicEventKey = Mode == self.AlternateLightMode.InspectItem and self.AlternateLightLogicEventKey.OpenItemLight or self.AlternateLightLogicEventKey.OpenNormalLight
  self.CurrentMode = Mode
  self:ApplyDetectionModeParams(Mode)
  self.ObjectHandle:SendLogicEvent(LogicEventKey)
  self.bLightOn = true
  if true == bBroadcast then
    self.OnLightOpenBroadcast:Broadcast()
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:open alternate light %s Layer=%s Mode=%s LogicEventKey=%s", self:GetInstanceContext(), tostring(Layer), tostring(Mode), tostring(LogicEventKey)))
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:CloseALS(bBroadcast)
  if self.CurrentLightState == self.SubModuleConfig.AlternateLightState.SwitchingToItemLight or self.CurrentLightState == self.SubModuleConfig.AlternateLightState.SwitchingToNormalLight then
    _SP.Logger.Log("[CIS][ALS]:reject close when switching")
    return
  end
  if nil == bBroadcast then
    bBroadcast = true
  end
  if self.bSessionActive ~= true or nil == self.ObjectHandle then
    return false
  end
  self.ObjectHandle:SendLogicEvent(self.AlternateLightLogicEventKey.CloseLight)
  self.bLightOn = false
  self:StopDetection()
  if true == bBroadcast then
    self.OnLightCloseBroadcast:Broadcast()
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:close alternate light %s Layer=%s Mode=%s", self:GetInstanceContext(), tostring(nil ~= self.Instance and self.Instance.CurrentLayer or nil), tostring(self.CurrentMode)))
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:SwitchALS(Layer)
  if self.bSessionActive ~= true or self.Instance == nil then
    return false
  end
  self:ApplyLayerLightPose(self.Instance)
  if true ~= self.bLightOn or nil == self.ObjectHandle then
    return false
  end
  local Mode = self:GetModeByLayer(Layer)
  self.CurrentMode = Mode
  self.ObjectHandle:SendLogicEvent(self.AlternateLightLogicEventKey.SwitchLight)
  _SP.Logger.Log(string.format("[CIS][ALS]:switch alternate light %s Layer=%s Mode=%s LogicEventKey=%s", self:GetInstanceContext(), tostring(Layer), tostring(Mode), tostring(self.AlternateLightLogicEventKey.SwitchLight)))
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:ApplyLayerLightPose(Instance)
  local X, Y, Z, Pitch, Yaw, Roll = _SP.CameraSystem:GetCameraLocationRotation()
  if nil == X or nil == Pitch then
    self.OperateItemPose = nil
    _SP.Logger.LogWarn(string.format("[CIS][ALS]:capture operate item pose failed %s Reason=CameraPoseMissing", self:GetInstanceContext()))
    return
  end
  self.OperateItemPose = {
    Location = UE.FVector(X, Y, Z),
    Rotation = UE.FRotator(Pitch, Yaw, Roll)
  }
  self:ApplyOperateItemPose(self.NativeSystem)
end

function s_CSM_CI_AlternateLightSourceSystem:ApplyOperateItemPose(NativeSystem)
  local Pose = self.OperateItemPose
  if nil == NativeSystem or nil == Pose then
    return false
  end
  if NativeSystem:SetItemLightPose(Pose.Location, Pose.Rotation) ~= true then
    _SP.Logger.LogError(string.format("[CIS][ALS]:apply operate item pose failed %s Reason=PoseRejected", self:GetInstanceContext()))
    return false
  end
  return true
end

function s_CSM_CI_AlternateLightSourceSystem:ApplyDetectionModeParams(Mode)
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    return false
  end
  self.CurrentMode = Mode
  local bSuccess = false
  if Mode == self.AlternateLightMode.InspectItem then
    bSuccess = NativeSystem:SetDetectionModeParams(self.InspectOuterConeAngle, true, self.FacingGateCosValue)
  else
    bSuccess = NativeSystem:SetDetectionModeParams(self.NormalOuterConeAngle, false, -1)
  end
  if true ~= bSuccess then
    _SP.Logger.LogError(string.format("[CIS][ALS]:apply detection mode params failed %s Mode=%s NormalOuter=%s InspectOuter=%s FacingGateCos=%s", self:GetInstanceContext(), tostring(Mode), tostring(self.NormalOuterConeAngle), tostring(self.InspectOuterConeAngle), tostring(self.FacingGateCosValue)))
  end
  return true == bSuccess
end

function s_CSM_CI_AlternateLightSourceSystem:RefreshLayerTargetDetection(Mode)
  if self.bTargetsCreated ~= true then
    return false
  end
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    return false
  end
  local EnabledCount = 0
  local BlockedCount = 0
  local bSuccess = true
  for _, ClueID in ipairs(self.TargetClueIDList) do
    local Layer = self.ClueLayerByID[ClueID]
    local bInMode = true
    if nil ~= Layer then
      if Mode == self.AlternateLightMode.InspectItem then
        bInMode = true == Layer.bInspectItem
      else
        bInMode = true == Layer.bNormal
      end
    end
    local bEnabled = true ~= self.RevealedClue[ClueID] and bInMode
    if bEnabled then
      EnabledCount = EnabledCount + 1
    else
      BlockedCount = BlockedCount + 1
    end
    if true ~= NativeSystem:SetClueTargetDetectionEnabled(ClueID, bEnabled) then
      bSuccess = false
      local Key = string.format("LayerTargetMissing:%s", tostring(ClueID))
      if true ~= self.FallbackLogMap[Key] then
        self.FallbackLogMap[Key] = true
        _SP.Logger.LogError(string.format("[CIS][ALS]:refresh layer target detection missing target %s Clue=%s", self:GetInstanceContext(), tostring(ClueID)))
      end
    end
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:refresh layer target detection %s Layer=%s Mode=%s Enabled=%d Blocked=%d", self:GetInstanceContext(), tostring(nil ~= self.Instance and self.Instance.CurrentLayer or nil), tostring(Mode), EnabledCount, BlockedCount))
  return bSuccess
end

function s_CSM_CI_AlternateLightSourceSystem:Update(Instance, DeltaTime)
  if self.bSessionActive ~= true or nil == Instance or Instance ~= self.Instance then
    return
  end
  if nil == self.ObjectHandle then
    return
  end
  local NativeSystem = self.NativeSystem
  if nil == NativeSystem then
    return
  end
  self:TryCreateHiddenClueTargets()
  local HitClueIDSet = BuildIndexSet(NativeSystem:CollectValidHitClueIDs(_SP.GetWorld()))
  if nil ~= Instance.PuzzleInstance and nil ~= Instance.LogicKey then
    for _, ClueID in ipairs(self.TargetClueIDList) do
      if true == self.RevealedClue[ClueID] and true ~= self.InteractReadyClue[ClueID] then
        local ClueData = self.ClueDataByID[ClueID]
        if nil ~= ClueData then
          local LogicObject = Instance.PuzzleInstance.PuzzleObjects[ClueData.PuzzleObjectID]
          local Handle = nil ~= LogicObject and LogicObject:GetHandle() or nil
          if nil ~= Handle and true ~= Handle:CheckCurrentStateIsHaveLogicKey(self.SubModuleConfig.ExposureFinishLogicEventKey) and (true == Handle:CheckCurrentStateIsHaveLogicKey(Instance.LogicKey.OperateItem) or true == Handle:CheckCurrentStateIsHaveLogicKey(Instance.LogicKey.EnterInspectMode)) then
            self.InteractReadyClue[ClueID] = true
            _SP.Logger.Log(string.format("[CIS][ALS]:update clue interact ready %s Clue=%s Object=%s", self:GetInstanceContext(), tostring(ClueID), tostring(ClueData.PuzzleObjectID)))
          end
        end
      end
    end
  end
  for _, ClueID in ipairs(self.TargetClueIDList) do
    if true ~= self.RevealedClue[ClueID] then
      if true == HitClueIDSet[ClueID] then
        local Elapsed = (self.ExposureTime[ClueID] or 0) + DeltaTime
        self.ExposureTime[ClueID] = Elapsed
        if Elapsed >= self.RevealTimeSeconds then
          self.RevealedClue[ClueID] = true
          self.ExposureTime[ClueID] = self.RevealTimeSeconds
          NativeSystem:SetClueTargetDetectionEnabled(ClueID, false)
          local PuzzleInstance = Instance.PuzzleInstance
          local ClueData = self.ClueDataByID[ClueID]
          local bEventExists, bEventSuccess = false, false
          if nil ~= PuzzleInstance and nil ~= ClueData then
            local LogicObject
            if nil ~= ClueData.LogicObjectID then
              LogicObject = PuzzleInstance.PuzzleObjects[ClueData.LogicObjectID]
            end
            if nil == LogicObject and nil ~= ClueData.PuzzleObjectID then
              LogicObject = PuzzleInstance.PuzzleObjects[ClueData.PuzzleObjectID]
            end
            if nil ~= LogicObject then
              bEventExists, bEventSuccess = PuzzleInstance:ExecuteLogicEventKeyAction(LogicObject, self.SubModuleConfig.ExposureFinishLogicEventKey)
            end
          end
          _SP.Logger.Log(string.format("[CIS][ALS]:clue reveal completed %s Clue=%s EventExists=%s EventSuccess=%s RevealTime=%sms", self:GetInstanceContext(), tostring(ClueID), tostring(bEventExists), tostring(bEventSuccess), tostring(self.RevealTimeSeconds * 1000)))
          if true ~= bEventSuccess then
            _SP.Logger.LogError(string.format("[CIS][ALS]:send exposure finish failed %s Clue=%s LogicObject=%s EventExists=%s EventSuccess=%s", self:GetInstanceContext(), tostring(ClueID), tostring(ClueData and ClueData.LogicObjectID), tostring(bEventExists), tostring(bEventSuccess)))
          end
        end
      elseif 0 ~= (self.ExposureTime[ClueID] or 0) then
        self.ExposureTime[ClueID] = 0
      end
    end
  end
  if true == self.bDebugEnabled and nil ~= NativeSystem.SetDebugClueLines then
    local Lines = _SP.BaseType.TArray.new()
    for _, ClueID in ipairs(self.TargetClueIDList) do
      local Elapsed = self.ExposureTime[ClueID] or 0
      local State = "Hidden"
      if true == self.RevealedClue[ClueID] then
        State = "Revealed"
      elseif Elapsed > 0 then
        State = "Exposing"
      end
      Lines:Add(string.format("Clue=%s State=%s Exposure=%dms/%dms Reached=%s", tostring(ClueID), State, math.floor(Elapsed * 1000), math.floor(self.RevealTimeSeconds * 1000), tostring(Elapsed >= self.RevealTimeSeconds)))
    end
    NativeSystem:SetDebugClueLines(_SP.TypeConversion.toUETArray(Lines, _SP.TypeConversion.CppBaseType.string))
  end
end

function s_CSM_CI_AlternateLightSourceSystem:SetDebugEnabled(bEnabled)
  self.bDebugEnabled = true == bEnabled
  local NativeSystem = self.NativeSystem
  if nil ~= NativeSystem then
    NativeSystem:SetDebugEnabled(self.bDebugEnabled)
  end
  _SP.Logger.Log(string.format("[CIS][ALS]:set debug enabled Enabled=%s", tostring(self.bDebugEnabled)))
end

function s_CSM_CI_AlternateLightSourceSystem:IsDebugEnabled()
  return self.bDebugEnabled == true
end

return s_CSM_CI_AlternateLightSourceSystem
