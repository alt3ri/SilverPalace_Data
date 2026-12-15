local lt_Common_TaskSystem_Action_TravelToMindPalace = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TravelToMindPalace:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TravelToMindPalace:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_TravelToMindPalace:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalace:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalace:StartAction_CallFromBase(...)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalace:ActionSettlementOver_CallFromBase()
  local WorldRegionModule = self.ParentSystem:GetOtherSubModule("WorldRegionModule")
  if nil == WorldRegionModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TravelToMindPalace:ActionSettlementOver_CallFromBase WorldRegionModule is nil")
    return
  end
  WorldRegionModule:TravelToMindPalace()
end

return lt_Common_TaskSystem_Action_TravelToMindPalace
