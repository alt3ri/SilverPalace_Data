local s_CSM_A_AffinityRedDot = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local RedDotClientConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
local REDDOT_ANIM_DYNAMICID_OFFSET = 100000
local AFFINITY_REDDOT_CONFIG_LIST = {
  RedDotClientConfigType.MainMenu_Affinity,
  RedDotClientConfigType.Affinity_Character,
  RedDotClientConfigType.Affinity_BaseInfoTab,
  RedDotClientConfigType.Affinity_ImpressionItem,
  RedDotClientConfigType.Affinity_RewardTab,
  RedDotClientConfigType.Affinity_RewardItem,
  RedDotClientConfigType.Affinity_IntelVoiceTab,
  RedDotClientConfigType.Affinity_IntelTab,
  RedDotClientConfigType.Affinity_IntelItem,
  RedDotClientConfigType.Affinity_VoiceTab,
  RedDotClientConfigType.Affinity_VoiceItem,
  RedDotClientConfigType.Affinity_RomanticDateEntry,
  RedDotClientConfigType.Affinity_AnimationItem,
  RedDotClientConfigType.Affinity_MemoirEntry,
  RedDotClientConfigType.Affinity_MemoirEvent,
  RedDotClientConfigType.Affinity_MemoirAlbum,
  RedDotClientConfigType.Affinity_MemoirPhoto,
  RedDotClientConfigType.Affinity_MemoirEvents,
  RedDotClientConfigType.Affinity_CharacterList,
  RedDotClientConfigType.Affinity_InviteEntry,
  RedDotClientConfigType.Affinity_InviteLocation,
  RedDotClientConfigType.Affinity_AppointmentEntry,
  RedDotClientConfigType.Affinity_AppointmentItem,
  RedDotClientConfigType.Affinity_AssistantEntry,
  RedDotClientConfigType.Affinity_AssistantFloor,
  RedDotClientConfigType.Affinity_AssistantSlot,
  RedDotClientConfigType.Affinity_TextMaskReveal
}

function s_CSM_A_AffinityRedDot:OnConstruct()
  self.RedDotUIModule = nil
  self._ReadTextMaskRevealRedDotMap = {}
  self._MemoirEventDynamicIdMap = {}
  self._MemoirEventPresentRecords = {}
  self._NextMemoirEventDynamicId = 0
  self._BindIDAllAffinityChanged = nil
  self._BindIDAffinityChanged = nil
  self._BindIDCoupleActionResult = nil
  self._BindIDAssignAssistantResult = nil
  self._BindIDPostAssignAssistantResult = nil
  self._BindIDNewCharacter = nil
  self._BindIDUnlockConditionChanged = nil
  self._BindIDTextMaskStateChanged = nil
  self._BindIDMemoirEventsChanged = nil
  self.PlayerDetailDataModule = nil
  self.GlobalEventModule = nil
  self.TextMaskModule = nil
  self.InviteModule = nil
  self.bRedDotDebugLog = false
end

function s_CSM_A_AffinityRedDot:OnInitialize()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if not self.RedDotUIModule then
    _SP.Logger.LogWarn("[AffinityRedDot] OnInitialize RedDotUIModule is nil")
  end
  self.InviteModule = self:GetOtherSubModule("AffinityInvite")
  if not self.InviteModule then
    _SP.Logger.LogWarn("[AffinityRedDot] OnInitialize AffinityInvite is nil; invite red dots are unavailable")
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    _SP.Logger.LogWarn("[AffinityRedDot] OnInitialize AffinitySystem is nil")
    return
  end
  self._BindIDAllAffinityChanged = AffinitySystem:RegisterOnAllAffinityChanged(self, self.OnAllAffinityChanged)
  self._BindIDAffinityChanged = AffinitySystem:RegisterOnAffinityChanged(self, self.OnAffinityChanged)
  self._BindIDCoupleActionResult = AffinitySystem:RegisterOnRecvCoupleActionResult(self, self.OnRecvCoupleActionResult)
  self._BindIDAssignAssistantResult = AffinitySystem:RegisterOnRecvAssignAssistantResult(self, self.OnRecvAssignAssistantResult)
  self._BindIDPostAssignAssistantResult = AffinitySystem:RegisterOnPostRecvAssignAssistantResult(self, self.OnPostRecvAssignAssistantResult)
  local MemoirSystem = self.ParentSubModule.MemoirSystem
  if MemoirSystem then
    self._BindIDMemoirEventsChanged = MemoirSystem:RegisterOnMemoirEventsChanged(self, self.OnMemoirEventsChanged)
  end
  self.GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if self.GlobalEventModule then
    self._BindIDUnlockConditionChanged = self.GlobalEventModule:RegisterUnlockConditionChange(self, self.OnUnlockConditionChanged)
  else
    _SP.Logger.LogWarn("[AffinityRedDot] OnInitialize GlobalEventModule is nil")
  end
  self.TextMaskModule = self:GetOtherSubModule("TextMask")
  if self.TextMaskModule then
    self._BindIDTextMaskStateChanged = self.TextMaskModule:RegisterTextMaskStateChanged(self, self.OnTextMaskStateChanged)
  else
    _SP.Logger.LogWarn("[AffinityRedDot] OnInitialize TextMaskModule is nil")
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self._BindIDNewCharacter = self.PlayerDetailDataModule:RegisterOnNewCharacter(self, self.OnNewCharacter)
  end
  self:BuildAndRefreshAll()
end

function s_CSM_A_AffinityRedDot:OnUnInitialize()
  if self.RedDotUIModule then
    for _, ConfigType in ipairs(AFFINITY_REDDOT_CONFIG_LIST) do
      self.RedDotUIModule:RemoveAllDynamicRedDot(ConfigType)
    end
    self.RedDotUIModule:RemoveAllDynamicRedDotIDData(RedDotClientConfigType.Affinity_MemoirEvent)
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if AffinitySystem then
    AffinitySystem:UnRegisterOnAllAffinityChanged(self._BindIDAllAffinityChanged)
    AffinitySystem:UnRegisterOnAffinityChanged(self._BindIDAffinityChanged)
    if AffinitySystem.UnRegisterOnRecvCoupleActionResult then
      AffinitySystem:UnRegisterOnRecvCoupleActionResult(self._BindIDCoupleActionResult)
    end
    if AffinitySystem.UnRegisterOnRecvAssignAssistantResult then
      AffinitySystem:UnRegisterOnRecvAssignAssistantResult(self._BindIDAssignAssistantResult)
    end
    if AffinitySystem.UnRegisterOnPostRecvAssignAssistantResult then
      AffinitySystem:UnRegisterOnPostRecvAssignAssistantResult(self._BindIDPostAssignAssistantResult)
    end
  end
  if self.PlayerDetailDataModule and self._BindIDNewCharacter then
    self.PlayerDetailDataModule:UnRegisterOnNewCharacter(self._BindIDNewCharacter)
  end
  if self.GlobalEventModule and self._BindIDUnlockConditionChanged then
    self.GlobalEventModule:UnregisterUnlockConditionChange(self._BindIDUnlockConditionChanged)
  end
  if self.TextMaskModule and self._BindIDTextMaskStateChanged then
    self.TextMaskModule:UnRegisterTextMaskStateChanged(self._BindIDTextMaskStateChanged)
  end
  local MemoirSystem = self.ParentSubModule and self.ParentSubModule.MemoirSystem
  if MemoirSystem and self._BindIDMemoirEventsChanged then
    MemoirSystem:UnRegisterOnMemoirEventsChanged(self._BindIDMemoirEventsChanged)
  end
  self._BindIDAllAffinityChanged = nil
  self._BindIDAffinityChanged = nil
  self._BindIDCoupleActionResult = nil
  self._BindIDAssignAssistantResult = nil
  self._BindIDPostAssignAssistantResult = nil
  self._BindIDNewCharacter = nil
  self._BindIDUnlockConditionChanged = nil
  self._BindIDTextMaskStateChanged = nil
  self._BindIDMemoirEventsChanged = nil
  self.PlayerDetailDataModule = nil
  self.GlobalEventModule = nil
  self.TextMaskModule = nil
  self.InviteModule = nil
  self.RedDotUIModule = nil
  self._ReadTextMaskRevealRedDotMap = {}
  self._MemoirEventDynamicIdMap = {}
  self._MemoirEventPresentRecords = {}
  self._NextMemoirEventDynamicId = 0
end

function s_CSM_A_AffinityRedDot:OnAllAffinityChanged()
  self:BuildAndRefreshAll()
end

function s_CSM_A_AffinityRedDot:OnUnlockConditionChanged(UnlockConditionID, bReached)
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if AffinitySystem then
    AffinitySystem:RefreshAffinityUnlockedState()
  end
  self:RefreshAllCharacterRedDots()
end

function s_CSM_A_AffinityRedDot:OnTextMaskStateChanged(MaskID, bRevealed)
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  local AffinityDataMap = AffinitySystem and AffinitySystem:GetAllAffinityDataMap()
  if not AffinityDataMap then
    return
  end
  for UniqueID, AffinityData in pairs(AffinityDataMap) do
    local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, AffinityData.CharacterID)
    if ConfigRow and tonumber(ConfigRow.RevealID) == MaskID then
      AffinitySystem:RefreshAffinityUnlockedState(AffinityData.CharacterID)
      self:BuildCharacterHierarchy(UniqueID)
      self:RefreshCharacterRedDot(UniqueID)
    end
  end
end

function s_CSM_A_AffinityRedDot:RefreshAllCharacterRedDots()
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  local AffinityDataMap = AffinitySystem and AffinitySystem:GetAllAffinityDataMap()
  if not AffinityDataMap then
    return
  end
  for UniqueID, _ in pairs(AffinityDataMap) do
    self:RefreshCharacterRedDot(UniqueID)
  end
end

function s_CSM_A_AffinityRedDot:OnAffinityChanged(UniqueID, CharacterID, UpdateType)
  self:BuildCharacterHierarchy(UniqueID)
  self:RefreshCharacterRedDot(UniqueID)
end

function s_CSM_A_AffinityRedDot:OnMemoirEventsChanged(CharacterUID)
  self:BuildCharacterHierarchy(CharacterUID)
  self:RefreshCharacterRedDot(CharacterUID)
end

function s_CSM_A_AffinityRedDot:OnRecvCoupleActionResult(CharacterUID, AnimationID, MemoirPhotoID)
  self:RefreshCharacterRedDot(CharacterUID)
end

function s_CSM_A_AffinityRedDot:OnRecvAssignAssistantResult(UniqueID, CharacterID, PositionID)
end

function s_CSM_A_AffinityRedDot:OnPostRecvAssignAssistantResult(AssistantNPCUIDMap)
  self:RefreshAssistantRedDot()
end

function s_CSM_A_AffinityRedDot:OnNewCharacter(InstID)
  if not InstID or InstID <= 0 or not self.PlayerDetailDataModule then
    return
  end
  local CharacterData = self.PlayerDetailDataModule:GetCharacterData(InstID)
  local CharID = CharacterData and CharacterData.character_id
  if not CharID or CharID <= 0 then
    return
  end
  local BaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharID)
  if not BaseInfo then
    return
  end
  if self.ParentSubModule then
    self.ParentSubModule:ReqAllAffinityInfo()
  end
end

function s_CSM_A_AffinityRedDot:BuildAndRefreshAll()
  if not self.RedDotUIModule then
    return
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    return
  end
  local AffinityDataMap = AffinitySystem:GetAllAffinityDataMap()
  if AffinityDataMap then
    for UniqueID, _ in pairs(AffinityDataMap) do
      self:BuildCharacterHierarchy(UniqueID)
      self:RefreshCharacterRedDot(UniqueID)
    end
  end
  self:BuildAssistantHierarchy()
  self:RefreshAssistantRedDot()
end

function s_CSM_A_AffinityRedDot:_CollectAssistantPositions()
  local Result = {}
  local P_AffinityAssistantPos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityAssistantPos)
  if not P_AffinityAssistantPos then
    return Result
  end
  for _, ConfigRow in pairs(P_AffinityAssistantPos) do
    if not ConfigRow.Temporary and ConfigRow.ID then
      Result[#Result + 1] = {
        PositionID = ConfigRow.ID,
        Floor = ConfigRow.Floor or 0
      }
    end
  end
  return Result
end

function s_CSM_A_AffinityRedDot:BuildAssistantHierarchy()
  if not self.RedDotUIModule then
    return
  end
  for _, Pos in ipairs(self:_CollectAssistantPositions()) do
    self:_BuildLink(RedDotClientConfigType.Affinity_AssistantFloor, Pos.Floor, RedDotClientConfigType.Affinity_AssistantSlot, Pos.PositionID)
  end
end

function s_CSM_A_AffinityRedDot:BuildCharacterHierarchy(UniqueID)
  if not (self.RedDotUIModule and UniqueID) or UniqueID <= 0 then
    return
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    return
  end
  local AffinityData = AffinitySystem:GetAffinityData(UniqueID)
  if not AffinityData then
    return
  end
  local CharID = AffinityData.CharacterID
  self:_BuildLink(RedDotClientConfigType.Affinity_Character, UniqueID, RedDotClientConfigType.Affinity_RewardTab, UniqueID)
  self:_BuildLink(RedDotClientConfigType.Affinity_BaseInfoTab, UniqueID, RedDotClientConfigType.Affinity_ImpressionItem, UniqueID)
  local RewardRows = self:_CollectRewardRows(CharID)
  for _, Row in ipairs(RewardRows) do
    self:_BuildLink(RedDotClientConfigType.Affinity_RewardTab, UniqueID, RedDotClientConfigType.Affinity_RewardItem, Row.ID)
  end
  self:_BuildMemoirAlbumLinks(UniqueID, CharID)
  self:_BuildLink(RedDotClientConfigType.Affinity_MemoirEntry, UniqueID, RedDotClientConfigType.Affinity_MemoirEvents, UniqueID)
  self:_BuildMemoirEventLinks(UniqueID)
  self:_BuildBizLeafChains(UniqueID, CharID, "UnlockIntel", RedDotClientConfigType.Affinity_IntelTab, RedDotClientConfigType.Affinity_IntelItem, nil, RedDotClientConfigType.Affinity_IntelVoiceTab)
  self:_BuildBizLeafChains(UniqueID, CharID, "UnlockVoices", RedDotClientConfigType.Affinity_VoiceTab, RedDotClientConfigType.Affinity_VoiceItem, nil, RedDotClientConfigType.Affinity_IntelVoiceTab)
  self:_BuildBizLeafChains(UniqueID, CharID, "UnlockAnimation", RedDotClientConfigType.Affinity_RomanticDateEntry, RedDotClientConfigType.Affinity_AnimationItem, self.CalcAnimationDynamicId)
  self:_BuildLink(RedDotClientConfigType.Affinity_Character, UniqueID, RedDotClientConfigType.Affinity_AppointmentEntry, UniqueID)
  local AppointmentList = self.ParentSubModule:GetAppointmentListByCharacterID(CharID)
  if AppointmentList then
    for _, Appointment in ipairs(AppointmentList) do
      if Appointment.ID then
        self:_BuildLink(RedDotClientConfigType.Affinity_AppointmentEntry, UniqueID, RedDotClientConfigType.Affinity_AppointmentItem, Appointment.ID)
      end
    end
  end
  self:_BuildLink(RedDotClientConfigType.Affinity_Character, UniqueID, RedDotClientConfigType.Affinity_InviteEntry, UniqueID)
  if self.InviteModule then
    local InviteLocationList = self.InviteModule:GetInviteLocationList(CharID)
    for _, Location in ipairs(InviteLocationList or {}) do
      local LocationDynamicID = self.InviteModule:GetInviteLocationRedDotDynamicID(CharID, Location.LocationID)
      if LocationDynamicID > 0 then
        self:_BuildLink(RedDotClientConfigType.Affinity_Character, UniqueID, RedDotClientConfigType.Affinity_InviteLocation, LocationDynamicID)
      end
    end
  end
  local TextMaskRevealNode = RedDotClientConfigType.Affinity_TextMaskReveal
  if TextMaskRevealNode then
    local BaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharID)
    local TextMaskID = BaseInfo and tonumber(BaseInfo.RevealID) or 0
    if TextMaskID > 0 and 0 == TextMaskID % 1 then
      self:_BuildLink(RedDotClientConfigType.Affinity_Character, UniqueID, TextMaskRevealNode, TextMaskID)
    end
  end
end

function s_CSM_A_AffinityRedDot:GetMemoirEventRedDotDynamicId(CharacterUID, RecordID)
  local PresentRecords = self._MemoirEventPresentRecords[CharacterUID]
  local DynamicIDs = self._MemoirEventDynamicIdMap[CharacterUID]
  return PresentRecords and PresentRecords[RecordID] and DynamicIDs and DynamicIDs[RecordID] or nil
end

function s_CSM_A_AffinityRedDot:_BuildMemoirEventLinks(CharacterUID)
  local MemoirSystem = self.ParentSubModule and self.ParentSubModule.MemoirSystem
  if not MemoirSystem then
    return
  end
  local DynamicIDs = self._MemoirEventDynamicIdMap[CharacterUID]
  if not DynamicIDs then
    DynamicIDs = {}
    self._MemoirEventDynamicIdMap[CharacterUID] = DynamicIDs
  end
  local OldPresentRecords = self._MemoirEventPresentRecords[CharacterUID] or {}
  local PresentRecords = {}
  for _, Event in ipairs(MemoirSystem:GetMemoirEventsByCharacterUID(CharacterUID) or {}) do
    local RecordID = Event.RecordID
    if RecordID and RecordID > 0 then
      local DynamicId = DynamicIDs[RecordID]
      if not DynamicId then
        self._NextMemoirEventDynamicId = self._NextMemoirEventDynamicId + 1
        DynamicId = self._NextMemoirEventDynamicId
        DynamicIDs[RecordID] = DynamicId
      end
      PresentRecords[RecordID] = true
      if not OldPresentRecords[RecordID] then
        self:_BuildLink(RedDotClientConfigType.Affinity_MemoirEvents, CharacterUID, RedDotClientConfigType.Affinity_MemoirEvent, DynamicId)
      end
    end
  end
  for RecordID in pairs(OldPresentRecords) do
    if not PresentRecords[RecordID] then
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_MemoirEvent, DynamicIDs[RecordID], false, "AffinityRedDot:MemoirEventRemoved")
    end
  end
  self._MemoirEventPresentRecords[CharacterUID] = PresentRecords
end

function s_CSM_A_AffinityRedDot:_BuildLink(ParentConfig, ParentDynamicId, ChildConfig, ChildDynamicId)
  self.RedDotUIModule:AddMultiLayerDynamicRedDotNode({
    {RedDotConfigType = ParentConfig, DynamicId = ParentDynamicId},
    {RedDotConfigType = ChildConfig, DynamicId = ChildDynamicId}
  })
end

function s_CSM_A_AffinityRedDot:_BuildBizLeafChains(UniqueID, CharID, UnlockFieldName, TabConfig, ItemConfig, DynamicIdTransform, ParentConfig)
  ParentConfig = ParentConfig or RedDotClientConfigType.Affinity_Character
  self:_BuildLink(ParentConfig, UniqueID, TabConfig, UniqueID)
  local AllIDs = self:_CollectConfiguredIDs(CharID, UnlockFieldName, nil)
  for _, ID in ipairs(AllIDs) do
    local LeafDynamicId = DynamicIdTransform and DynamicIdTransform(self, CharID, ID) or ID
    self:_BuildLink(TabConfig, UniqueID, ItemConfig, LeafDynamicId)
    if self.bRedDotDebugLog then
      _SP.Logger.LogFormat("[AffinityRedDot] _BuildBizLeafChains CharID:%d ItemConfig:%d RawID:%d LeafDynamicId:%d", CharID, ItemConfig, ID, LeafDynamicId)
    end
  end
end

function s_CSM_A_AffinityRedDot:RefreshCharacterRedDot(UniqueID)
  if not (self.RedDotUIModule and UniqueID) or UniqueID <= 0 then
    return
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    return
  end
  local AffinityData = AffinitySystem:GetAffinityData(UniqueID)
  if not AffinityData then
    return
  end
  if not self.ParentSubModule:IsCharacterAffinityUnlocked(AffinityData.CharacterID) then
    self:_ClearCharacterRedDots(AffinityData)
    return
  end
  self:_RefreshImpression(AffinityData)
  self:_RefreshReward(AffinityData)
  self:_RefreshIDTree(AffinityData, "UnlockIntel", AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadIntelIDs, RedDotClientConfigType.Affinity_IntelItem)
  self:_RefreshIDTree(AffinityData, "UnlockVoices", AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadVoiceIDs, RedDotClientConfigType.Affinity_VoiceItem)
  self:_RefreshAnimationTree(AffinityData)
  self:_RefreshMemoirPhotos(AffinityData)
  self:_RefreshMemoirEvents(AffinityData)
  self:_RefreshAppointment(AffinityData)
  self:_RefreshInviteRedDot(AffinityData)
  self:_RefreshTextMaskReveal(AffinityData)
  if self.bRedDotDebugLog then
    local function _DumpNode(ConfigType, DynamicId, Label)
      _SP.Logger.LogFormat("[AffinityRedDot-DEBUG] UniqueID:%d CharID:%d %s DynamicId=%d IsActive=%s", AffinityData.UniqueID, AffinityData.CharacterID, Label, DynamicId, tostring(self.RedDotUIModule:IsRedDotActive(ConfigType, DynamicId)))
    end
    
    _DumpNode(RedDotClientConfigType.Affinity_Character, AffinityData.UniqueID, "Affinity_Character")
    _DumpNode(RedDotClientConfigType.Affinity_ImpressionItem, AffinityData.UniqueID, "ImpressionItem")
    _DumpNode(RedDotClientConfigType.Affinity_BaseInfoTab, AffinityData.UniqueID, "BaseInfoTab")
    _DumpNode(RedDotClientConfigType.Affinity_RewardTab, AffinityData.UniqueID, "RewardTab")
    _DumpNode(RedDotClientConfigType.Affinity_IntelTab, AffinityData.UniqueID, "IntelTab")
    _DumpNode(RedDotClientConfigType.Affinity_VoiceTab, AffinityData.UniqueID, "VoiceTab")
    _DumpNode(RedDotClientConfigType.Affinity_MemoirEvents, AffinityData.UniqueID, "MemoirEvents")
    _DumpNode(RedDotClientConfigType.Affinity_RomanticDateEntry, AffinityData.UniqueID, "RomanticDateEntry")
    _DumpNode(RedDotClientConfigType.Affinity_MemoirEntry, AffinityData.UniqueID, "MemoirEntry")
    _DumpNode(RedDotClientConfigType.Affinity_AppointmentEntry, AffinityData.UniqueID, "AppointmentEntry")
    _DumpNode(RedDotClientConfigType.Affinity_InviteEntry, AffinityData.UniqueID, "InviteEntry")
    local TextMaskRevealNode = RedDotClientConfigType.Affinity_TextMaskReveal
    if TextMaskRevealNode then
      local BaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, AffinityData.CharacterID)
      local TextMaskID = BaseInfo and tonumber(BaseInfo.RevealID) or 0
      if TextMaskID > 0 and 0 == TextMaskID % 1 then
        _DumpNode(TextMaskRevealNode, TextMaskID, "TextMaskReveal")
      end
    end
  end
end

function s_CSM_A_AffinityRedDot:_ClearCharacterRedDots(AffinityData)
  local UniqueID = AffinityData.UniqueID
  local CharacterID = AffinityData.CharacterID
  self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_ImpressionItem, UniqueID, false, "AffinityRedDot:Locked")
  for _, Row in ipairs(self:_CollectRewardRows(CharacterID)) do
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_RewardItem, Row.ID, false, "AffinityRedDot:Locked")
  end
  self:_ClearIDTree(CharacterID, "UnlockIntel", RedDotClientConfigType.Affinity_IntelItem)
  self:_ClearIDTree(CharacterID, "UnlockVoices", RedDotClientConfigType.Affinity_VoiceItem)
  self:_ClearIDTree(CharacterID, "UnlockAnimation", RedDotClientConfigType.Affinity_AnimationItem, self.CalcAnimationDynamicId)
  local MemoirSystem = self.ParentSubModule and self.ParentSubModule.MemoirSystem
  local MemoirData = MemoirSystem and MemoirSystem:GetMemoirListByCharacterID(CharacterID)
  for _, Photo in ipairs(MemoirData and MemoirData.Photos or {}) do
    if Photo.ID and Photo.ID > 0 then
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_MemoirPhoto, Photo.ID, false, "AffinityRedDot:Locked")
    end
  end
  for RecordID in pairs(self._MemoirEventPresentRecords[UniqueID] or {}) do
    local DynamicId = self._MemoirEventDynamicIdMap[UniqueID][RecordID]
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_MemoirEvent, DynamicId, false, "AffinityRedDot:Locked")
  end
  local AppointmentList = self.ParentSubModule:GetAppointmentListByCharacterID(CharacterID)
  if AppointmentList then
    for _, Appointment in ipairs(AppointmentList) do
      if Appointment.ID then
        self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_AppointmentItem, Appointment.ID, false, "AffinityRedDot:Locked")
      end
    end
  end
  self:_ClearInviteRedDots(AffinityData)
  local TextMaskRevealNode = RedDotClientConfigType.Affinity_TextMaskReveal
  if TextMaskRevealNode then
    local BaseInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
    local TextMaskID = BaseInfo and tonumber(BaseInfo.RevealID) or 0
    if TextMaskID > 0 and 0 == TextMaskID % 1 then
      self.RedDotUIModule:SetRedDotActive(TextMaskRevealNode, TextMaskID, false, "AffinityRedDot:Locked")
    end
  end
end

function s_CSM_A_AffinityRedDot:_ClearIDTree(CharacterID, UnlockFieldName, ItemConfig, DynamicIdTransform)
  for _, ID in ipairs(self:_CollectConfiguredIDs(CharacterID, UnlockFieldName, nil)) do
    local LeafDynamicId = DynamicIdTransform and DynamicIdTransform(self, CharacterID, ID) or ID
    self.RedDotUIModule:SetRedDotActive(ItemConfig, LeafDynamicId, false, "AffinityRedDot:Locked")
    if DynamicIdTransform and LeafDynamicId ~= ID then
      self.RedDotUIModule:SetRedDotActive(ItemConfig, ID, false, "AffinityRedDot:LockedLegacy")
    end
  end
end

function s_CSM_A_AffinityRedDot:RefreshAssistantRedDot()
  if not self.RedDotUIModule then
    return
  end
  local AffinitySystem = self.ParentSubModule and self.ParentSubModule.AffinitySystem
  if not AffinitySystem then
    return
  end
  local Occupied = {}
  local AffinityDataMap = AffinitySystem:GetAllAffinityDataMap()
  if AffinityDataMap then
    for _, AffinityData in pairs(AffinityDataMap) do
      local Pos = AffinityData.AssistantPos
      if Pos and Pos > 0 then
        Occupied[Pos] = true
      end
    end
  end
  for _, Pos in ipairs(self:_CollectAssistantPositions()) do
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_AssistantSlot, Pos.PositionID, not Occupied[Pos.PositionID], "AffinityRedDot:Assistant")
  end
end

function s_CSM_A_AffinityRedDot:CalcAnimationDynamicId(CharacterID, AnimationID)
  if not (AnimationID and not (AnimationID <= 0) and CharacterID) or CharacterID <= 0 then
    return 0
  end
  if AnimationID >= REDDOT_ANIM_DYNAMICID_OFFSET * 10 then
    _SP.Logger.LogWarn("[AffinityRedDot] CalcAnimationDynamicId AnimationID:%d digits exceed offset, may collide!", AnimationID)
  end
  return CharacterID * REDDOT_ANIM_DYNAMICID_OFFSET + AnimationID
end

function s_CSM_A_AffinityRedDot:SetRedDotDebugLog(bEnable)
  self.bRedDotDebugLog = bEnable and true or false
  _SP.Logger.LogFormat("[AffinityRedDot] SetRedDotDebugLog bEnable:%s", tostring(self.bRedDotDebugLog))
end

function s_CSM_A_AffinityRedDot:_ToSet(Array)
  local Set = {}
  if Array then
    for _, V in pairs(Array) do
      Set[V] = true
    end
  end
  return Set
end

function s_CSM_A_AffinityRedDot:_CollectConfiguredIDs(CharacterID, UnlockFieldName, MaxLevel)
  local Result = {}
  local TableType = _SP.DataManager.DBConfig.TableType.P_AffinityLevel
  local AffinityLevelTable = _SP.DataManager:GetTable(TableType)
  if not AffinityLevelTable then
    _SP.Logger.LogWarn("[AffinityRedDot] _CollectConfiguredIDs AffinityLevelTable is nil, UnlockFieldName:%s", UnlockFieldName)
    return Result
  end
  for _, ConfigRow in pairs(AffinityLevelTable) do
    if ConfigRow.CharacterID == CharacterID and (nil == MaxLevel or MaxLevel >= ConfigRow.Level) then
      local UnlockList = ConfigRow[UnlockFieldName]
      if UnlockList then
        for _, ID in ipairs(UnlockList) do
          Result[#Result + 1] = ID
        end
      end
    end
  end
  return Result
end

function s_CSM_A_AffinityRedDot:_RefreshIDTree(AffinityData, UnlockFieldName, ReadIDs, ItemConfig, DynamicIdTransform)
  local UnlockedIDs = self:_CollectConfiguredIDs(AffinityData.CharacterID, UnlockFieldName, AffinityData.Level or 0)
  local ReadSet = self:_ToSet(ReadIDs)
  for _, ID in ipairs(UnlockedIDs) do
    local LeafDynamicId = DynamicIdTransform and DynamicIdTransform(self, AffinityData.CharacterID, ID) or ID
    self.RedDotUIModule:SetRedDotActive(ItemConfig, LeafDynamicId, not ReadSet[ID], "AffinityRedDot:Refresh")
    if DynamicIdTransform and LeafDynamicId ~= ID then
      self.RedDotUIModule:SetRedDotActive(ItemConfig, ID, false, "AffinityRedDot:CleanLegacy")
    end
    if self.bRedDotDebugLog then
      _SP.Logger.LogFormat("[AffinityRedDot] _RefreshIDTree CharID:%d ItemConfig:%d RawID:%d LeafDynamicId:%d bActive:%s", AffinityData.CharacterID, ItemConfig, ID, LeafDynamicId, tostring(not ReadSet[ID]))
    end
  end
end

function s_CSM_A_AffinityRedDot:_RefreshAnimationTree(AffinityData)
  local AnimationList = self.ParentSubModule:GetAnimationListByCharacterID(AffinityData.CharacterID)
  if not AnimationList then
    return
  end
  local CompletedSet = self:_ToSet(AffinityData.RedPointInfo and AffinityData.RedPointInfo.CompletedCoupleActionIDs)
  local FollowType = _SP.DataManager.DataEnumTypeConfig.RomanticDateInteractionType.Follow
  for _, AnimationData in ipairs(AnimationList) do
    if AnimationData.InteractionType ~= FollowType and AnimationData.bUnlock then
      local AnimationID = AnimationData.ID
      local LeafDynamicId = self.CalcAnimationDynamicId(self, AffinityData.CharacterID, AnimationID)
      local bActive = not CompletedSet[AnimationID]
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_AnimationItem, LeafDynamicId, bActive, "AffinityRedDot:Refresh")
      if LeafDynamicId ~= AnimationID then
        self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_AnimationItem, AnimationID, false, "AffinityRedDot:CleanLegacy")
      end
      if self.bRedDotDebugLog then
        _SP.Logger.LogFormat("[AffinityRedDot] _RefreshAnimationTree CharID:%d AnimationID:%d LeafDynamicId:%d bActive:%s", AffinityData.CharacterID, AnimationID, LeafDynamicId, tostring(bActive))
      end
    end
  end
end

function s_CSM_A_AffinityRedDot:_RefreshImpression(AffinityData)
  local RedPoint = AffinityData.RedPointInfo
  local ReadStage = RedPoint and RedPoint.ReadStage or 0
  local CurStage = AffinityData.Stage or 0
  self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_ImpressionItem, AffinityData.UniqueID, ReadStage < CurStage, "AffinityRedDot:Impression")
end

function s_CSM_A_AffinityRedDot:_CollectRewardRows(CharacterID)
  local Result = {}
  local P_AffinityLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_AffinityLevel)
  if not P_AffinityLevel then
    return Result
  end
  for _, ConfigRow in pairs(P_AffinityLevel) do
    if ConfigRow.CharacterID == CharacterID and ConfigRow.Reward and ConfigRow.ID then
      Result[#Result + 1] = {
        ID = ConfigRow.ID,
        Level = ConfigRow.Level or 0
      }
    end
  end
  return Result
end

function s_CSM_A_AffinityRedDot:_RefreshReward(AffinityData)
  local ClaimedLevel = AffinityData.ClaimedRewardLevel or 0
  local CurLevel = AffinityData.Level or 0
  local RewardRows = self:_CollectRewardRows(AffinityData.CharacterID)
  for _, Row in ipairs(RewardRows) do
    local bClaimable = CurLevel >= Row.Level and ClaimedLevel < Row.Level
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_RewardItem, Row.ID, bClaimable, "AffinityRedDot:Reward")
  end
end

function s_CSM_A_AffinityRedDot:_RefreshMemoirPhotos(AffinityData)
  local RedPoint = AffinityData.RedPointInfo
  local ReadSet = self:_ToSet(RedPoint and RedPoint.ReadMemoirPhotos)
  local MemoirSystem = self.ParentSubModule and self.ParentSubModule.MemoirSystem
  local MemoirData = MemoirSystem and MemoirSystem:GetMemoirListByCharacterID(AffinityData.CharacterID)
  for _, Photo in ipairs(MemoirData and MemoirData.Photos or {}) do
    if Photo.ID and Photo.ID > 0 then
      local bUnread = Photo.bUnlock == true and not ReadSet[Photo.ID]
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_MemoirPhoto, Photo.ID, bUnread, "AffinityRedDot:MemoirPhoto")
    end
  end
end

function s_CSM_A_AffinityRedDot:_BuildMemoirAlbumLinks(CharacterUID, CharacterID)
  if not self.RedDotUIModule then
    return
  end
  self:_BuildLink(RedDotClientConfigType.Affinity_MemoirEntry, CharacterUID, RedDotClientConfigType.Affinity_MemoirAlbum, CharacterUID)
  local MemoirSystem = self.ParentSubModule and self.ParentSubModule.MemoirSystem
  local MemoirData = MemoirSystem and MemoirSystem:GetMemoirListByCharacterID(CharacterID)
  for _, Photo in ipairs(MemoirData and MemoirData.Photos or {}) do
    if Photo.ID and Photo.ID > 0 then
      self:_BuildLink(RedDotClientConfigType.Affinity_MemoirAlbum, CharacterUID, RedDotClientConfigType.Affinity_MemoirPhoto, Photo.ID)
    end
  end
end

function s_CSM_A_AffinityRedDot:_RefreshMemoirEvents(AffinityData)
  local ReadIDs = AffinityData.RedPointInfo and AffinityData.RedPointInfo.ReadMemoirEvents
  local ReadSet = self:_ToSet(ReadIDs)
  local CharacterUID = AffinityData.UniqueID
  local DynamicIDs = self._MemoirEventDynamicIdMap[CharacterUID] or {}
  for RecordID in pairs(self._MemoirEventPresentRecords[CharacterUID] or {}) do
    local bUnread = not ReadSet[RecordID]
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_MemoirEvent, DynamicIDs[RecordID], bUnread, "AffinityRedDot:MemoirEvent")
    if self.bRedDotDebugLog then
      _SP.Logger.LogFormat("[AffinityRedDot] _RefreshMemoirEvents CharacterUID:%d RecordID:%d DynamicId:%d bUnread:%s", CharacterUID, RecordID, DynamicIDs[RecordID], tostring(bUnread))
    end
  end
end

function s_CSM_A_AffinityRedDot:_RefreshAppointment(AffinityData)
  local AppointmentList = self.ParentSubModule:GetAppointmentListByCharacterID(AffinityData.CharacterID)
  if not AppointmentList then
    return
  end
  for _, Appointment in ipairs(AppointmentList) do
    if Appointment.ID then
      local bUnread = false
      if not Appointment.bDisplayOnly then
        bUnread = Appointment.bUnlock and not Appointment.bRead
      end
      if Appointment.DateTaskIDList and #Appointment.DateTaskIDList > 0 then
        _SP.Logger.LogFormat("[AffinityRedDot] _RefreshAppointment AppointmentID:%d bUnlock:%s CurrentLevel:%d UnlockLevel:%d bRead:%s bComplete:%s bUnread:%s", Appointment.ID, tostring(Appointment.bUnlock), AffinityData.Level or 0, Appointment.UnlockAffinityLevel or 0, tostring(Appointment.bRead), tostring(Appointment.bComplete), tostring(bUnread))
      end
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_AppointmentItem, Appointment.ID, bUnread, "AffinityRedDot:Appointment")
    end
  end
end

function s_CSM_A_AffinityRedDot:_RefreshInviteRedDot(AffinityData)
  if not self.InviteModule then
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteEntry, AffinityData.UniqueID, false, "AffinityRedDot:InviteUnavailable")
    return
  end
  local LocationList = self.InviteModule:GetInviteLocationList(AffinityData.CharacterID)
  local bAnyUnreadLocation = false
  for _, Location in ipairs(LocationList or {}) do
    local LocationDynamicID = self.InviteModule:GetInviteLocationRedDotDynamicID(AffinityData.CharacterID, Location.LocationID)
    if LocationDynamicID > 0 then
      local bUnread = false
      if Location.IsUnlocked and #self.InviteModule:GetInviteRedDotScenarioIDs(AffinityData.CharacterID, Location.LocationID) > 0 and not self.InviteModule:IsInviteLocationRead(AffinityData.CharacterID, Location.LocationID) then
        bUnread = true
        bAnyUnreadLocation = true
      end
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteLocation, LocationDynamicID, bUnread, "AffinityRedDot:InviteLocation")
    end
  end
  self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteEntry, AffinityData.UniqueID, bAnyUnreadLocation, "AffinityRedDot:InviteEntry")
end

function s_CSM_A_AffinityRedDot:_ClearInviteRedDots(AffinityData)
  if not self.InviteModule then
    self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteEntry, AffinityData.UniqueID, false, "AffinityRedDot:InviteUnavailable")
    return
  end
  local LocationList = self.InviteModule:GetInviteLocationList(AffinityData.CharacterID)
  for _, Location in ipairs(LocationList or {}) do
    local LocationDynamicID = self.InviteModule:GetInviteLocationRedDotDynamicID(AffinityData.CharacterID, Location.LocationID)
    if LocationDynamicID > 0 then
      self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteLocation, LocationDynamicID, false, "AffinityRedDot:InviteLocationLocked")
    end
  end
  self.RedDotUIModule:SetRedDotActive(RedDotClientConfigType.Affinity_InviteEntry, AffinityData.UniqueID, false, "AffinityRedDot:InviteEntryLocked")
end

function s_CSM_A_AffinityRedDot:_RefreshTextMaskReveal(AffinityData)
  local RedDotConfigType = RedDotClientConfigType.Affinity_TextMaskReveal
  if not RedDotConfigType then
    return
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, AffinityData.CharacterID)
  local RevealID = ConfigRow and tonumber(ConfigRow.RevealID) or 0
  if RevealID <= 0 or 0 ~= RevealID % 1 then
    return
  end
  local bUnread = RevealID > 0 and self.ParentSubModule:IsCharacterAffinityRevealable(AffinityData.CharacterID) and not self:IsCharacterAffinityRevealRedDotRead(AffinityData.CharacterID, RevealID)
  self.RedDotUIModule:SetRedDotActive(RedDotConfigType, RevealID, bUnread, "AffinityRedDot:TextMaskReveal")
end

function s_CSM_A_AffinityRedDot:_IsValidTextMaskRevealRedDot(CharacterID, TextMaskID)
  if type(CharacterID) ~= "number" or CharacterID <= 0 or 0 ~= CharacterID % 1 or type(TextMaskID) ~= "number" or TextMaskID <= 0 or 0 ~= TextMaskID % 1 then
    return false
  end
  local ConfigRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_AffinityCharacterBaseInfo, CharacterID)
  return nil ~= ConfigRow and tonumber(ConfigRow.RevealID) == TextMaskID
end

function s_CSM_A_AffinityRedDot:IsCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID)
  if not self:_IsValidTextMaskRevealRedDot(CharacterID, TextMaskID) then
    return false
  end
  local CharacterReadMap = self._ReadTextMaskRevealRedDotMap[CharacterID]
  return nil ~= CharacterReadMap and true == CharacterReadMap[TextMaskID]
end

function s_CSM_A_AffinityRedDot:MarkCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID)
  if not (self:_IsValidTextMaskRevealRedDot(CharacterID, TextMaskID) and self.ParentSubModule:IsCharacterAffinityRevealable(CharacterID)) or self:IsCharacterAffinityRevealRedDotRead(CharacterID, TextMaskID) then
    return false
  end
  local CharacterReadMap = self._ReadTextMaskRevealRedDotMap[CharacterID]
  if not CharacterReadMap then
    CharacterReadMap = {}
    self._ReadTextMaskRevealRedDotMap[CharacterID] = CharacterReadMap
  end
  CharacterReadMap[TextMaskID] = true
  local AffinitySystem = self.ParentSubModule.AffinitySystem
  local AffinityData = AffinitySystem and AffinitySystem:GetAffinityDataByCharacterID(CharacterID)
  if AffinityData then
    self:RefreshCharacterRedDot(AffinityData.UniqueID)
  end
  return true
end

return s_CSM_A_AffinityRedDot
