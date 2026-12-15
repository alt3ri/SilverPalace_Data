local s_CSM_A_AssistantNPC = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_A_AssistantNPC:OnConstruct()
  self.AssistantNPCUIDMap = {}
  self.AssistantNPCDataMap = {}
  self.PlayerDetailDataModule = nil
  self.CharacterSkinChangedBindID = nil
  self.FollowAssistantCharacterIDMap = nil
  self.FollowAssistantCharacterConfigTable = nil
  self.ValidPositionIDs = {}
  self.ValidPositionFloors = {}
  self.TempPositionID = 0
  self.TempNPCData = nil
  self.TempAssistantUID = 0
  self.CurrentSendGiftCharacterUID = 0
  self.InteractScenarioByStage = {}
  self.NormalGiftScenarioID = 0
  self.PreferGiftScenarioID = 0
  self.ReturnGiftScenarioByStage = {}
  self.LoadedScenarioMap = {}
  self.PreparedScenarioMap = {}
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  self.ScenarioAssetsPreparedBindID = nil
  self.CurrentPerformScenarioType = nil
  self.NonFPlayScenarioID = 0
  self.NonFPlayCharacterUID = 0
  self.bNonFPlayNeedNotifyUI = false
  self.StateNameReceiveGift = "Appreciate"
  self.StateNameReturnGift = "ReturnGift"
  self.StateNameLeave = "Leave"
  self.OnCreateAssistantNPC = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnRemoveAssistantNPC = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnChangeAssistantNPCState = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnAssistantNPCStateChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.ChangeAssistantNPCStateTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.ChangeAssistantNPCStateTimer:Bind(self, self.OnAssistantAnimationEnd)
end

function s_CSM_A_AssistantNPC:OnInitialize()
  self.BindIDRecvAllAssistants = self.ParentSubModule:RegisterOnRecvAllAssistants(self, self.OnRecvAllAssistants)
  self.BindIDRecvAssignAssistantResult = self.ParentSubModule:RegisterOnRecvAssignAssistantResult(self, self.OnRecvAssignAssistantResult)
  self.BindIDRecvSendGiftResult = self.ParentSubModule:RegisterOnRecvSendGiftResult(self, self.OnRecvSendGiftResult)
  self.AffinitySystem = self.ParentSubModule:GetAffinitySystem()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.CharacterSkinChangedBindID = self.PlayerDetailDataModule:RegisterCharacterSkinChangedDelegate(self, self.OnCharacterSkinChanged)
  else
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:OnInitialize PlayerDetailDataModule is nil")
  end
  self:InitAssistantNPCConfigs()
  self:OnInitAllAssistants()
  self:InitScenarioSystem()
end

function s_CSM_A_AssistantNPC:OnUnInitialize()
  if self.PlayerDetailDataModule and self.CharacterSkinChangedBindID ~= nil then
    self.PlayerDetailDataModule:UnRegisterCharacterSkinChangedDelegate(self.CharacterSkinChangedBindID)
    self.CharacterSkinChangedBindID = nil
  end
  self.PlayerDetailDataModule = nil
  self:UnloadCharacterScenario()
  if self.ScenarioSystem and self.ScenarioAssetsPreparedBindID then
    self.ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:UnRegister(self.ScenarioAssetsPreparedBindID)
    self.ScenarioAssetsPreparedBindID = nil
  end
  self.ScenarioSystem = nil
  if self.TempAssistantUID > 0 then
    self:ReqRemoveTempAssistantNPC()
  end
  if self.BindIDRecvAllAssistants then
    self.ParentSubModule:UnRegisterOnRecvAllAssistants(self.BindIDRecvAllAssistants)
    self.BindIDRecvAllAssistants = nil
  end
  if self.BindIDRecvAssignAssistantResult then
    self.ParentSubModule:UnRegisterOnRecvAssignAssistantResult(self.BindIDRecvAssignAssistantResult)
    self.BindIDRecvAssignAssistantResult = nil
  end
  if self.BindIDRecvSendGiftResult then
    self.ParentSubModule:UnRegisterOnRecvSendGiftResult(self.BindIDRecvSendGiftResult)
    self.BindIDRecvSendGiftResult = nil
  end
  if self.OnCreateAssistantNPC then
    self.OnCreateAssistantNPC:RemoveAll()
  end
  if self.OnRemoveAssistantNPC then
    self.OnRemoveAssistantNPC:RemoveAll()
  end
  if self.OnChangeAssistantNPCState then
    self.OnChangeAssistantNPCState:RemoveAll()
  end
  if self.OnAssistantNPCStateChanged then
    self.OnAssistantNPCStateChanged:RemoveAll()
  end
  if self.ChangeAssistantNPCStateTimer then
    self.ChangeAssistantNPCStateTimer:Reset()
  end
  self.FollowAssistantCharacterIDMap = nil
  self.FollowAssistantCharacterConfigTable = nil
end

function s_CSM_A_AssistantNPC:OnCoreTick(DeltaTime)
  if self.ChangeAssistantNPCStateTimer and self.ChangeAssistantNPCStateTimer:IsStart() then
    self.ChangeAssistantNPCStateTimer:TickEvent(DeltaTime)
  end
end

function s_CSM_A_AssistantNPC:RegisterOnCreateAssistantNPC(LuaObject, Callback, ...)
  return self.OnCreateAssistantNPC:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AssistantNPC:UnRegisterOnCreateAssistantNPC(BindID)
  self.OnCreateAssistantNPC:UnRegister(BindID)
end

function s_CSM_A_AssistantNPC:RegisterOnRemoveAssistantNPC(LuaObject, Callback, ...)
  return self.OnRemoveAssistantNPC:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AssistantNPC:UnRegisterOnRemoveAssistantNPC(BindID)
  self.OnRemoveAssistantNPC:UnRegister(BindID)
end

function s_CSM_A_AssistantNPC:RegisterOnChangeAssistantNPCState(LuaObject, Callback, ...)
  return self.OnChangeAssistantNPCState:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AssistantNPC:UnRegisterOnChangeAssistantNPCState(BindID)
  self.OnChangeAssistantNPCState:UnRegister(BindID)
end

function s_CSM_A_AssistantNPC:RegisterOnAssistantNPCStateChanged(LuaObject, Callback, ...)
  return self.OnAssistantNPCStateChanged:Register(LuaObject, Callback, ...)
end

function s_CSM_A_AssistantNPC:UnRegisterOnAssistantNPCStateChanged(BindID)
  self.OnAssistantNPCStateChanged:UnRegister(BindID)
end

function s_CSM_A_AssistantNPC:BroadcastAssistantNPCStateChanged(UniqueID, bIsStart, bNeedCameraAnim)
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:BroadcastAssistantNPCStateChanged UniqueID:%d, bIsStart:%s", UniqueID, tostring(bIsStart))
  if self.OnAssistantNPCStateChanged then
    self.OnAssistantNPCStateChanged:Broadcast(UniqueID, bIsStart, bNeedCameraAnim)
  end
end

function s_CSM_A_AssistantNPC:OnRecvAllAssistants(AssistantNPCUIDMap)
  if not AssistantNPCUIDMap then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:OnRecvAllAssistants AssistantNPCUIDMap is nil")
    return
  end
  self:HandleAllAssistantsResult(AssistantNPCUIDMap)
end

function s_CSM_A_AssistantNPC:OnRecvAssignAssistantResult(UniqueID, CharacterID, PositionID)
  self:HandleAssignAssistantResult(UniqueID, CharacterID, PositionID)
end

function s_CSM_A_AssistantNPC:OnRecvSendGiftResult(UniqueID, bHasPreferGift, GiftItemList)
  self:HandleSendGiftResult(UniqueID, bHasPreferGift, GiftItemList)
end

function s_CSM_A_AssistantNPC:OnCharacterSkinChanged(UniqueID, OldSkinID, SkinID)
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:OnCharacterSkinChanged UniqueID:%d OldSkinID:%d SkinID:%d", UniqueID, OldSkinID, SkinID)
  if not self.PlayerDetailDataModule then
    return
  end
  local bMatched = false
  for _, AssistantNPCData in pairs(self.AssistantNPCDataMap) do
    if AssistantNPCData.UniqueID == UniqueID then
      bMatched = true
      self:RefreshAssistantSkin(AssistantNPCData, SkinID)
    end
  end
  if self.TempAssistantNPCData and self.TempAssistantNPCData.UniqueID == UniqueID then
    bMatched = true
    self:RefreshAssistantSkin(self.TempAssistantNPCData, SkinID)
  end
  if not bMatched then
    _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:OnCharacterSkinChanged no matching assistant UniqueID:%d SkinID:%d", UniqueID, SkinID)
  end
end

function s_CSM_A_AssistantNPC:RefreshAssistantSkin(AssistantNPCData, SkinID)
  local PlotID = self.PlayerDetailDataModule:GetCharacterAffinityPlotID(AssistantNPCData.CharacterID, SkinID)
  if nil == PlotID then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:RefreshAssistantSkin cant find PlotID UniqueID:%d CharacterID:%d SkinID:%d", AssistantNPCData.UniqueID, AssistantNPCData.CharacterID, SkinID)
    return
  end
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:RefreshAssistantSkin UniqueID:%d PositionID:%d OldPlotID:%s PlotID:%d", AssistantNPCData.UniqueID, AssistantNPCData.PositionID, tostring(AssistantNPCData.PlotID), PlotID)
  self:RemoveAssistantFromWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
  AssistantNPCData.PlotID = PlotID
  self:AssignAssistantToWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
end

function s_CSM_A_AssistantNPC:InitScenarioSystem()
  local ScenarioSubModule = self.ParentSubModule.MainModule:GetSubModule("ScenarioModule")
  if ScenarioSubModule then
    self.ScenarioSystem = ScenarioSubModule:GetSubModuleSystem("ScenarioSys")
  end
  if self.ScenarioSystem == nil then
    _SP.Logger.LogError("s_CSM_A_AssistantNPC:InitScenarioSystem, ScenarioSystem is nil!")
    return
  end
  self.ScenarioAssetsPreparedBindID = self.ScenarioSystem.MultiCastDelegate_OnScenarioAssetsPrepared:Register(self, self.OnScenarioAssetsPrepared)
end

function s_CSM_A_AssistantNPC:_GetAffinityScenarioType(ScenarioID)
  local FType = _SP.DataManager.DataEnumTypeConfig.ScenarioType.F
  if not self.ScenarioSystem then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAffinityScenarioType ScenarioSystem is nil ScenarioID:%d", ScenarioID)
    return FType
  end
  local ScenarioType = self.ScenarioSystem:GetScenarioType(ScenarioID)
  if nil == ScenarioType then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAffinityScenarioType ScenarioType is nil ScenarioID:%d, fallback to F", ScenarioID)
    return FType
  end
  return ScenarioType
end

function s_CSM_A_AssistantNPC:OnScenarioAssetsPrepared(ScenarioID)
  if not self.LoadedScenarioMap[ScenarioID] then
    return
  end
  self.PreparedScenarioMap[ScenarioID] = true
  if self.PendingPlayScenarioID ~= ScenarioID then
    return
  end
  local CharacterUID = self.PendingPlayCharacterUID
  local bNeedNotifyUI = self.bPendingPlayNeedNotifyUI
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  self:PlayScenario(ScenarioID, CharacterUID, bNeedNotifyUI)
end

function s_CSM_A_AssistantNPC:_ParseStageScenarios(Raw, FieldName, CharacterID, bInteraction)
  local ByStage = {}
  if nil == Raw or "" == Raw then
    return ByStage
  end
  if type(Raw) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_ParseStageScenarios invalid type CharacterID:%d Field:%s Type:%s", CharacterID, FieldName, type(Raw))
    return ByStage
  end
  local MinStage, MaxStage = self.AffinitySystem:GetCharacterAffinityStageRange(CharacterID)
  if not MinStage then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_ParseStageScenarios missing stage range CharacterID:%d Field:%s", CharacterID, FieldName)
    return ByStage
  end
  local Stage = MinStage - 1
  for Segment in (Raw .. "#"):gmatch("(.-)#") do
    Stage = Stage + 1
    if MaxStage < Stage then
      _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_ParseStageScenarios extra stage CharacterID:%d Field:%s Stage:%d", CharacterID, FieldName, Stage)
      break
    end
    local Values = {}
    local bValid = "" ~= Segment
    local ValuePattern = bInteraction and "=" or "#"
    for Value in (Segment .. ValuePattern):gmatch("(.-)" .. ValuePattern) do
      local ScenarioID = Value:match("^%d+$") and tonumber(Value) or nil
      if not ScenarioID or ScenarioID <= 0 or not bInteraction and #Values > 0 then
        bValid = false
        break
      end
      if bInteraction and self:_GetAffinityScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
        bValid = false
        break
      end
      Values[#Values + 1] = ScenarioID
    end
    if bValid and #Values > 0 then
      ByStage[Stage] = bInteraction and Values or Values[1]
    else
      _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_ParseStageScenarios invalid CharacterID:%d Field:%s Stage:%d Segment:%s", CharacterID, FieldName, Stage, Segment)
    end
  end
  if not bInteraction and Stage == MinStage and ByStage[MinStage] then
    for GiftStage = MinStage + 1, MaxStage do
      ByStage[GiftStage] = ByStage[MinStage]
    end
  end
  return ByStage
end

function s_CSM_A_AssistantNPC:_PlayCurrentInteractScenario(CharacterUID)
  local AffinityData = self.ParentSubModule:GetAffinityData(CharacterUID)
  local Stage = AffinityData and AffinityData.Stage or 0
  local MinStage = AffinityData and self.AffinitySystem:GetCharacterAffinityStageRange(AffinityData.CharacterID)
  local ScenarioIDs = {}
  if MinStage then
    for CandidateStage = MinStage, Stage do
      for _, ScenarioID in ipairs(self.InteractScenarioByStage[CandidateStage] or {}) do
        ScenarioIDs[#ScenarioIDs + 1] = ScenarioID
      end
    end
  end
  if 0 == #ScenarioIDs then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_PlayCurrentInteractScenario missing CharacterUID:%d Stage:%d", CharacterUID, Stage)
    return
  end
  if not self.ScenarioSystem then
    return
  end
  local ScenarioID = ScenarioIDs[math.random(1, #ScenarioIDs)]
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:_PlayCurrentInteractScenario CharacterUID:%d Stage:%d CandidateCount:%d ScenarioID:%d", CharacterUID, Stage, #ScenarioIDs, ScenarioID)
  local Params = self.ScenarioSystem.GetPlayerParams()
  Params.ScenarioInstanceIDs = {ScenarioID}
  Params.PlayReason = "AssistantNPC:PlayInteractionScenario"
  self.ScenarioSystem:LightWeightPlay(Params)
end

function s_CSM_A_AssistantNPC:SetSendGiftCharacterUID(CharacterUID)
  local LastCharacterUID = self.CurrentSendGiftCharacterUID
  if LastCharacterUID == CharacterUID then
    if self.NonFPlayScenarioID > 0 then
      self:_StopNonFPlay()
    end
    self:_PlayCurrentInteractScenario(CharacterUID)
    return
  end
  if LastCharacterUID > 0 then
    if self.NonFPlayScenarioID > 0 then
      self:_StopNonFPlay()
    end
    self:UnloadCharacterScenario()
  end
  self.CurrentSendGiftCharacterUID = CharacterUID
  if self.CurrentSendGiftCharacterUID > 0 then
    local AffinityData = self.ParentSubModule:GetAffinityData(CharacterUID)
    if AffinityData then
      self:LoadCharacterScenario(AffinityData.CharacterID)
    else
      _SP.Logger.LogError("s_CSM_A_AssistantNPC:SetSendGiftCharacterUID cant find AffinityData CharacterUID:%d", CharacterUID)
    end
    self:_PlayCurrentInteractScenario(CharacterUID)
  end
end

function s_CSM_A_AssistantNPC:LoadCharacterScenario(CharacterID)
  self:UnloadCharacterScenario()
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:LoadCharacterScenario cant find ConfigRow CharacterID:%d", CharacterID)
    return
  end
  self.InteractScenarioByStage = self:_ParseStageScenarios(ConfigRow.InteractScenarioID, "InteractScenarioID", CharacterID, true)
  self.NormalGiftScenarioID = ConfigRow.NormalGiftScenarioID or 0
  if self.NormalGiftScenarioID > 0 then
    self:LoadScenario(self.NormalGiftScenarioID, self.CurrentSendGiftCharacterUID)
  end
  self.PreferGiftScenarioID = ConfigRow.PreferGiftScenarioID or 0
  if self.PreferGiftScenarioID > 0 then
    self:LoadScenario(self.PreferGiftScenarioID, self.CurrentSendGiftCharacterUID)
  end
  self.ReturnGiftScenarioByStage = self:_ParseStageScenarios(ConfigRow.ReturnGiftScenarioID, "ReturnGiftScenarioID", CharacterID, false)
end

function s_CSM_A_AssistantNPC:UnloadCharacterScenario()
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  self.CurrentPerformScenarioType = nil
  self.NonFPlayCharacterUID = 0
  self.bNonFPlayNeedNotifyUI = false
  self.NonFPlayScenarioID = 0
  if self.ChangeAssistantNPCStateTimer then
    self.ChangeAssistantNPCStateTimer:Reset()
  end
  local LoadedScenarioMap = self.LoadedScenarioMap
  self.LoadedScenarioMap = {}
  self.PreparedScenarioMap = {}
  for ScenarioID, _ in pairs(LoadedScenarioMap) do
    self:UnloadScenario(ScenarioID)
  end
  self.InteractScenarioByStage = {}
  self.NormalGiftScenarioID = 0
  self.PreferGiftScenarioID = 0
  self.ReturnGiftScenarioByStage = {}
end

function s_CSM_A_AssistantNPC:LoadScenario(ScenarioID, CharacterUID)
  if not self.ScenarioSystem then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:LoadScenario ScenarioSystem is nil ScenarioID:%d", ScenarioID)
    return
  end
  if self.LoadedScenarioMap[ScenarioID] then
    return
  end
  local ScenarioType = self:_GetAffinityScenarioType(ScenarioID)
  local PlayerParams = self.ScenarioSystem.GetPlayerParams()
  PlayerParams.ScenarioInstanceID = ScenarioID
  local bIsNonF = ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F
  if bIsNonF then
    local InstanceInfo = self:_GetAssistantScenarioInstanceInfo(CharacterUID, ScenarioID)
    if not InstanceInfo then
      _SP.Logger.LogError("s_CSM_A_AssistantNPC:LoadScenario InstanceInfo is nil CharacterUID:%s ScenarioID:%s", tostring(CharacterUID), tostring(ScenarioID))
      return
    end
    PlayerParams.PlotActorHandles = {
      InstanceInfo.PlotActorInstanceID
    }
    PlayerParams.PlotActorSlots = {0}
    PlayerParams.OverrideClapperPos = _SP.TypeConversion.toLuaVector(InstanceInfo.Location)
    PlayerParams.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(InstanceInfo.Rotation)
  end
  PlayerParams.bPrepareCPPAssets = bIsNonF
  self.LoadedScenarioMap[ScenarioID] = true
  self.PreparedScenarioMap[ScenarioID] = false
  self.ScenarioSystem:PrepareAssets(PlayerParams)
end

function s_CSM_A_AssistantNPC:UnloadScenario(ScenarioID)
  if self.ScenarioSystem then
    self.ScenarioSystem:TryUnloadAssets(ScenarioID)
  else
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:UnloadScenario ScenarioSystem is nil ScenarioID:%d", ScenarioID)
  end
end

function s_CSM_A_AssistantNPC:_GetAssistantScenarioInstanceInfo(CharacterUID, ScenarioID)
  CharacterUID = CharacterUID or self.CurrentSendGiftCharacterUID
  local AffinityData = CharacterUID and self.ParentSubModule:GetAffinityData(CharacterUID) or nil
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAssistantScenarioInstanceInfo cant find AffinityData CharacterUID:%s ScenarioID:%s", tostring(CharacterUID), tostring(ScenarioID))
    return nil
  end
  local InteractID = self:GetCharacterInteractID(AffinityData.CharacterID)
  if InteractID <= 0 then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAssistantScenarioInstanceInfo invalid InteractID CharacterUID:%s CharacterID:%s ScenarioID:%s", tostring(CharacterUID), tostring(AffinityData.CharacterID), tostring(ScenarioID))
    return nil
  end
  local AffinityAssistantModule = self:GetOtherSubModule("AffinityAssistant")
  if not AffinityAssistantModule or not AffinityAssistantModule.GetAssistantInstanceInfo then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAssistantScenarioInstanceInfo AffinityAssistant module or interface is nil InteractID:%s ScenarioID:%s", tostring(InteractID), tostring(ScenarioID))
    return nil
  end
  local InstanceInfo = AffinityAssistantModule:GetAssistantInstanceInfo(InteractID)
  if not (InstanceInfo and InstanceInfo.PlotActorInstanceID and not (InstanceInfo.PlotActorInstanceID <= 0) and InstanceInfo.Location) or not InstanceInfo.Rotation then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:_GetAssistantScenarioInstanceInfo invalid instance info CharacterUID:%s InteractID:%s ScenarioID:%s", tostring(CharacterUID), tostring(InteractID), tostring(ScenarioID))
    return nil
  end
  return InstanceInfo
end

function s_CSM_A_AssistantNPC:PlayScenario(ScenarioID, CharacterUID, bNeedNotifyUI)
  if self.ScenarioSystem then
    local Params = self.ScenarioSystem.GetPlayerParams()
    Params.ScenarioInstanceIDs = {ScenarioID}
    Params.PlayReason = "AssistantNPC:PlayScenario"
    local bIsNonF = self:_GetAffinityScenarioType(ScenarioID) ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F
    if bIsNonF then
      local InstanceInfo = self:_GetAssistantScenarioInstanceInfo(CharacterUID, ScenarioID)
      if not InstanceInfo then
        _SP.Logger.LogError("s_CSM_A_AssistantNPC:PlayScenario InstanceInfo is nil CharacterUID:%s ScenarioID:%s", tostring(CharacterUID), tostring(ScenarioID))
        return
      end
      Params.PlotActorHandles = {
        InstanceInfo.PlotActorInstanceID
      }
      Params.PlotActorSlots = {0}
      Params.OverrideClapperPos = _SP.TypeConversion.toLuaVector(InstanceInfo.Location)
      Params.OverrideClapperRot = _SP.TypeConversion.toLuaRotator(InstanceInfo.Rotation)
      Params.LuaObj = self
      self.NonFPlayScenarioID = ScenarioID
      self.NonFPlayCharacterUID = CharacterUID or 0
      self.bNonFPlayNeedNotifyUI = true == bNeedNotifyUI
      Params.LuaCallBack = self.OnNonFScenarioPlayOver
      Params.bSetRoleState = false
      if bNeedNotifyUI and CharacterUID and CharacterUID > 0 then
        self:BroadcastAssistantNPCStateChanged(CharacterUID, true, true)
      end
      self.ScenarioSystem:LightWeightPlay(Params)
    else
      self.ScenarioSystem:LightWeightPlay(Params)
    end
  else
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:PlayScenario ScenarioSystem is nil ScenarioID:%d", ScenarioID)
  end
end

function s_CSM_A_AssistantNPC:OnNonFScenarioPlayOver()
  local PlayCharacterUID = self.NonFPlayCharacterUID
  local bPlayNeedNotifyUI = self.bNonFPlayNeedNotifyUI
  self.NonFPlayScenarioID = 0
  self.NonFPlayCharacterUID = 0
  self.bNonFPlayNeedNotifyUI = false
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:OnNonFScenarioPlayOver CharacterUID:%s, bNeedNotifyUI:%s", tostring(PlayCharacterUID), tostring(bPlayNeedNotifyUI))
  if bPlayNeedNotifyUI and PlayCharacterUID > 0 then
    self:BroadcastAssistantNPCStateChanged(PlayCharacterUID, false, true)
  end
end

function s_CSM_A_AssistantNPC:_StopNonFPlay()
  if self.NonFPlayScenarioID <= 0 then
    return
  end
  self.NonFPlayScenarioID = 0
  self.NonFPlayCharacterUID = 0
  self.bNonFPlayNeedNotifyUI = false
  if self.ScenarioSystem then
    self.ScenarioSystem:StopCurrent()
  end
end

function s_CSM_A_AssistantNPC:OnExitSendGiftUI()
  if self.NonFPlayScenarioID > 0 then
    return
  end
  self:UnloadCharacterScenario()
  self.CurrentSendGiftCharacterUID = 0
end

function s_CSM_A_AssistantNPC:_RequestPlayScenario(ScenarioID, CharacterUID, bNeedNotifyUI)
  if not ScenarioID or ScenarioID <= 0 then
    return
  end
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  local ScenarioType = self:_GetAffinityScenarioType(ScenarioID)
  if ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    if not self.LoadedScenarioMap[ScenarioID] then
      self.PendingPlayScenarioID = ScenarioID
      self.PendingPlayCharacterUID = CharacterUID or self.CurrentSendGiftCharacterUID
      self.bPendingPlayNeedNotifyUI = true == bNeedNotifyUI
      self:LoadScenario(ScenarioID, CharacterUID)
      if not self.LoadedScenarioMap[ScenarioID] then
        self.PendingPlayScenarioID = 0
        self.PendingPlayCharacterUID = 0
        self.bPendingPlayNeedNotifyUI = false
      end
    elseif self.PreparedScenarioMap[ScenarioID] then
      self:PlayScenario(ScenarioID, CharacterUID, bNeedNotifyUI)
    else
      self.PendingPlayScenarioID = ScenarioID
      self.PendingPlayCharacterUID = CharacterUID or self.CurrentSendGiftCharacterUID
      self.bPendingPlayNeedNotifyUI = true == bNeedNotifyUI
      _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:_RequestPlayScenario wait assets ScenarioID:%d", ScenarioID)
    end
  else
    self:PlayScenario(ScenarioID, CharacterUID)
  end
end

function s_CSM_A_AssistantNPC:StopInteractScenario()
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  self.NonFPlayCharacterUID = 0
  self.bNonFPlayNeedNotifyUI = false
  if not self.ScenarioSystem then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:StopInteractScenario ScenarioSystem is nil")
    return
  end
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:StopInteractScenario stop current scenario")
  self.ScenarioSystem:StopCurrentF()
end

function s_CSM_A_AssistantNPC:OnAssistantAnimationEnd()
  local FType = _SP.DataManager.DataEnumTypeConfig.ScenarioType.F
  if self.CurrentPerformScenarioType ~= nil and self.CurrentPerformScenarioType ~= FType then
    self.CurrentPerformScenarioType = nil
  else
    _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:OnAssistantAnimationEnd OnAssistantNPCStateChanged AnimEnd UniqueID:%d", self.CurrentSendGiftCharacterUID)
    self:BroadcastAssistantNPCStateChanged(self.CurrentSendGiftCharacterUID, false)
  end
end

function s_CSM_A_AssistantNPC:InitAssistantNPCConfigs()
  self:InitPositionsConfigs()
end

function s_CSM_A_AssistantNPC:InitPositionsConfigs()
  self.ValidPositionIDs = {}
  local P_AffinityAssistantPos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityAssistantPos)
  if not P_AffinityAssistantPos then
    _SP.Logger.LogCfgError("P_AffinityAssistantPos", nil, nil, "s_CSM_A_AssistantNPC:InitValidPositionIDs P_AffinityAssistantPos is nil")
    return
  end
  for _, ConfigRow in pairs(P_AffinityAssistantPos) do
    local PositionID = ConfigRow.ID
    local Floor = ConfigRow.Floor
    if ConfigRow.Temporary then
      self.TempPositionID = PositionID
    else
      self.ValidPositionIDs[PositionID] = true
    end
    self.ValidPositionFloors[Floor] = true
  end
  self:LogValidPositionIDs()
end

function s_CSM_A_AssistantNPC:LogValidPositionIDs()
  local StrInfo = "s_CSM_A_AssistantNPC:ValidPositionIDs: "
  for ID, _ in pairs(self.ValidPositionIDs) do
    StrInfo = StrInfo .. tostring(ID) .. ", "
  end
  _SP.Logger.Log(StrInfo)
end

function s_CSM_A_AssistantNPC:LogAssistantNPCDataMap()
  local StrInfo = "s_CSM_A_AssistantNPC:LogAssistantNPCDataMap: "
  for PositionID, AssistantNPCData in pairs(self.AssistantNPCDataMap) do
    StrInfo = StrInfo .. " PositionID:" .. tostring(PositionID)
    StrInfo = StrInfo .. ", UniqueID:" .. tostring(AssistantNPCData.UniqueID)
    StrInfo = StrInfo .. ", CharacterID:" .. tostring(AssistantNPCData.CharacterID)
  end
  _SP.Logger.Log(StrInfo)
end

function s_CSM_A_AssistantNPC:OnInitAllAssistants()
  self.ParentSubModule:ReqAllAffinityInfo()
end

function s_CSM_A_AssistantNPC:GetAssistantPlotID(UniqueID, CharacterID)
  if not self.PlayerDetailDataModule then
    return nil
  end
  local PlotID = self.PlayerDetailDataModule:GetUnlockedCharacterAffinityPlotID(UniqueID)
  if nil == PlotID then
    PlotID = self.PlayerDetailDataModule:GetCharacterAffinityPlotID(CharacterID)
  end
  return PlotID
end

function s_CSM_A_AssistantNPC:HandleAllAssistantsResult(AssistantNPCUIDMap)
  if not AssistantNPCUIDMap then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleAllAssistantsResult AssistantNPCUIDMap is nil")
    return
  end
  self.AssistantNPCUIDMap = AssistantNPCUIDMap
  local ValidPositionIDs = {}
  for PositionID, UniqueID in pairs(AssistantNPCUIDMap) do
    if not self:IsValidPosition(PositionID) then
      _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleAllAssistantsResult Position is not valid UniqueID:%d, PositionID:%d", UniqueID, PositionID)
    else
      local AffinityData = self.ParentSubModule:GetAffinityData(UniqueID)
      if not AffinityData then
        _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleAllAssistantsResult cant find AffinityData UniqueID:%d", UniqueID)
      else
        local CharacterInteractID = self:GetCharacterInteractID(AffinityData.CharacterID)
        local CharacterPlotID = self:GetAssistantPlotID(UniqueID, AffinityData.CharacterID)
        local AssistantNPCData = self.AssistantNPCDataMap[PositionID]
        if not AssistantNPCData then
          AssistantNPCData = {
            UniqueID = UniqueID,
            CharacterID = AffinityData.CharacterID,
            InteractID = CharacterInteractID,
            PositionID = PositionID,
            PlotID = CharacterPlotID
          }
          self.AssistantNPCDataMap[PositionID] = AssistantNPCData
          self:AssignAssistantToWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
        else
          local LastAssistantNPCData = _SP.DeepCopyTable(AssistantNPCData, {})
          if LastAssistantNPCData.UniqueID ~= UniqueID or LastAssistantNPCData.CharacterID ~= AffinityData.CharacterID or LastAssistantNPCData.PlotID ~= CharacterPlotID then
            AssistantNPCData.UniqueID = UniqueID
            AssistantNPCData.CharacterID = AffinityData.CharacterID
            AssistantNPCData.InteractID = CharacterInteractID
            AssistantNPCData.PositionID = PositionID
            AssistantNPCData.PlotID = CharacterPlotID
            self:RemoveAssistantFromWorld(LastAssistantNPCData.CharacterID, LastAssistantNPCData.PositionID, LastAssistantNPCData.InteractID)
            self:AssignAssistantToWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
          else
          end
        end
        ValidPositionIDs[PositionID] = true
      end
    end
  end
  local NotValidPositionIDs = {}
  for PositionID, AssistantNPCData in pairs(self.AssistantNPCDataMap) do
    if not ValidPositionIDs[PositionID] then
      self:RemoveAssistantFromWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
      NotValidPositionIDs[PositionID] = true
    end
  end
  for PositionID, Value in pairs(NotValidPositionIDs) do
    self.AssistantNPCDataMap[PositionID] = nil
  end
end

function s_CSM_A_AssistantNPC:HandleAssignAssistantResult(UniqueID, CharacterID, PositionID)
  if 0 == PositionID then
    for LastPositionID, AssistantNPCData in pairs(self.AssistantNPCDataMap) do
      if AssistantNPCData.UniqueID == UniqueID then
        local InteractID = self:GetCharacterInteractID(CharacterID)
        self:RemoveAssistantFromWorld(CharacterID, LastPositionID, InteractID)
        self.AssistantNPCDataMap[LastPositionID] = nil
        return
      end
    end
  end
  if self.TempAssistantUID == UniqueID then
    self:ReqRemoveTempAssistantNPC()
  end
  if not self:IsValidPosition(PositionID) and not self:IsTempPosition(PositionID) then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleAssignAssistantResult position is not valid or temp position UniqueID:%d, CharacterID:%d, PositionID:%d", UniqueID, CharacterID, PositionID)
    return
  end
  local InteractID = self:GetCharacterInteractID(CharacterID)
  local PlotID = self:GetAssistantPlotID(UniqueID, CharacterID)
  local AssistantNPCData = self.AssistantNPCDataMap[PositionID]
  if not AssistantNPCData then
    AssistantNPCData = {
      UniqueID = UniqueID,
      CharacterID = CharacterID,
      InteractID = InteractID,
      PositionID = PositionID,
      PlotID = PlotID
    }
    self.AssistantNPCDataMap[PositionID] = AssistantNPCData
    self:AssignAssistantToWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
  else
    local LastAssistantNPCData = _SP.DeepCopyTable(AssistantNPCData, {})
    if LastAssistantNPCData.UniqueID ~= UniqueID or LastAssistantNPCData.CharacterID ~= CharacterID or LastAssistantNPCData.PlotID ~= PlotID then
      AssistantNPCData.UniqueID = UniqueID
      AssistantNPCData.CharacterID = CharacterID
      AssistantNPCData.InteractID = InteractID
      AssistantNPCData.PositionID = PositionID
      AssistantNPCData.PlotID = PlotID
      self:RemoveAssistantFromWorld(LastAssistantNPCData.CharacterID, LastAssistantNPCData.PositionID, LastAssistantNPCData.InteractID)
      self:AssignAssistantToWorld(AssistantNPCData.CharacterID, AssistantNPCData.PositionID, AssistantNPCData.InteractID)
    else
    end
  end
end

function s_CSM_A_AssistantNPC:HandleSendGiftResult(UniqueID, bHasPreferGift, GiftItemList)
  local AffinityData = self.ParentSubModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleSendGiftResult cant find AffinityData UniqueID:%d", UniqueID)
    return
  end
  if not GiftItemList then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:HandleSendGiftResult GiftItemList is nil UniqueID:%d", UniqueID)
    return
  end
end

function s_CSM_A_AssistantNPC:AssignAssistantToWorld(CharacterID, PositionID, InteractID)
  if not self:IsValidPosition(PositionID) and not self:IsTempPosition(PositionID) then
    _SP.Logger.LogError("s_CSM_A_AssistantNPC:AssignAssistantToWorld Position is not valid or temp position, CharacterID:%d, PositionID:%d, InteractID:%d", CharacterID, PositionID, InteractID)
    return
  end
  local AssistantNPCData = self.AssistantNPCDataMap[PositionID]
  if self:IsTempPosition(PositionID) then
    AssistantNPCData = self.TempAssistantNPCData
  end
  local PlotID
  if AssistantNPCData and AssistantNPCData.CharacterID == CharacterID then
    PlotID = AssistantNPCData.PlotID
    if nil == PlotID then
      PlotID = self:GetAssistantPlotID(AssistantNPCData.UniqueID, CharacterID)
      AssistantNPCData.PlotID = PlotID
    end
  end
  if nil == PlotID then
    local CurrentModule = _SP.ModuleManager.CurrentModule
    local PlayerDetailDataModule = nil ~= CurrentModule and CurrentModule:GetSubModule("PlayerDetailDataModule") or nil
    if nil == PlayerDetailDataModule then
      _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:AssignAssistantToWorld CharacterID:%d, PositionID:%d, InteractID:%d, PlayerDetailDataModule is nil!", CharacterID, PositionID, InteractID)
      return nil
    end
    PlotID = PlayerDetailDataModule:GetCharacterAffinityPlotID(CharacterID)
    if AssistantNPCData and AssistantNPCData.CharacterID == CharacterID then
      AssistantNPCData.PlotID = PlotID
    end
  end
  if nil == PlotID then
    _SP.Logger.LogError("s_CSM_A_AssistantNPC:AssignAssistantToWorld CharacterID:%d, PositionID:%d, InteractID:%d, PlotID is nil!", CharacterID, PositionID, InteractID)
    return nil
  end
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:AssignAssistantToWorld CharacterID:%d, PositionID:%d, InteractID:%d, PlotID:%d", CharacterID, PositionID, InteractID, PlotID)
  self.OnCreateAssistantNPC:Broadcast(InteractID, PositionID, PlotID)
end

function s_CSM_A_AssistantNPC:RemoveAssistantFromWorld(CharacterID, PositionID, InteractID)
  if not self:IsValidPosition(PositionID) and not self:IsTempPosition(PositionID) then
    _SP.Logger.LogError("s_CSM_A_AssistantNPC:RemoveAssistantFromWorld Position is not valid or temp position, CharacterID:%d, PositionID:%d, InteractID:%d", CharacterID, PositionID, InteractID)
    return
  end
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:RemoveAssistantFromWorld OnRemoveAssistantNPC CharacterID:%d, PositionID:%d, InteractID:%d", CharacterID, PositionID, InteractID)
  self.OnRemoveAssistantNPC:Broadcast(InteractID, PositionID)
end

function s_CSM_A_AssistantNPC:GetCharacterInteractID(CharacterID)
  CharacterID = CharacterID or 0
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:GetCharacterInteractID cant find ConfigRow CharacterID:%d", CharacterID)
    return 0
  end
  return ConfigRow.InteractID or 0
end

function s_CSM_A_AssistantNPC:GetCharacterFollowAssistantID(CharacterID)
  CharacterID = CharacterID or 0
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:GetCharacterFollowAssistantID cant find ConfigRow CharacterID:%d", CharacterID)
    return 0
  end
  return ConfigRow.FollowAssistantID or 0
end

function s_CSM_A_AssistantNPC:BuildFollowAssistantCharacterIDMap(ConfigTable)
  local CharacterIDMap = {}
  for _, ConfigRow in pairs(ConfigTable) do
    local FollowAssistantID = ConfigRow.FollowAssistantID or 0
    if FollowAssistantID > 0 then
      local CharacterID = ConfigRow.ID or 0
      if CharacterID <= 0 then
        _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", ConfigRow.ID, "ID", "s_CSM_A_AssistantNPC:BuildFollowAssistantCharacterIDMap invalid CharacterID:%d FollowAssistantID:%d", CharacterID, FollowAssistantID)
      else
        local ExistingCharacterID = CharacterIDMap[FollowAssistantID]
        if nil == ExistingCharacterID then
          CharacterIDMap[FollowAssistantID] = CharacterID
        elseif ExistingCharacterID ~= CharacterID then
          _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", CharacterID, "FollowAssistantID", "s_CSM_A_AssistantNPC:BuildFollowAssistantCharacterIDMap duplicate FollowAssistantID:%d ExistingCharacterID:%d CharacterID:%d", FollowAssistantID, ExistingCharacterID, CharacterID)
          CharacterIDMap[FollowAssistantID] = 0
        end
      end
    end
  end
  return CharacterIDMap
end

function s_CSM_A_AssistantNPC:GetCharacterIDByFollowAssistantID(FollowAssistantID)
  FollowAssistantID = FollowAssistantID or 0
  if FollowAssistantID <= 0 then
    return 0
  end
  local ConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo)
  if not ConfigTable then
    self.FollowAssistantCharacterIDMap = nil
    self.FollowAssistantCharacterConfigTable = nil
    _SP.Logger.LogCfgError("C_AffinityCharacterBaseInfo", nil, nil, "s_CSM_A_AssistantNPC:GetCharacterIDByFollowAssistantID cant find ConfigTable FollowAssistantID:%d", FollowAssistantID)
    return 0
  end
  if not self.FollowAssistantCharacterIDMap or self.FollowAssistantCharacterConfigTable ~= ConfigTable then
    self.FollowAssistantCharacterIDMap = self:BuildFollowAssistantCharacterIDMap(ConfigTable)
    self.FollowAssistantCharacterConfigTable = ConfigTable
  end
  return self.FollowAssistantCharacterIDMap[FollowAssistantID] or 0
end

function s_CSM_A_AssistantNPC:ReqStartPerformSendGiftResult(UniqueID, bHasPreferGift, bHasReturnGift)
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  self.CurrentPerformScenarioType = nil
  local AffinityData = self.ParentSubModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:ReqStartPerformSendGiftResult cant find AffinityData UniqueID:%d, bHasPreferGift:%s bHasReturnGift:%s", UniqueID, tostring(bHasPreferGift), tostring(bHasReturnGift))
    return
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, AffinityData.CharacterID)
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:ReqStartPerformSendGiftResult cant find ConfigRow in C_AffinityCharacterBaseInfo UniqueID:%d, bHasPreferGift:%s bHasReturnGift:%s", UniqueID, tostring(bHasPreferGift), tostring(bHasReturnGift))
    return
  end
  local StateName = bHasReturnGift and self.StateNameReturnGift or self.StateNameReceiveGift
  local InteractID = ConfigRow.InteractID or 0
  local ScenarioID = 0
  local AnimTime = 1.0
  if bHasReturnGift then
    ScenarioID = self.ReturnGiftScenarioByStage[AffinityData.Stage or 0] or 0
    AnimTime = ConfigRow.ReturnGiftAnimTime or 1.0
  elseif bHasPreferGift then
    ScenarioID = self.PreferGiftScenarioID
    AnimTime = ConfigRow.AppreciateAnimTime or 1.0
  else
    ScenarioID = self.NormalGiftScenarioID
    AnimTime = ConfigRow.AppreciateAnimTime or 1.0
  end
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:ReqStartPerformSendGiftResult OnChangeAssistantNPCState UniqueID:%d, bHasPreferGift:%s, bHasReturnGift:%s, InteractID:%d, ScenarioID:%d, StateName:%s", UniqueID, tostring(bHasPreferGift), tostring(bHasReturnGift), InteractID, ScenarioID, StateName)
  local ScenarioType = ScenarioID > 0 and self:_GetAffinityScenarioType(ScenarioID) or nil
  self.CurrentPerformScenarioType = ScenarioType
  if ScenarioType and ScenarioType ~= _SP.DataManager.DataEnumTypeConfig.ScenarioType.F then
    if self.ChangeAssistantNPCStateTimer then
      self.ChangeAssistantNPCStateTimer:Reset()
    end
    if self.NonFPlayScenarioID > 0 and self.NonFPlayCharacterUID == UniqueID then
      self:_StopNonFPlay()
    end
    self:_RequestPlayScenario(ScenarioID, UniqueID, true)
  else
    self.OnChangeAssistantNPCState:Broadcast(InteractID, ScenarioID, StateName)
    if self.ChangeAssistantNPCStateTimer then
      self.ChangeAssistantNPCStateTimer:Reset()
      self.ChangeAssistantNPCStateTimer:Start(false, AnimTime)
    end
    if ScenarioID > 0 then
      self:PlayScenario(ScenarioID)
    end
    self:BroadcastAssistantNPCStateChanged(UniqueID, true)
  end
end

function s_CSM_A_AssistantNPC:ReqStopPerformSendGiftResult(UniqueID)
  self.PendingPlayScenarioID = 0
  self.PendingPlayCharacterUID = 0
  self.bPendingPlayNeedNotifyUI = false
  local FType = _SP.DataManager.DataEnumTypeConfig.ScenarioType.F
  if self.CurrentPerformScenarioType ~= nil and self.CurrentPerformScenarioType ~= FType then
    self.CurrentPerformScenarioType = nil
    self.NonFPlayCharacterUID = 0
    self.bNonFPlayNeedNotifyUI = false
    if self.ChangeAssistantNPCStateTimer then
      self.ChangeAssistantNPCStateTimer:Reset()
    end
    _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:ReqStopPerformSendGiftResult skip assistant state for non-F UniqueID:%d", UniqueID)
  else
    self.CurrentPerformScenarioType = nil
    _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:ReqStopPerformSendGiftResult UniqueID:%d", UniqueID)
    local AffinityData = self.ParentSubModule:GetAffinityData(UniqueID)
    if not AffinityData then
      _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:ReqStopPerformSendGiftResult cant find AffinityData UniqueID:%d ", UniqueID)
      return
    end
    local StateName = self.StateNameLeave
    local InteractID = self:GetCharacterInteractID(AffinityData.CharacterID)
    local ScenarioID = 0
    _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:ReqStopPerformSendGiftResult OnChangeAssistantNPCState UniqueID:%d, InteractID:%d, ScenarioID:%d, StateName:%s", UniqueID, InteractID, ScenarioID, StateName)
    self.OnChangeAssistantNPCState:Broadcast(InteractID, ScenarioID, StateName)
  end
end

function s_CSM_A_AssistantNPC:IsValidPosition(PositionID)
  return self.ValidPositionIDs[PositionID] or false
end

function s_CSM_A_AssistantNPC:IsTempPosition(PositionID)
  return PositionID == self.TempPositionID or false
end

function s_CSM_A_AssistantNPC:GetTempPositionID()
  return self.TempPositionID
end

function s_CSM_A_AssistantNPC:IsTempAssistantNPC(InteractID)
  if not self.TempAssistantNPCData then
    return false
  end
  return self.TempAssistantNPCData.InteractID == InteractID
end

function s_CSM_A_AssistantNPC:GetAssistantNPCDataMap()
  return _SP.SPUtil.MakeDeepConst(self.AssistantNPCDataMap)
end

function s_CSM_A_AssistantNPC:ReqCreateTempAssistantNPC(UniqueID)
  local AffinityData = self.ParentSubModule:GetAffinityData(UniqueID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:ReqCreateTempAssistantNPC cant find AffinityData UniqueID:%d", UniqueID)
    return
  end
  local InteractID = self:GetCharacterInteractID(AffinityData.CharacterID)
  if InteractID <= 0 then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:ReqCreateTempAssistantNPC cant find InteractID UniqueID:%d, CharacterID:%d", UniqueID, AffinityData.CharacterID)
    return
  end
  self:ReqRemoveTempAssistantNPC()
  self.TempAssistantUID = UniqueID
  self.TempAssistantNPCData = {
    UniqueID = UniqueID,
    CharacterID = AffinityData.CharacterID,
    InteractID = InteractID,
    PositionID = self.TempPositionID,
    PlotID = self:GetAssistantPlotID(UniqueID, AffinityData.CharacterID)
  }
  self:AssignAssistantToWorld(self.TempAssistantNPCData.CharacterID, self.TempAssistantNPCData.PositionID, self.TempAssistantNPCData.InteractID)
end

function s_CSM_A_AssistantNPC:ReqRemoveTempAssistantNPC()
  if not self.TempAssistantNPCData then
    return
  end
  self:RemoveAssistantFromWorld(self.TempAssistantNPCData.CharacterID, self.TempAssistantNPCData.PositionID, self.TempAssistantNPCData.InteractID)
  self.TempAssistantUID = 0
  self.TempAssistantNPCData = nil
end

function s_CSM_A_AssistantNPC:TryTransmitToAssistantNPC(CharacterID)
  local AffinityData = self.ParentSubModule:GetAffinityDataByCharacterID(CharacterID)
  if not AffinityData then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:TryTransmitToAssistantNPC cant find AffinityData CharacterID:%d", CharacterID)
    return
  end
  if AffinityData.CharacterID ~= CharacterID then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:TryTransmitToAssistantNPC CharacterID:%d is not the same as AffinityData.CharacterID:%d", CharacterID, AffinityData.CharacterID)
    return
  end
  if self.ParentSubModule:CheckAndShowNpcOccupied(CharacterID) then
    return
  end
  local PositionID = AffinityData.AssistantPos
  if not self:IsValidPosition(AffinityData.AssistantPos) then
    PositionID = self.TempPositionID
    self:ReqCreateTempAssistantNPC(AffinityData.UniqueID)
  end
  self:TryTransmitToPosition(PositionID)
end

function s_CSM_A_AssistantNPC:TryTransmitToPosition(PositionID)
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityAssistantPos, PositionID)
  if not ConfigRow then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:TryTransmitToPosition cant find C_AffinityAssistantPos PositionID:%d", PositionID)
    return
  end
  local Loc = ConfigRow.Position
  local Rot = ConfigRow.Rotation
  local TransmitTransform = _SP.TypeConversion.NewTransform(Loc, Rot)
  local TransmitModule = self.ParentSubModule:GetOtherSubModule("TransmitSystem")
  if not TransmitModule then
    _SP.Logger.LogWarn("s_CSM_A_AssistantNPC:TryTransmitToPosition TransmitModule is nil")
    return
  end
  local opts = {
    TransitionStyleID = self.ParentSubModule.SubModuleConfig.AssistantNPCTransmitTransitionStyleID
  }
  TransmitModule:TransmitByTransform(TransmitTransform, opts)
  _SP.Logger.LogFormat("s_CSM_A_AssistantNPC:TryTransmitToPosition TransmitByTransform Success PositionID:%d", PositionID)
end

return s_CSM_A_AssistantNPC
