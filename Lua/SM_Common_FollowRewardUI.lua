local SM_Common_FollowRewardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_FollowRewardUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowRewardUI/SMC_Common_FollowRewardUI"):New()
SM_Common_FollowRewardUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_FollowRewardUI/SL_Common_FollowRewardUI"):New()

function SM_Common_FollowRewardUI:OnConstruct(MainModuleConfig)
  self.FollowRewardUISystem = self:GetSubModuleSystem("FollowRewardUI")
end

function SM_Common_FollowRewardUI:OnInitialize(MainModuleConfig)
end

function SM_Common_FollowRewardUI:OnUnInitialize()
  self.FollowRewardUISystem = nil
end

function SM_Common_FollowRewardUI:OnSystemFunctionActive(Params, SystemFunctionType)
  self.FollowRewardUISystem:OnSystemFunctionActive(Params, SystemFunctionType)
end

function SM_Common_FollowRewardUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.FollowRewardUISystem:OnSystemFunctionDeActive(Params, SystemFunctionType)
end

return SM_Common_FollowRewardUI
