local lt_Common_TaskSystem_Action_UnloadSubLevels = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_UnloadSubLevels:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_UnloadSubLevels:OnConstruct_CallFromBase")
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_UnloadSubLevels:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.SubLevelIDs = {}
  local ParamArr_SubLevel = _SP.SPUtil.split(ActionConfig.client_param1, "#")
  for _, Param_SubLevel in ipairs(ParamArr_SubLevel) do
    table.insert(self.SubLevelIDs, math.floor(tonumber(Param_SubLevel or 0)))
  end
end

function lt_Common_TaskSystem_Action_UnloadSubLevels:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_UnloadSubLevels:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_UnloadSubLevels:StartAction_CallFromBase(...)
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_UnloadSubLevels:StartAction_CallFromBase, WorldRegionModule is nil")
    self:OnActionEnd_Base()
    return
  end
  local SubLevelDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldRegionSubLevels)
  for _, SubLevelID in ipairs(self.SubLevelIDs) do
    local SubLevelData = SubLevelDataTable[SubLevelID]
    if SubLevelData then
      WorldRegionModule:UnloadSubLevelDynamicByLevelPath(SubLevelData.LevelPath)
    else
      _SP.Logger.LogError("lt_Common_TaskSystem_Action_UnloadSubLevels:StartAction_CallFromBase, empty sub level data, sublevel id: %d", SubLevelID)
    end
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_UnloadSubLevels
