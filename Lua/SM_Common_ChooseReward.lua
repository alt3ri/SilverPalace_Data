local SM_Common_ChooseReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ChooseReward.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChooseReward/SMC_Common_ChooseReward"):New()
SM_Common_ChooseReward.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_ChooseReward/SL_Common_ChooseReward"):New()

function SM_Common_ChooseReward:OnInitialize(MainModuleConfig)
  self.Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.ChooseReward)
  if self.Handle ~= nil then
    self.Handle:RegisterOnSystemFunctionLoad(self, self.OnSystemFunctionLoad)
    self.Handle:RegisterOnSystemFunctionUnLoad(self, self.OnSystemFunctionUnload)
    self.Handle:RegisterOnSystemFunctionActive(self, self.OnSystemFunctionActive)
    self.Handle:RegisterOnSystemFunctionDeActive(self, self.OnSystemFunctionDeActive)
  end
end

function SM_Common_ChooseReward:OnUnInitialize()
  if self.Handle ~= nil then
    self.Handle:UnRegisterOnSystemFunctionLoad()
    self.Handle:UnRegisterOnSystemFunctionUnLoad()
    self.Handle:UnRegisterOnSystemFunctionActive()
    self.Handle:UnRegisterOnSystemFunctionDeActive()
  end
end

function SM_Common_ChooseReward:OnSystemFunctionLoad(Params, WaitingList)
end

function SM_Common_ChooseReward:OnSystemFunctionUnload(Params)
  _SP.Logger.Log("SM_Common_ChooseReward: OnSystemFunctionUnload")
end

function SM_Common_ChooseReward:OnSystemFunctionActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  local ChooseRewardSystem = self:GetSubModuleSystem("ChooseRewardSystem")
  local ActiveParams = Params.ActiveParams
  if ActiveParams and ActiveParams.ChooseReward then
    local CanChooseRewardList = ActiveParams.ChooseReward.CanChooseRewardList
    local HasChooseRewardIndexList = ActiveParams.ChooseReward.HasChooseRewardIndexList
    local CanChooseMaxCount = ActiveParams.ChooseReward.CanChooseMaxCount
    ChooseRewardSystem:SetChooseRewardInfo(CanChooseRewardList, HasChooseRewardIndexList, CanChooseMaxCount)
    local OnConfirmDelegate = ActiveParams.ChooseReward.OnConfirmDelegate
    local OnCancelDelegate = ActiveParams.ChooseReward.OnCancelDelegate
    ChooseRewardSystem:SetCallback(OnConfirmDelegate, OnCancelDelegate)
  end
  self:OpenWidget("UMG_WPUI_Entrance_ChoiceReward_Popup")
end

function SM_Common_ChooseReward:OnSystemFunctionDeActive(Params)
  self:CloseWidget("UMG_WPUI_Entrance_ChoiceReward_Popup")
  _SP.Logger.Log("SM_Common_ChooseReward: OnSystemFunctionDeActive")
end

function SM_Common_ChooseReward:TryExitSystem()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function SM_Common_ChooseReward:OnSystemFunctionConstruct(Params, WaitingList)
end

return SM_Common_ChooseReward
