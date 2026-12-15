local characterdata = require("Module.CommonSubModule.SubModule_PlayerDetailData.ModuleSystem.Utils.CharacterData")
local s_CSM_T_TeamUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_T_TeamUISystem:OnConstruct(waitingList)
  self.AllTeamInfo = {}
  self.TmpTeamInfo = {}
  self.CurrentTeamID = 1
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
  self.TeamGemInfo = {}
  self.PresetTeamGemInfo = {}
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
    _SP.Logger.Log("s_CSM_T_TeamUISystem : CharacterIDTable is nil")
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
  self.bNeedTmpModelReload = false
end

function s_CSM_T_TeamUISystem:OnInitialize(waitingList)
  self.ChageName = false
  self.OnEventRefreshPanel = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventRefreshTeamName = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEventButtonTextChange = _SP.DeclarationUtil.LuaDelegate()
  self.OnEventCharacterMultiple = _SP.DeclarationUtil.LuaDelegate()
  self.OnEventCoreTick = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnExitTeamMultiple = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnPlayExitTeamAimation = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnCloseSingleUI = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_T_TeamUISystem : TeamDataSystem is nil")
    return
  end
  self.PlayerDetailSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.PlayerDetailSystem then
    _SP.Logger.LogWarn("c_UMG_Team_Select_Main_PC : PlayerDetailSystem is nil")
    return
  end
  self.GemDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("GemData")
  if not self.GemDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : GemDataSystem is nil")
    return
  end
  self.BagDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("BagData")
  if not self.BagDataSystem then
    _SP.Logger.LogWarn("s_CSM_G_GemUISystem : BagDataSystem is nil")
    return
  end
  self.OnTeamDataChangeHandle = self.TeamDataSystem:RegisterOnTeamDataChange(self, self.OnTeamDataChange)
  self.OnActiveTeamChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamChange(self, self.OnActiveTeamChange)
  self.OnCharacterChangeHandle = self.TeamDataSystem:RegisterOnActiveTeamCharacterChange(self, self.OnCharacterChange)
  self.OnTeamReconnectedHandle = self.TeamDataSystem:RegisterOnTeamReconnected(self, self.OnTeamReconnected)
  self.OnTmpTeamDataChangeHandle = self.TeamDataSystem:RegisterTmpTeamChange(self, self.OnTmpTeamDataChange)
  self.TeamDataSystem:RegisterCharacterCreateEvt()
  self.PreviewTeamID = self.TeamDataSystem:GetCurrentTeamID()
  self:RefReshTeamInfo()
  self:InitSortInfo()
  self.ParentSubModule.SendChangeTeamMsg = false
end

function s_CSM_T_TeamUISystem:PlayOpenShow()
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewOpenShow(self:GetPreviewTeamInfo().Characters)
end

function s_CSM_T_TeamUISystem:TryReloadTmpModelOnShown()
  if not self.bNeedTmpModelReload then
    return
  end
  self.bNeedTmpModelReload = false
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, true)
end

function s_CSM_T_TeamUISystem:GetCharacterHeadIcon(characterID)
  return _SP.UIManager.UIIconManager:GetCharacterCardIcon(characterID)
end

function s_CSM_T_TeamUISystem:GetCharacterRareBg(rareType)
  return _SP.UIManager.UIIconManager:OnGetItemBgPath(_SP.DataManager.DataEnumTypeConfig.ItemBgType.Mid_2K, tonumber(rareType))
end

function s_CSM_T_TeamUISystem:OnGetElementTypeData(ElementType)
  local characterElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  if characterElementTable then
    for _, v in pairs(characterElementTable) do
      if v.ID == ElementType then
        return v
      end
    end
    _SP.Logger.LogCfgError("C_CharacterElementTable", ElementType, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): C_CharacterElementTable is nil ElementType: " .. ElementType)
    return nil
  else
    _SP.Logger.LogCfgError("C_CharacterElementTable", nil, nil, "s_CSM_T_TeamUISystem:OnGetElementTypeData(): characterElementTable is nil")
    return
  end
end

function s_CSM_T_TeamUISystem:OnGetIdentityTypeData(IdentityType)
  local identityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  if identityTable then
    for _, v in pairs(identityTable) do
      if v.ID == IdentityType then
        return v
      end
    end
    _SP.Logger.LogCfgError("C_IdentityTable", IdentityType, nil, "s_CSM_T_TeamUISystem:OnGetIdentityTypeData(): identityTable is nil IdentityTable: " .. IdentityType)
    return IdentityType
  else
    _SP.Logger.LogCfgError("C_IdentityTable", nil, nil, "s_CSM_T_TeamUISystem:OnGetIdentityTypeData(): identityTable is nil")
    return
  end
end

function s_CSM_T_TeamUISystem:OnGetIconByElementType(ElementType)
  local elementData = self:OnGetElementTypeData(ElementType)
  return elementData.ElementIcon
end

function s_CSM_T_TeamUISystem:OnGetIconByIdentityType(IdentityType)
  local IdentityData = self:OnGetIdentityTypeData(IdentityType)
  return IdentityData.IconPath
end

function s_CSM_T_TeamUISystem:GetAverageTeamLevel()
  local CharacterNum = 0
  local SumOfLevel = 0
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local curTeamInfo = self:GetPreviewTeamInfo()
    if curTeamInfo and curTeamInfo.Characters then
      for _, inst_id in pairs(curTeamInfo.Characters) do
        if 0 ~= inst_id then
          SumOfLevel = SumOfLevel + PlayerDetailDataModule:GetCharacterLevel(inst_id)
        end
        CharacterNum = CharacterNum + 1
      end
    end
  end
  if 0 == CharacterNum then
    return -1
  end
  return SumOfLevel // CharacterNum
end

function s_CSM_T_TeamUISystem:OnUnInitialize()
  self.TeamDataSystem:UnRegisterOnTeamDataChange(self.OnTeamDataChangeHandle)
  self.TeamDataSystem:UnRegisterOnActiveTeamChange(self.OnActiveTeamChangeHandle)
  self.TeamDataSystem:UnRegisterOnActiveTeamCharacterChange(self.OnCharacterChangeHandle)
  self.TeamDataSystem:UnRegisterOnTeamReconnected(self.OnTeamReconnectedHandle)
  self.TeamDataSystem:UnRegisterTmpTeamChange(self.OnTmpTeamDataChangeHandle)
  for _, audioEventID in pairs(self.CharacterID2AudioEventIDMap) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioEventID)
  end
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
  self.TmpTeamType = 0
  self.TmpTeamID = 0
  self.TmpTeamData = {}
end

function s_CSM_T_TeamUISystem:OnCoreTick(DeltaTime)
  if self.OnEventCoreTick then
    self.OnEventCoreTick:Broadcast(DeltaTime)
  end
end

function s_CSM_T_TeamUISystem:OnLeaveTeam()
  self.ParentSubModule:TryExitSystem()
end

function s_CSM_T_TeamUISystem:OnTeamReconnected()
  self.ParentSubModule.SendChangeTeamMsg = false
end

function s_CSM_T_TeamUISystem:OnTeamDataChange(result)
  self.ParentSubModule.SendChangeTeamMsg = false
  if self.ParentSubModule.IsBattle then
    return
  end
  if self:IsTmpTeam() then
    return
  end
  if 0 ~= result then
    self:ShowLoadingBtns(true)
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem:OnTeamDataChange")
  self:RefReshTeamInfo()
  self:RefreshShowTeam(self.ChageName)
  self:OnClickSingleCloseNew()
  self:ConsumePendingAudioEvent()
end

function s_CSM_T_TeamUISystem:CloseSingleUI()
  if self.SingleClose then
    self.SingleClose = false
    if self.bIsSingle then
      self.OnCloseSingleUI:Broadcast()
    end
  end
end

function s_CSM_T_TeamUISystem:OnActiveTeamChange()
  self.ParentSubModule.SendChangeTeamMsg = false
  if self.ParentSubModule.IsBattle then
    return
  end
  if self:IsTmpTeam() then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem:OnActiveTeamChange")
  self:RefReshTeamInfo()
  self:RefreshSelectedCharacterIDs()
  self.OnEventRefreshPanel:Broadcast()
end

function s_CSM_T_TeamUISystem:OnCharacterChange(bSwitchTeam)
  self.ParentSubModule.SendChangeTeamMsg = false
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
  _SP.Logger.Log("s_CSM_T_TeamUISystem:OnCharacterChange")
  self:RefReshTeamInfo()
  self:RefreshSelectedCharacterIDs()
  if not self.bIsSingle and (nil == switchTeam or false == switchTeam) and not self.ChageName then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, true)
  end
  if self.ChageName then
    self.ChageName = false
  end
  self.OnEventRefreshPanel:Broadcast()
end

function s_CSM_T_TeamUISystem:OnExitTeam()
end

function s_CSM_T_TeamUISystem:OnRealExitTeam()
  self.ParentSubModule:DeActiveWait()
end

function s_CSM_T_TeamUISystem:OnTmpTeamDataChange()
  if self.ParentSubModule.IsBattle then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem:OnTmpTeamDataChange")
  self:RefReshTmpTeamInfo()
  self:RefreshShowTeam()
  self:OnClickSingleCloseNew()
  self:ConsumePendingAudioEvent()
end

function s_CSM_T_TeamUISystem:RefReshTmpTeamInfo()
  local TmpTeamInfo = self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, self.TmpTeamID)
  if not TmpTeamInfo then
    return
  end
  if TmpTeamInfo.team_type == self.TmpTeamType and TmpTeamInfo.team_src == self.TmpTeamID then
    self.TmpTeamInfo = {
      TeamID = TmpTeamInfo.team_src,
      TeamName = TmpTeamInfo.name,
      Characters = TmpTeamInfo.characters
    }
  end
  if self.IsFirstActive then
    self:TryInitTeamByCurrentTeam()
    self.IsFirstActive = false
  end
  self:RefreshTmpTeamGemInfo()
end

function s_CSM_T_TeamUISystem:TryInitTeamByCurrentTeam()
  if self.TmpTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_DUNGEON and self.TmpTeamData and self.TmpTeamData.DungeonID and self:CheckTeamIsEmpty(self.TmpTeamInfo.Characters) then
    local bInit, characters = self:NeedInitCharactersByCurrentTeam(self.TmpTeamData.DungeonID)
    if bInit then
      self:ShowLoadingBtns(false)
      self.TeamDataSystem:SetTeamCharacterIDList(self.PreviewTeamID, characters, self.TmpTeamType)
    else
      self:HideForModelLoading()
    end
  end
end

function s_CSM_T_TeamUISystem:NeedInitCharactersByCurrentTeam(dungeonID)
  local RepeatableDungeonsTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, dungeonID)
  if not RepeatableDungeonsTable or not RepeatableDungeonsTable.DungeonTypeID then
    return false, nil
  end
  local RepeatableDungeonsTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DungeonsTypeTable, RepeatableDungeonsTable.DungeonTypeID)
  if not RepeatableDungeonsTable or not RepeatableDungeonsTable.DungeonTeamType then
    return false, nil
  end
  if RepeatableDungeonsTable.DungeonTeamType ~= _SP.DataManager.DataEnumTypeConfig.DungeonTeamType.WorldDungeon then
    return false, nil
  end
  local PlayerDetailModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailModule then
    return false, nil
  end
  local characterList = PlayerDetailModule:GetCurrentTeamList()
  return true, characterList
end

function s_CSM_T_TeamUISystem:CheckTeamIsEmpty(characterList)
  for slot, character_id in pairs(characterList) do
    if 0 ~= character_id then
      return false
    end
  end
  return true
end

function s_CSM_T_TeamUISystem:RefReshTeamInfo()
  self.AllTeamInfo = {}
  local AllTeamList = self.TeamDataSystem:GetAllTeamList()
  for i, v in pairs(AllTeamList) do
    local name = v.name
    if _SP.SPUtil.IsNullOrEmpty(name) then
      local teamTrans = _SP.MultiLanguageManager:GetLanguageTransData(1010100010)
      name = table.concat({
        teamTrans,
        " ",
        i
      })
    end
    self.AllTeamInfo[#self.AllTeamInfo + 1] = {
      TeamID = i,
      TeamName = name,
      Characters = v.characters
    }
  end
  self.CurrentTeamID = self.TeamDataSystem:GetCurrentTeamID()
  self:RefreshTeamGemInfo()
end

function s_CSM_T_TeamUISystem:GetPreviewTeamGemInfo()
  if self:IsTmpTeam() then
    return self.TmpTeamGemInfo
  else
    return self.TeamGemInfo[self.PreviewTeamID]
  end
end

function s_CSM_T_TeamUISystem:RefreshTmpTeamGemInfo()
  self.TmpTeamGemInfo = self:RefreshSingleTeamGemInfo(self.TmpTeamID, self.TmpTeamInfo)
end

function s_CSM_T_TeamUISystem:RefreshTeamGemInfo()
  self.TeamGemInfo = {}
  for k, v in ipairs(self.AllTeamInfo) do
    self.TeamGemInfo[v.TeamID] = self:RefreshSingleTeamGemInfo(v.TeamID, v)
  end
end

function s_CSM_T_TeamUISystem:RefreshSingleTeamGemInfo(teamID, teamInfo)
  local curGemInfo = {}
  if self:IsTmpTeam() then
    curGemInfo = self.GemDataSystem:GetTeamGemDataConst_Tmp(teamID, self.TmpTeamType)
  else
    curGemInfo = self.GemDataSystem:GetTeamGemDataConst(teamID)
  end
  local CharacterGemInfo = {}
  for k, v in ipairs(curGemInfo) do
    CharacterGemInfo[k] = {}
    CharacterGemInfo[k].CharacterID = teamInfo.Characters[k]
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

function s_CSM_T_TeamUISystem:GetPresetTeamGemInfo()
  return self.PresetTeamGemInfo
end

function s_CSM_T_TeamUISystem:RefreshTempTeamInfoSingle()
  local newInstID = self.InstID
  local TempTeamInfo = self:GetPreviewTeamInfoDeepCopy()
  TempTeamInfo.Characters[self.PositionID] = newInstID
  self.PresetTeamGemInfo = self:RefreshPresetTeamGemInfoSingle(self.PreviewTeamID, TempTeamInfo, newInstID)
end

function s_CSM_T_TeamUISystem:RefreshTempTeamInfoMultiple()
  local newInstIDs = {
    0,
    0,
    0,
    0
  }
  for inst_id, t_position in pairs(self.selectedInstIDs) do
    newInstIDs[t_position] = inst_id
  end
  self.PresetTeamGemInfo = self:RefreshPresetTeamGemInfoMultiple(self.PreviewTeamID, newInstIDs)
end

function s_CSM_T_TeamUISystem:RefreshPresetTeamGemInfoSingle(teamID, teamInfo, newInstID)
  local curGemInfo = self.GemDataSystem:GenerateTempTeamGemsBySingle(teamID, self.PositionID, newInstID, self.TmpTeamType)
  local CharacterGemInfo = {}
  if not curGemInfo then
    return CharacterGemInfo
  end
  for k, v in ipairs(curGemInfo) do
    CharacterGemInfo[k] = {}
    CharacterGemInfo[k].CharacterID = teamInfo.Characters[k]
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

function s_CSM_T_TeamUISystem:RefreshPresetTeamGemInfoMultiple(teamID, newInstIDs)
  local curGemInfo = self.GemDataSystem:GenerateTempTeamGemsByList(teamID, newInstIDs, self.TmpTeamType)
  local CharacterGemInfo = {}
  if not curGemInfo then
    return CharacterGemInfo
  end
  for k, v in ipairs(curGemInfo) do
    CharacterGemInfo[k] = {}
    CharacterGemInfo[k].CharacterID = newInstIDs[k] or 0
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

function s_CSM_T_TeamUISystem:GetGemIsInvalidList()
  local TempGemInvalidList = {}
  local curTeamGemInfo = self.PresetTeamGemInfo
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

function s_CSM_T_TeamUISystem:_checkGemInfoCharacterID()
  if self:IsTmpTeam() then
    return self.TmpTeamGemInfo and self.InstID == self.TmpTeamGemInfo[self.PositionID].CharacterID
  else
    return self.TeamGemInfo[self.PreviewTeamID] and self.InstID == self.TeamGemInfo[self.PreviewTeamID][self.PositionID].CharacterID
  end
end

function s_CSM_T_TeamUISystem:_checkSelectedCharacterInTeam()
  if self:IsTmpTeam() then
    if not self.TmpTeamGemInfo then
      return false
    end
    for _, v in pairs(self.TmpTeamGemInfo) do
      if v.CharacterID == self.InstID then
        return true
      end
    end
  else
    if not self.TeamGemInfo[self.PreviewTeamID] then
      return false
    end
    for _, v in pairs(self.TeamGemInfo[self.PreviewTeamID]) do
      if v.CharacterID == self.InstID then
        return true
      end
    end
  end
  return false
end

function s_CSM_T_TeamUISystem:GetTeamGemInfoWithoutSelected()
  local TempTeamInfo = self:GetPreviewTeamInfoDeepCopy()
  TempTeamInfo.Characters[self.PositionID] = 0
  local curPresetTeamGemInfo = self:RefreshPresetTeamGemInfoSingle(self.PreviewTeamID, TempTeamInfo, 0)
  return curPresetTeamGemInfo
end

function s_CSM_T_TeamUISystem:_getGemData(GemID)
  if 0 == GemID then
    return {}
  end
  local AllGemList = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_GemTable)
  if not AllGemList[tonumber(GemID)] then
    return {}
  end
  return AllGemList[tonumber(GemID)]
end

function s_CSM_T_TeamUISystem:GetGemIconPath(GemID)
  local ItemUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemUITable)
  if ItemUITable and ItemUITable[tonumber(GemID)] then
    local curItemUIInfo = ItemUITable[tonumber(GemID)]
    return curItemUIInfo
  end
  return nil
end

function s_CSM_T_TeamUISystem:GetPreviewTeamInfo()
  local PreviewTeamInfo = {}
  if self:IsTmpTeam() then
    PreviewTeamInfo = self.TmpTeamInfo
  else
    PreviewTeamInfo = self.AllTeamInfo[self.PreviewTeamID]
  end
  return _SP.SPUtil.CountTableNum(PreviewTeamInfo) > 0 and PreviewTeamInfo or nil
end

function s_CSM_T_TeamUISystem:GetPreviewTeamInfoDeepCopy()
  local PreviewTeamInfo = {}
  if self:IsTmpTeam() then
    _SP.DeepCopyTable(self.TmpTeamInfo, PreviewTeamInfo)
  else
    _SP.DeepCopyTable(self.AllTeamInfo[self.PreviewTeamID], PreviewTeamInfo)
  end
  return _SP.SPUtil.CountTableNum(PreviewTeamInfo) > 0 and PreviewTeamInfo or nil
end

function s_CSM_T_TeamUISystem:GetAllCharacterList()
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

function s_CSM_T_TeamUISystem:CharacterListFilter(characterList)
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

function s_CSM_T_TeamUISystem:CharacterListSort(characterList)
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

function s_CSM_T_TeamUISystem:sortCharacters(Characters, TeamCharacters)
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

function s_CSM_T_TeamUISystem:SetIsSingle(bIsSingle)
  self.bIsSingle = bIsSingle
end

function s_CSM_T_TeamUISystem:OnClickCharacter(InstID)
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

function s_CSM_T_TeamUISystem:ShowToast(Tips)
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1019900004)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010600045)
  args.isNotShowClose = true
  self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):OnOpenDialog(args)
end

function s_CSM_T_TeamUISystem:OnClickPosition(PositionID)
  self.PositionID = PositionID
  local InstID = 0
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
  if PreviewTeamInfo.Characters[PositionID] then
    InstID = PreviewTeamInfo.Characters[PositionID]
  end
  self:OnChangeCharacterSingle(InstID)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):FocusOnSlot(PositionID)
end

function s_CSM_T_TeamUISystem:OnChangeCharacterSingle(InstID)
  self.InstID = InstID
  self.TextType = self.SubModuleConfig.TextEnum.Null
  local PreviewTeamInfo = self:GetPreviewTeamInfo()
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
    end
  elseif positionCharacterID == InstID then
    self.TextType = self.SubModuleConfig.TextEnum.Quite
  else
    self.TextType = self.SubModuleConfig.TextEnum.Change
  end
  self.OnEventButtonTextChange:ExecuteIfBind(self.TextType)
end

function s_CSM_T_TeamUISystem:OnClickSingleSave()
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

function s_CSM_T_TeamUISystem:OnClickSingleClose()
  self:RefreshShowTeam(true)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewBackShow(self:GetPreviewTeamInfo().Characters)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):ExitFocus()
end

function s_CSM_T_TeamUISystem:OnClickSingleCloseNew()
  if self.bIsSingle and not self.ChageName then
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewBackShow(self:GetPreviewTeamInfo().Characters)
    self:GetSubModuleOtherSystem("TeamCharacterManager"):ExitFocus()
  end
  self:CloseSingleUI()
end

local maxSelection = 4

function s_CSM_T_TeamUISystem:OnChangeCharacterMulti(InstID)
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

function s_CSM_T_TeamUISystem:OnClickMultiSave()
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
    self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, true)
  else
    self.ParentSubModule.SendChangeTeamMsg = true
  end
  local netMode = _SP.NetWork:IsNetMode()
  if not netMode then
    self.ParentSubModule.SendChangeTeamMsg = false
  end
  return true
end

function s_CSM_T_TeamUISystem:OnClickMultiClose()
  self:RefreshShowTeam(true)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, true)
end

function s_CSM_T_TeamUISystem:SetTeamName(TeamName, TeamID)
  if self:IsTmpTeam() then
    return
  end
  _SP.Logger.Log("s_CSM_T_TeamUISystem:SetTeamName  TeamName : ", TeamName)
  self.ChageName = true
  self.TeamDataSystem:ChangeTeamName(TeamID and TeamID or self.PreviewTeamID, TeamName)
end

function s_CSM_T_TeamUISystem:QuickSwitchTeam(Index)
  if self:IsTmpTeam() then
    return
  end
  self.PreviewTeamID = self.PreviewTeamID + Index
  local MaxTeamNum = #self.AllTeamInfo
  if self.PreviewTeamID < 1 then
    self.PreviewTeamID = MaxTeamNum
  elseif MaxTeamNum < self.PreviewTeamID then
    self.PreviewTeamID = 1
  end
  self:RefreshShowTeam(true)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, false)
end

function s_CSM_T_TeamUISystem:ChangePreviewTeam(TeamID)
  if self:IsTmpTeam() then
    return
  end
  self.PreviewTeamID = TeamID
  self:RefreshShowTeam(true)
  self:GetSubModuleOtherSystem("TeamCharacterManager"):TeamViewReplayShow(self:GetPreviewTeamInfo().Characters, false)
end

function s_CSM_T_TeamUISystem:HideForModelLoading()
  local UMG_Team_MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_Team_MainPanel")
  if UMG_Team_MainPanel then
    UMG_Team_MainPanel:HideForModelLoading()
  end
end

function s_CSM_T_TeamUISystem:ShowLoadingBtns(show)
  local UMG_Team_MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_Team_MainPanel")
  if UMG_Team_MainPanel then
    UMG_Team_MainPanel:ShowAddRoleBtns(show)
  end
end

function s_CSM_T_TeamUISystem:EnableTeam()
  local Characters = self:GetPreviewTeamInfo().Characters
  if 0 == _SP.SPUtil.CountTableNum(Characters) then
    self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1010800014)
    return false
  end
  self.ParentSubModule.SendChangeTeamMsg = true
  self.TeamDataSystem:TrySwitchTeam(self.PreviewTeamID)
  return true
end

function s_CSM_T_TeamUISystem:RefreshShowTeam(bSkipModelLoad)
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

function s_CSM_T_TeamUISystem:RefreshSelectedCharacterIDs()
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

function s_CSM_T_TeamUISystem:PushPendingAudioEvent(audioEventID)
  if not audioEventID then
    self.pendingAudioEventID = nil
    return
  end
  self.pendingAudioEventID = audioEventID
end

function s_CSM_T_TeamUISystem:ConsumePendingAudioEvent()
  if self.pendingAudioEventID then
    _SP.AudioUtil.PlayAudioAt2DSync(self.pendingAudioEventID)
    self.pendingAudioEventID = nil
  end
end

function s_CSM_T_TeamUISystem:OnBackToMain()
  local UMG_Team_MainPanel = self.ViewModel:GetWidgetLuaObject("UMG_Team_MainPanel")
  if UMG_Team_MainPanel then
    UMG_Team_MainPanel:OnBackToMain()
  end
  local UMG_Team_Main = self.ViewModel:GetWidgetLuaObject("UMG_Team_Main")
  if UMG_Team_Main then
    UMG_Team_Main:OnBackToMain()
  end
end

function s_CSM_T_TeamUISystem:OnOutMain()
  local UMG_Team_Main = self.ViewModel:GetWidgetLuaObject("UMG_Team_Main")
  if UMG_Team_Main then
    UMG_Team_Main:OnOutMain()
  end
end

function s_CSM_T_TeamUISystem:OnRequestExitTeam()
  self.ParentSubModule:TryExitSystem()
end

function s_CSM_T_TeamUISystem:OnCharFilterChange()
  _SP.Logger.Log("s_CSM_T_TeamUISystem:OnCharFilterChange")
  self:RefreshSelectedCharacterIDs()
  if self.bIsSingle then
    local PreviewTeamInfo = self:GetPreviewTeamInfo()
    local InstID = PreviewTeamInfo.Characters[self.PositionID]
    self:OnChangeCharacterSingle(InstID)
    if 0 ~= InstID then
      self:GetSubModuleOtherSystem("TeamCharacterManager"):SetFocusCharacter(InstID)
    else
      self:GetSubModuleOtherSystem("TeamCharacterManager"):SetFocusCharacter(0)
    end
  end
end

function s_CSM_T_TeamUISystem:ResetCharacterFilterAndSort()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:ResetCharacterFilterMap(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level, _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending)
  end
end

function s_CSM_T_TeamUISystem:InitSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    local sortType, sortOrder
    PlayerDetailDataModule:GetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team)
    self.SortData = {
      sortType = sortType or _SP.DataManager.DataEnumTypeConfig.CharacterSortType.Level,
      sortOrder = sortOrder or _SP.DataManager.DataEnumTypeConfig.CharacterSortOrder.Descending
    }
  end
end

function s_CSM_T_TeamUISystem:SaveSortInfo()
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if PlayerDetailDataModule then
    PlayerDetailDataModule:SetCharacterSortData(_SP.DataManager.DataEnumTypeConfig.CharacterEntryType.Team, self.SortData.sortType, self.SortData.sortOrder)
  end
end

function s_CSM_T_TeamUISystem:ActiveCharacterShow(InstID)
  self.ParentSubModule.NotBack2DungeonSystem = true
  _SP.SystemFunctionController:SwitchGroupByUserOperation("MainHUD_CharacterShow", {InstID = InstID}, "Server")
end

function s_CSM_T_TeamUISystem:UnloadSequence()
  _SP.Logger.Log("s_CSM_T_TeamUISystem:UnloadSequence begin")
  self.ParentSubModule:UnloadSequence()
end

function s_CSM_T_TeamUISystem:SetInBattle()
  self.ParentSubModule:SetIsBattle(true)
end

function s_CSM_T_TeamUISystem:TryReqTmpTeam()
  if self:IsTmpTeam() then
    self:ShowLoadingBtns(false)
    if self.TeamDataSystem:GetCurTeamData_Temp(self.TmpTeamType, self.TmpTeamID) == nil then
      self.TeamDataSystem:QueryTmpTeam(self.TmpTeamType, {
        self.TmpTeamID
      })
    else
      self:RefReshTmpTeamInfo()
      self:RefreshShowTeam(true)
      self:HideForModelLoading()
      self.bNeedTmpModelReload = true
    end
  end
end

function s_CSM_T_TeamUISystem:IsTmpTeam()
  return self.TmpTeamType > 0
end

function s_CSM_T_TeamUISystem:CheckTmpTeamCanEnter()
  return self.TeamDataSystem:CheckCanEnterDungeon(self.TmpTeamType, {
    self.TmpTeamID
  })
end

return s_CSM_T_TeamUISystem
