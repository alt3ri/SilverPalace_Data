local s_CSM_Safe_SafeSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_Safe_SafeSystem:OnConstruct()
  self.DigitCache = {}
  self.CurrentSafeID = nil
  self.CurrentPuzzleInstance = nil
  self.CurrentResult = nil
  self.CurrentSafeChecked = nil
  self.LoadCameraHandleList = {}
  self.CachedDynamicInstanceStateList = {}
  self.DynamicInstanceID2PuzzleID = {}
  self.GameplaySystemHandle = nil
  self.MoveInputLocked = false
  self.Timer_EnterDelay = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_EnterDelay:Bind(self, self.OnEnterDelayEnd)
  self.Timer_ExitDelay = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ExitDelay:Bind(self, self.OnExitDelayEnd)
  self.ExitStateDone = false
  self.ExitTimerDone = false
  self.ExitTriggered = false
  self.Timer_FadeInEnd = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_FadeInEnd:Bind(self, self.OnFadeInEnd)
  self.OnCurrentSafeFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PuzzleCustomEventBindID = nil
  self.PuzzleStateChangeBindID = nil
  self.PuzzleID2CameraConfig = {}
  local safeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SafeTable)
  if safeTable then
    for _, config in pairs(safeTable) do
      if config.ID and 0 ~= config.ID then
        self.PuzzleID2CameraConfig[config.ID] = {
          enterOrbitID = config.EnterCameraOrbitID,
          exitOrbitID = config.ExitCameraOrbitID,
          enterLocalObjectID = config.EnterLocalObjectID,
          exitLocalObjectID = config.ExitLocalObjectID
        }
      end
    end
  end
end

function s_CSM_Safe_SafeSystem:OnInitialize()
  self.SafeCameraSystem = self.ParentSubModule:GetSubModuleSystem("SafeCameraSystem")
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if PuzzleModule then
    self.PuzzleCustomEventBindID = PuzzleModule:RegisterPuzzleCustomEventBroadcast(self, self.OnPuzzleCustomEvent)
  else
    _SP.Logger.LogError("s_CSM_Safe_SafeSystem: PuzzleModule not found \226\128\148 safe interaction will not work")
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    self.GameplaySystemHandle = GameplaySystemDispatcher:RequestSystemPipeline(_SP.SystemFunctionController.Config.SystemFunctionType.SafeInput)
    self.GameplaySystemHandle:RegistSystemActivePrepare(self, self.OnGameSystemActivePrepare)
    self.GameplaySystemHandle:RegistSystemActiveStart(self, self.OnGameSystemActiveStart)
    self.GameplaySystemHandle:RegistSystemDeActivePrepare(self, self.OnGameSystemDeActivePrepare)
    self.GameplaySystemHandle:RegistSystemDeActiveStart(self, self.OnGameSystemDeActiveStart)
  else
    _SP.Logger.LogError("s_CSM_Safe_SafeSystem: GameplaySystemDispatcher not found")
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.PuzzleInstanceEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
    self.DynamicSystemNameIndex = UE.ESPLESystemType.PuzzleEditMode
    self.DynamicInstanceStateChangeBindID = InstanceSystem:RegisterOnDynamicInstanceStateChangeEvent(self, self.OnDynamicInstanceStateChange)
  else
    _SP.Logger.LogWarn("s_CSM_Safe_SafeSystem: InstanceSystemModule not found \226\128\148 camera PreLoad/Unload disabled")
  end
  self.OnTaskPersistentCreateBindID = nil
  self.OnTaskPersistentDestroyBindID = nil
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    self.OnTaskPersistentCreateBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:Register(self, self.OnTaskPersistentCreate)
    self.OnTaskPersistentDestroyBindID = TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:Register(self, self.OnTaskPersistentDestroy)
  end
end

function s_CSM_Safe_SafeSystem:OnUnInitialize()
  self:_UnregisterPuzzleStateChange()
  self.ParentSubModule:GetSubModuleSystem("SafeCameraSystem"):DeactivateCamera()
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    if nil ~= self.InstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
      self.InstanceStateChangeBindID = nil
    end
    if nil ~= self.DynamicInstanceStateChangeBindID then
      InstanceSystem:UnRegisterOnDynamicInstanceStateChangeEvent(self.DynamicInstanceStateChangeBindID)
      self.DynamicInstanceStateChangeBindID = nil
    end
  end
  local TaskModule = self.ParentSubModule.MainModule:GetSubModule("GameTaskSystem")
  if nil ~= TaskModule then
    local TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
    if nil ~= self.OnTaskPersistentCreateBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentCreate:UnRegister(self.OnTaskPersistentCreateBindID)
    end
    self.OnTaskPersistentCreateBindID = nil
    if nil ~= self.OnTaskPersistentDestroyBindID then
      TaskInfoSystem.MultiCastDelegate_OnTaskPersistentDestroy:UnRegister(self.OnTaskPersistentDestroyBindID)
    end
    self.OnTaskPersistentDestroyBindID = nil
  end
  if self.PuzzleCustomEventBindID then
    local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule:UnregisterPuzzleCustomEventBroadcast(self.PuzzleCustomEventBindID)
    end
    self.PuzzleCustomEventBindID = nil
  end
  self.MoveInputLocked = false
  if nil ~= self.Timer_EnterDelay then
    self.Timer_EnterDelay:UnBind()
    self.Timer_EnterDelay:Reset()
    self.Timer_EnterDelay = nil
  end
  if nil ~= self.Timer_ExitDelay then
    self.Timer_ExitDelay:UnBind()
    self.Timer_ExitDelay:Reset()
    self.Timer_ExitDelay = nil
  end
  if nil ~= self.Timer_FadeInEnd then
    self.Timer_FadeInEnd:UnBind()
    self.Timer_FadeInEnd:Reset()
    self.Timer_FadeInEnd = nil
  end
  for k, v in pairs(self.LoadCameraHandleList) do
    if nil ~= v and v > 0 and self.SafeCameraSystem then
      self.SafeCameraSystem:UnloadCameraConfig(k)
    end
  end
  self.LoadCameraHandleList = {}
  self.ExitStateDone = false
  self.ExitTimerDone = false
  self.ExitTriggered = false
  self.DigitCache = {}
  self.CurrentSafeID = nil
  self.CurrentPuzzleInstance = nil
  self.CurrentResult = nil
  self.CurrentSafeChecked = nil
  self.GameplaySystemHandle = nil
  self.CachedDynamicInstanceStateList = {}
  self.DynamicInstanceID2PuzzleID = {}
  self.SafeCameraSystem = nil
end

function s_CSM_Safe_SafeSystem:OnClear()
  self.PuzzleID2CameraConfig = {}
  self.OnCurrentSafeFinished = nil
end

function s_CSM_Safe_SafeSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local SwitchState = UE.ESPLEInstancesState
  for _, id in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Load then
      self:LoadOrUnloadCamera(id, true)
    elseif InstanceState == SwitchState.Unload then
      self:LoadOrUnloadCamera(id, false)
    end
  end
end

function s_CSM_Safe_SafeSystem:OnDynamicInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.DynamicSystemNameIndex then
    return
  end
  for _, InstanceID in pairs(InstanceIDs) do
    local PuzzleID = self.DynamicInstanceID2PuzzleID[InstanceID]
    self.CachedDynamicInstanceStateList[InstanceID] = InstanceState
    if nil ~= PuzzleID then
      local SwitchState = UE.ESPLEInstancesState
      if InstanceState == SwitchState.Load then
        self:LoadOrUnloadCamera(PuzzleID, true)
      elseif InstanceState == SwitchState.Unload then
        self:LoadOrUnloadCamera(PuzzleID, false)
      end
    end
  end
end

function s_CSM_Safe_SafeSystem:LoadOrUnloadCamera(Id, bLoad)
  if self.SafeCameraSystem == nil then
    return
  end
  local cameraConfig = self.PuzzleID2CameraConfig[Id]
  if cameraConfig then
    self:CountCameraPreloadHandle(cameraConfig.enterOrbitID, bLoad)
    self:CountCameraPreloadHandle(cameraConfig.exitOrbitID, bLoad)
    if not bLoad and nil ~= self.DigitCache[Id] then
      self.DigitCache[Id] = nil
    end
  end
end

function s_CSM_Safe_SafeSystem:CountCameraPreloadHandle(OrbitID, bLoad)
  if self.SafeCameraSystem == nil then
    return
  end
  if nil ~= OrbitID then
    if bLoad then
      if nil == self.LoadCameraHandleList[OrbitID] then
        self.LoadCameraHandleList[OrbitID] = 0
      end
      local OrbitCount = self.LoadCameraHandleList[OrbitID]
      if 0 == OrbitCount then
        self.SafeCameraSystem:LoadCameraConfig(OrbitID)
      end
      self.LoadCameraHandleList[OrbitID] = OrbitCount + 1
    else
      local OrbitCount = self.LoadCameraHandleList[OrbitID]
      if nil == OrbitCount then
        _SP.Logger.LogError("s_CSM_Safe_SafeSystem:CountCameraPreloadHandle, invalid OrbitID:%d", OrbitID)
        return
      end
      OrbitCount = OrbitCount - 1
      if OrbitCount <= 0 then
        self.SafeCameraSystem:UnloadCameraConfig(OrbitID)
        OrbitCount = 0
      end
      self.LoadCameraHandleList[OrbitID] = OrbitCount
    end
  end
end

function s_CSM_Safe_SafeSystem:OnTaskPersistentCreate(Data)
  local SystemType = Data.SystemType
  local PuzzleID = Data.TemplateID
  if nil == SystemType then
    return
  end
  if nil == Data.TaskID or nil == Data.TaskType or nil == Data.Index then
    _SP.Logger.LogError("s_CSM_Safe_SafeSystem:OnTaskPersistentCreate, invalid data, task id:%d, task type:%d, task index:%d", Data.TaskID or -1, Data.TaskType or -1, Data.Index or -1)
    return
  end
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
  local InstanceID = math.floor(tonumber(InstanceIDStr))
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.Puzzle and nil ~= PuzzleID then
    self.DynamicInstanceID2PuzzleID[InstanceID] = PuzzleID
    local InstanceState = self.CachedDynamicInstanceStateList[InstanceID]
    if nil ~= InstanceState then
      local SwitchState = UE.ESPLEInstancesState
      if InstanceState ~= SwitchState.Unload then
        self:LoadOrUnloadCamera(PuzzleID, true)
      end
    end
  end
end

function s_CSM_Safe_SafeSystem:OnTaskPersistentDestroy(Data)
  local SystemType = Data.SystemType
  local PuzzleID = Data.TemplateID
  if nil == SystemType then
    return
  end
  if nil == Data.TaskID or nil == Data.TaskType or nil == Data.Index then
    _SP.Logger.LogError("s_CSM_Safe_SafeSystem:OnTaskPersistentDestroy, invalid data, task id:%d, task type:%d, task index:%d", Data.TaskID or -1, Data.TaskType or -1, Data.Index or -1)
    return
  end
  local InstanceIDStr = string.format("%s%02d%02d", math.floor(tonumber(Data.TaskID)), math.floor(tonumber(Data.TaskType)), math.floor(tonumber(Data.Index)))
  local InstanceID = math.floor(tonumber(InstanceIDStr))
  if SystemType == _SP.DataManager.DataEnumTypeConfig.ETaskObjectSystemType.Puzzle and nil ~= PuzzleID then
    if nil ~= self.CurrentSafeID and PuzzleID == self.CurrentSafeID then
      _SP.Logger.Log(string.format("s_CSM_Safe_SafeSystem:OnTaskPersistentDestroy \226\128\148 current safe destroyed, force exit. SafeID=%s", tostring(PuzzleID)))
      self:ExitSafeView(false, true)
    end
    self.DynamicInstanceID2PuzzleID[InstanceID] = nil
    local InstanceState = self.CachedDynamicInstanceStateList[InstanceID]
    if nil ~= InstanceState then
      local SwitchState = UE.ESPLEInstancesState
      if InstanceState ~= SwitchState.Unload then
        self:LoadOrUnloadCamera(PuzzleID, false)
      end
    end
  end
end

function s_CSM_Safe_SafeSystem:OnGameSystemActivePrepare(Params, OutActivePrepareParams)
  OutActivePrepareParams.PlayFadeIn = true
  _SP.WorldStateSystem:OnLittleGameStart()
end

function s_CSM_Safe_SafeSystem:OnGameSystemActiveStart(Params)
  local RealParams = Params[1]
  if not RealParams or not RealParams.SafeID then
    _SP.Logger.LogError("s_CSM_Safe_SafeSystem:OnGameSystemActiveStart \226\128\148 missing SafeID in params")
    return
  end
  self.CurrentSafeID = RealParams.SafeID
  self.CurrentPuzzleInstance = RealParams.PuzzleInstance
  local Config = self:GetSafeConfig(self.CurrentSafeID)
  if Config and Config.EnterCameraOrbitID ~= nil then
    local enterTransform = self:_GetPuzzleObjectTransform(Config.EnterLocalObjectID)
    self.ParentSubModule:GetSubModuleSystem("SafeCameraSystem"):ActivateCamera(Config.EnterCameraOrbitID, enterTransform)
  end
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemActiveFinished({BlinkBlackOut = false})
    self.Timer_FadeInEnd:Reset()
    self.Timer_FadeInEnd:Start(false, 0.2)
  end
  local enterDelay = Config and Config.EnterDelayTime
  if enterDelay and enterDelay > 0 then
    self.Timer_EnterDelay:Reset()
    self.Timer_EnterDelay:Start(false, enterDelay)
  else
    self:OnEnterDelayEnd()
  end
end

function s_CSM_Safe_SafeSystem:OnGameSystemDeActivePrepare(Params, OutDeActivePrepareParams)
  OutDeActivePrepareParams.PlayFadeIn = true
end

function s_CSM_Safe_SafeSystem:OnGameSystemDeActiveStart(Params)
  self:_UnregisterPuzzleStateChange()
  self.ParentSubModule:GetSubModuleSystem("SafeCameraSystem"):DeactivateCamera()
  local safeID = self.CurrentSafeID
  self.CurrentSafeID = nil
  self.CurrentPuzzleInstance = nil
  self.CurrentResult = nil
  self.CurrentSafeChecked = nil
  _SP.WorldStateSystem:OnLittleGameEnd()
  _SP.Logger.Log(string.format("s_CSM_Safe_SafeSystem:OnGameSystemDeActiveStart \226\128\148 SafeID=%s", tostring(safeID)))
  if self.GameplaySystemHandle then
    self.GameplaySystemHandle:OnSystemDeActiveFinished()
  end
end

function s_CSM_Safe_SafeSystem:ExitSafeView(bResetPuzzle, bDestroyInPlay)
  if not self.GameplaySystemHandle then
    return
  end
  if self.Timer_EnterDelay then
    self.Timer_EnterDelay:Reset()
  end
  if self.Timer_ExitDelay then
    self.Timer_ExitDelay:Reset()
  end
  self.ExitStateDone = false
  self.ExitTimerDone = false
  self.ExitTriggered = false
  self.MoveInputLocked = false
  if self.CurrentSafeID ~= nil and bResetPuzzle and not bDestroyInPlay then
    local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule.SubSystems.PuzzleManager:FinishPuzzleInstance(self.CurrentPuzzleInstance, false)
      PuzzleModule:ActivatePuzzle(self.CurrentSafeID)
    end
  end
  if self.CurrentResult == true and self.CurrentSafeID ~= nil then
    local config = self:GetSafeConfig(self.CurrentSafeID)
    if config and config.ResetOnEnd and 1 == config.ResetOnEnd then
      local resetTransform = self:_GetResetTransform(config)
      local transmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
      if resetTransform and transmitModule then
        transmitModule:DirectlyTransmit(resetTransform, true)
      end
    end
  end
  self.CurrentResult = false
  self.CurrentSafeChecked = false
  self.GameplaySystemHandle:TryExit()
  if bResetPuzzle or bDestroyInPlay then
    self.ViewModel:CloseWidget("UMG_SafeDepositBox_Main")
  end
end

function s_CSM_Safe_SafeSystem:OnPuzzleCustomEvent(EventName, EventParam, PuzzleInstance, ActorHandle)
  local SMC = self.ParentSubModule.SubModuleConfig
  if EventName ~= SMC.SafeCustomEventName and EventName ~= SMC.SafeUnlockInputName then
    return
  end
  if EventName == SMC.SafeUnlockInputName then
    self:OnMoveInputCooldownEnd()
    return
  end
  local SafeID = PuzzleInstance and PuzzleInstance.PuzzleID
  if not SafeID then
    _SP.Logger.LogError(string.format("s_CSM_Safe_SafeSystem: invalid EventParam '%s'", tostring(EventParam)))
    return
  end
  if not self:GetSafeConfig(SafeID) then
    return
  end
  local GameplaySystemDispatcher = self.ParentSubModule.MainModule:GetSubModule("GameplaySystemDispatcher")
  if GameplaySystemDispatcher then
    GameplaySystemDispatcher:PushRequest(_SP.SystemFunctionController.Config.SystemFunctionType.SafeInput, {SafeID = SafeID, PuzzleInstance = PuzzleInstance})
  end
end

function s_CSM_Safe_SafeSystem:OnPuzzleStateChange(PuzzleID, PuzzleState)
  if not self.CurrentPuzzleInstance then
    return
  end
  if PuzzleID ~= self.CurrentPuzzleInstance.PuzzleID then
    return
  end
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  local FinishSuccessState = PuzzleModule and PuzzleModule.SubModuleConfig.PuzzleState.FinishSuccess or 4
  if PuzzleState == FinishSuccessState then
    self.ExitStateDone = true
    self:_TryTriggerExit()
  end
end

function s_CSM_Safe_SafeSystem:GetSafeConfig(SafeID)
  local row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SafeTable, SafeID)
  if not row then
    _SP.Logger.LogCfgError("C_SafeTable", SafeID, nil, "s_CSM_Safe_SafeSystem: SafeID %d not found in C_SafeTable", SafeID)
  end
  return row
end

function s_CSM_Safe_SafeSystem:GetDigitCache(SafeID)
  if not self.DigitCache[SafeID] then
    self.DigitCache[SafeID] = {
      digits = {
        0,
        0,
        0,
        0
      },
      selectedIndex = 0
    }
  end
  return self.DigitCache[SafeID]
end

function s_CSM_Safe_SafeSystem:OnCoreTick(DeltaTime)
  if self.Timer_EnterDelay ~= nil and self.Timer_EnterDelay:IsStart() then
    self.Timer_EnterDelay:TickEvent(DeltaTime)
  end
  if nil ~= self.Timer_ExitDelay and self.Timer_ExitDelay:IsStart() then
    self.Timer_ExitDelay:TickEvent(DeltaTime)
  end
  if nil ~= self.Timer_FadeInEnd and self.Timer_FadeInEnd:IsStart() then
    self.Timer_FadeInEnd:TickEvent(DeltaTime)
  end
end

function s_CSM_Safe_SafeSystem:OnMoveInputCooldownEnd()
  if self.MoveInputLocked == false then
    _SP.Logger.Log("s_CSM_Safe_SafeSystem:OnMoveInputCooldownEnd MoveInputLocked Reset Twice")
  end
  self.MoveInputLocked = false
end

function s_CSM_Safe_SafeSystem:OnEnterDelayEnd()
  self.ViewModel:OpenWidget("UMG_SafeDepositBox_Main")
end

function s_CSM_Safe_SafeSystem:OnExitDelayEnd()
  self.ExitTimerDone = true
  self:_TryTriggerExit()
end

function s_CSM_Safe_SafeSystem:OnFadeInEnd()
  _SP.Logger.Log("s_CSM_Safe_SafeSystem:OnFadeInEnd")
  _SP.AudioUtil.PlayAudioAt2DSync(250660)
end

function s_CSM_Safe_SafeSystem:OnMoveKeyDelta(Delta, bHold, bMobile)
  if self.MoveInputLocked then
    return
  end
  if self.CurrentSafeChecked then
    return
  end
  if self.CurrentSafeID == nil then
    return
  end
  local ax = math.abs(Delta.X)
  local ay = math.abs(Delta.Y)
  if bMobile then
    if Delta.Y > 0 then
      self:OnInputDigitUp()
    elseif Delta.Y < 0 then
      self:OnInputDigitDown()
    else
      return
    end
  elseif ax >= ay then
    if Delta.X < 0 then
      self:OnInputSwitchLeft()
    elseif Delta.X > 0 then
      self:OnInputSwitchRight()
    else
      return
    end
  elseif Delta.Y > 0 then
    self:OnInputDigitUp()
  elseif Delta.Y < 0 then
    self:OnInputDigitDown()
  else
    return
  end
  self.MoveInputLocked = true
end

function s_CSM_Safe_SafeSystem:OnMobileDialPressed(Index)
  if self.CurrentSafeChecked then
    return
  end
  if self.CurrentSafeID == nil then
    return
  end
  local digitIndex = math.floor(tonumber(Index) or -1)
  if digitIndex < 1 or digitIndex > 4 then
    _SP.Logger.LogWarn(string.format("s_CSM_Safe_SafeSystem:OnMobileDialPressed invalid Index=%s", tostring(Index)))
    return
  end
  local config = self:GetSafeConfig(self.CurrentSafeID)
  if not config then
    return
  end
  local cache = self:GetDigitCache(self.CurrentSafeID)
  cache.selectedIndex = digitIndex - 1
  self:_NotifySafeObjectBPDelegate(config, tostring(digitIndex))
end

function s_CSM_Safe_SafeSystem:OnInputSwitchLeft()
  local cache = self:GetDigitCache(self.CurrentSafeID)
  cache.selectedIndex = (cache.selectedIndex - 1 + 4) % 4
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if PuzzleModule then
    PuzzleModule:NotifyPuzzleMessage(self.ParentSubModule.SubModuleConfig.MsgDigitLeft)
  end
end

function s_CSM_Safe_SafeSystem:OnInputSwitchRight()
  local cache = self:GetDigitCache(self.CurrentSafeID)
  cache.selectedIndex = (cache.selectedIndex + 1) % 4
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if PuzzleModule then
    PuzzleModule:NotifyPuzzleMessage(self.ParentSubModule.SubModuleConfig.MsgDigitRight)
  end
end

function s_CSM_Safe_SafeSystem:_NotifySafeObjectBPDelegate(Config, Value)
  local puzzleObject = self:_GetSafePuzzleObject(Config)
  if puzzleObject and puzzleObject.ObjectHandle then
    puzzleObject.ObjectHandle:NotifyBPDelegate(Value)
  end
end

function s_CSM_Safe_SafeSystem:OnInputDigitUp()
  self:StepDigit(1)
end

function s_CSM_Safe_SafeSystem:OnInputDigitDown()
  self:StepDigit(-1)
end

function s_CSM_Safe_SafeSystem:StepDigit(delta)
  local cache = self:GetDigitCache(self.CurrentSafeID)
  local idx = cache.selectedIndex
  cache.digits[idx + 1] = (cache.digits[idx + 1] + delta + 10) % 10
  local SMC = self.ParentSubModule.SubModuleConfig
  local msgName = delta > 0 and SMC.MsgDigitUp or SMC.MsgDigitDown
  local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
  if PuzzleModule then
    PuzzleModule:NotifyPuzzleMessage(msgName)
  end
  self:CheckPassword(cache)
end

function s_CSM_Safe_SafeSystem:CheckPassword(cache)
  local Config = self:GetSafeConfig(self.CurrentSafeID)
  if not Config then
    return
  end
  local input = string.format("%d%d%d%d", cache.digits[1], cache.digits[2], cache.digits[3], cache.digits[4])
  if input == Config.Password then
    self.CurrentSafeChecked = true
    if Config.ExitCameraOrbitID ~= nil then
      local exitTransform = self:_GetPuzzleObjectTransform(Config.ExitLocalObjectID)
      self.ParentSubModule:GetSubModuleSystem("SafeCameraSystem"):ActivateCamera(Config.ExitCameraOrbitID, exitTransform)
    end
    self.ViewModel:CloseWidget("UMG_SafeDepositBox_Main")
    local exitDelay = Config.ExitDelayTime
    if exitDelay and exitDelay > 0 then
      self.Timer_ExitDelay:Reset()
      self.Timer_ExitDelay:Start(false, exitDelay)
    else
      self.ExitTimerDone = true
    end
    local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule:NotifyPuzzleMessage(self.ParentSubModule.SubModuleConfig.MsgPasswordCorrect)
      self.PuzzleStateChangeBindID = PuzzleModule:RegisterPuzzleStateChange(self, self.OnPuzzleStateChange)
    else
      self.ExitStateDone = true
      self:_TryTriggerExit()
    end
  end
end

function s_CSM_Safe_SafeSystem:_GetPuzzleObject(LocalObjectID)
  if not LocalObjectID then
    return nil
  end
  if not self.CurrentPuzzleInstance then
    return nil
  end
  local puzzleObjects = self.CurrentPuzzleInstance.PuzzleObjects
  if not puzzleObjects then
    return nil
  end
  local puzzleObject = puzzleObjects[LocalObjectID]
  if not puzzleObject or not puzzleObject:IsCreated() then
    _SP.Logger.LogWarn(string.format("s_CSM_Safe_SafeSystem:_GetPuzzleObject \226\128\148 LocalObjectID=%s not ready", tostring(LocalObjectID)))
    return nil
  end
  return puzzleObject
end

function s_CSM_Safe_SafeSystem:_GetPuzzleObjectTransform(LocalObjectID)
  local puzzleObject = self:_GetPuzzleObject(LocalObjectID)
  if not puzzleObject then
    return nil
  end
  return puzzleObject.ObjectHandle:GetInteractingObjectActorTransform()
end

function s_CSM_Safe_SafeSystem:_GetSafePuzzleObject(Config)
  return self:_GetPuzzleObject(Config.EnterLocalObjectID or Config.ExitLocalObjectID)
end

function s_CSM_Safe_SafeSystem:_GetResetTransform(Config)
  if not Config.ResetPosition or not Config.ResetRotation then
    _SP.Logger.LogCfgError("C_SafeTable", Config.ID, nil, "s_CSM_Safe_SafeSystem:_GetResetTransform invalid reset transform")
    return nil
  end
  return _SP.TypeConversion.NewTransform(Config.ResetPosition, Config.ResetRotation)
end

function s_CSM_Safe_SafeSystem:_TryTriggerExit()
  if self.ExitStateDone and self.ExitTimerDone and not self.ExitTriggered then
    self.ExitTriggered = true
    self.OnCurrentSafeFinished:Broadcast()
    self:_UnregisterPuzzleStateChange()
    self.CurrentResult = true
    self:ExitSafeView(false, false)
  end
end

function s_CSM_Safe_SafeSystem:_UnregisterPuzzleStateChange()
  if self.PuzzleStateChangeBindID then
    local PuzzleModule = self.ParentSubModule:GetOtherSubModule("PuzzleModule")
    if PuzzleModule then
      PuzzleModule:UnregisterPuzzleStateChange(self.PuzzleStateChangeBindID)
    end
    self.PuzzleStateChangeBindID = nil
  end
end

return s_CSM_Safe_SafeSystem
