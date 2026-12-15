local lt_Common_TaskSystem_Action_LoadSubLevels = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_LoadSubLevels:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_LoadSubLevels:OnConstruct_CallFromBase")
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LoadSubLevels:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.LoadHandles = {}
  self.SubLevelIDs = {}
  local ParamArr_SubLevel = _SP.SPUtil.split(ActionConfig.client_param1, "#")
  for _, Param_SubLevel in ipairs(ParamArr_SubLevel) do
    table.insert(self.SubLevelIDs, math.floor(tonumber(Param_SubLevel or 0)))
  end
end

function lt_Common_TaskSystem_Action_LoadSubLevels:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_LoadSubLevels:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_LoadSubLevels:StartAction_CallFromBase(...)
  local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  if not WorldRegionModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_LoadSubLevels:StartAction_CallFromBase, WorldRegionModule is nil")
    return
  end
  local SubLevelDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldRegionSubLevels)
  for _, SubLevelID in ipairs(self.SubLevelIDs) do
    local SubLevelData = SubLevelDataTable[SubLevelID]
    if SubLevelData then
      local LoadHandle = WorldRegionModule:LoadSubLevelDynamic(SubLevelData.LevelPath, SubLevelData.RelativeLoc, SubLevelData.RelativeRot)
      if LoadHandle then
        table.insert(self.LoadHandles, LoadHandle)
      else
        _SP.Logger.LogError("lt_Common_TaskSystem_Action_LoadSubLevels:StartAction_CallFromBase, invalid LoadHandle, sublevel id: %d", SubLevelID)
      end
    else
      _SP.Logger.LogError("lt_Common_TaskSystem_Action_LoadSubLevels:StartAction_CallFromBase, empty sub level data, sublevel id: %d", SubLevelID)
    end
  end
  if next(self.LoadHandles) ~= nil then
    self.OnSubLevelLoadedHandle = WorldRegionModule:RegisterSubLevelLoadedDelegate(self, self.OnSubLevelLoaded)
  end
end

function lt_Common_TaskSystem_Action_LoadSubLevels:OnSubLevelLoaded(LoadedHandles)
  _SP.Logger.LogWithGFrameNumber("lt_Common_TaskSystem_Action_LoadSubLevels:OnSubLevelLoaded")
  for _, LoadedHandle in ipairs(LoadedHandles) do
    local FoundIdx = _SP.FindValueKeyInTbl(self.LoadHandles, LoadedHandle)
    if nil ~= FoundIdx then
      table.remove(self.LoadHandles, FoundIdx)
    end
  end
  if nil == next(self.LoadHandles) then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    WorldRegionModule:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    self.OnSubLevelLoadedHandle = nil
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_LoadSubLevels:OnUnInitialize_CallFromBase()
  if self.OnSubLevelLoadedHandle ~= nil then
    local WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
    WorldRegionModule:UnregisterSubLevelLoadedDelegate(self.OnSubLevelLoadedHandle)
    self.OnSubLevelLoadedHandle = nil
  end
end

return lt_Common_TaskSystem_Action_LoadSubLevels
