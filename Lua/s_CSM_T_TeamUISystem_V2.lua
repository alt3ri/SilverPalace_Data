local characterdata = require("Module.CommonSubModule.SubModule_PlayerDetailData.ModuleSystem.Utils.CharacterData")
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_CSM_T_TeamUISystem_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local MODEL_LOADING_LOCK_TIMEOUT = 60

function s_CSM_T_TeamUISystem_V2:OnConstruct(waitingList)
  self.PreviewTeamID = 1
  self.PositionID = 0
  self.InstID = 0
  self.bIsSingle = false
  self.ChageName = false
  self.selectedInstIDs = {}
  self.usedNumbers = {}
  self.TmpTeamType = 0
  self.TmpTeamID = 0
  self.TmpTeamData = {}
  self.SortData = {}
  self.SingleClose = false
  self.AudioIdTab = {
    14282,
    14280,
    14279,
    14278,
    14281
  }
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  local CharacterIDTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  if not CharacterIDTable then
    _SP.Logger.Log("s_CSM_T_TeamUISystem_V2 : CharacterIDTable is nil")
  else
    self.CharacterID2AudioEventIDMap = {}
    for _, v in pairs(CharacterIDTable) do
      if v.JoinTeamAudioID and v.JoinTeamAudioID > 0 then
        self.CharacterID2AudioEventIDMap[v.ID] = v.JoinTeamAudioID
        _SP.AudioUtil.LoadAudioEventAssetAsync(v.JoinTeamAudioID)
      end
    end
  end
  self.IsFirstActive = true
  self._bModelLoadingLocked = false
  self._ModelLoadingLockDeadline = 0
  self._bWaitOpenShowModel = false
  self.TeamLayer = self.ParentSubModule.SubModuleConfig.TeamLayerEnum.TeamShow
end

function s_CSM_T_TeamUISystem_V2:OnInitialize(waitingList)
  self.ChageName = false
  self.OnEventRefreshPanel = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventTeamLayerChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventRefreshTeamName = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventButtonStateChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnEventCharacterMultiple = _SP.DeclarationUtil.LuaDelegate()
  self.OnEventCoreTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitTeamMultiple = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPlayExitTeamAimation = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCloseSingleUI = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventModelLoadingStateChange = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2 : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2 : TeamDataSystem is nil")
    return
  end
  self.PlayerDetailSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2 : PlayerDetailSystem is nil")
    return
  end
  self.GemDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("GemData")
  if not self.GemDataSystem then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2 : GemDataSystem is nil")
    return
  end
  self.BagDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2 : BagDataSystem is nil")
    return
  end
  self.OnTeamDataChangeHandle = self.TeamDataSystem:RegisterOnTeamDataChange(self, self.OnTeamDataChange)
  self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamChange(self, self.OnActiveTeamChange)
  self.OnCharacterChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnCharacterChange)
  self.OnTmpTeamDataChangeHandle = self.TeamDataSystem:RegisterTmpTeamChange(self, self.OnTmpTeamDataChange)
  self._bNetReconnecting = false
  self._NetHandler_DisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnNetDisConnected)
  self._NetHandler_Reconnecting = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, self, self._OnNetDisConnected)
  self._NetHandler_Established = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnNetEstablished)
  self.TeamDataSystem:RegisterCharacterCreateEvt()
  self.PreviewTeamID = self.TeamDataSystem:GetCurrentTeamID()
  self:InitSortInfo()
  self.ParentSubModule.SendChangeTeamMsg = false
  self.IsFirstActive = true
  if not self.ShowRoleHandle then
    self.ShowRoleHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnTeamCharacterReady, self, self.OnTeamCharacterReady)
  end
end

function s_CSM_T_TeamUISystem_V2:OnTeamCharacterReady()
  self:_SetModelLoadingLock(false)
end

function s_CSM_T_TeamUISystem_V2:PrepareOpenShow()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:HideForModelLoading(PreviewTeamInfo.Characters)
  end
  self._bWaitOpenShowModel = self._bModelLoadingLocked
end

function s_CSM_T_TeamUISystem_V2:IsWaitingOpenShowModel()
  return self._bWaitOpenShowModel == true
end

function s_CSM_T_TeamUISystem_V2:PlayOpenShow()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:HideForModelLoading(PreviewTeamInfo.Characters)
  end
  self:RefreshSelectedCharacterIDs()
  self.OnEventRefreshPanel:Broadcast()
  if not PreviewTeamInfo then
    return
  end
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewOpenShow(PreviewTeamInfo.Characters)
end

function s_CSM_T_TeamUISystem_V2:OnGetElementTypeData(ElementType)
  local characterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if characterElementTable then
    for _, v in pairs(characterElementTable) do
      if v.ID == ElementType then
        return v
      end
    end
    _SP.Logger.LogCfgError("C_CharacterElementTable", ElementType, nil, "s_CSM_T_TeamUISystem_V2:OnGetElementTypeData(): C_CharacterElementTable is nil ElementType: " .. ElementType)
    return nil
  else
    _SP.Logger.LogCfgError("C_CharacterElementTable", nil, nil, "s_CSM_T_TeamUISystem_V2:OnGetElementTypeData(): characterElementTable is nil")
    return
  end
end

function s_CSM_T_TeamUISystem_V2:OnGetIdentityTypeData(IdentityType)
  local identityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  if identityTable then
    for _, v in pairs(identityTable) do
      if v.ID == IdentityType then
        return v
      end
    end
    _SP.Logger.LogCfgError("C_IdentityTable", IdentityType, nil, "s_CSM_T_TeamUISystem_V2:OnGetIdentityTypeData(): identityTable is nil IdentityTable: " .. IdentityType)
    return IdentityType
  else
    _SP.Logger.LogCfgError("C_IdentityTable", nil, nil, "s_CSM_T_TeamUISystem_V2:OnGetIdentityTypeData(): identityTable is nil")
    return
  end
end

function s_CSM_T_TeamUISystem_V2:GetPlayerCustomCharacterName(InstID)
  if not self.PlayerDetailDataModule or not self.PlayerDetailSystem then
    return nil
  end
  local CharacterID = self.PlayerDetailSystem:GetCharacterIDByInstID(InstID, true)
  if CharacterID ~= self.PlayerDetailDataModule:GetCurrentMainCharacterID() then
    return nil
  end
  local CustomName = _SP.NetWork:GetMainRoleName()
  if _SP.SPUtil.IsNullOrEmpty(CustomName) then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2:GetPlayerCustomCharacterName: main role name is empty, InstID = %s", tostring(InstID))
    return nil
  end
  return CustomName
end

function s_CSM_T_TeamUISystem_V2:GetAverageTeamLevel()
  local CharacterNum = 0
  local SumOfLevel = 0
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local curTeamInfo = self:GetPreviewTeamInfo()
    if curTeamInfo and curTeamInfo.Characters then
      for _, inst_id in pairs(curTeamInfo.Characters) do
        SumOfLevel = SumOfLevel + PlayerDetailDataModule:GetCharacterLevel(inst_id)
        CharacterNum = CharacterNum + 1
      end
    end
  end
  if 0 == CharacterNum then
    return -1
  end
  return SumOfLevel // CharacterNum
end

function s_CSM_T_TeamUISystem_V2:OnUnInitialize()
  if self.TeamDataSystem then
    self.TeamDataSystem:UnRegisterOnTeamDataChange(self.OnTeamDataChangeHandle)
    self.TeamDataSystem:UnRegisterOnActiveTeamChange(self.OnActiveTeamChangeHandle)
    self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnCharacterChangeHandle)
    self.TeamDataSystem:UnRegisterTmpTeamChange(self.OnTmpTeamDataChangeHandle)
  end
  if self._NetHandler_DisConnected then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandler_DisConnected)
    self._NetHandler_DisConnected = nil
  end
  if self._NetHandler_Reconnecting then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandler_Reconnecting)
    self._NetHandler_Reconnecting = nil
  end
  if self._NetHandler_Established then
    _SP.NetWork:UnRegisterNetHandler(self._NetHandler_Established)
    self._NetHandler_Established = nil
  end
  self._bNetReconnecting = false
  self:ClearTmpTeamWaitingListHandle()
  self:_SetModelLoadingLock(false)
  for _, audioEventID in pairs(self.CharacterID2AudioEventIDMap) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioEventID)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  self.TmpTeamType = 0
  self.TmpTeamID = 0
  self.TmpTeamData = {}
  if self.ShowRoleHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ShowRoleHandle)
    self.ShowRoleHandle = nil
  end
end

function s_CSM_T_TeamUISystem_V2:OnCoreTick(DeltaTime)
  if self.OnEventCoreTick then
    self.OnEventCoreTick:Broadcast(DeltaTime)
  end
  if self._bModelLoadingLocked then
    self._ModelLoadingLockDeadline = self._ModelLoadingLockDeadline - (DeltaTime or 0)
    if self._ModelLoadingLockDeadline <= 0 then
      _SP.Logger.LogWarn("s_CSM_T_TeamUISystem_V2: ModelLoadingLocked OverTime (%s s), Force Unlock", tostring(MODEL_LOADING_LOCK_TIMEOUT))
      self:OnTeamCharacterReady()
    end
  end
end

function s_CSM_T_TeamUISystem_V2:OnLeaveTeam()
  self.ParentSubModule:TryExitSystem()
end

function s_CSM_T_TeamUISystem_V2:_OnNetDisConnected()
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:_OnNetDisConnected")
  self._bNetReconnecting = true
end

function s_CSM_T_TeamUISystem_V2:_OnNetEstablished()
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:_OnNetEstablished")
  self._bNetReconnecting = false
  self.ParentSubModule.SendChangeTeamMsg = false
  if self:IsTmpTeam() then
    self.TeamDataSystem:QueryTmpTeam(self.TmpTeamType, {
      self.TmpTeamID
    })
  end
end

function s_CSM_T_TeamUISystem_V2:OnTeamDataChange(result)
  self.ParentSubModule.SendChangeTeamMsg = false
  if self._bNetReconnecting then
    return
  end
  if self.ParentSubModule.IsBattle then
    return
  end
  if not self.ParentSubModule.bFadeInAnimationEnd then
    return
  end
  if self:IsTmpTeam() then
    return
  end
  if 0 ~= result then
    self:_SetModelLoadingLock(false)
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:OnTeamDataChange")
  self:RefreshShowTeam(self.ChageName)
  self:OnClickSingleCloseNew()
  self:ConsumePendingAudioEvent()
end

function s_CSM_T_TeamUISystem_V2:CloseSingleUI()
  if self.SingleClose then
    self.SingleClose = false
    if self.bIsSingle then
      self.OnCloseSingleUI:Broadcast()
    end
  end
end

function s_CSM_T_TeamUISystem_V2:OnActiveTeamChange()
  self.ParentSubModule.SendChangeTeamMsg = false
  if self._bNetReconnecting then
    return
  end
  if self.ParentSubModule.IsBattle then
    return
  end
  if self:IsTmpTeam() then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:OnActiveTeamChange")
  self:RefreshSelectedCharacterIDs()
  self.OnEventRefreshPanel:Broadcast()
end

function s_CSM_T_TeamUISystem_V2:OnCharacterChange(bSwitchTeam)
  self.ParentSubModule.SendChangeTeamMsg = false
  if self._bNetReconnecting then
    return
  end
  if self.ParentSubModule.IsBattle then
    return
  end
  if self.ParentSubModule.bCloseUI then
    return
  end
  if self:IsTmpTeam() then
    return
  end
  local switchTeam = bSwitchTeam or false
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:OnCharacterChange")
  self:RefreshSelectedCharacterIDs()
  if not self.bIsSingle and (nil == switchTeam or false == switchTeam) and not self.ChageName then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, true)
  end
  if self.ChageName then
    self.ChageName = false
  end
  self.OnEventRefreshPanel:Broadcast()
end

function s_CSM_T_TeamUISystem_V2:OnExitTeam()
end

function s_CSM_T_TeamUISystem_V2:OnRealExitTeam()
  self.ParentSubModule:DeActiveWait()
end

function s_CSM_T_TeamUISystem_V2:OnTmpTeamDataChange()
  self:ClearTmpTeamWaitingListHandle()
  if self._bNetReconnecting then
    return
  end
  if self.ParentSubModule.IsBattle then
    return
  end
  if not self.ParentSubModule.bFadeInAnimationEnd then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:OnTmpTeamDataChange")
  self:RefreshShowTeam()
  self:OnClickSingleCloseNew()
  self:ConsumePendingAudioEvent()
end

function s_CSM_T_TeamUISystem_V2:TryInitTeamByCurrentTeam()
  if not self.IsFirstActive then
    return
  end
  self.IsFirstActive = false
  if self.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON and self.TmpTeamData and self.TmpTeamData.DungeonID then
    local TmpTeamInfo = self:GetTmpTeamInfo()
    if TmpTeamInfo and self:CheckTeamIsEmpty(TmpTeamInfo.Characters) then
      local bInit, characters = self:NeedInitCharactersByCurrentTeam(self.TmpTeamData.DungeonID)
      if bInit then
        self.TeamDataSystem:SetTeamCharacterIDList(self.PreviewTeamID, characters, self.TmpTeamType)
      else
      end
    end
  end
end

function s_CSM_T_TeamUISystem_V2:NeedInitCharactersByCurrentTeam(dungeonID)
  local RepeatableDungeonsTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, dungeonID)
  if not RepeatableDungeonsTable or not RepeatableDungeonsTable.DungeonTypeID then
    return false, nil
  end
  local DungeonsTypeTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, RepeatableDungeonsTable.DungeonTypeID)
  if not DungeonsTypeTable or not DungeonsTypeTable.DungeonTeamType then
    return false, nil
  end
  if DungeonsTypeTable.DungeonTeamType ~= _SP.DataManager.DataEnumTypeConfig.DungeonTeamType.WorldDungeon then
    return false, nil
  end
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailModule then
    return false, nil
  end
  local characterList = PlayerDetailModule:GetCurrentTeamList()
  return true, characterList
end

function s_CSM_T_TeamUISystem_V2:CheckTeamIsEmpty(characterList)
  for slot, character_id in pairs(characterList) do
    if 0 ~= character_id then
      return false
    end
  end
  return true
end

function s_CSM_T_TeamUISystem_V2:MakeTeamInfoViewData(TeamID, TeamData)
  local TeamName = TeamData and TeamData.name or ""
  if _SP.SPUtil.IsNullOrEmpty(TeamName) then
    local teamTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010100010)
    TeamName = table.concat({
      teamTrans,
      " ",
      TeamID
    })
  end
  return {
    TeamID = TeamID,
    TeamName = TeamName,
    Characters = TeamData and TeamData.characters or {}
  }
end

function s_CSM_T_TeamUISystem_V2:GetAllTeamInfoList()
  local AllTeamInfoList = {}
  local AllTeamList = self.TeamDataSystem:GetAllTeamList()
  for TeamID, TeamData in pairs(AllTeamList) do
    AllTeamInfoList[#AllTeamInfoList + 1] = self:MakeTeamInfoViewData(TeamID, TeamData)
  end
  table.sort(AllTeamInfoList, function(a, b)
    return a.TeamID < b.TeamID
  end)
  return AllTeamInfoList
end

function s_CSM_T_TeamUISystem_V2:GetTeamCount()
  local Count = 0
  for _ in pairs(self.TeamDataSystem:GetAllTeamList()) do
    Count = Count + 1
  end
  return Count
end

function s_CSM_T_TeamUISystem_V2:GetTeamInfoByID(TeamID)
  local TeamData = self.TeamDataSystem:GetTeamConst(TeamID)
  if not TeamData then
    return nil
  end
  return self:MakeTeamInfoViewData(TeamID, TeamData)
end

function s_CSM_T_TeamUISystem_V2:GetTmpTeamInfo()
  local TmpTeamData = self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, self.TmpTeamID)
  if not TmpTeamData then
    return nil
  end
  return {
    TeamID = TmpTeamData.team_src,
    TeamName = TmpTeamData.name,
    Characters = TmpTeamData.characters
  }
end

function s_CSM_T_TeamUISystem_V2:GetCurrentTeamID()
  return self.TeamDataSystem:GetCurrentTeamID()
end

function s_CSM_T_TeamUISystem_V2:_BuildCharacterGemInfo(curGemInfo, CharactersBySlot)
  local CharacterGemInfo = {}
  if not curGemInfo then
    return CharacterGemInfo
  end
  CharactersBySlot = CharactersBySlot or {}
  for k, v in ipairs(curGemInfo) do
    CharacterGemInfo[k] = {}
    CharacterGemInfo[k].CharacterID = CharactersBySlot[k] or 0
    CharacterGemInfo[k].GemSlotInfo = {}
    CharacterGemInfo[k].GemSlotInvalidNum = 0
    for k2, v2 in ipairs(v) do
      local GemData = self:_getGemData(v2.GemID)
      local hasGem = v2.GemState ~= _SP.MsgEnum.EnmGemState.EMPTY
      local canUse = v2.GemState == _SP.MsgEnum.EnmGemState.VALID
      if v2.GemState == _SP.MsgEnum.EnmGemState.INVALID then
        CharacterGemInfo[k].GemSlotInvalidNum = CharacterGemInfo[k].GemSlotInvalidNum + 1
      end
      CharacterGemInfo[k].GemSlotInfo[k2] = {
        hasGem = hasGem,
        canUse = canUse,
        GemData = GemData
      }
    end
  end
  return CharacterGemInfo
end

function s_CSM_T_TeamUISystem_V2:GetPreviewTeamGemInfo()
  if self:IsTmpTeam() then
    local TmpTeamData = self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, self.TmpTeamID)
    local CharactersBySlot = TmpTeamData and TmpTeamData.characters or {}
    local curGemInfo = self.GemDataSystem:GetTeamGemDataConst_Tmp(self.TmpTeamID, self.TmpTeamType)
    return self:_BuildCharacterGemInfo(curGemInfo, CharactersBySlot)
  else
    local TeamData = self.TeamDataSystem:GetTeamConst(self.PreviewTeamID)
    local CharactersBySlot = TeamData and TeamData.characters or {}
    local curGemInfo = self.GemDataSystem:GetTeamGemDataConst(self.PreviewTeamID)
    return self:_BuildCharacterGemInfo(curGemInfo, CharactersBySlot)
  end
end

function s_CSM_T_TeamUISystem_V2:GetPresetTeamGemInfo()
  if self.bIsSingle then
    local TempTeamInfo = self:GetPreviewTeamInfoDeepCopy()
    if not TempTeamInfo then
      return {}
    end
    local CharactersBySlot = TempTeamInfo.Characters or {}
    CharactersBySlot[self.PositionID] = self.InstID
    local curGemInfo = self.GemDataSystem:GenerateTempTeamGemsBySingle(self.PreviewTeamID, self.PositionID, self.InstID, self.TmpTeamType)
    return self:_BuildCharacterGemInfo(curGemInfo, CharactersBySlot)
  else
    local newInstIDs = {
      0,
      0,
      0,
      0
    }
    for inst_id, t_position in pairs(self.selectedInstIDs) do
      newInstIDs[t_position] = inst_id
    end
    local curGemInfo = self.GemDataSystem:GenerateTempTeamGemsByList(self.PreviewTeamID, newInstIDs, self.TmpTeamType)
    return self:_BuildCharacterGemInfo(curGemInfo, newInstIDs)
  end
end

function s_CSM_T_TeamUISystem_V2:GetGemIsInvalidList()
  local TempGemInvalidList = {}
  local curTeamGemInfo = self:GetPresetTeamGemInfo()
  if self.bIsSingle then
    if self:_checkGemInfoCharacterID() then
      curTeamGemInfo = self:GetTeamGemInfoWithoutSelected()
    elseif self:_checkSelectedCharacterInTeam() then
      return TempGemInvalidList
    end
  end
  for i = 1, #curTeamGemInfo do
    local PresetTeamGemInfo = curTeamGemInfo[i]
    local newCharacterID = PresetTeamGemInfo.CharacterID
    if PresetTeamGemInfo.GemSlotInvalidNum <= 0 then
      newCharacterID = 0
    end
    if 0 ~= newCharacterID then
      TempGemInvalidList[#TempGemInvalidList + 1] = newCharacterID
    end
  end
  return TempGemInvalidList
end

function s_CSM_T_TeamUISystem_V2:_checkGemInfoCharacterID()
  local PreviewGemInfo = self:GetPreviewTeamGemInfo()
  return PreviewGemInfo[self.PositionID] and self.InstID == PreviewGemInfo[self.PositionID].CharacterID
end

function s_CSM_T_TeamUISystem_V2:_checkSelectedCharacterInTeam()
  local PreviewGemInfo = self:GetPreviewTeamGemInfo()
  for _, v in pairs(PreviewGemInfo) do
    if v.CharacterID == self.InstID then
      return true
    end
  end
  return false
end

function s_CSM_T_TeamUISystem_V2:GetTeamGemInfoWithoutSelected()
  local TempTeamInfo = self:GetPreviewTeamInfoDeepCopy()
  if not TempTeamInfo then
    return {}
  end
  TempTeamInfo.Characters[self.PositionID] = 0
  local curGemInfo = self.GemDataSystem:GenerateTempTeamGemsBySingle(self.PreviewTeamID, self.PositionID, 0, self.TmpTeamType)
  return self:_BuildCharacterGemInfo(curGemInfo, TempTeamInfo.Characters)
end

function s_CSM_T_TeamUISystem_V2:_getGemData(GemID)
  if 0 == GemID then
    return {}
  end
  local AllGemList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if not AllGemList[tonumber(GemID)] then
    return {}
  end
  return AllGemList[tonumber(GemID)]
end

function s_CSM_T_TeamUISystem_V2:GetGemIconPath(GemID)
  local ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  if ItemUITable and ItemUITable[tonumber(GemID)] then
    local curItemUIInfo = ItemUITable[tonumber(GemID)]
    return curItemUIInfo
  end
  return nil
end

function s_CSM_T_TeamUISystem_V2:GetPreviewTeamInfo()
  local PreviewTeamInfo
  if self:IsTmpTeam() then
    PreviewTeamInfo = self:GetTmpTeamInfo()
  else
    PreviewTeamInfo = self:GetTeamInfoByID(self.PreviewTeamID)
  end
  return PreviewTeamInfo
end

function s_CSM_T_TeamUISystem_V2:GetPreviewTeamInfoDeepCopy()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo then
    return nil
  end
  local DeepCopyTeamInfo = {}
  _SP.DeepCopyTable(PreviewTeamInfo, DeepCopyTeamInfo)
  return DeepCopyTeamInfo
end

function s_CSM_T_TeamUISystem_V2:GetAllCharacterList()
  local characterList = self.PlayerDetailSystem:GetCharacterList()
  local hasFilter = false
  hasFilter, characterList = self:CharacterListFilter(characterList)
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    local preSortedCharacters = self:sortCharacters(characterList, PreviewTeamInfo.Characters)
    local sortedCharacters = self:CharacterListSort(preSortedCharacters)
    return hasFilter, sortedCharacters
  else
    local preSortedCharacters = self:sortCharacters(characterList, {})
    local sortedCharacters = self:CharacterListSort(preSortedCharacters)
    return hasFilter, sortedCharacters
  end
end

function s_CSM_T_TeamUISystem_V2:CharacterListFilter(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule and PlayerDetailDataModule:HasCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team) then
    local filterFunc
    if not self:IsTmpTeam() then
      filterFunc = PlayerDetailDataModule:MakeCharacterFilter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.PreviewTeamID)
    else
      filterFunc = PlayerDetailDataModule:MakeCharacterFilter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {
        self.PreviewTeamID
      }, self.TmpTeamType)
    end
    local newCharacterList = {}
    for characterID, characterData in pairs(characterList) do
      if filterFunc(characterData) then
        newCharacterList[characterID] = characterData
      end
    end
    return true, newCharacterList
  end
  return false, characterList
end

function s_CSM_T_TeamUISystem_V2:CharacterListSort(characterList)
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortFunc
    if not self:IsTmpTeam() then
      sortFunc = PlayerDetailDataModule:MakeCharacterSorter(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.PreviewTeamID)
    else
      sortFunc = PlayerDetailDataModule:MakeCharacterSorter_TmpTeam(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, {
        self.PreviewTeamID
      }, self.TmpTeamType)
    end
    if sortFunc then
      table.sort(characterList, function(a, b)
        return sortFunc(a.data, b.data)
      end)
    end
  end
  return characterList
end

function s_CSM_T_TeamUISystem_V2:sortCharacters(Characters, TeamCharacters)
  local sortedCharacters = {}
  for position, characterID in pairs(TeamCharacters) do
    if Characters[characterID] then
      table.insert(sortedCharacters, {
        characterID = characterID,
        data = Characters[characterID],
        inTeam = true,
        position = position
      })
    end
  end
  for characterID, characterData in pairs(Characters) do
    local isInTeam = false
    for _, teamChar in ipairs(sortedCharacters) do
      if teamChar.characterID == characterID then
        isInTeam = true
        break
      end
    end
    if not isInTeam then
      table.insert(sortedCharacters, {
        characterID = characterID,
        data = characterData,
        inTeam = false,
        position = -1
      })
    end
  end
  return sortedCharacters
end

function s_CSM_T_TeamUISystem_V2:SetIsSingle(bIsSingle)
  self.bIsSingle = bIsSingle
end

function s_CSM_T_TeamUISystem_V2:OnClickCharacter(InstID)
  if self.bIsSingle then
    self:OnChangeCharacterSingle(InstID)
    self:GetSubModuleOtherSystem("TeamCharacterManager"):SetFocusCharacter(InstID)
  else
    self:OnChangeCharacterMulti(InstID)
    local tempTeamPreview = {}
    for inst_id, t_position in pairs(self.selectedInstIDs) do
      tempTeamPreview[t_position] = inst_id
    end
  end
end

function s_CSM_T_TeamUISystem_V2:ShowToast(Tips)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010600045)
  args.isNotShowClose = true
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function s_CSM_T_TeamUISystem_V2:OnClickPosition(PositionID)
  self.PositionID = PositionID
  local InstID = 0
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo and PreviewTeamInfo.Characters[PositionID] then
    InstID = PreviewTeamInfo.Characters[PositionID]
  end
  self:OnChangeCharacterSingle(InstID)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):FocusOnSlot(PositionID)
end

function s_CSM_T_TeamUISystem_V2:OnChangeCharacterSingle(InstID)
  self.InstID = InstID
  self.TextType = self.SubModuleConfig.TextEnum.Null
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo then
    return
  end
  local positionCharacterID = PreviewTeamInfo.Characters[self.PositionID]
  if 0 == positionCharacterID then
    if 0 ~= InstID then
      local bIsInTeam = false
      for k, v in pairs(PreviewTeamInfo.Characters) do
        if v == InstID then
          bIsInTeam = true
        end
      end
      if bIsInTeam then
        self.TextType = self.SubModuleConfig.TextEnum.Change
      else
        self.TextType = self.SubModuleConfig.TextEnum.Join
      end
    else
      self.TextType = self.SubModuleConfig.TextEnum.Null
    end
  elseif positionCharacterID == InstID then
    self.TextType = self.SubModuleConfig.TextEnum.Quite
  else
    self.TextType = self.SubModuleConfig.TextEnum.Change
  end
  self.OnEventButtonStateChange:ExecuteIfBind()
end

function s_CSM_T_TeamUISystem_V2:OnClickSingleSave()
  self.SingleClose = true
  if self.TextType == self.SubModuleConfig.TextEnum.Join then
    local tips = self.TeamDataSystem:SetTeamCharacterID(self.PreviewTeamID, self.PositionID, self.InstID, self.TmpTeamType)
    if nil ~= tips and "Success" == tips then
      self.SingleClose = true
      self.ParentSubModule.SendChangeTeamMsg = true
    else
      self.SingleClose = false
      self.ParentSubModule.SendChangeTeamMsg = false
    end
    self:PushPendingAudioEvent(self.CharacterID2AudioEventIDMap[self.PlayerDetailDataModule:GetCharacterIDByInstID(self.InstID)])
  elseif self.TextType == self.SubModuleConfig.TextEnum.Change then
    local tips = self.TeamDataSystem:SetTeamCharacterID(self.PreviewTeamID, self.PositionID, self.InstID, self.TmpTeamType)
    if nil ~= tips and "Success" == tips then
      self.SingleClose = true
      self.ParentSubModule.SendChangeTeamMsg = true
    else
      self.SingleClose = false
      self.ParentSubModule.SendChangeTeamMsg = false
    end
    self:PushPendingAudioEvent(self.CharacterID2AudioEventIDMap[self.PlayerDetailDataModule:GetCharacterIDByInstID(self.InstID)])
  elseif self.TextType == self.SubModuleConfig.TextEnum.Quite then
    local tips = self.TeamDataSystem:SetTeamCharacterID(self.PreviewTeamID, self.PositionID, 0, self.TmpTeamType)
    if nil ~= tips and "Success" == tips then
      self.SingleClose = true
      self.ParentSubModule.SendChangeTeamMsg = true
    else
      self.SingleClose = false
      self.ParentSubModule.SendChangeTeamMsg = false
    end
  end
  if self.SingleClose == false then
    self.OnCloseSingleUI:Broadcast()
    self:OnClickSingleClose()
  end
end

function s_CSM_T_TeamUISystem_V2:OnClickSingleClose()
  self:RefreshShowTeam(true)
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewBackShow(PreviewTeamInfo.Characters)
  end
  self:GetSubModuleOtherSystem("TeamCharacterManager"):ExitFocus()
end

function s_CSM_T_TeamUISystem_V2:OnClickSingleCloseNew()
  if self.bIsSingle and not self.ChageName then
    local PreviewTeamInfo = self:GetPreviewTeamInfo()
    if PreviewTeamInfo then
      self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewBackShow(PreviewTeamInfo.Characters)
    end
    self:GetSubModuleOtherSystem("TeamCharacterManager"):ExitFocus()
  end
  self:CloseSingleUI()
end

local maxSelection = 4

function s_CSM_T_TeamUISystem_V2:OnChangeCharacterMulti(InstID)
  if _SP.SPUtil.CountTableNum(self.selectedInstIDs) >= maxSelection and not self.selectedInstIDs[InstID] then
    local tips = _SP.MultiLanguageManager:GetLanguageTransData(1010800015)
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidget(tips)
    return
  end
  if self.selectedInstIDs[InstID] then
    local num = self.selectedInstIDs[InstID]
    self.selectedInstIDs[InstID] = nil
    self.usedNumbers[num] = false
  else
    local num = 1
    while self.usedNumbers[num] do
      num = num + 1
    end
    self.selectedInstIDs[InstID] = num
    self.usedNumbers[num] = true
  end
  self.OnEventCharacterMultiple:ExecuteIfBind()
end

function s_CSM_T_TeamUISystem_V2:OnClickMultiSave()
  local SlotToID = {}
  local InstIDs = {}
  for InstID, SlotIndex in pairs(self.selectedInstIDs) do
    SlotToID[SlotIndex] = InstID
  end
  for SlotIndex = 1, self.TeamDataSystem.MaxTeamMember do
    InstIDs[SlotIndex] = SlotToID[SlotIndex] or 0
  end
  local ret = self.TeamDataSystem:SetTeamCharacterIDList(self.PreviewTeamID, InstIDs, self.TmpTeamType)
  if not ret then
    self:RefreshShowTeam(true)
    local PreviewTeamInfo = self:GetPreviewTeamInfo()
    if PreviewTeamInfo then
      self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(PreviewTeamInfo.Characters, true)
    end
  else
    self.ParentSubModule.SendChangeTeamMsg = true
  end
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self.ParentSubModule.SendChangeTeamMsg = false
  end
  return true
end

function s_CSM_T_TeamUISystem_V2:OnClickMultiClose()
  self:RefreshShowTeam(true)
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(PreviewTeamInfo.Characters, true)
  end
end

function s_CSM_T_TeamUISystem_V2:SetTeamName(TeamName, TeamID)
  if self:IsTmpTeam() then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:SetTeamName  TeamName : ", TeamName)
  self.ChageName = true
  self.TeamDataSystem:ChangeTeamName(TeamID and TeamID or self.PreviewTeamID, TeamName)
end

function s_CSM_T_TeamUISystem_V2:QuickSwitchTeam(Index)
  if self:IsTmpTeam() then
    return
  end
  self.PreviewTeamID = self.PreviewTeamID + Index
  local MaxTeamNum = self:GetTeamCount()
  if self.PreviewTeamID < 1 then
    self.PreviewTeamID = MaxTeamNum
  elseif MaxTeamNum < self.PreviewTeamID then
    self.PreviewTeamID = 1
  end
  self:RefreshShowTeam(true)
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(PreviewTeamInfo.Characters, false)
  end
end

function s_CSM_T_TeamUISystem_V2:ChangePreviewTeam(TeamID)
  if self:IsTmpTeam() then
    return
  end
  if self.PreviewTeamID == TeamID then
    return
  end
  self.PreviewTeamID = TeamID
  self:RefreshShowTeam(true)
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(PreviewTeamInfo.Characters, false)
  end
end

function s_CSM_T_TeamUISystem_V2:_HasModelToLoad(CharaList)
  if not CharaList then
    local PreviewTeamInfo = self:GetPreviewTeamInfo()
    CharaList = PreviewTeamInfo and PreviewTeamInfo.Characters
  end
  if not CharaList then
    return false
  end
  for _, InstID in pairs(CharaList) do
    if InstID and 0 ~= InstID then
      return true
    end
  end
  return false
end

function s_CSM_T_TeamUISystem_V2:HideForModelLoading(CharaList)
  local bHasModel = self:_HasModelToLoad(CharaList)
  self:_SetModelLoadingLock(bHasModel)
end

function s_CSM_T_TeamUISystem_V2:IsModelLoading()
  return self._bModelLoadingLocked == true
end

function s_CSM_T_TeamUISystem_V2:_SetModelLoadingLock(bLock)
  if bLock then
    self._ModelLoadingLockDeadline = MODEL_LOADING_LOCK_TIMEOUT
    if self._bModelLoadingLocked then
      return
    end
    self._bModelLoadingLocked = true
  else
    if not self._bModelLoadingLocked then
      return
    end
    self._bModelLoadingLocked = false
    self._bWaitOpenShowModel = false
    self._ModelLoadingLockDeadline = 0
  end
  if self.OnEventModelLoadingStateChange then
    self.OnEventModelLoadingStateChange:Broadcast(self._bModelLoadingLocked)
  end
end

function s_CSM_T_TeamUISystem_V2:EnableTeam()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo or 0 == _SP.SPUtil.CountTableNum(PreviewTeamInfo.Characters) then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800014)
    return false
  end
  self.ParentSubModule.SendChangeTeamMsg = true
  self.TeamDataSystem:TrySwitchTeam(self.PreviewTeamID)
  return true
end

function s_CSM_T_TeamUISystem_V2:RefreshShowTeam(bSkipModelLoad)
  self:RefreshSelectedCharacterIDs()
  self.OnEventRefreshPanel:Broadcast()
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo then
    return
  end
  if not self.bIsSingle and not bSkipModelLoad and PreviewTeamInfo.Characters then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(PreviewTeamInfo.Characters, true)
  end
end

function s_CSM_T_TeamUISystem_V2:RefreshSelectedCharacterIDs()
  self.selectedInstIDs = {}
  self.usedNumbers = {}
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if not PreviewTeamInfo then
    return
  end
  local Characters = PreviewTeamInfo.Characters
  for k, InstID in pairs(Characters) do
    if 0 ~= InstID then
      self.usedNumbers[k] = true
      self.selectedInstIDs[InstID] = k
    end
  end
end

function s_CSM_T_TeamUISystem_V2:PushPendingAudioEvent(audioEventID)
  if not audioEventID then
    self.pendingAudioEventID = nil
    return
  end
  self.pendingAudioEventID = audioEventID
end

function s_CSM_T_TeamUISystem_V2:ConsumePendingAudioEvent()
  if self.pendingAudioEventID then
    _SP.AudioUtil.PlayAudioAt2DSync(self.pendingAudioEventID)
    self.pendingAudioEventID = nil
  end
end

function s_CSM_T_TeamUISystem_V2:OnRequestExitTeam()
  self.ParentSubModule:TryExitSystem()
end

function s_CSM_T_TeamUISystem_V2:OnCharFilterChange()
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:OnCharFilterChange")
  self:RefreshSelectedCharacterIDs()
  if self.bIsSingle then
    local PreviewTeamInfo = self:GetPreviewTeamInfo()
    if not PreviewTeamInfo then
      return
    end
    local InstID = PreviewTeamInfo.Characters[self.PositionID]
    self:OnChangeCharacterSingle(InstID)
    if 0 ~= InstID then
      self:GetSubModuleOtherSystem("TeamCharacterManager"):SetFocusCharacter(InstID)
    else
      self:GetSubModuleOtherSystem("TeamCharacterManager"):SetFocusCharacter(0)
    end
  end
end

function s_CSM_T_TeamUISystem_V2:ResetCharacterFilterAndSort()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending)
  end
end

function s_CSM_T_TeamUISystem_V2:InitSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortType, sortOrder = PlayerDetailDataModule:GetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    self.SortData = {
      sortType = sortType or _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      sortOrder = sortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
    }
  end
end

function s_CSM_T_TeamUISystem_V2:SaveSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.SortData.sortType, self.SortData.sortOrder)
  end
end

function s_CSM_T_TeamUISystem_V2:ActiveCharacterShow()
  self.ParentSubModule.NotBack2DungeonSystem = true
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {
    InstID = self.InstID
  }, "Server")
end

function s_CSM_T_TeamUISystem_V2:UnloadSequence()
  _SP.Logger.Log("s_CSM_T_TeamUISystem_V2:UnloadSequence begin")
  self.ParentSubModule:UnloadSequence()
end

function s_CSM_T_TeamUISystem_V2:SetInBattle()
  self.ParentSubModule:SetIsBattle(true)
end

function s_CSM_T_TeamUISystem_V2:RequestTmpTeamInfoOnSystemFunctionLoad(Params, WaitingList)
  local SwitchParamTable = Params and Params.LoadParams and Params.LoadParams.TmpTeamShow
  if not SwitchParamTable or _SP.SPUtil.CountTableNum(SwitchParamTable) <= 0 then
    return
  end
  local TmpTeamType = SwitchParamTable.TmpTeamType or 0
  if TmpTeamType <= 0 then
    return
  end
  self.TmpTeamType = TmpTeamType
  self.TmpTeamID = SwitchParamTable.TmpTeamID
  self.TmpTeamData = SwitchParamTable.TmpTeamData
  if self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, self.TmpTeamID) ~= nil then
    self:ClearTmpTeamWaitingListHandle()
    return
  end
  if self.TmpTeamWaitingListHandle then
    return
  end
  if WaitingList then
    self.TmpTeamWaitingListHandle = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("RequestTmpTeamInfo"))
    _SP.Logger.LogFormat("s_CSM_T_TeamUISystem_V2:RequestTmpTeamInfoOnSystemFunctionLoad RegisterWaitingList, TmpTeamType=%s, TmpTeamID=%s", tostring(TmpTeamType), tostring(self.TmpTeamID))
  end
  self.TeamDataSystem:QueryTmpTeam(self.TmpTeamType, {
    self.TmpTeamID
  })
end

function s_CSM_T_TeamUISystem_V2:ClearTmpTeamWaitingListHandle()
  if self.TmpTeamWaitingListHandle then
    self.TmpTeamWaitingListHandle:OnWaitingOver()
    self.TmpTeamWaitingListHandle = nil
    _SP.Logger.LogWithGFrameNumber("s_CSM_T_TeamUISystem_V2:ClearTmpTeamWaitingListHandle OnWaitingOver")
  end
end

function s_CSM_T_TeamUISystem_V2:IsTmpTeam()
  return self.TmpTeamType > 0
end

function s_CSM_T_TeamUISystem_V2:CheckTmpTeamCanEnter()
  return self.TeamDataSystem:CheckCanEnterDungeon(self.TmpTeamType, {
    self.TmpTeamID
  })
end

function s_CSM_T_TeamUISystem_V2:ChangeTeamLayer(teamLayer)
  if self.TeamLayer == teamLayer then
    return
  end
  local preTeamLayer = self.TeamLayer
  self.TeamLayer = teamLayer
  self.OnEventTeamLayerChange:Broadcast(preTeamLayer)
  self.OnEventButtonStateChange:ExecuteIfBind()
end

function s_CSM_T_TeamUISystem_V2:ReturnToPreLayer()
  if self.TeamLayer == self.SubModuleConfig.TeamLayerEnum.TeamShow then
    return
  end
  local preTeamLayer = self.TeamLayer
  if preTeamLayer == self.SubModuleConfig.TeamLayerEnum.TeamList_SelectList then
    self.TeamLayer = self.SubModuleConfig.TeamLayerEnum.TeamList
  elseif preTeamLayer == self.SubModuleConfig.TeamLayerEnum.TeamList then
    self.TeamLayer = self.SubModuleConfig.TeamLayerEnum.TeamShow
  elseif preTeamLayer == self.SubModuleConfig.TeamLayerEnum.SelectList then
    self.TeamLayer = self.SubModuleConfig.TeamLayerEnum.TeamShow
  else
    self.TeamLayer = self.SubModuleConfig.TeamLayerEnum.TeamShow
  end
  self.OnEventTeamLayerChange:Broadcast(preTeamLayer)
  self.OnEventButtonStateChange:ExecuteIfBind()
end

return s_CSM_T_TeamUISystem_V2
