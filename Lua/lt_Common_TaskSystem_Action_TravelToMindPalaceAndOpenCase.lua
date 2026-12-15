local lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil or ActionConfig.client_param1 == "" then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:OnConstruct_CallFromBase client_param1 is nil or empty")
    self.CaseID = 0
  else
    self.CaseID = math.floor(tonumber(ActionConfig.client_param1 or 0))
  end
end

function lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:StartAction_CallFromBase(...)
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:ActionSettlementOver_CallFromBase()
  local CaseSubModule = self.ParentSystem:GetOtherSubModule("CaseModule")
  if nil == CaseSubModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase:ActionSettlementOver_CallFromBase CaseSubModule is nil")
    return
  end
  CaseSubModule:TravelToCaseMindPalace(self.CaseID)
end

return lt_Common_TaskSystem_Action_TravelToMindPalaceAndOpenCase
