local s_CSM_PDD_SwitchTempTeam = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_PDD_SwitchTempTeam:OnConstruct()
end

function s_CSM_PDD_SwitchTempTeam:OnInitialize()
  self.SysControlHandle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.SwitchTempTeam)
  if self.SysControlHandle then
    self.SysControlHandle:RegisterOnSystemFunctionEnable(self, self.OnSystemFuncEnable)
    self.SysControlHandle:RegisterOnSystemFunctionDisable(self, self.OnSystemFuncDisable)
  end
  self.TeamData = self:GetSubModuleOtherSystem("PddTempTeam")
end

function s_CSM_PDD_SwitchTempTeam:OnUnInitialize()
  if self.SysControlHandle then
    self.SysControlHandle:UnRegisterOnSystemFunctionEnable()
    self.SysControlHandle:UnRegisterOnSystemFunctionDisable()
    _SP.SystemFunctionController:ReleaseSystemFunctionHandle(self.SysControlHandle)
    self.SysControlHandle = nil
  end
end

function s_CSM_PDD_SwitchTempTeam:CheckCurrentWorldState()
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  if GSDMod and GSDMod:CheckHasSystemStartedOrQueued(_SP.SystemFunctionController.Config.SystemFunctionType.ScenarioMutex) then
    _SP.Logger.LogWithGFrameNumber("s_CSM_PDD_SwitchTempTeam:CheckCurrentWorldState, pass by ScenarioMutex")
    return true
  end
  local worldState = _SP.WorldStateSystem:GetCurrentWorldState()
  if worldState == UE.EWorldState.EWS_PreFight or worldState == UE.EWorldState.EWS_Fight or worldState == UE.EWorldState.EWS_PostFight then
    _SP.Logger.LogError("s_CSM_PDD_SwitchTempTeam:CheckCurrentWorldState, PreFight or Fight or PostFight")
    return false
  end
  return true
end

function s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable(params)
  _SP.Logger.Log("s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable")
  if self:CheckCurrentWorldState() == false then
    return
  end
  local Source_AreaChecker = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker
  if not params.EnableParams[Source_AreaChecker] then
    _SP.Logger.LogError("s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable params.EnableParams[Source_AreaChecker] is nil")
    return
  end
  if not params.EnableParams[Source_AreaChecker].PersistData then
    _SP.Logger.LogError("s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable params.EnableParams[Source_AreaChecker].PersistData is nil")
    return
  end
  local PersistData = params.EnableParams[Source_AreaChecker].PersistData
  _SP.Logger.LogFormat("s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable PersistData.ID: %d, PersistData.TaskType: %d", PersistData.ID, PersistData.TaskType)
  if self:CheckTeamData(PersistData) == true then
    _SP.Logger.Log("s_CSM_PDD_SwitchTempTeam:OnSystemFuncEnable CheckTeamData Same")
    return
  end
  if not self.TeamData then
    self.TeamData = self:GetSubModuleOtherSystem("PddTempTeam")
  end
  local Param = self.TeamData:MakeParamData(1, _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WORLD, PersistData.ID, PersistData.TaskType)
  self.TeamData:TrySwitchTempTeam(Param)
end

function s_CSM_PDD_SwitchTempTeam:OnSystemFuncDisable(params)
  _SP.Logger.Log("s_CSM_PDD_SwitchTempTeam:OnSystemFuncDisable ")
  if self:CheckCurrentWorldState() == false then
    return
  end
  if not self.TeamData then
    self.TeamData = self:GetSubModuleOtherSystem("PddTempTeam")
  end
  self.TeamData:RecycleTmpTeam(true)
  local GSDMod = self:GetOtherSubModule("GameplaySystemDispatcher")
  local bTmpTeamPending = nil ~= GSDMod and GSDMod:CheckHasSystemStartedOrQueued(_SP.SystemFunctionController.Config.SystemFunctionType.PddTempTeam)
  if not bTmpTeamPending and self.ParentSubModule:GetCurrentTeamType() == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_NONE then
    _SP.Logger.Log("s_CSM_PDD_SwitchTempTeam:OnSystemFuncDisable already main team, skip switch")
    return
  end
  self.TeamData:SwitchTempTeamToMainTeam()
end

function s_CSM_PDD_SwitchTempTeam:CheckTeamData(PersistData)
  if not PersistData.ObjectParam then
    return false
  end
  local curTeamType = self.ParentSubModule:GetCurrentTeamType()
  local curTeamid = self.ParentSubModule:GetCurTeamID()
  local teamIndex = math.floor(tonumber(PersistData.ObjectParam) or 0)
  if teamIndex == curTeamid then
    local isRecycle = self.TeamData:GetRecycleTmpTeam()
    if curTeamType == _SP.MsgEnum.EnmTmpTeamType.ENM_TMP_TEAM_TYPE_WORLD and false == isRecycle then
      return true
    else
      return false
    end
  end
  return false
end

function s_CSM_PDD_SwitchTempTeam:GetTmpCharacterID(tmpCharacters)
  local valueTable = {}
  local GenderAdaptiveType = _SP.DataManager.DataEnumTypeConfig.GenderAdaptiveType
  for _, v in pairs(tmpCharacters) do
    local tmp_character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, v)
    if tmp_character_cfg then
      if tmp_character_cfg.GenderAdaptiveType and tmp_character_cfg.GenderAdaptiveType == GenderAdaptiveType.GenderRevert then
        valueTable[#valueTable + 1] = self.ParentSubModule:GetCurrentFamilyCharacterID()
      else
        valueTable[#valueTable + 1] = tmp_character_cfg.CharacterID or 0
      end
    end
  end
  return valueTable
end

return s_CSM_PDD_SwitchTempTeam
