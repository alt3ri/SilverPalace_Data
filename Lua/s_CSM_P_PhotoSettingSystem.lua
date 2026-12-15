local s_CSM_P_PhotoSettingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_P_PhotoSettingSystem:OnConstruct(waitingList)
  self.CPPPhotoSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPPhotoSystem.StaticClass())
  self.CharacterInfoFacade = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  self.RequestCharacterFinishedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPhotoCharacterRequestResult, self, self.OnRequestCharacterFinishedCallback)
  self.OnPhotoSettingChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnSelectPhotoCharacterChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRequestCharacterFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_P_PhotoSettingSystem:OnInitialize(waitingList)
  self.GameBigWorldTime = self:GetOtherSubModule("GameBigWorldTime")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.RoleManager = self:GetOtherSubModule("RoleManager")
  self.PostProcessingManager = self:GetOtherSubModule("PostProcessing")
  self.PhotoSettingEnum = _SP.DataManager.DataEnumTypeConfig.EPhotoSetting
  self.PhotoSettingStateTable = {}
  self.PhotoCharacterInfoList = {}
  self.GroupPhotoCharacterList = {}
  self.RecordWorldTimeAndWeatherInfo = {}
  self.CurSelectPhotoCharacterID = nil
  self.DraggingCharacterID = nil
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.None
  self.bControllerMoveArmed = false
  self.PendingCharacterID = nil
  self.bGroupPhotoOperationValid = true
  self:InitConfig()
  self:InitPhotoSettingFuncTable()
  self:InitPhotoCharacterInfo()
end

function s_CSM_P_PhotoSettingSystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_P_PhotoSettingSystem:OnActive()
end

function s_CSM_P_PhotoSettingSystem:OnClear(waitingList)
  self:ClearPhotoCharacters()
end

function s_CSM_P_PhotoSettingSystem:OnUnInitialize()
  if self.RequestCharacterFinishedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.RequestCharacterFinishedHandle)
    self.RequestCharacterFinishedHandle = nil
  end
  self:ClearPhotoCharacters()
end

function s_CSM_P_PhotoSettingSystem:InitConfig()
  self.C_PhotoCameraSetting = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoCameraSetting)
  self.C_PhotoGraphicsSetting = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoGraphicsSetting)
  self.C_PhotoCharacterControl = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoCharacterControl)
  self.C_PhotoSettingGroup = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PhotoSettingGroup)
  self.RoleSpawnResearchRadius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "RoleSpawnResearchRadius")) or 500
  self.RoleRingStep = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "RoleRingStep")) or 100
  self.RoleMoveRadius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "RoleMoveRadius")) or 500
  local roleDragSpeedScale = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "RoleDragSpeedScale")) or 1.0
  local roleStickMoveSpeed = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "RoleStickMoveSpeed")) or self.SubModuleConfig.DefaultRoleStickMoveSpeed
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:SetDragSpeedScale(roleDragSpeedScale)
    self.CPPPhotoSystem:SetStickMoveSpeed(roleStickMoveSpeed)
  end
  self.CheckParams = {}
  self.CheckParams.Radius = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "CheckRadius")) or 200
  self.CheckParams.Height = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_PhotoConfig, "CheckHeight")) or 180
end

function s_CSM_P_PhotoSettingSystem:InitPhotoSettingFuncTable()
  self.PhotoSettingFuncTable = {
    [self.PhotoSettingEnum.FocalLength] = self.HandleFocalLengthChanged,
    [self.PhotoSettingEnum.DepthOfField] = self.HandlePostProcessingChanged,
    [self.PhotoSettingEnum.Aperture] = self.HandlePostProcessingChanged,
    [self.PhotoSettingEnum.FocusDistance] = self.HandlePostProcessingChanged,
    [self.PhotoSettingEnum.LensYaw] = self.HandleLensYawChanged,
    [self.PhotoSettingEnum.EyeTracking] = self.HandleEyeTrackingChanged,
    [self.PhotoSettingEnum.GuideLine] = self.HandleGuideLine,
    [self.PhotoSettingEnum.HideSelf] = self.HandleHideModel,
    [self.PhotoSettingEnum.HideMonster] = self.HandleHideModel,
    [self.PhotoSettingEnum.HideNpc] = self.HandleHideModel
  }
end

function s_CSM_P_PhotoSettingSystem:ActivePhotoSetting()
  if self.ParentSubModule:GetPhotoMode() == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.Normal then
    self:AddGroupPhotoCharacter(self.ParentSubModule:GetPhotoMainCharacterID())
  end
  self.RecordWorldTimeAndWeatherInfo = {}
  self:RecordGameSettingInfo()
  self:InitPhotoSettingStateTable()
end

function s_CSM_P_PhotoSettingSystem:DeactivePhotoSetting()
  self:CancelDragCharacter()
  self:SetSelectPhotoCharacter(nil)
  self:ClearPhotoCharacters()
  self:ResetPhotoSettingStateTable()
  self:RestoreGameSettingInfo()
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:SetPhotoLookAtEnabled(false)
  end
  self:SetWorldTimeAndWeather(self.RecordWorldTimeAndWeatherInfo.Time, self.RecordWorldTimeAndWeatherInfo.Weather)
end

function s_CSM_P_PhotoSettingSystem:GetCameraSettingList()
  if not self.PhotoSettingStateTable then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCameraSettingList PhotoSettingStateTable is nil")
    return
  end
  local CameraSettingList = {}
  for settingID, settingInfo in pairs(self.PhotoSettingStateTable) do
    if settingInfo.bEnable then
      CameraSettingList[#CameraSettingList + 1] = settingID
    end
  end
  return CameraSettingList
end

function s_CSM_P_PhotoSettingSystem:IsShowCameraSetting(SettingID)
  SettingID = tonumber(SettingID) or 0
  if not self.PhotoSettingStateTable then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:IsShowCameraSetting PhotoSettingStateTable is nil")
    return false
  end
  local tempPhotoSettingInfo = self.PhotoSettingStateTable[SettingID]
  if not tempPhotoSettingInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:IsShowCameraSetting PhotoSettingStateTable[%s] is nil", tostring(SettingID))
    return false
  end
  return tempPhotoSettingInfo.bEnable
end

function s_CSM_P_PhotoSettingSystem:GetSettingGroupById(groupId)
  return self.C_PhotoSettingGroup[groupId]
end

function s_CSM_P_PhotoSettingSystem:GetSettingConfigById(settingid)
  return self.C_PhotoCameraSetting[settingid]
end

function s_CSM_P_PhotoSettingSystem:ResetAllSetting()
  self:ResetPhotoSettingStateTable()
  self:SetWorldTimeAndWeather(self.RecordWorldTimeAndWeatherInfo.Time, self.RecordWorldTimeAndWeatherInfo.Weather)
  self:ClearGroupPhotoCharacter()
end

function s_CSM_P_PhotoSettingSystem:InitPhotoSettingStateTable(bForceClear)
  local tabList = self.ParentSubModule:GetPhotoTabList()
  local num = nil ~= tabList and #tabList or 0
  if num <= 0 then
    return
  end
  local bPhotoSettingEnable = false
  for i = 1, #tabList do
    if tabList[i] == _SP.DataManager.DataEnumTypeConfig.EPhotoTabType.CameraSettings then
      bPhotoSettingEnable = true
      break
    end
  end
  if not bPhotoSettingEnable then
    return
  end
  if not self.C_PhotoCameraSetting then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:InitPhotoSettingStateTable C_PhotoCameraSetting is nil")
    return
  end
  for settingID, configRow in pairs(self.C_PhotoCameraSetting) do
    local tempPhotoInfo = {
      CurValue = 1 ~= tonumber(configRow.NeedInit) and tonumber(configRow.DefaultValue) or nil,
      DefaultValue = tonumber(configRow.DefaultValue),
      MaxValue = tonumber(configRow.MaxValue),
      MinValue = tonumber(configRow.MinValue),
      bEnable = true,
      InfluenceList = {}
    }
    self.PhotoSettingStateTable[configRow.PhotoSetting] = tempPhotoInfo
  end
  for settingID, settingInfo in pairs(self.PhotoSettingStateTable) do
    settingInfo.bEnable = self:GetSettingIsEnable(settingID)
    if settingInfo.bEnable then
      self:SetPhotoSettingValue(settingID, tonumber(settingInfo.DefaultValue))
    end
  end
end

function s_CSM_P_PhotoSettingSystem:ResetPhotoSettingStateTable()
  for settingID, settingInfo in pairs(self.PhotoSettingStateTable) do
    self:SetPhotoSettingValue(settingID, tonumber(settingInfo.DefaultValue))
  end
end

function s_CSM_P_PhotoSettingSystem:GetSettingIsEnable(settingID)
  if not self.C_PhotoCameraSetting then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetSettingIsEnable C_PhotoCameraSetting is nil")
    return false
  end
  local configRow = self.C_PhotoCameraSetting[settingID]
  if not configRow then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetSettingIsEnable configRow is nil, settingID : %d", settingID)
    return false
  end
  if configRow.Dependency then
    local bDependencyValid = true
    for i = 1, #configRow.Dependency do
      local dependencyInfo = _SP.SPUtil.split(configRow.Dependency[i], "=")
      local denpedencySettingInfo = self.PhotoSettingStateTable[tonumber(dependencyInfo[1])]
      if denpedencySettingInfo then
        local curValue = denpedencySettingInfo.CurValue or denpedencySettingInfo.DefaultValue
        denpedencySettingInfo.InfluenceList[settingID] = true
        if not curValue or curValue ~= tonumber(dependencyInfo[2]) then
          return false
        end
      end
    end
  end
  if configRow.BlockMode then
    for i = 1, #configRow.BlockMode do
      if self.ParentSubModule:GetPhotoMode() == configRow.BlockMode[i] then
        return false
      end
    end
  end
  return true
end

function s_CSM_P_PhotoSettingSystem:UpdatePhotoSettingEnable(settingID)
  if not self.PhotoSettingStateTable then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PhotoSettingStateTable is nil")
    return false
  end
  if self.PhotoSettingStateTable[settingID] == nil then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue settingID : %d is not valid", settingID)
    return false
  end
  local preEnable = self.PhotoSettingStateTable[settingID].bEnable
  self.PhotoSettingStateTable[settingID].bEnable = self:GetSettingIsEnable(settingID)
  if self.PhotoSettingStateTable[settingID].bEnable ~= preEnable then
    if self.PhotoSettingStateTable[settingID].bEnable then
      self:SetPhotoSettingValue(settingID, self.PhotoSettingStateTable[settingID].DefaultValue)
    else
      self.PhotoSettingStateTable[settingID].CurValue = nil
      self.OnPhotoSettingChanged:Broadcast(settingID, nil, false)
    end
  end
end

function s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue(settingID, value)
  if not self.PhotoSettingStateTable then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PhotoSettingStateTable is nil")
    return false
  end
  if self.PhotoSettingStateTable[settingID] == nil then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue settingID : %d is not valid", settingID)
    return false
  end
  if self.PhotoSettingStateTable[settingID].bEnable == false then
    return false
  end
  if self.PhotoSettingStateTable[settingID].CurValue == value then
    return false
  end
  if self.PhotoSettingStateTable[settingID].MaxValue and value > self.PhotoSettingStateTable[settingID].MaxValue then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue settingID : %d, more than MaxValue, MaxValue : %f, CurValue : %f ", settingID, self.PhotoSettingStateTable[settingID].MaxValue, value)
    return false
  end
  if self.PhotoSettingStateTable[settingID].MinValue and value < self.PhotoSettingStateTable[settingID].MinValue then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue settingID : %d, less than MinValue, MinValue : %f, CurValue : %f ", settingID, self.PhotoSettingStateTable[settingID].MinValue, value)
    return false
  end
  if self:UpdatePhotoSetting(settingID, value) then
    self.PhotoSettingStateTable[settingID].CurValue = value
    if self.PhotoSettingStateTable[settingID].InfluenceList then
      for influenceSettingID, _ in pairs(self.PhotoSettingStateTable[settingID].InfluenceList) do
        self:UpdatePhotoSettingEnable(influenceSettingID)
      end
    end
    self.OnPhotoSettingChanged:Broadcast(settingID, value, self.PhotoSettingStateTable[settingID].bEnable)
    _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:SetPhotoSettingValue settingID : %d, value : %f", settingID, value)
  end
end

function s_CSM_P_PhotoSettingSystem:GetPhotoSettingValue(settingID)
  if self.PhotoSettingStateTable[settingID] then
    return self.PhotoSettingStateTable[settingID].CurValue
  end
end

function s_CSM_P_PhotoSettingSystem:UpdatePhotoSetting(settingID, value)
  local func = self.PhotoSettingFuncTable[settingID]
  if type(func) == "function" then
    return func(self, settingID, value)
  end
end

function s_CSM_P_PhotoSettingSystem:ResetPhotoSettingValue(settingID)
  if not self.PhotoSettingStateTable then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:ResetPhotoSettingValue PhotoSettingStateTable is nil")
    return
  end
  local photoSettingInfo = self.PhotoSettingStateTable[settingID]
  if not photoSettingInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:ResetPhotoSettingValue photoSettingInfo is nil, settingID : %d", settingID)
    return
  end
  self:SetPhotoSettingValue(settingID, photoSettingInfo.DefaultValue)
end

function s_CSM_P_PhotoSettingSystem:ResetCameraInfo()
  if not self.SubModuleConfig.CameraSettingGroup then
    return
  end
  for key, settingID in pairs(self.SubModuleConfig.CameraSettingGroup) do
    self:ResetPhotoSettingValue(settingID)
  end
end

function s_CSM_P_PhotoSettingSystem:RecordGameSettingInfo()
  self.DepthOfFieldQualityState = UE.UKismetSystemLibrary.GetConsoleVariableIntValue("r.DepthOfFieldQuality")
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:RecordGameSettingInfo DepthOfFieldQualityState : %d", self.DepthOfFieldQualityState)
  if self.DepthOfFieldQualityState < 1 then
    local cmd = string.format("r.DepthOfFieldQuality 1")
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cmd)
  end
end

function s_CSM_P_PhotoSettingSystem:RestoreGameSettingInfo()
  if self.DepthOfFieldQualityState then
    local cmd = string.format("r.DepthOfFieldQuality %d", self.DepthOfFieldQualityState)
    UE.UKismetSystemLibrary.ExecuteConsoleCommand(_SP.GetWorld(), cmd)
  end
end

function s_CSM_P_PhotoSettingSystem:HandleFocalLengthChanged(settingID, value)
  return _SP.CameraSystem:SetPhotoFocalLength(value)
end

function s_CSM_P_PhotoSettingSystem:HandlePostProcessingChanged(settingID, value)
  if not self.PostProcessingManager then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:HanldeDepthOfFieldChanged PostProcessingManager is nil")
    return false
  end
  if not self.PhotoSettingStateTable then
    return false
  end
  if settingID == self.PhotoSettingEnum.DepthOfField then
    local bEnable = 1 == value
    if self.PostProcessingManager then
      if bEnable then
        self.PostProcessingManager:EnablePhotoMode()
        local focusDistanceValue = self.PhotoSettingStateTable[self.PhotoSettingEnum.FocusDistance] ~= nil and self.PhotoSettingStateTable[self.PhotoSettingEnum.FocusDistance].DefaultValue
        local apertureValue = nil ~= self.PhotoSettingStateTable[self.PhotoSettingEnum.Aperture] and self.PhotoSettingStateTable[self.PhotoSettingEnum.Aperture].DefaultValue
        return self.PostProcessingManager:SetPhotoModeDOF(true, apertureValue, focusDistanceValue)
      else
        self.PostProcessingManager:CancelPhotoMode()
        return true
      end
    end
  elseif settingID == self.PhotoSettingEnum.Aperture then
    local focusDistanceValue = self.PhotoSettingStateTable[self.PhotoSettingEnum.FocusDistance] ~= nil and self.PhotoSettingStateTable[self.PhotoSettingEnum.FocusDistance].CurValue or self.PhotoSettingStateTable[self.PhotoSettingEnum.FocusDistance].DefaultValue
    return self.PostProcessingManager:SetPhotoModeDOF(true, value, focusDistanceValue)
  elseif settingID == self.PhotoSettingEnum.FocusDistance then
    local apertureValue = nil ~= self.PhotoSettingStateTable[self.PhotoSettingEnum.Aperture] and self.PhotoSettingStateTable[self.PhotoSettingEnum.Aperture].CurValue or self.PhotoSettingStateTable[self.PhotoSettingEnum.Aperture].DefaultValue
    return self.PostProcessingManager:SetPhotoModeDOF(true, apertureValue, value)
  end
end

function s_CSM_P_PhotoSettingSystem:HandleLensYawChanged(settingID, value)
  return _SP.CameraSystem:SetPhotoRollDelta(value)
end

function s_CSM_P_PhotoSettingSystem:HandleEyeTrackingChanged(settingID, value)
  if not self.CPPPhotoSystem then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:HandleEyeTrackingChanged CPPPhotoSystem is nil.")
    return false
  end
  return self.CPPPhotoSystem:SetPhotoLookAtEnabled(1 == value)
end

function s_CSM_P_PhotoSettingSystem:HandleGuideLine(settingID, value)
  return true
end

function s_CSM_P_PhotoSettingSystem:HandleHideModel(settingID, bHide)
  bHide = 1 == bHide
  if settingID == _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideSelf then
    if self.ParentSubModule:GetPhotoMode() == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.Normal then
      local PhotoSystem = self:GetSubModuleOtherSystem("PhotoSystem")
      if PhotoSystem then
        PhotoSystem:SetCharacterHidden(bHide)
      end
    elseif bHide then
      self.RoleManager:HideCurrentCharacter()
    else
      self.RoleManager:ShowCurrentCharacter()
    end
    return true
  elseif settingID == _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideNpc then
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.ConversationNPC, bHide, "s_CSM_P_PhotoSettingSystem")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCFlow, bHide, "s_CSM_P_PhotoSettingSystem")
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.DTypeScenario, bHide, "s_CSM_P_PhotoSettingSystem")
    end
    return true
  elseif settingID == _SP.DataManager.DataEnumTypeConfig.EPhotoSetting.HideMonster then
    local SystemStateObserverModule = self:GetOtherSubModule("SystemStateObserver")
    if nil ~= SystemStateObserverModule then
      SystemStateObserverModule:UpdateSystemDisableStateDirectly(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.NPCMonster, bHide, "s_CSM_P_PhotoSettingSystem")
    end
    if self.ParentSubModule:GetPhotoMode() == _SP.DataManager.DataEnumTypeConfig.EPhotoMode.InFight then
      local BattleMonsterModule = self.ParentSubModule:GetOtherSubModule("BattleMonsterSubModule")
      if BattleMonsterModule then
        BattleMonsterModule:SetHiddenAllMonsterCharacters(bHide)
      end
    end
    return true
  end
end

function s_CSM_P_PhotoSettingSystem:RecordWorldTimeAndWeather()
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RecordWorldTimeAndWeather GameBigWorldTime is nil")
    return
  end
  self.RecordWorldTimeAndWeatherInfo.Time = self.GameBigWorldTime:GetCurrentGameTime()
  self.RecordWorldTimeAndWeatherInfo.Weather = self.GameBigWorldTime:GetCurrentGameWeather()
end

function s_CSM_P_PhotoSettingSystem:SetWorldTimeAndWeather(worldTime, weather)
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:SetWorldTimeAndWeather GameBigWorldTime is nil")
    return false
  end
  if self.GameBigWorldTime:IsTODLocked() then
    return false
  end
  if worldTime and weather then
    if self.RecordWorldTimeAndWeatherInfo.Time == nil then
      self:RecordWorldTimeAndWeather()
    elseif worldTime == self.RecordWorldTimeAndWeatherInfo.Time and weather == self.RecordWorldTimeAndWeatherInfo.Weather then
      self.RecordWorldTimeAndWeatherInfo = {}
    end
    self.GameBigWorldTime:RequestPushGameTimeWeather(worldTime, weather)
  end
  return true
end

function s_CSM_P_PhotoSettingSystem:InitPhotoCharacterInfo()
  if not self.C_PhotoCharacterControl then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:InitPhotoCharacterInfo C_PhotoCharacterControl is nil")
    return
  end
  local characterID, showType
  local tempCharacterControlInfo = {}
  for ID, configRow in pairs(self.C_PhotoCharacterControl) do
    characterID = configRow.CharacterID
    showType = configRow.ShowType
    if characterID then
      local bFamilyCharacter = self.PlayerDetailDataModule:GetCurrentFamilyCharacterID() == characterID
      if not bFamilyCharacter then
        if not self.PhotoCharacterInfoList[characterID] then
          self.PhotoCharacterInfoList[characterID] = {}
        end
        if showType then
          local tempCharacterShowList = self.PhotoCharacterInfoList[characterID][showType]
          tempCharacterShowList = tempCharacterShowList or {}
          tempCharacterShowList[#tempCharacterShowList + 1] = ID
          self.PhotoCharacterInfoList[characterID][showType] = tempCharacterShowList
        end
      end
    end
  end
end

function s_CSM_P_PhotoSettingSystem:GetCharacterList()
  if not self.PhotoCharacterInfoList then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterList PhotoCharacterInfoList is nil")
    return
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterList PlayerDetailDataModule is nil")
    return
  end
  local mainCharacterID = self.ParentSubModule:GetPhotoMainCharacterID()
  local sortInfoList = {}
  for characterID, info in pairs(self.PhotoCharacterInfoList) do
    local bOwned = self.PlayerDetailDataModule:IsCharacterCanUseByCharacterID(characterID)
    local level = 0
    if bOwned then
      local characterData = self.PlayerDetailDataModule:GetCharacterDataByTID(characterID, nil, true)
      level = characterData and characterData.level or 0
    end
    sortInfoList[#sortInfoList + 1] = {
      CharacterID = characterID,
      bIsMain = characterID == mainCharacterID,
      bOwned = true == bOwned,
      Rarity = self.PlayerDetailDataModule:GetCharacterRareFromTable(characterID) or 0,
      Level = level
    }
  end
  table.sort(sortInfoList, function(infoA, infoB)
    if infoA.bIsMain ~= infoB.bIsMain then
      return infoA.bIsMain
    end
    if infoA.bOwned ~= infoB.bOwned then
      return infoA.bOwned
    end
    if infoA.Rarity ~= infoB.Rarity then
      return infoA.Rarity > infoB.Rarity
    end
    if infoA.Level ~= infoB.Level then
      return infoA.Level > infoB.Level
    end
    return infoA.CharacterID < infoB.CharacterID
  end)
  local characterList = {}
  for i = 1, #sortInfoList do
    characterList[#characterList + 1] = sortInfoList[i].CharacterID
  end
  return characterList
end

function s_CSM_P_PhotoSettingSystem:GetCharacterAnimationList(characterID)
  if not self.PhotoCharacterInfoList then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterAnimationList PhotoCharacterInfoList is nil")
    return
  end
  local curPhotoCharacterInfo = self.PhotoCharacterInfoList[characterID]
  if not curPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterAnimationList curPhotoCharacterInfo is nil")
    return
  end
  return curPhotoCharacterInfo[_SP.DataManager.DataEnumTypeConfig.EPhotoCharacterShowType.Action]
end

function s_CSM_P_PhotoSettingSystem:GetCharacterEmojiList(characterID)
  if not self.PhotoCharacterInfoList then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterAnimationList PhotoCharacterInfoList is nil")
    return
  end
  local curPhotoCharacterInfo = self.PhotoCharacterInfoList[characterID]
  if not curPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterAnimationList curPhotoCharacterInfo is nil")
    return
  end
  return curPhotoCharacterInfo[_SP.DataManager.DataEnumTypeConfig.EPhotoCharacterShowType.Emoji]
end

function s_CSM_P_PhotoSettingSystem:GetCharacterControlConfig(ID)
  if not self.C_PhotoCharacterControl then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetCharacterControlConfig C_PhotoCharacterControl is nil")
    return
  end
  local CharacterControlConfig = self.C_PhotoCharacterControl[ID]
  if not CharacterControlConfig then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:CharacterControlConfig CharacterControlConfig is nil ID=%s", tostring(ID))
    return
  end
  return CharacterControlConfig
end

function s_CSM_P_PhotoSettingSystem:GetGroupPhotoCharacterInfo(characterID)
  return self.GroupPhotoCharacterList[characterID]
end

function s_CSM_P_PhotoSettingSystem:OnRequestCharacterFinishedCallback(characterKey)
  local characterID = characterKey >> 32
  if self.PendingCharacterID ~= characterID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:OnRequestCharacterFinishedCallback PendingCharacterID is not match, characterID : %d", characterID)
  else
    self.PendingCharacterID = nil
  end
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo or tempGroupPhotoCharacterInfo.CharacterKey ~= characterKey then
    return
  end
  local bFound, data = self.CPPPhotoSystem:GetPhotoCharacterByKey(characterKey)
  if not bFound or data.State == UE.EPhotoCharacterState.Pending then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:OnRequestCharacterFinishedCallback CharacterData State is not valid, characterID : %d", characterID)
    return
  end
  if data.State == UE.EPhotoCharacterState.Failed then
    self.GroupPhotoCharacterList[characterID] = nil
    if self.CurSelectPhotoCharacterID == characterID then
      self:SetSelectPhotoCharacter(nil)
    end
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:OnRequestCharacterFinishedCallback Character loaded failed, characterID : %d", characterID)
    return
  end
  tempGroupPhotoCharacterInfo.PhotoHandleID = data.HandleID
  tempGroupPhotoCharacterInfo.Transform = data.WorldTransform
  if characterID == self.ParentSubModule:GetPhotoMainCharacterID() then
    self.CPPPhotoSystem:SetCurrentPhotoCharacter(data.HandleID)
    local hideSelf = self.PhotoSettingStateTable[self.PhotoSettingEnum.HideSelf]
    self.CPPPhotoSystem:SetCharacterHidden(hideSelf and 1 == hideSelf.CurValue or false)
  end
  if tempGroupPhotoCharacterInfo.PhotoHandleID and tempGroupPhotoCharacterInfo.PhotoHandleID > 0 then
    local config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable, characterID)
    if config and config.PhotoGroupName and config.PhotoGroupName ~= "" then
      self.CPPPhotoSystem:SetCharacterGroupName(tempGroupPhotoCharacterInfo.PhotoHandleID, config.PhotoGroupName)
    end
    local bPrepared = self.CPPPhotoSystem:PreparePhotoCharacterForPhoto(tempGroupPhotoCharacterInfo.PhotoHandleID)
    if bPrepared then
      local bFound, poseList = self.CPPPhotoSystem:GetAvailablePhotoCharacterPoseIndices(tempGroupPhotoCharacterInfo.PhotoHandleID)
      if bFound then
        tempGroupPhotoCharacterInfo.PoseList = poseList:ToTable()
        _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter PoseList : %s", table.concat(tempGroupPhotoCharacterInfo.PoseList, ", "))
      else
        _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Found Pose Failed, characterID : %d", characterID)
      end
      local bEmotionFound, emotionPoseList = self.CPPPhotoSystem:GetAvailablePhotoCharacterEmotionPoseIndices(tempGroupPhotoCharacterInfo.PhotoHandleID)
      if bEmotionFound then
        tempGroupPhotoCharacterInfo.EmotionPoseList = emotionPoseList:ToTable()
        _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter EmotionPoseList : %s", table.concat(tempGroupPhotoCharacterInfo.EmotionPoseList, ", "))
      else
        _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Found Emotion Pose Failed, characterID : %d", characterID)
      end
    else
      _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Prepared Failed, characterID : %d", characterID)
    end
  end
  self.OnRequestCharacterFinished:Broadcast(characterID)
  if characterID ~= self.ParentSubModule:GetPhotoMainCharacterID() then
    self:SetSelectPhotoCharacter(characterID)
  end
  if 0 ~= tempGroupPhotoCharacterInfo.Rotation then
    self:RotateCharacter(characterID, tempGroupPhotoCharacterInfo.Rotation)
  end
  if 0 ~= tempGroupPhotoCharacterInfo.AnimationID then
    self:PlayCharacterAnimation(characterID, tempGroupPhotoCharacterInfo.AnimationID)
  end
  if 0 ~= tempGroupPhotoCharacterInfo.EmojiID then
    self:PlayCharacterEmoji(characterID, tempGroupPhotoCharacterInfo.EmojiID)
  end
end

function s_CSM_P_PhotoSettingSystem:IsAddGroupPhotoCharacter(characterID)
  local info = self.GroupPhotoCharacterList[characterID]
  return nil ~= info
end

function s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter(characterID)
  if self.PendingCharacterID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter PendingCharacterID : %d.", self.PendingCharacterID)
    return false, UE.EPhotoCharacterResult.Pending
  end
  if not characterID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter characterID is nil.")
    return false, UE.EPhotoCharacterResult.InvalidPawnID
  end
  if _SP.SPUtil.CountTableNum(self.GroupPhotoCharacterList) == self.SubModuleConfig.MaxGroupPhotoCharacterNum then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter GroupPhotoCharacter Num has reached the limit, limit : %d", self.SubModuleConfig.MaxGroupPhotoCharacterNum)
    return false, UE.EPhotoCharacterResult.CapacityExceeded
  end
  if self.GroupPhotoCharacterList[characterID] then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter GroupPhotoCharacter is already exist, characterID : %d", characterID)
    return false, UE.EPhotoCharacterResult.DuplicateCharacter
  end
  if not self.CharacterInfoFacade then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter CharacterInfoFacade is nil.")
    return false, UE.EPhotoCharacterResult.SystemUnavailable
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter CPPPhotoSystem is nil.")
    return false, UE.EPhotoCharacterResult.SystemUnavailable
  end
  local bHasTransform, roleTransform = self.CharacterInfoFacade:GetCurrentCharacterTransform()
  if not bHasTransform then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Current Character Transform is not valid.")
    return false, UE.EPhotoCharacterResult.InvalidTransform
  end
  local curSkinID = 0
  if self.PlayerDetailDataModule then
    local characterInstID = self.PlayerDetailDataModule:GetInstIDByCharacterID(characterID)
    curSkinID = self.PlayerDetailDataModule:GetCharacterCurrentPawnSkinID(characterInstID)
  end
  local bMainCharacter = characterID == self.ParentSubModule:GetPhotoMainCharacterID()
  if bMainCharacter then
    self:CheckCanPlayAnimation(roleTransform.Translation)
  end
  local result = self.CPPPhotoSystem:RequestCharacter(characterID, curSkinID, roleTransform, not bMainCharacter, self.RoleSpawnResearchRadius, self.RoleRingStep, not bMainCharacter)
  if result ~= UE.EPhotoCharacterResult.Success and result ~= UE.EPhotoCharacterResult.Pending then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Failed, characterID : %d, reason : %s", characterID, result)
    return false, result
  end
  self.PendingCharacterID = characterID
  local aniamationList = self:GetCharacterAnimationList(characterID)
  local emojiList = self:GetCharacterEmojiList(characterID)
  self.GroupPhotoCharacterList[characterID] = {
    AnimationID = nil ~= aniamationList and aniamationList[1] or 0,
    EmojiID = nil ~= emojiList and emojiList[1] or 0,
    CharacterKey = characterID << 32 | curSkinID
  }
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter Succeeded characterID : %d", characterID)
  return true, UE.EPhotoCharacterResult.Success
end

function s_CSM_P_PhotoSettingSystem:RemoveGroupPhotoCharacter(characterID)
  if not characterID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RemoveGroupPhotoCharacter characterID is nil.")
    return false, UE.EPhotoCharacterResult.InvalidPawnID
  end
  if characterID == self.ParentSubModule:GetPhotoMainCharacterID() then
    return false, UE.EPhotoCharacterResult.InvalidPawnID
  end
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RemoveGroupPhotoCharacter GroupPhotoCharacter is not valid, characterID : %d", characterID)
    return false, UE.EPhotoCharacterResult.InvalidPawnID
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:AddGroupPhotoCharacter CPPPhotoSystem is nil.")
    return false, UE.EPhotoCharacterResult.SystemUnavailable
  end
  if self.PendingCharacterID == characterID then
    return false, UE.EPhotoCharacterResult.Pending
  end
  if self.DraggingCharacterID == characterID then
    self:CancelDragCharacter()
  end
  if self.CurSelectPhotoCharacterID == characterID then
    self:SetSelectPhotoCharacter(nil)
  end
  if tempGroupPhotoCharacterInfo.PhotoHandleID and tempGroupPhotoCharacterInfo.PhotoHandleID > 0 then
    self.CPPPhotoSystem:SetPhotoCharacterPhotoMode(tempGroupPhotoCharacterInfo.PhotoHandleID, false)
    local result = self.CPPPhotoSystem:RemovePhotoCharacter(tempGroupPhotoCharacterInfo.PhotoHandleID)
  end
  self.GroupPhotoCharacterList[characterID] = nil
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:RemoveGroupPhotoCharacter characterID : %d", characterID)
  return true, UE.EPhotoCharacterResult.Success
end

function s_CSM_P_PhotoSettingSystem:ClearGroupPhotoCharacter()
  self.PendingCharacterID = nil
  for characterID, Info in pairs(self.GroupPhotoCharacterList) do
    self:RemoveGroupPhotoCharacter(characterID)
  end
end

function s_CSM_P_PhotoSettingSystem:ClearPhotoCharacters()
  self.GroupPhotoCharacterList = {}
  self.PendingCharacterID = nil
  self.DraggingCharacterID = nil
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.None
  self.bControllerMoveArmed = false
  self.CurSelectPhotoCharacterID = nil
  if UE.UKismetSystemLibrary.IsValid(self.CPPPhotoSystem) then
    self.CPPPhotoSystem:ClearPhotoCharacters()
  end
end

function s_CSM_P_PhotoSettingSystem:SetSelectPhotoCharacter(characterID, bFromController)
  self:SetControllerMoveArmed(true == bFromController and nil ~= characterID)
  if self.CurSelectPhotoCharacterID == characterID then
    return false
  end
  if self.DragSource == self.SubModuleConfig.EPhotoDragSource.Controller then
    self:EndDragCharacter()
  end
  local preSelectCharacterID = self.CurSelectPhotoCharacterID
  self.CurSelectPhotoCharacterID = characterID
  self.OnSelectPhotoCharacterChanged:Broadcast(preSelectCharacterID, characterID)
  return true
end

function s_CSM_P_PhotoSettingSystem:GetSelectPhotoCharacter()
  return self.CurSelectPhotoCharacterID
end

function s_CSM_P_PhotoSettingSystem:GetSelectPhotoCharacterHandleID()
  if not self.CurSelectPhotoCharacterID then
    return nil
  end
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[self.CurSelectPhotoCharacterID]
  if not (tempGroupPhotoCharacterInfo and tempGroupPhotoCharacterInfo.PhotoHandleID) or tempGroupPhotoCharacterInfo.PhotoHandleID <= 0 then
    return nil
  end
  return tempGroupPhotoCharacterInfo.PhotoHandleID
end

function s_CSM_P_PhotoSettingSystem:GetSelectPhotoCharacterScreenRect()
  local handleID = self:GetSelectPhotoCharacterHandleID()
  if not handleID then
    return false, 0, 0, 0, 0
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:GetSelectPhotoCharacterScreenRect CPPPhotoSystem is nil.")
    return false, 0, 0, 0, 0
  end
  local bValid, width, height, pivotX, pivotY = self.CPPPhotoSystem:GetPhotoCharacterScreenRect(handleID, 0, 0, 0, 0)
  return true == bValid, width or 0, height or 0, pivotX or 0, pivotY or 0
end

function s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter(absPos)
  if self.ParentSubModule:GetPhotoMode() ~= _SP.DataManager.DataEnumTypeConfig.EPhotoMode.Normal then
    return false
  end
  if not absPos then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter absPos is nil.")
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter CPPPhotoSystem is nil.")
    return false
  end
  if not self.CharacterInfoFacade then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter CharacterInfoFacade is nil.")
    return false
  end
  if self.DragSource == self.SubModuleConfig.EPhotoDragSource.Controller then
    self:EndDragCharacter()
  end
  local bHasTransform, roleTransform = self.CharacterInfoFacade:GetCurrentCharacterTransform()
  if not bHasTransform or not roleTransform then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter Current Character Transform is not valid.")
    return false
  end
  local bPicked, handleID = self.CPPPhotoSystem:BeginDragPhotoCharacter(absPos, roleTransform.Translation, self.RoleMoveRadius)
  if not (bPicked and handleID) or handleID <= 0 then
    self:SetSelectPhotoCharacter(nil)
    return false
  end
  local characterID = self.CPPPhotoSystem:GetPawnIDByPhotoHandleID(handleID)
  if not self.GroupPhotoCharacterList[characterID] then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter picked character not in group list, characterID : %s", tostring(characterID))
    self.CPPPhotoSystem:CancelDragPhotoCharacter()
    self:SetSelectPhotoCharacter(nil)
    return false
  end
  self.DraggingCharacterID = characterID
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.Touch
  self:SetSelectPhotoCharacter(characterID)
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:TryBeginDragCharacter characterID : %d", characterID)
  if not self:IsGroupPhotoOperationValid() then
    self.ParentSubModule:ShowToastByID(1000012211)
    self:EndDragCharacter()
    return false
  end
  return true
end

function s_CSM_P_PhotoSettingSystem:UpdateDragCharacter(absPos)
  if not self.DraggingCharacterID or not absPos then
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:UpdateDragCharacter CPPPhotoSystem is nil.")
    return false
  end
  local bApplied = self.CPPPhotoSystem:UpdateDragPhotoCharacter(absPos)
  return true == bApplied
end

function s_CSM_P_PhotoSettingSystem:EndDragCharacter()
  local characterID = self.DraggingCharacterID
  if not characterID then
    return false
  end
  self.DraggingCharacterID = nil
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.None
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:EndDragCharacter CPPPhotoSystem is nil.")
    return false
  end
  local bCommitted, _, moveResult = self.CPPPhotoSystem:EndDragPhotoCharacter()
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if bCommitted and tempGroupPhotoCharacterInfo and moveResult then
    tempGroupPhotoCharacterInfo.Transform = UE.FTransform(moveResult.AppliedTransform.Rotation, moveResult.AppliedTransform.Translation, moveResult.AppliedTransform.Scale3D)
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:EndDragCharacter characterID : %d, bCommitted : %s", characterID, tostring(bCommitted))
  return true == bCommitted
end

function s_CSM_P_PhotoSettingSystem:CancelDragCharacter()
  if not self.DraggingCharacterID then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:CancelDragCharacter characterID : %d", self.DraggingCharacterID)
  self.DraggingCharacterID = nil
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.None
  if self.CPPPhotoSystem then
    self.CPPPhotoSystem:CancelDragPhotoCharacter()
  end
end

function s_CSM_P_PhotoSettingSystem:SetControllerMoveArmed(bArmed)
  if not bArmed and self.DragSource == self.SubModuleConfig.EPhotoDragSource.Controller then
    self:EndDragCharacter()
  end
  if self.bControllerMoveArmed == bArmed then
    return
  end
  self.bControllerMoveArmed = bArmed
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:SetControllerMoveArmed bArmed : %s", tostring(bArmed))
end

function s_CSM_P_PhotoSettingSystem:IsControllerMoveArmed()
  return self.bControllerMoveArmed == true
end

function s_CSM_P_PhotoSettingSystem:UpdateControllerMoveCharacter(axis, bStartMove)
  if not self.bControllerMoveArmed or not axis then
    return false
  end
  if self.ParentSubModule:GetPhotoMode() ~= _SP.DataManager.DataEnumTypeConfig.EPhotoMode.Normal then
    return false
  end
  if self.DragSource == self.SubModuleConfig.EPhotoDragSource.Touch then
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:UpdateControllerMoveCharacter CPPPhotoSystem is nil.")
    return false
  end
  if not self:IsGroupPhotoOperationValid() then
    if bStartMove then
      self.ParentSubModule:ShowToastByID(1000012211)
    end
    return false
  end
  if not self.DraggingCharacterID and not self:BeginControllerMoveCharacter() then
    return false
  end
  local bApplied = self.CPPPhotoSystem:UpdateMovePhotoCharacterByAxis(axis)
  return true == bApplied
end

function s_CSM_P_PhotoSettingSystem:BeginControllerMoveCharacter()
  local characterID = self.CurSelectPhotoCharacterID
  local handleID = self:GetSelectPhotoCharacterHandleID()
  if not characterID or not handleID then
    return false
  end
  if not self.CharacterInfoFacade then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:BeginControllerMoveCharacter CharacterInfoFacade is nil.")
    return false
  end
  local bHasTransform, roleTransform = self.CharacterInfoFacade:GetCurrentCharacterTransform()
  if not bHasTransform or not roleTransform then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:BeginControllerMoveCharacter Current Character Transform is not valid.")
    return false
  end
  if not self.CPPPhotoSystem:BeginMovePhotoCharacterByHandle(handleID, roleTransform.Translation, self.RoleMoveRadius) then
    return false
  end
  self.DraggingCharacterID = characterID
  self.DragSource = self.SubModuleConfig.EPhotoDragSource.Controller
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:BeginControllerMoveCharacter characterID : %d", characterID)
  return true
end

function s_CSM_P_PhotoSettingSystem:EndControllerMoveCharacter()
  if self.DragSource ~= self.SubModuleConfig.EPhotoDragSource.Controller then
    return false
  end
  return self:EndDragCharacter()
end

function s_CSM_P_PhotoSettingSystem:ExitControllerMoveMode()
  self:SetControllerMoveArmed(false)
end

function s_CSM_P_PhotoSettingSystem:RotateCharacter(characterID, newRotation)
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RotateCharacter Character is nil, characterID : %d", characterID)
    return false
  end
  tempGroupPhotoCharacterInfo.Rotation = newRotation
  if self.PendingCharacterID == characterID then
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RotateCharacter CPPPhotoSystem is nil.")
    return false
  end
  if not tempGroupPhotoCharacterInfo.PhotoHandleID or tempGroupPhotoCharacterInfo.PhotoHandleID <= 0 then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:RotateCharacter PhotoHandleID is invalid. characterID : %d", characterID)
    return false
  end
  return self.CPPPhotoSystem:SetRotationOffset(tempGroupPhotoCharacterInfo.PhotoHandleID, newRotation)
end

function s_CSM_P_PhotoSettingSystem:PlayCharacterAnimation(characterID, animationID)
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterAnimation character is nil, characterID : %d", characterID)
    return false
  end
  if self.PendingCharacterID == characterID then
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterAnimation CPPPhotoSystem is nil.")
    return false
  end
  local config = self:GetCharacterControlConfig(animationID)
  if not config then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterAnimation config is nil. animationID : %d", animationID)
    return false
  end
  local animationIndex = config.Index or 1
  if animationIndex ~= self.SubModuleConfig.DefaultPoseIndex and not self:IsGroupPhotoOperationValid() then
    self.ParentSubModule:ShowToastByID(1000012211)
    return false
  end
  if tempGroupPhotoCharacterInfo.PhotoHandleID and tempGroupPhotoCharacterInfo.PhotoHandleID > 0 then
    local loolAtWeight = config.LookAtWeight or {}
    local bodyLookAtWeight = tonumber(loolAtWeight[1]) or 0
    local headLookAtWeight = tonumber(loolAtWeight[2]) or 1
    local eyeLookAtWeight = tonumber(loolAtWeight[3]) or 1
    local bPlay = self.CPPPhotoSystem:SetPhotoCharacterPose(tempGroupPhotoCharacterInfo.PhotoHandleID, animationIndex, bodyLookAtWeight, headLookAtWeight, eyeLookAtWeight)
    if bPlay then
      tempGroupPhotoCharacterInfo.AnimationID = animationID
    end
    return bPlay
  end
  return false
end

function s_CSM_P_PhotoSettingSystem:IsGroupPhotoOperationValid()
  return self.bGroupPhotoOperationValid
end

function s_CSM_P_PhotoSettingSystem:CheckCanPlayAnimation(ActorLoc)
  if not self.CheckParams then
    return true
  end
  local Radius = tonumber(self.CheckParams.Radius)
  local Height = tonumber(self.CheckParams.Height)
  local Tolerance = tonumber(self.CheckParams.Tolerance) or 10
  local HorizontalPlaneOffset = self.SubModuleConfig.HorizontalPlaneOffset or 5
  local CharacterHalfHeight = self.SubModuleConfig.PhotoCharacterInitParams.CollisionCapsuleHalfHeight
  if not (Radius and not (Radius <= 0) and Height) or Height <= 0 then
    return true
  end
  local ActorsToIgnore = UE.TArray(UE.AActor)
  local CenterX = ActorLoc.X
  local CenterY = ActorLoc.Y
  local HalfHeight = Height * 0.5
  local TraceCenter = UE.FVector(CenterX, CenterY, ActorLoc.Z - CharacterHalfHeight + Tolerance + HalfHeight)
  local bHit = UE.USPGameTraceSystem.LuaCylinderTraceSingleTraversabilityTraceWithIgnore(_SP.GetWorld(), TraceCenter, UE.FRotator(0, 0, 0), Radius, HalfHeight, ActorsToIgnore, self.ParentSubModule.bEnableDebug)
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:CheckCanPlayAnimation Check Range bHit : %s", tostring(bHit))
  local bHasGround = true
  if not bHit then
    local YawOffsets = {
      0,
      45,
      90,
      -45,
      -90,
      135,
      -135,
      180
    }
    local CheckRadiusList = {
      Radius,
      Radius * 0.5
    }
    local CheckDownDistance = 10
    local TraceGroundDistance = Tolerance + CheckDownDistance
    local GroundCenter = UE.FVector(CenterX, CenterY, ActorLoc.Z + Tolerance - CharacterHalfHeight)
    for _, YawOffset in ipairs(YawOffsets) do
      for _, CheckRadius in ipairs(CheckRadiusList) do
        local TestRot = UE.FRotator(0, YawOffset, 0)
        local Dir = TestRot:GetForwardVector()
        local GroundStart = GroundCenter + Dir * CheckRadius
        local bGroundHit, FloorZ = UE.USPGameTraceSystem.LuaFindFloorZ(_SP.GetWorld(), GroundStart, TraceGroundDistance, nil, nil, self.ParentSubModule.bEnableDebug)
        if not bGroundHit then
          bHasGround = false
          break
        end
      end
      if not bHasGround then
        break
      end
    end
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:CheckCanPlayAnimation Find Floor Result : %s", tostring(bHasGround))
  self.bGroupPhotoOperationValid = not bHit and bHasGround
  _SP.Logger.LogWithGFrameNumber("s_CSM_P_PhotoSettingSystem:CheckCanPlayAnimation bGroupPhotoOperationValid : %s", tostring(self.bGroupPhotoOperationValid))
end

function s_CSM_P_PhotoSettingSystem:PauseCharacterAnimation(characterID)
end

function s_CSM_P_PhotoSettingSystem:StopCharacterAnimation(characterID)
end

function s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji(characterID, emojiID)
  if not characterID or not emojiID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji characterID or emojiID is nil")
    return false
  end
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji Character is nil, characterID : %d", characterID)
    return false
  end
  tempGroupPhotoCharacterInfo.EmojiID = emojiID
  if self.PendingCharacterID == characterID then
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji CPPPhotoSystem is nil")
    return false
  end
  local config = self:GetCharacterControlConfig(emojiID)
  if not config then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji config is nil, emojiID : %d", emojiID)
    return false
  end
  local emotionIndex = tonumber(config.Index)
  if not emotionIndex or emotionIndex < 0 or emotionIndex ~= math.floor(emotionIndex) then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji config index is invalid, emojiID : %d", emojiID)
    return false
  end
  if not tempGroupPhotoCharacterInfo.PhotoHandleID or tempGroupPhotoCharacterInfo.PhotoHandleID <= 0 then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:PlayCharacterEmoji PhotoHandleID is invalid, characterID : %d", characterID)
    return false
  end
  local loolAtWeight = config.LookAtWeight or {}
  local bodyLookAtWeight = tonumber(loolAtWeight[1]) or -1
  local headLookAtWeight = tonumber(loolAtWeight[2]) or -1
  local eyeLookAtWeight = tonumber(loolAtWeight[3]) or -1
  return self.CPPPhotoSystem:SetPhotoCharacterEmotionPose(tempGroupPhotoCharacterInfo.PhotoHandleID, emotionIndex, bodyLookAtWeight, headLookAtWeight, eyeLookAtWeight)
end

function s_CSM_P_PhotoSettingSystem:StopCharacterEmoji(characterID)
  if not characterID then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:StopCharacterEmoji characterID is nil")
    return false
  end
  local tempGroupPhotoCharacterInfo = self.GroupPhotoCharacterList[characterID]
  if not tempGroupPhotoCharacterInfo then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:StopCharacterEmoji Character is nil, characterID : %d", characterID)
    return false
  end
  if not self.CPPPhotoSystem then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:StopCharacterEmoji CPPPhotoSystem is nil")
    return false
  end
  if not tempGroupPhotoCharacterInfo.PhotoHandleID or tempGroupPhotoCharacterInfo.PhotoHandleID <= 0 then
    _SP.Logger.LogError("s_CSM_P_PhotoSettingSystem:StopCharacterEmoji PhotoHandleID is invalid, characterID : %d", characterID)
    return false
  end
  local bSuccess = self.CPPPhotoSystem:SetPhotoCharacterEmotionPose(tempGroupPhotoCharacterInfo.PhotoHandleID, 0)
  if bSuccess then
    tempGroupPhotoCharacterInfo.EmojiID = 0
  end
  return true == bSuccess
end

function s_CSM_P_PhotoSettingSystem:RegisterOnPhotoSettingChanged(luaObject, callback, ...)
  return self.OnPhotoSettingChanged:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSettingSystem:UnRegisterOnPhotoSettingChanged(bindID)
  self.OnPhotoSettingChanged:UnRegister(bindID)
end

function s_CSM_P_PhotoSettingSystem:RegisterOnSelectPhotoCharacterChanged(luaObject, callback, ...)
  return self.OnSelectPhotoCharacterChanged:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSettingSystem:UnRegisterOnSelectPhotoCharacterChanged(bindID)
  self.OnSelectPhotoCharacterChanged:UnRegister(bindID)
end

function s_CSM_P_PhotoSettingSystem:RegisterOnRequestCharacterFinished(luaObject, callback, ...)
  return self.OnRequestCharacterFinished:Register(luaObject, callback, ...)
end

function s_CSM_P_PhotoSettingSystem:UnRegisterOnRequestCharacterFinished(bindID)
  self.OnRequestCharacterFinished:UnRegister(bindID)
end

local function CompareTrackCharacterID(InfoA, InfoB)
  return InfoA.CharacterID < InfoB.CharacterID
end

function s_CSM_P_PhotoSettingSystem:GetGroupPhotoCharacterTrackInfo()
  local InfoList = {}
  if not self.GroupPhotoCharacterList then
    return InfoList
  end
  for CharacterID, Info in pairs(self.GroupPhotoCharacterList) do
    InfoList[#InfoList + 1] = {
      CharacterID = CharacterID,
      Rotation = Info.Rotation or 0,
      AnimationID = Info.AnimationID or 0,
      EmojiID = Info.EmojiID or 0
    }
  end
  table.sort(InfoList, CompareTrackCharacterID)
  return InfoList
end

function s_CSM_P_PhotoSettingSystem:GetWorldTimeWeatherTrackInfo()
  if not self.RecordWorldTimeAndWeatherInfo or self.RecordWorldTimeAndWeatherInfo.Time == nil then
    return nil
  end
  if not self.GameBigWorldTime then
    _SP.Logger.LogWarn("s_CSM_P_PhotoSettingSystem:GetWorldTimeWeatherTrackInfo GameBigWorldTime is nil")
    return nil
  end
  return {
    WeatherID = self.GameBigWorldTime:GetCurrentGameWeather(),
    TimePeriodID = self.GameBigWorldTime:GetCurrentGameTimePeriod()
  }
end

return s_CSM_P_PhotoSettingSystem
