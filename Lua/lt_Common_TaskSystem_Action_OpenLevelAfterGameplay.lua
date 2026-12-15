local lt_Common_TaskSystem_Action_OpenLevelAfterGameplay = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:OnConstruct_CallFromBase Error client_param1")
  end
  self.OpenLevelID = math.floor(tonumber(ActionConfig.client_param1 or 0))
end

function lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLevelAfterGameplay:StartAction_CallFromBase(...)
  local WorldRegion = _SP.ModuleManager.CurrentModule.SubModules.WorldRegionModule
  if nil == WorldRegion then
    self:LevelActionLogWarn("LuaEventCenter:SwitchMainLevel WorldRegionModule is nil")
    return
  end
  if WorldRegion:GetCurrentMapID() == self.OpenLevelID then
    self:OnActionEnd_Base()
    return
  end
  WorldRegion:TravelToMapAfterGameplay(self.OpenLevelID, true)
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_OpenLevelAfterGameplay
