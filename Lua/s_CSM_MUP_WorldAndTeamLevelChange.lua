local s_CSM_MUP_WorldAndTeamLevelChange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_MUP_WorldAndTeamLevelChange:OnConstruct(waitingList)
  self.WorldAndTeamLevelChangeBindId = _SP.NetWork:RegisterWorldAndTeamLevelChangeDelegate(self, self.OnWorldAndTeamLevelChange)
  self.TeamLevelErrorCodeBindId = _SP.NetWork:RegisterWorldAndTeamLevelErrorCodeDelegate(self, self.ErrorCodeHandle)
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnInitialize(waitingList)
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnInitializeNetworkData(waitingList)
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnWorldAndTeamLevelChange(PreWorldLevel, WorldLevel, PreWorldLevelMax, WorldLevelMax, PreTeamLevel, TeamLevel, PreTeamExp, TeamExp)
  _SP.Logger.Log(string.format("SM_Common_MiddleUpPop:OnWorldAndTeamLevelChange   "))
  if PreTeamLevel ~= TeamLevel or PreTeamExp ~= TeamExp then
    local showData = {
      PreTeamLevel,
      TeamLevel,
      PreTeamExp,
      TeamExp
    }
    if self:GetTeamExpIncrement(PreTeamLevel, TeamLevel, PreTeamExp, TeamExp) > 0 then
      self.ParentSubModule:ShowMiddlePopUp(self.SubModuleConfig.UMGType.AdventureLevelUp, showData, true)
    end
  end
end

function s_CSM_MUP_WorldAndTeamLevelChange:ErrorCodeHandle(errorCode, bCurrentMaxTeamLevel)
  if errorCode == _SP.MsgEnum.EnmTextCode.ENM_TEXT_TEAM_EXP_FULL then
    if bCurrentMaxTeamLevel then
      _SP.Logger.LogWarn("s_CSM_MUP_WorldAndTeamLevelChange:ErrorCodeHandle bCurrentMaxTeamLevel is true")
      return
    end
    if self:GetOtherSubModule("Popup") then
      self:GetOtherSubModule("Popup"):GetSubModuleSystem("PopupSystem"):ShowToastWidgetByID(1019900087)
    else
      _SP.Logger.LogWarn("SM_Common_MiddleUpPop:ErrorCodeHandle self:GetOtherSubModule(Popup) is nil")
    end
  end
end

function s_CSM_MUP_WorldAndTeamLevelChange:GetTeamExpIncrement(OldTeamLevel, NewTeamLevel, OldTeamExp, NewTeamExp)
  if OldTeamLevel == NewTeamLevel then
    return math.max(NewTeamExp - OldTeamExp, 0)
  end
  local P_TeamLevelTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_TeamLevelTable)
  if nil == P_TeamLevelTable then
    _SP.Logger.LogCfgError("P_TeamLevelTable", nil, nil, "SM_Common_MiddleUpPop:GetTeamExpIncrement: P_TeamLevelTable not found !")
    return 0
  end
  local TeamExpIncrement = 0
  for TeamLevel = OldTeamLevel, NewTeamLevel - 1 do
    local Row = P_TeamLevelTable[TeamLevel]
    if nil ~= Row then
      TeamExpIncrement = TeamExpIncrement + Row.require_team_exp
    else
      _SP.Logger.LogWarn("SM_Common_MiddleUpPop:GetTeamExpIncrement: P_TeamLevelTable row not found by team level = %s !", tostring(TeamLevel))
    end
  end
  TeamExpIncrement = TeamExpIncrement - OldTeamExp + NewTeamExp
  return TeamExpIncrement
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnActive()
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnClear(waitingList)
end

function s_CSM_MUP_WorldAndTeamLevelChange:OnUnInitialize()
  _SP.NetWork:UnRegisterWorldAndTeamLevelChangeDelegate(self.WorldAndTeamLevelChangeBindId)
  _SP.NetWork:UnRegisterWorldAndTeamLevelErrorCodeDelegate(self.TeamLevelErrorCodeBindId)
end

return s_CSM_MUP_WorldAndTeamLevelChange
