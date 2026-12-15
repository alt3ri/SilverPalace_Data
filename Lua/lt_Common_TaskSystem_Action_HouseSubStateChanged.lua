local lt_Common_TaskSystem_Action_HouseSubStateChanged = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_HouseSubStateChanged:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_HouseSubStateChanged:OnConstruct_CallFromBase")
  if ActionConfig.client_param1 == nil then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_HouseSubStateChanged:OnConstruct_CallFromBase Error client_param1")
  end
  self.HouseID = math.floor(tonumber(ActionConfig.client_param1 or 0))
end

function lt_Common_TaskSystem_Action_HouseSubStateChanged:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_HouseSubStateChanged:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_HouseSubStateChanged:StartAction_CallFromBase(...)
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  if nil == HouseRegionSubModule then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_HouseSubStateChanged:StartAction_CallFromBase, HouseRegionSubModule is nil")
    return
  end
  local HouseSubState = HouseRegionSubModule:GetHouseSubState(self.HouseID)
  if HouseSubState == HouseRegionSubModule.SubModuleConfig.EHouseSubState.FinishOpening then
    self:OnActionEnd_Base()
  else
    self.BindID = HouseRegionSubModule:RegisterHouseSubStateChangedEvent(self, self.OnHouseSubStateChanged)
  end
end

function lt_Common_TaskSystem_Action_HouseSubStateChanged:OnHouseSubStateChanged(InHouseID, OldSubState, CurrentSubState)
  local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
  local EHouseSubState = HouseRegionSubModule.SubModuleConfig.EHouseSubState
  if InHouseID == self.HouseID and CurrentSubState == EHouseSubState.FinishOpening then
    self:OnActionEnd_Base()
  end
end

function lt_Common_TaskSystem_Action_HouseSubStateChanged:OnUnInitialize_CallFromBase()
  if self.BindID then
    local HouseRegionSubModule = self.ParentSubModule:GetOtherSubModule("HouseRegion")
    if nil == HouseRegionSubModule then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_HouseSubStateChanged:OnUnInitialize_CallFromBase, WantedPosterGameplay is nil")
      return
    end
    HouseRegionSubModule:UnregisterHouseSubStateChangedEvent(self.BindID)
    self.BindID = nil
  end
end

return lt_Common_TaskSystem_Action_HouseSubStateChanged
