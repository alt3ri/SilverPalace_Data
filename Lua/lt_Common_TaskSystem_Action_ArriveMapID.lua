local lt_Common_TaskSystem_Action_ArriveMapID = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_ArriveMapID:OnConstruct_CallFromBase(ActionConfig)
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_ArriveMapID:OnConstruct_CallFromBase Error client_param1")
    return
  end
  self:LevelActionLog("s_Common_TS_TaskInfoSystem lt_Common_TaskSystem_Action_ArriveMapID:OnConstruct_CallFromBase client_param1 : %s", tostring(ActionConfig.client_param1))
  self.TargetLevelID = math.floor(tonumber(ActionConfig.client_param1))
end

function lt_Common_TaskSystem_Action_ArriveMapID:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_ArriveMapID:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_ArriveMapID:StartAction_CallFromBase(...)
  self.ParentSystem.TickManager:RegisterTickObject(self)
  self.WorldRegionSubModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
end

function lt_Common_TaskSystem_Action_ArriveMapID:OnActionEnd_CallFromBase(...)
  self.ParentSystem.TickManager:UnRegisterTickObject(self)
end

function lt_Common_TaskSystem_Action_ArriveMapID:OnCoreTick(DeltaTime)
  if self.WorldRegionSubModule == nil then
    _SP.Logger.LogWarn("LuaEventCenter:SwitchMainLevel WorldRegionModule is nil")
    return
  end
  if self.WorldRegionSubModule:CheckPlayerInID(self.TargetLevelID) == true then
    self:OnActionEnd_Base()
  end
end

return lt_Common_TaskSystem_Action_ArriveMapID
