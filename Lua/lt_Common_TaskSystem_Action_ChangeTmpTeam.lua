local lt_Common_TaskSystem_Action_ChangeTmpTeam = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ChangeTmpTeam:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:OnConstruct_CallFromBase")
  self.IsRecall = 0
  self.IsWaitSwitchEnd = true
  if ActionConfig.client_param1 ~= nil and 0 == tonumber(ActionConfig.client_param1) then
    self.IsWaitSwitchEnd = false
  end
  self.DelegateHandle_WaitRole = nil
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:OnConstruct_CallFromBase IsRecall = %d", self.IsRecall)
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:StartLoading_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:StartLoading_CallFromBase")
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:StartCreating_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:StartCreating_CallFromBase")
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:StartAction_CallFromBase")
  self.PlayerDetailDataModule = _SP.ModuleManager:GetSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule ~= nil then
    local WorldRegionModule = _SP.ModuleManager:GetSubModule("WorldRegionModule")
    if nil == WorldRegionModule then
      self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:StartAction_CallFromBase:WorldRegionModule is nil")
      self:OnActionEnd_Base()
    end
    self.Param = {src = 0, src_ext = 0}
    self.Param.src = WorldRegionModule:GetCurrentMapID()
    self.Param.src_ext = self.ActionConfig.origin_step
    if self:CheckCurTeam() == true then
      self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:CheckCurTeam SameTeam")
      self:OnActionEnd_Base()
      return
    end
    self:UnRegisterSwitchTempTeamDelegate()
    self.DelegateHandle_WaitRole = self.PlayerDetailDataModule:RegisterSwitchTempTeamDelegate(self, self.OnCharacterCreated)
    self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:SwitchTempTeamFromLA %d %d", self.Param.src, self.Param.src_ext)
    self.PlayerDetailDataModule:SwitchTempTeamFromLA(self.Param)
    if not self.IsWaitSwitchEnd then
      self:OnActionEnd_Base()
    end
  else
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:CheckCurTeam()
  local mapTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapDataTable, self.Param.src)
  if not mapTable then
    return false
  end
  local MapTeamTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapTeamTable, mapTable.MapTeamId)
  if not MapTeamTable or not MapTeamTable.StepTmpTeam then
    return false
  end
  local teamIndex = 0
  for k, v in pairs(MapTeamTable.StepTmpTeam) do
    local arr = _SP.SPUtil.split(v, "=")
    local step = math.floor(tonumber(arr[1]) or 0)
    local index = math.floor(tonumber(arr[2]) or 0)
    if step == self.Param.src_ext then
      teamIndex = index
      break
    end
  end
  local curTeamid = self.PlayerDetailDataModule:GetCurTeamID()
  if curTeamid == teamIndex then
    return true
  end
  return false
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:GetTmpCharacterID(tmpCharacters)
  local valueTable = {}
  local GenderAdaptiveType = _SP.DataManager.DataEnumTypeConfig.GenderAdaptiveType
  for _, v in pairs(tmpCharacters) do
    local tmp_character_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_TmpCharacterTable, v)
    if tmp_character_cfg then
      if tmp_character_cfg.GenderAdaptiveType and tmp_character_cfg.GenderAdaptiveType == GenderAdaptiveType.GenderRevert then
        valueTable[#valueTable + 1] = self.PlayerDetailDataModule:GetCurrentFamilyCharacterID()
      else
        valueTable[#valueTable + 1] = tmp_character_cfg.CharacterID or 0
      end
    end
  end
  return valueTable
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:OnCharacterCreated()
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:OnCharacterCreated")
  if self.PlayerDetailDataModule ~= nil then
    self.PlayerDetailDataModule:UnRegisterSwitchTempTeamDelegate(self.DelegateHandle_WaitRole)
  end
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_ChangeTmpTeam:UnRegisterSwitchTempTeamDelegate()
  self:LevelActionLog("lt_Common_TaskSystem_Action_ChangeTmpTeam:UnRegisterSwitchTempTeamDelegate")
  if self.PlayerDetailDataModule ~= nil and nil ~= self.DelegateHandle_WaitRole then
    self.PlayerDetailDataModule:UnRegisterSwitchTempTeamDelegate(self.DelegateHandle_WaitRole)
    self.DelegateHandle_WaitRole = nil
  end
end

return lt_Common_TaskSystem_Action_ChangeTmpTeam
