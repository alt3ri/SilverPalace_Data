local s_CSM_P_PhotoSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PhotoSystem:OnConstruct(waitingList)
  self.CPPPhotoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPhotoSystem.StaticClass())
  self.SCSManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPSilverCreatureSummonedSystem.StaticClass())
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.CPPRoleManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPRoleManagerSystem.StaticClass())
  self.ScreenCapturedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnScreenShotCapturedFinished, self, self.OnScreenCapturedFinished)
  self.SavePhotoCppHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSaveToAlbumFinished, self, self.OnSavePhotoFinished)
  self.OnRequestPhotoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSavePhotoDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPhotoTaskFinishedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PhotoModeEnum = _SP.DataManager.DataEnumTypeConfig.EPhotoMode
  self.PhotoMode = self.PhotoModeEnum.Normal
  self.HideModeType = 0
  self.DetectionGroupID = nil
  self.DefaultZoomRatio = 0
  self.CurZoomRatio = 0
  self.bPhotoStart = false
  self.bTakingPhoto = false
  self.PhotoModeQueue = {}
  self.PhotoMainCharacterID = nil
  self.OpenSource = nil
  self.PhotoTaskSnapshot = nil
  self:InitConfig()
end

function s_CSM_P_PhotoSystem:OnInitialize(waitingList)
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  self.TimeDilation = self:GetOtherSubModule("TimeDilation")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
end

function s_CSM_P_PhotoSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PhotoSystem:OnActive()
end

function s_CSM_P_PhotoSystem:OnClear(waitingList)
end

function s_CSM_P_PhotoSystem:OnUnInitialize()
  if self.ScreenCapturedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ScreenCapturedHandle)
    self.ScreenCapturedHandle = nil
  end
  if self.SavePhotoCppHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SavePhotoCppHandle)
    self.SavePhotoCppHandle = nil
  end
end

function s_CSM_P_PhotoSystem:OnCoreTick(deltaTime)
end

function s_CSM_P_PhotoSystem:InitConfig()
  if self.CPPPhotoSystem and self.CPPPhotoSystem.InitializePhotoCharacterParams then
    local initParams = UE.FSPPhotoCharacterInitParams()
    for name, value in pairs(self.SubModuleConfig.PhotoCharacterInitParams) do
      initParams[name] = value
    end
    if not self.CPPPhotoSystem:InitializePhotoCharacterParams(initParams) then
      _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:InitConfig PhotoCharacter initialization parameters rejected.")
    end
  end
  local zoomRatio = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "LookAtZoomRatioInPhotoMode"))
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:SetLookAtZoomRatio(zoomRatio)
  end
  self.DefaultZoomRatio = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "DefaultZoomRatio")) or 0.2
  self.C_PhotoMode = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoMode)
end

function s_CSM_P_PhotoSystem:RegisterOnRequestPhotoDelegate(luaObject, callback, ...)
  return self.OnRequestPhotoDelegate:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSystem:UnRegisterOnRequestPhotoDelegate(bindID)
  self.OnRequestPhotoDelegate:UnRegister(bindID)
end

function s_CSM_P_PhotoSystem:RegisterOnSavePhotoDelegate(luaObject, callback, ...)
  return self.OnSavePhotoDelegate:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSystem:UnRegisterOnSavePhotoDelegate(bindID)
  self.OnSavePhotoDelegate:UnRegister(bindID)
end

function s_CSM_P_PhotoSystem:RegisterOnPhotoTaskFinishedDelegate(luaObject, callback, ...)
  return self.OnPhotoTaskFinishedDelegate:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSystem:UnRegisterOnPhotoTaskFinishedDelegate(bindID)
  self.OnPhotoTaskFinishedDelegate:UnRegister(bindID)
end

function s_CSM_P_PhotoSystem:OnScreenCapturedFinished()
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnScreenCapturedFinished.")
  self.bTakingPhoto = false
  local photoTexture = self.CPPPhotoSystem:GetPhotoTexture()
  if photoTexture then
    if self.PhotoMode == self.PhotoModeEnum.InTask and self.DetectionGroupID ~= nil then
      local DetectionSystem = self.ParentSubModule:GetSubModuleSystem("PhotoDetectionSystem")
      if DetectionSystem then
        DetectionSystem:OnFastCoreTick(0)
        if not DetectionSystem:GetDetectionResult() then
          _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnScreenCapturedFinished. DetectionResult is false.")
          return
        end
        self.OnPhotoTaskFinishedDelegate:Broadcast(self.DetectionGroupID)
        self:FinishTaskPhoto()
      end
    end
    self.OnRequestPhotoDelegate:Broadcast(photoTexture)
  end
end

function s_CSM_P_PhotoSystem:OnSavePhotoFinished(result)
  local errorCode = self.SubModuleConfig.SaveFailedReason.None
  local tempResult = false
  if 0 == result and self.CPPPhotoSystem then
    tempResult, errorCode = self.CPPPhotoSystem:GetLastSaveToAlbumResult()
  end
  self.OnSavePhotoDelegate:Broadcast(result, errorCode)
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnSavePhotoFinished. result : %d, errorCode :%d", result, errorCode)
end

function s_CSM_P_PhotoSystem:OnPhotoStarted()
  if self.bPhotoStart then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:OnPhotoStarted Photo has already started.")
    return
  end
  self.bPhotoStart = true
  self.CurZoomRatio = self.DefaultZoomRatio
  self:CheckPhotoMode()
  self:UpdateWorldTimePause(true)
  self:UpdatePhotoMainCharacterID()
  self:UpdateSceneWidgetVisibleState(false)
  if self.PhotoMode == self.PhotoModeEnum.Normal then
    _SP.CameraSystem:ActivatePhotoCamera(false, true, self.DefaultZoomRatio)
    if self.CPPRoleManager then
      self.CPPRoleManager:SuspendTeam("s_CSM_P_PhotoSystem")
    end
  elseif self.PhotoMode == self.PhotoModeEnum.InTask then
    local DetectionSystem = self.ParentSubModule:GetSubModuleSystem("PhotoDetectionSystem")
    local InitialLookAtLocation
    if DetectionSystem then
      DetectionSystem:InitDetectionData(self.DetectionGroupID)
      InitialLookAtLocation = DetectionSystem:GetDetectionTargetLocation()
    end
    _SP.CameraSystem:ActivatePhotoCamera(true, true, self.DefaultZoomRatio, InitialLookAtLocation)
    if self.RoleManager then
      self.RoleManager:HideCurrentCharacter()
    end
  elseif self.PhotoMode == self.PhotoModeEnum.InSequence then
    local scenarioModule = _SP.ModuleManager:GetSubModule("ScenarioModule")
    local scenarioSys = scenarioModule and scenarioModule:GetSubModuleSystem("ScenarioSys")
    local cameraTransform = scenarioSys and scenarioSys:GetDialogueCameraTrans()
    if cameraTransform and cameraTransform.Translation then
      _SP.CameraSystem:ActivatePhotoCameraSeamlessAndAlignOrigin(cameraTransform.Translation)
    else
      _SP.CameraSystem:ActivatePhotoCameraSeamless()
    end
    self.CurZoomRatio = _SP.CameraSystem:GetPhotoZoom()
  else
    _SP.CameraSystem:ActivatePhotoCamera(false, true, self.DefaultZoomRatio)
  end
  local PhotoSettingSystem = self:GetSubModuleOtherSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:ActivePhotoSetting()
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnPhotoStarted. PhotoMode : %d", self.PhotoMode)
end

function s_CSM_P_PhotoSystem:OnPhotoFinished()
  if not self.bPhotoStart then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:OnPhotoFinished Photo system is not active.")
    return
  end
  self.bTakingPhoto = false
  self.bPhotoStart = false
  self.PhotoMainCharacterID = nil
  self.CurZoomRatio = 0
  self:UpdateWorldTimePause(false)
  local PhotoSettingSystem = self:GetSubModuleOtherSystem("PhotoSettingSystem")
  if PhotoSettingSystem then
    PhotoSettingSystem:DeactivePhotoSetting()
  end
  for i = 1, self.SubModuleConfig.HideModelType.Max do
    self:HideModel(i, false)
  end
  if self.RoleManager then
    if self.CPPPhotoSystem then
      if self.PhotoMode == self.PhotoModeEnum.Normal and self.CPPRoleManager then
        self.CPPRoleManager:ResumeTeam("s_CSM_P_PhotoSystem")
      end
      self.CPPPhotoSystem:ClearPhotoData()
    end
    if self.PhotoMode == self.PhotoModeEnum.InTask then
      self.RoleManager:ShowCurrentCharacter()
    end
  end
  _SP.CameraSystem:DeactivatePhotoCamera()
  self:UpdateSceneWidgetVisibleState(true)
  self:FinishTaskPhoto()
  self:HandleOpenSource()
  self.PhotoMode = self.PhotoModeEnum.Normal
  self.OpenSource = nil
  self.PhotoTaskSnapshot = nil
  _SP.Logger.Log("s_CSM_P_PhotoSystem:OnPhotoFinished.")
end

function s_CSM_P_PhotoSystem:SetCharacterHidden(bHide)
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:SetCharacterHidden(bHide)
  end
end

function s_CSM_P_PhotoSystem:GetIsPhotoStart()
  return self.bPhotoStart
end

function s_CSM_P_PhotoSystem:BackToHUDBackgroud()
  local SystemFunctionController = _SP.SystemFunctionController:GetModule()
  if nil == SystemFunctionController then
    return
  end
  local SystemFunctionSwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if SystemFunctionSwitchController then
    SystemFunctionSwitchController:ExitToBackground()
  end
end

function s_CSM_P_PhotoSystem:SetOpenSource(Source)
  self.OpenSource = Source
end

function s_CSM_P_PhotoSystem:HandleOpenSource()
end

function s_CSM_P_PhotoSystem:UpdateWorldTimePause(bPause)
  if not self.TimeDilation then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:UpdateWorldTimePause TimeDilation Module is nil")
    return
  end
  if not self.C_PhotoMode then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:UpdateWorldTimePause C_PhotoMode is nil")
    return
  end
  local photoModeConfig = self.C_PhotoMode[self.PhotoMode]
  if not photoModeConfig then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:UpdateWorldTimePause photoModeConfig is nil")
    return
  end
  if 1 ~= photoModeConfig.TimePause then
    return
  end
  if bPause then
    self.TimeDilation:RequestGamePause(_SP.CommonDefine.PauseGameReason.UISystem)
  else
    self.TimeDilation:CancelGamePause(_SP.CommonDefine.PauseGameReason.UISystem)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:UpdateWorldTimePause bPause : %s", tostring(bPause))
end

function s_CSM_P_PhotoSystem:UpdatePhotoMainCharacterID()
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:OnPhotoStarted PlayerDetailDataModule is nil")
    return
  end
  local characterData = self.PlayerDetailDataModule:GetCurrentCharacterData()
  if characterData then
    self.PhotoMainCharacterID = characterData.character_id
  end
end

function s_CSM_P_PhotoSystem:ResetCameraInfo()
  _SP.CameraSystem:ResetPhotoCameraParameters()
end

function s_CSM_P_PhotoSystem:GetPhotoTabList()
  if not self.C_PhotoMode then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:GetPhotoTabList C_PhotoMode is nil")
    return
  end
  local photoModeConfig = self.C_PhotoMode[self.PhotoMode]
  if not photoModeConfig then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:GetPhotoTabList photoModeConfig is nil")
    return
  end
  local tabList = self:CheckPhotoTabValid(photoModeConfig.Tab)
  return tabList
end

function s_CSM_P_PhotoSystem:CheckPhotoTabValid(tabList)
  if not tabList then
    return
  end
  local result = {}
  for key, tabID in pairs(tabList) do
    local bAdd = true
    if tabID == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.EnvironmentSettings and _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.BigWorld then
      bAdd = false
    end
    if bAdd then
      result[#result + 1] = tabID
    end
  end
  return result
end

function s_CSM_P_PhotoSystem:OnCameraZoomed(ZoomValue)
  if self:GetIsTakingPhoto() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnCameraZoomed Failed, Cause In Taking Photo.")
    return
  end
  _SP.CameraSystem:AddPhotoZoomInput(ZoomValue)
end

function s_CSM_P_PhotoSystem:OnCameraMoved(InputVector2D)
  if self:GetIsTakingPhoto() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnCameraMoved, Cause In Taking Photo.")
    return
  end
  _SP.CameraSystem:AddPhotoMoveInput(InputVector2D)
end

function s_CSM_P_PhotoSystem:OnCameraRotated(InputVector2D)
  if self:GetIsTakingPhoto() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:OnCameraRotated, Cause In Taking Photo.")
    return
  end
  InputVector2D.Y = -InputVector2D.Y
  _SP.CameraSystem:AddPhotoLookInput(InputVector2D)
end

function s_CSM_P_PhotoSystem:GetDefaultZoomRatio()
  return self.DefaultZoomRatio
end

function s_CSM_P_PhotoSystem:GetPhotoZoom()
  return self.CurZoomRatio
end

function s_CSM_P_PhotoSystem:SetPhotoZoom(ZoomRatio)
  if self:GetIsTakingPhoto() then
    _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:SetPhotoZoom, Cause In Taking Photo.")
    return
  end
  self.CurZoomRatio = ZoomRatio
  _SP.CameraSystem:SetPhotoZoom(ZoomRatio)
end

function s_CSM_P_PhotoSystem:GetPhotoSaveDirectory()
  return self.CPPPhotoSystem ~= nil and self.CPPPhotoSystem:GetPhotoSaveDirectory() or nil
end

function s_CSM_P_PhotoSystem:GetPhotoSavedFilePath()
  return self.CPPPhotoSystem ~= nil and self.CPPPhotoSystem:GetPhotoSavedFilePath() or nil
end

function s_CSM_P_PhotoSystem:GetDetectionGroupID()
  return self.DetectionGroupID
end

function s_CSM_P_PhotoSystem:CheckPhotoMode()
  self:QueuePhotoMode(self.PhotoModeEnum.Normal)
  local RomanticDateModule = self:GetOtherSubModule("RomanticDate")
  if RomanticDateModule and RomanticDateModule:IsInRomanticDateState() then
    self:QueuePhotoMode(self.PhotoModeEnum.InConnection)
  end
  if self.CharacterInfoFacade and self.CharacterInfoFacade:GetIsInFight() then
    self:QueuePhotoMode(self.PhotoModeEnum.InFight)
  end
  if self.PlayerDetailDataModule and self.PlayerDetailDataModule:IsTempTeam() then
    self:QueuePhotoMode(self.PhotoModeEnum.InConnection)
  end
  if self.RoleManager and self.RoleManager:GetRoleOuterState() == UE.ESPRoleState.Free then
    if self.CharacterInfoFacade and self.CPPRoleManager then
      local bInSpecialMoveState = self.CharacterInfoFacade:GetCharacterSpecialMoveState() ~= UE.ECharacterSpecialMoveState.Normal
      if bInSpecialMoveState then
        self:QueuePhotoMode(self.PhotoModeEnum.InMotion)
      elseif self.RoleManager:IsRidingState() then
        local bHasSpeed, speed = self.CharacterInfoFacade:GetLinearSpeed()
        if speed and speed > 1.0 then
          self:QueuePhotoMode(self.PhotoModeEnum.InMotion)
        else
          self:QueuePhotoMode(self.PhotoModeEnum.InConnection)
        end
      elseif 0 ~= UE.UKismetMathLibrary.VSize(self.CPPRoleManager:Sq_GetPlayerCharacterVelocity()) then
        self:QueuePhotoMode(self.PhotoModeEnum.InMotion)
      end
    end
  else
    self:QueuePhotoMode(self.PhotoModeEnum.InMotion)
  end
  table.sort(self.PhotoModeQueue)
  self.PhotoMode = self.PhotoModeQueue[#self.PhotoModeQueue]
  self.PhotoModeQueue = {}
end

function s_CSM_P_PhotoSystem:QueuePhotoMode(photoMode)
  self.PhotoModeQueue[#self.PhotoModeQueue + 1] = photoMode
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:QueuePhotoMode Add PhotoMode : %d", photoMode)
end

function s_CSM_P_PhotoSystem:StartSequencePhoto()
  self:QueuePhotoMode(self.PhotoModeEnum.InSequence)
end

function s_CSM_P_PhotoSystem:StartTaskPhoto(DetectionGroupID)
  if not DetectionGroupID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:StartTaskPhoto DetectionGroupID is nil.")
    return
  end
  self.DetectionGroupID = DetectionGroupID
  self:QueuePhotoMode(self.PhotoModeEnum.InTask)
  _SP.Logger.LogFormat("s_CSM_P_PhotoSystem:StartTaskPhoto DetectionGroupID : %d.", DetectionGroupID)
end

function s_CSM_P_PhotoSystem:FinishTaskPhoto()
  if self.DetectionGroupID then
    _SP.Logger.LogFormat("s_CSM_P_PhotoSystem:FinishTaskPhoto DetectionGourpID : %d.", self.DetectionGroupID)
  end
  self.DetectionGroupID = nil
  local DetectionSystem = self.ParentSubModule:GetSubModuleSystem("PhotoDetectionSystem")
  if DetectionSystem then
    DetectionSystem:ClearDetectionData()
  end
end

function s_CSM_P_PhotoSystem:CheckCanStartTaskPhoto()
  if not (self.RoleManager and self.CPPRoleManager) or not self.CharacterInfoFacade then
    return false
  end
  if self.RoleManager:IsRidingState() then
    local bHasSpeed, speed = self.CharacterInfoFacade:GetLinearSpeed()
    if speed and speed > 1.0 then
      return false
    end
  elseif 0 ~= UE.UKismetMathLibrary.VSize(self.CPPRoleManager:Sq_GetPlayerCharacterVelocity()) then
    return false
  end
  return true
end

function s_CSM_P_PhotoSystem:TakePhoto()
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:TakePhoto.")
  if self.CPPPhotoSystem then
    self.bTakingPhoto = true
    self.CPPPhotoSystem:TakePhoto()
  end
end

function s_CSM_P_PhotoSystem:RenderPhoto(Widget)
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:RenderWidget(Widget)
  end
end

function s_CSM_P_PhotoSystem:SavePhoto()
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:SavePhoto.")
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:SavePhoto()
  end
end

function s_CSM_P_PhotoSystem:GetPhotoMode()
  return self.PhotoMode
end

function s_CSM_P_PhotoSystem:GetIsTakingPhoto()
  return self.bTakingPhoto
end

function s_CSM_P_PhotoSystem:GetPhotoMainCharacterID()
  return self.PhotoMainCharacterID
end

function s_CSM_P_PhotoSystem:HideModel(modelType, bHide)
  local hideType = 1 << modelType
  local curHideState = 0 ~= self.HideModeType & hideType
  if curHideState == bHide then
    return
  end
  if bHide then
    self.HideModeType = self.HideModeType + hideType
  else
    self.HideModeType = math.max(self.HideModeType - hideType, 0)
  end
  _SP.Logger.LogFormat("s_CSM_P_PhotoSystem:HideModel Model Type : %d, bHide : %s.", modelType, tostring(bHide))
  if modelType == self.SubModuleConfig.HideModelType.Character then
    local bIsRiding = self.RoleManager and self.RoleManager:IsRidingState()
    if bIsRiding then
      if bHide then
        self.RoleManager:HideCurrentCharacter()
      else
        self.RoleManager:ShowCurrentCharacter()
      end
    else
      self:SetCharacterHidden(bHide)
    end
  elseif modelType == self.SubModuleConfig.HideModelType.NPC then
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, bHide, "s_CSM_P_PhotoSystem")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, bHide, "s_CSM_P_PhotoSystem")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, bHide, "s_CSM_P_PhotoSystem")
    end
  elseif modelType == self.SubModuleConfig.HideModelType.Monster then
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, bHide, "s_CSM_P_PhotoSystem")
    end
  elseif modelType == self.SubModuleConfig.HideModelType.SilverCreature and self.SCSManager then
    self.SCSManager:ToggleSCSVisibility(not bHide)
  end
end

function s_CSM_P_PhotoSystem:CapturePhotoTaskSnapshot(DetectionGroupID)
  self.PhotoTaskSnapshot = nil
  local TaskModule = self:GetOtherSubModule("GameTaskSystem")
  local TaskInfoSystem = TaskModule and TaskModule:GetSubModuleSystem("TaskInfoSystem")
  if not TaskInfoSystem or not TaskInfoSystem.AllAction then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSystem:CapturePhotoTaskSnapshot TaskInfoSystem is nil, DetectionGroupID : %s", tostring(DetectionGroupID))
    return
  end
  local TaskPhotoActionType = self.SubModuleConfig.TaskPhotoActionType
  for _, ActionMap in pairs(TaskInfoSystem.AllAction) do
    for _, Action in pairs(ActionMap) do
      if Action.ActionTypeID == TaskPhotoActionType and Action.ActionConfig and tonumber(Action.ActionConfig.client_param1) == DetectionGroupID then
        self.PhotoTaskSnapshot = {
          DetectionGroupID = DetectionGroupID,
          TaskID = Action.ParentTaskID,
          TaskType = Action.TaskType
        }
        return
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSystem:CapturePhotoTaskSnapshot No active task action, DetectionGroupID : %s", tostring(DetectionGroupID))
end

function s_CSM_P_PhotoSystem:GetPhotoTaskSnapshot()
  local Snapshot = self.PhotoTaskSnapshot
  if not Snapshot then
    return nil
  end
  return {
    DetectionGroupID = Snapshot.DetectionGroupID,
    TaskID = Snapshot.TaskID,
    TaskType = Snapshot.TaskType
  }
end

function s_CSM_P_PhotoSystem:UpdateSceneWidgetVisibleState(bVisible)
  local SceneWidgetSubModule = self:GetOtherSubModule("SceneWidgetManager")
  if SceneWidgetSubModule then
    if bVisible then
      SceneWidgetSubModule:RestoreCachedSceneComponentVisibleState()
    else
      SceneWidgetSubModule:ToggleAllVisibleSceneWidgetVisibility()
    end
  end
end

function s_CSM_P_PhotoSystem:UpdateHomesteadCameraDitherState(bIgnoreDither)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.HomeDecorate then
    return
  end
  local HomesteadModule = self:GetOtherSubModule("Homestead")
  if not HomesteadModule then
    return
  end
  HomesteadModule:SetCameraIgnoreDitherStateForHomesteadButler(bIgnoreDither)
end

return s_CSM_P_PhotoSystem
