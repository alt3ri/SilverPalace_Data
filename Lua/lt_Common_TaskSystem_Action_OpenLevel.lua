local lt_Common_TaskSystem_Action_OpenLevel = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_OpenLevel:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLevel:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_OpenLevel:OnConstruct_CallFromBase Error client_param1")
  end
  self.OpenLevelID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_OpenLevel:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLevel:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_OpenLevel:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_OpenLevel:StartAction_CallFromBase TargetLevel : %s ", tostring(self.OpenLevelID))
  local WorldRegion = _SP.ModuleManager.CurrentModule:GetSubModule("WorldRegionModule")
  if nil == WorldRegion then
    _SP.Logger.LogWarn("LuaEventCenter:SwitchMainLevel WorldRegionModule is nil")
    return
  end
  if WorldRegion:GetCurrentMapID() == self.OpenLevelID then
    self:OnActionEnd_Base()
    return
  end
  self:OnActionEnd_Base()
  WorldRegion:TravelToMap(self.OpenLevelID)
end

return lt_Common_TaskSystem_Action_OpenLevel
