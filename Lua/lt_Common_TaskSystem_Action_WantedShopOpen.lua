local lt_Common_TaskSystem_Action_WantedShopOpen = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskSystem/TaskAction/lt_Common_TaskSystem_Action_Base")

function lt_Common_TaskSystem_Action_WantedShopOpen:OnConstruct_CallFromBase(ActionConfig)
  self:LevelActionLog("lt_Common_TaskSystem_Action_WantedShopOpen:OnConstruct_CallFromBase")
end

function lt_Common_TaskSystem_Action_WantedShopOpen:StartLoading_CallFromBase(...)
  self:OnLoadingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedShopOpen:StartCreating_CallFromBase(...)
  self:OnCreatingOver_Base()
end

function lt_Common_TaskSystem_Action_WantedShopOpen:StartAction_CallFromBase(...)
  local WantedPosterShop = self.ParentSubModule:GetOtherSubModule("WantedPosterShop")
  if nil == WantedPosterShop then
    self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedShopOpen:StartAction_CallFromBase, WantedPosterGameplay is nil")
    return
  end
  self.BindID = WantedPosterShop:RegisterShopOpen(self, self.OnShopOpen)
end

function lt_Common_TaskSystem_Action_WantedShopOpen:OnShopOpen()
  self:OnActionEnd_Base()
end

function lt_Common_TaskSystem_Action_WantedShopOpen:OnUnInitialize_CallFromBase()
  if self.BindID then
    local WantedPosterShop = self.ParentSubModule:GetOtherSubModule("WantedPosterShop")
    if nil == WantedPosterShop then
      self:LevelActionLogWarn("lt_Common_TaskSystem_Action_WantedShopOpen:OnUnInitialize_CallFromBase, WantedPosterGameplay is nil")
      return
    end
    WantedPosterShop:UnregisterShopOpen(self.BindID)
  end
end

return lt_Common_TaskSystem_Action_WantedShopOpen
