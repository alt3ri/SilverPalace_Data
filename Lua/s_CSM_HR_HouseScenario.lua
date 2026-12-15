local EHouseSequenceState = {
  None = 0,
  Loading = 1,
  Playing = 2
}
local s_CSM_HR_HouseScenario = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HR_HouseScenario:OnConstruct()
  self.SPSequenceSystem = nil
  self.SeqLoadedHandle = nil
  self.SeqStopHandle = nil
  self.DialogueSeqLoadedHandle = nil
  self.On3DUICreateTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.On3DUICreateTimer:Bind(self, self.OnCreate3DUIDelay)
  self.On3DUICreateTimer:Reset()
  self.PendingData_Opening3DUI = {WorldPosition = nil, WorldRotator = nil}
  self.CoreTickHandle = nil
  self.HouseScenarioState = EHouseSequenceState.None
  self.HouseSequenceState = EHouseSequenceState.None
  self.OnSequencePlayStartEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSequencePlayEndEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnOpeningDialoguePlayEndEvent = _SP.DeclarationUtil.LuaDelegate()
  self.SequenceIdCache = nil
  self.DialogueScenarioID = nil
  self.HouseIdCache = nil
  self.OpeningWidgetId = nil
  self.bHideCurrentCharacter = false
end

function s_CSM_HR_HouseScenario:OnInitialize()
  local SPSequenceManager = self:GetOtherSubModule("SPSequenceManager")
  self.SPSequenceSystem = SPSequenceManager:GetSubModuleSystem("SPSequenceManager")
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PlayHouseSequence)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  end
end

function s_CSM_HR_HouseScenario:OnUnInitialize()
  self:OnSequencePlayEnd()
  self:_ShowCurrentCharacter()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  self.On3DUICreateTimer = nil
  if nil ~= self.DialogueSeqLoadedHandle then
    local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
    local ScenarioSys = ScenarioModule and ScenarioModule:GetSubModuleSystem("ScenarioSys")
    if nil ~= ScenarioSys then
      ScenarioSys.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.DialogueSeqLoadedHandle)
    end
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:ReleaseSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.PlayHouseSequence)
  end
end

function s_CSM_HR_HouseScenario:SetGlobalPause(bIsPause)
  if bIsPause then
    if self.CoreTickHandle ~= nil then
      _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
      self.CoreTickHandle = nil
    end
  elseif self.CoreTickHandle == nil and self.HouseSequenceState ~= EHouseSequenceState.None then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
end

function s_CSM_HR_HouseScenario:OnCoreTick(DeltaTime)
  self.On3DUICreateTimer:TickEvent(DeltaTime)
end

function s_CSM_HR_HouseScenario:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  _SP.Logger.Log("s_CSM_HR_HouseScenario:OnGameSystemActivePrepare")
  OutActivePrepareParams.PlayFadeIn = self:IsValidSequenceID()
  OutActivePrepareParams.EnterWorldState = UE.EWorldState.EWS_UISystem
end

function s_CSM_HR_HouseScenario:OnGameSystemActiveStart(Params)
  _SP.Logger.Log("s_CSM_HR_HouseScenario:OnGameSystemActiveStart")
  if self:IsValidSequenceID() then
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, true, "s_CSM_HR_HouseScenario")
    end
    self.SeqLoadedHandle = self.SPSequenceSystem:RegisterSPSequenceLoadedCallback(self.SequenceIdCache, self, self.OnSequenceLoaded)
    self.SPSequenceSystem:LoadSPEstatesSequence(self.SequenceIdCache, self.ParentSubModule.SubModuleConfig.HouseRegionModuleName)
  else
    self.OnSequencePlayStartEvent:Broadcast(self.HouseIdCache)
    self.GameplaySystemHandle:OnSystemActiveFinished()
  end
end

function s_CSM_HR_HouseScenario:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  _SP.Logger.Log("s_CSM_HR_HouseScenario:OnGameSystemDeActivePrepare")
  OutDeActivePrepareParams.PlayFadeIn = self:IsValidSequenceID()
  OutDeActivePrepareParams.LeaveWorldState = UE.EWorldState.EWS_UISystem
end

function s_CSM_HR_HouseScenario:OnGameSystemDeActiveStart(Params)
  _SP.Logger.Log("s_CSM_HR_HouseScenario:OnGameSystemDeActiveStart")
  self:_ShowCurrentCharacter()
  if self.CoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.SPSequenceSystem and self:IsValidSequenceID() then
    self.SPSequenceSystem:UnLoadSPSequence(self.SequenceIdCache)
    self.SequenceIdCache = nil
  end
  local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
  if nil ~= SystemStateObserverModule then
    SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.Billboard, false, "s_CSM_HR_HouseScenario")
  end
  self.GameplaySystemHandle:OnSystemDeActiveFinished()
end

function s_CSM_HR_HouseScenario:PreloadOpeningSequence(InHouseID)
  if self.HouseSequenceState ~= EHouseSequenceState.None then
    return
  end
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, InHouseID)
  if not HouseData then
    _SP.Logger.LogCfgError("C_HouseTable", InHouseID, nil, "s_CSM_HR_HouseScenario:PlayPreBuySequence, Empty data, house id:%d", InHouseID)
    return
  end
  self.SPSequenceSystem:LoadSPEstatesSequence(HouseData.SequenceID, self.ParentSubModule.SubModuleConfig.HouseRegionModuleName)
end

function s_CSM_HR_HouseScenario:RequestPlayOpeningSequence(InHouseId)
  if self.HouseSequenceState ~= EHouseSequenceState.None then
    return false
  end
  self.SequenceIdCache = nil
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, InHouseId)
  if HouseData then
    if nil ~= HouseData.SequenceID and HouseData.SequenceID >= 0 then
      self.SequenceIdCache = HouseData.SequenceID
    else
    end
  else
    _SP.Logger.LogCfgError("C_HouseTable", InHouseId, nil, "s_CSM_HR_HouseScenario:PlayOpeningSequence, Empty data, house id:%d", InHouseId)
  end
  self.HouseIdCache = InHouseId
  self.HouseSequenceState = EHouseSequenceState.Loading
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.PlayHouseSequence, {}, _SP.SystemFunctionController.Config.GameplayExclusivity.Weak)
  end
  return true
end

function s_CSM_HR_HouseScenario:OnSequenceLoaded(InSeqId)
  if InSeqId ~= self.SequenceIdCache then
    return
  end
  if self.SPSequenceSystem then
    self.SPSequenceSystem:UnRegisterSPSequenceLoadedCallback(self.SequenceIdCache, self.SeqLoadedHandle)
    self.SeqLoadedHandle = nil
  end
  if not self.CoreTickHandle then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  if self.HouseSequenceState == EHouseSequenceState.Loading then
    self.HouseSequenceState = EHouseSequenceState.Playing
    self.SeqStopHandle = self.SPSequenceSystem:RegisterSPSequenceStopedCallback(self, self.OnSequencePlayEnd)
    self:_HideCurrentCharacter()
    self.OnSequencePlayStartEvent:Broadcast(self.HouseIdCache)
    local bFoundUIAnchor, NewWidgetLocation, NewWidgetRotation, DelaySpawnTime = self.SPSequenceSystem:PlaySPEstatesSequence(self.SequenceIdCache)
    if bFoundUIAnchor then
      self.PendingData_Opening3DUI.WorldPosition = NewWidgetLocation
      self.PendingData_Opening3DUI.WorldRotator = NewWidgetRotation
      self.On3DUICreateTimer:Start(false, DelaySpawnTime)
    end
    self.GameplaySystemHandle:OnSystemActiveFinished()
  else
    _SP.Logger.LogError("s_CSM_HR_HouseScenario:OnSequenceLoaded, error state:%d", self.HouseSequenceState)
  end
end

function s_CSM_HR_HouseScenario:OnSequencePlayEnd(InSeqID)
  if InSeqID ~= self.SequenceIdCache then
    return
  end
  if self.SPSequenceSystem and self.SeqStopHandle ~= nil then
    self.SPSequenceSystem:UnRegisterSPSequenceStopedCallback(self.SeqStopHandle)
    self.SeqStopHandle = nil
  end
  if self.HouseSequenceState == EHouseSequenceState.Playing then
    self:_ShowCurrentCharacter()
    self.HouseSequenceState = EHouseSequenceState.None
    if nil ~= self.OpeningWidgetId then
      local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
      if SceneWidgetSubModule then
        SceneWidgetSubModule:RequestDestroySceneWidget(self.OpeningWidgetId)
        self.OpeningWidgetId = nil
      end
    end
    self.OnSequencePlayEndEvent:Broadcast(self.HouseIdCache)
    self.HouseIdCache = nil
    self.GameplaySystemHandle:TryExit()
  end
  local HouseRegionModule = self:GetOtherSubModule("HouseRegion")
  local HouseContainerSystem = HouseRegionModule:GetSubModuleSystem("HouseContainerSystem")
  HouseContainerSystem.OpeningHouseID = nil
end

function s_CSM_HR_HouseScenario:_HideCurrentCharacter()
  if self.bHideCurrentCharacter then
    return
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.bHideCurrentCharacter = true
    RoleManagerModule:HideCurrentCharacter()
  end
end

function s_CSM_HR_HouseScenario:_ShowCurrentCharacter()
  if not self.bHideCurrentCharacter then
    return
  end
  local RoleManagerModule = self:GetOtherSubModule("RoleManager")
  if RoleManagerModule then
    self.bHideCurrentCharacter = false
    RoleManagerModule:ShowCurrentCharacter()
  end
end

function s_CSM_HR_HouseScenario:PlayOpeningDialogueSequence(InHouseID)
  if self.HouseScenarioState ~= EHouseSequenceState.None then
    return false
  end
  local ScenarioModule = self.ParentSubModule:GetOtherSubModule("ScenarioModule")
  if not ScenarioModule then
    _SP.Logger.LogError("s_CSM_HR_HouseScenario:PlayOpeningDialogueSequence, Empty ScenarioModule")
  end
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, InHouseID)
  if not HouseData then
    _SP.Logger.LogCfgError("C_HouseTable", InHouseID, nil, "s_CSM_HR_HouseScenario:PlayOpeningDialogueSequence, Empty data, house id:%d", InHouseID)
    return false
  end
  if HouseData.OpeningDialogueScenarioID == nil or HouseData.OpeningDialogueScenarioID <= 0 then
    return false
  end
  self.HouseIdCache = InHouseID
  self.HouseScenarioState = EHouseSequenceState.Playing
  self.DialogueScenarioID = HouseData.OpeningDialogueScenarioID
  local ScenarioSys = ScenarioModule:GetSubModuleSystem("ScenarioSys")
  local PlayerParams = ScenarioSys.GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {
    self.DialogueScenarioID
  }
  PlayerParams.PlayReason = "PlayOpeningDialogue"
  PlayerParams.LuaObj = self
  PlayerParams.LuaCallBack = self.OnOpeningDialoguePlayEnd
  ScenarioSys:ControllerPlay(PlayerParams)
  return true
end

function s_CSM_HR_HouseScenario:OnCreate3DUIDelay()
  self.On3DUICreateTimer:Reset()
  if self.PendingData_Opening3DUI.WorldPosition ~= nil then
    if nil == self.OpeningWidgetId then
      local WidgetType = self.ParentSubModule.SubModuleConfig.SequenceWidgetID
      local WidgetTransform = _SP.TypeConversion.NewTransform(self.PendingData_Opening3DUI.WorldPosition, self.PendingData_Opening3DUI.WorldRotator)
      local CPPUIManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGameUIManager.StaticClass())
      self.OpeningWidgetId = CPPUIManager.SceneWidgetManager:RequestSceneWidgetWithActor(_SP.GetWorld(), WidgetType, WidgetTransform)
    else
      _SP.Logger.LogError("s_CSM_HR_HouseScenario:OnCreate3DUIDelay, exist Opening widget, widget id:%d", self.OpeningWidgetId)
    end
    self.PendingData_Opening3DUI = {}
  end
end

function s_CSM_HR_HouseScenario:OnOpeningDialoguePlayEnd()
  if self.HouseScenarioState ~= EHouseSequenceState.Playing then
    return
  end
  _SP.Logger.Log("s_CSM_HR_HouseScenario:OnOpeningDialoguePlayEnd")
  self.HouseScenarioState = EHouseSequenceState.None
  self.OnOpeningDialoguePlayEndEvent:ExecuteIfBind(self.HouseIdCache)
  self.HouseIdCache = nil
  self.DialogueScenarioID = nil
end

function s_CSM_HR_HouseScenario:GetSequencePlayingHouseId()
  return self.HouseIdCache
end

function s_CSM_HR_HouseScenario:IsValidSequenceID()
  return self.SequenceIdCache ~= nil and self.SequenceIdCache > 0
end

return s_CSM_HR_HouseScenario
