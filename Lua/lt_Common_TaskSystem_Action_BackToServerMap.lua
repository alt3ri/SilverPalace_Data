local lt_Common_TaskSystem_Action_BackToServerMap = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_BackToServerMap:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_BackToServerMap:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_BackToServerMap:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_BackToServerMap:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_BackToServerMap:StartAction_CallFromBase(...)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_BackToServerMap:ActionSettlementOver_CallFromBase()
  local WorldRegionModule = self.ParentSystem:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_BackToServerMap:ActionSettlementOver_CallFromBase WorldRegionModule is nil")
    return
  end
  WorldRegionModule:BackToServerMap()
end

return lt_Common_TaskSystem_Action_BackToServerMap
