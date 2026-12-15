local s_CSM_CC_Data = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingSystemBase")

function s_CSM_CC_Data:OnConstruct(waitingList)
end

function s_CSM_CC_Data:OnInitialize(waitingList)
  self.SelectConstellationLevel = 0
  self.bConstellationPosInit = false
  self.CPPConstellationSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UConstellationManagerSystem.StaticClass())
  if self.CPPConstellationSystem then
    self.ConstellationConfigLoadFinishedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnConstellationConfigLoadFinished, self, self.OnConstellationConfigLoadFinished)
    self.ConstellationConfigLoadWaitingListHandle = waitingList:RegisterWaitingList("ConstellationConfigLoaded")
    self.CPPConstellationSystem:InitConfigPath(self.SubModuleConfig.DataAssetConfigPath)
  end
  self.ActivatePerformDuration = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_ConstellationConstConfig, "ActivatePerformTime")) or 1
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.TrainingModule = self:GetTrainingModule()
  self.CharacterData = self:GetCurrentCharacterData()
end

function s_CSM_CC_Data:OnInitializeNetworkData(waitingList)
end

function s_CSM_CC_Data:OnActive()
end

function s_CSM_CC_Data:OnClear(waitingList)
end

function s_CSM_CC_Data:OnUnInitialize()
  if self.ConstellationConfigLoadFinishedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ConstellationConfigLoadFinishedHandle)
    self.ConstellationConfigLoadFinishedHandle = nil
  end
  if self.CPPConstellationSystem then
    self.CPPConstellationSystem:ReleaseAllConstellationData()
  end
end

function s_CSM_CC_Data:OnConstellationConfigLoadFinished(loadResult)
  if self.ConstellationConfigLoadWaitingListHandle ~= nil then
    self.ConstellationConfigLoadWaitingListHandle:OnWaitingOver()
    self.ConstellationConfigLoadWaitingListHandle = nil
  end
  if 0 ~= loadResult then
    _SP.Logger.LogWarn("s_CSM_CC_Data:OnConstellationConfigLoadFinished config load failed")
    return
  end
  self:SetConstellationDataToCPP()
end

function s_CSM_CC_Data:OnCurrentCharacterChanged(character_data_current, character_data_before, params)
  if self.ConstellationConfigLoadWaitingListHandle then
    return
  end
  self.CharacterData = character_data_current
  self:SetConstellationDataToCPP()
  self:StopActiveConstellationAudio()
end

function s_CSM_CC_Data:OnTrainingTabOpen(character_data, training_func_current, training_func_before, params)
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.Cognito then
    self:SetConstellationDataToCPP()
    _SP.AudioUtil.PlayAudioAt2DSync(14684)
  end
end

function s_CSM_CC_Data:OnTrainingTabClose(character_data, training_func_current, training_func_before, params)
  if training_func_current == _SP.DataManager.DataEnumTypeConfig.CharacterTrainingTab.Cognito then
    _SP.AudioUtil.PlayAudioAt2DSync(14685)
  end
end

function s_CSM_CC_Data:ShowCharacterConstellationDetails(ConstellationLevel)
  if not ConstellationLevel and self.PlayerDetailDataModule and self.CharacterData then
    local curConstellationLevel = self.PlayerDetailDataModule:GetCharacterConstellationLevel(self.CharacterData.inst_id)
    local maxConstellationLevel = self.PlayerDetailDataModule:GetMaxConstellationLevel()
    ConstellationLevel = curConstellationLevel == maxConstellationLevel and maxConstellationLevel or curConstellationLevel + 1
  end
  self:SetSelectConstellationLevel(ConstellationLevel, false)
  self:SwitchConstellationDetailPanelState(true)
end

function s_CSM_CC_Data:ChangeConstellationPointState(point)
  if not self.CPPConstellationSystem then
    _SP.Logger.LogWarn("s_CSM_CC_Data:ChangeConstellationPointState CPPConstellationSystem is nil")
    return
  end
  self.CPPConstellationSystem:SetConstellationChange(point)
end

function s_CSM_CC_Data:OnMouseEnterOrLeaveConstellationPoint(point, bMouseEnter)
  if not self.CPPConstellationSystem then
    _SP.Logger.LogWarn("s_CSM_CC_Data:OnMouseEnterOrLeaveConstellationPoint CPPConstellationSystem is nil")
    return
  end
  self.CPPConstellationSystem:SetConstellationMouseEnterOrLeave(point, bMouseEnter)
end

function s_CSM_CC_Data:PlayActiveConstellationAudio(point)
  local maxConstellationLevel = self.PlayerDetailDataModule:GetMaxConstellationLevel() or 6
  if point < maxConstellationLevel then
    _SP.AudioUtil.PlayAudioAt2DSync(251036)
  else
    _SP.AudioUtil.PlayAudioAt2DSync(251037)
  end
  self:StopActiveConstellationAudio()
  local audioID, audioWeight = self.PlayerDetailDataModule:GetActiveConstellationAudioInfo(self:GetCurCharacterID(), point)
  if not (audioID and -1 ~= audioID and audioWeight) or -1 == audioWeight then
    _SP.Logger.LogWarn("s_CSM_CC_Data:PlayActiveConstellationAudio Audio Info is not valid. characterID : %d, pointIndex : %d", self:GetCurCharacterID(), point)
    return
  end
  local randomValue = math.random(0, 1)
  if randomValue <= audioWeight / 10000 then
    self.CurPlayAudioID = audioID
    _SP.AudioUtil.PlayAudioAt2DSync(audioID)
  end
end

function s_CSM_CC_Data:StopActiveConstellationAudio()
  if self.CurPlayAudioID then
    _SP.AudioUtil.StopPlayAudio(self.CurPlayAudioID)
    self.CurPlayAudioID = nil
  end
end

function s_CSM_CC_Data:SetSelectConstellationLevel(ConstellationLevel, bJump)
  if not ConstellationLevel or self.SelectConstellationLevel == ConstellationLevel then
    return
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14715)
  if self.TrainingModule and bJump then
    self.TrainingModule:JumpToConstellationPoint(self.SelectConstellationLevel, ConstellationLevel)
    self:NotifyJumpToConstellation(ConstellationLevel)
  end
  self.SelectConstellationLevel = ConstellationLevel
end

function s_CSM_CC_Data:NotifyJumpToConstellation(ConstellationLevel)
  if not self.CPPConstellationSystem then
    _SP.Logger.LogWarn("s_CSM_CC_Data:SetConstellationDataToCPP CPPConstellationSystem is nil")
    return
  end
  self.CPPConstellationSystem:SetJumpToConstellation(ConstellationLevel)
end

function s_CSM_CC_Data:GetSelectConstellationLevel()
  return self.SelectConstellationLevel
end

function s_CSM_CC_Data:GetCurCharacterInstID()
  if self.CharacterData then
    return self.CharacterData.inst_id
  end
  return 0
end

function s_CSM_CC_Data:GetCurCharacterID()
  if self.CharacterData then
    return self.CharacterData.character_id
  end
  return 0
end

function s_CSM_CC_Data:GetCurCharacterData()
  return self.CharacterData
end

function s_CSM_CC_Data:GetActivatePerformDuration()
  return self.ActivatePerformDuration or 0
end

function s_CSM_CC_Data:SetConstellationPosInit(bInit)
  self.bConstellationPosInit = bInit
end

function s_CSM_CC_Data:IsConstellationPosInit()
  return self.bConstellationPosInit
end

function s_CSM_CC_Data:SwitchConstellationDetailPanelState(bEnter)
  local switchFunction = bEnter and _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.CognitoActive or _SP.DataManager.DataEnumTypeConfig.CharacterTrainingFunction.Cognito
  local bSwitchSuccess = self:SwitchFunction(switchFunction)
  if not bSwitchSuccess then
    _SP.Logger.LogWarn("s_CSM_CC_Data:SwitchConstellationDetailPanelState Can't SwitchFunction")
    return
  end
  if not bEnter then
    self:SetSelectConstellationLevel(0, true)
  end
end

function s_CSM_CC_Data:SetConstellationDataToCPP()
  if not self.CPPConstellationSystem then
    _SP.Logger.LogWarn("s_CSM_CC_Data:SetConstellationDataToCPP CPPConstellationSystem is nil")
    return
  end
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_CC_Data:SetConstellationDataToCPP PlayerDetailDataModule is nil")
    return
  end
  if not self.CharacterData then
    _SP.Logger.LogWarn("s_CSM_CC_Data:SetConstellationDataToCPP CharacterData is nil")
    return
  end
  local constellationData = UE.TArray(UE.EConstellationState)
  local characterID = self.CharacterData.character_id
  for i = 1, self.PlayerDetailDataModule:GetMaxConstellationLevel() do
    local state = self.PlayerDetailDataModule:GetConstellationState(self:GetCurCharacterInstID(), i)
    constellationData:Add(state)
  end
  self.CPPConstellationSystem:SetConstellationData(characterID, constellationData)
end

return s_CSM_CC_Data
