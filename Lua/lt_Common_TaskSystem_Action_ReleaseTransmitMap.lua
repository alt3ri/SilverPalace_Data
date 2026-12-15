local lt_Common_TaskSystem_Action_ReleaseTransmitMap = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ReleaseTransmitMap:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ReleaseTransmitMap:OnConstruct_CallFromBase client_param1 : %s ", tostring(ActionConfig.client_param1))
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_ReleaseTransmitMap:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self.MapID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_ReleaseTransmitMap:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ReleaseTransmitMap:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ReleaseTransmitMap:StartAction_CallFromBase(...)
  self:LevelActionLog("lt_Common_TaskSystem_Action_ReleaseTransmitMap:StartAction_CallFromBase TargetLevel : %s ", tostring(self.MapID))
  local SubLevelStreaming = self.ParentSubModule:GetOtherSubModule("SubLevelStreaming")
  if SubLevelStreaming then
    SubLevelStreaming:SetHoldMapToRelease(self.MapID)
  end
  self:OnActionEnd_Base()
end

return lt_Common_TaskSystem_Action_ReleaseTransmitMap
