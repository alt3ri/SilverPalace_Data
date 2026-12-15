local s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnConstruct(waitingList)
  self.OnEventRefreshTeam = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnInitialize(waitingList)
  self:InitData()
  self:InitEvent()
  self:InitTeamRecommendTable()
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnSystemFunctionActive(Params)
  if Params.ActiveParams and Params.ActiveParams.WantedPosterTeamRecommendUI and Params.ActiveParams.WantedPosterTeamRecommendUI.LevelId then
    self.CurSelectLevelId = Params.ActiveParams.WantedPosterTeamRecommendUI.LevelId
  end
  self.ViewModel:OpenWidget("UMG_WPUI_HilbertQuickTeam_Popup")
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ViewModel:CloseWidget("UMG_WPUI_HilbertQuickTeam_Popup")
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:InitData()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_WantedPosterTeamRecommendUI
  })
  self.ConstValue_CharacterFemaleID = 1001
  self.ConstValue_CharacterMaleID = 1002
  self.WPTeamRecommendTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WPTeamRecommend)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogCfgError("C_WPTeamRecommend", nil, nil, "s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : PlayerDetailDataModule is nil")
    return
  end
  self.TeamDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("TeamData")
  if not self.TeamDataSystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : TeamDataSystem is nil")
    return
  end
  self.CharacterDataSystem = self.PlayerDetailDataModule:GetSubModuleSystem("CharacterData")
  if not self.CharacterDataSystem then
    _SP.Logger.LogWarn("s_CSM_WPSEUI_WantedPosterEntranceTeamSystem : CharacterDataSystem is nil")
    return
  end
  self.CurSelectLevelId = 0
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:InitEvent()
  self.OnWantedTeamDataChangeHandle = self.TeamDataSystem:RegisterTmpTeamChange(self, self.OnWantedTeamDataChange)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnActive()
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnClear(waitingList)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnUnInitialize()
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:InitTeamRecommendTable()
  self.TeamRecommendGroupMap = {}
  for id, teamRecommendInfo in pairs(self.WPTeamRecommendTable) do
    if not self.TeamRecommendGroupMap[teamRecommendInfo.Group] then
      self.TeamRecommendGroupMap[teamRecommendInfo.Group] = {}
    end
    self.TeamRecommendGroupMap[teamRecommendInfo.Group][#self.TeamRecommendGroupMap[teamRecommendInfo.Group] + 1] = teamRecommendInfo
  end
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:GetTeamRecommendInfoListByGroup(Group)
  if not self.TeamRecommendGroupMap then
    return {}
  end
  return self.TeamRecommendGroupMap[Group] or {}
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:GetTeamRecommendInfoByID(id)
  return self.WPTeamRecommendTable[id]
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:IsCharacterUnlock(characterID)
  if not self.PlayerDetailDataModule then
    return false
  end
  if not characterID then
    return false
  end
  if characterID == self.ConstValue_CharacterFemaleID or characterID == self.ConstValue_CharacterMaleID then
    return self.PlayerDetailDataModule:IsCharacterUnlockByCharacterID(self.ConstValue_CharacterFemaleID) or self.PlayerDetailDataModule:IsCharacterUnlockByCharacterID(self.ConstValue_CharacterMaleID)
  end
  return self.PlayerDetailDataModule:IsCharacterUnlockByCharacterID(characterID)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:GetCurSelectLevelId()
  return self.CurSelectLevelId or 0
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:SetCurSelectLevelId(LevelId)
  self.CurSelectLevelId = LevelId
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:GetWantedPosterEntryTable(id)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, id)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:MakeTeamDataByRecommendId(RecommendId)
  local curLevelInfoID = self:GetCurSelectLevelId()
  local TeamData = self.TeamDataSystem:GetCurrentCharacterTeamIDs_Temp(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, curLevelInfoID)
  if not RecommendId then
    return TeamData
  end
  local RecommendInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WPTeamRecommend, RecommendId)
  if not RecommendInfo then
    return TeamData
  end
  if not RecommendInfo.Main or not self:IsCharacterUnlock(RecommendInfo.Main) then
    return TeamData
  end
  TeamData[1] = self.CharacterDataSystem:GetInstIDByCharacterID(self:FormatLeaderCharacterID(RecommendInfo.Main))
  local UnlockAssistList = {}
  for k, v in ipairs(RecommendInfo.Assist) do
    if v and v > 0 and self:IsCharacterUnlock(v) then
      UnlockAssistList[#UnlockAssistList + 1] = v
    end
  end
  for slot, characterID in pairs(TeamData) do
    if 1 ~= slot then
      local AssistCharacterID = UnlockAssistList[slot - 1]
      if AssistCharacterID and AssistCharacterID > 0 then
        TeamData[slot] = self.CharacterDataSystem:GetInstIDByCharacterID(self:FormatLeaderCharacterID(AssistCharacterID))
      else
        TeamData[slot] = 0
      end
    end
  end
  return TeamData
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:FormatLeaderCharacterID(CharacterID)
  if not CharacterID then
    return nil
  end
  if CharacterID == self.ConstValue_CharacterFemaleID or CharacterID == self.ConstValue_CharacterMaleID then
    return self.PlayerDetailDataModule:GetCurrentMainCharacterID()
  end
  return CharacterID
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:SaveRecommendTeamData(RecommendTeamData)
  local curLevelInfoID = self:GetCurSelectLevelId()
  local TeamDataList = {}
  TeamDataList[curLevelInfoID] = RecommendTeamData
  self.TeamDataSystem:SetTeamCharacterIDList_MultipleTeams(_SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WANTED, TeamDataList)
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:CloseRecommendFrame()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem:OnWantedTeamDataChange()
  self.OnEventRefreshTeam:Broadcast()
end

return s_CSM_WPTRUI_WantedPosterTeamRecommendUISystem
