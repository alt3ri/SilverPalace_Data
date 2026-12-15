local SM_Common_RedeemRewardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_RedeemRewardUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RedeemRewardUI/SMC_Common_RedeemRewardUI"):New()
SM_Common_RedeemRewardUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_RedeemRewardUI/SL_Common_RedeemRewardUI"):New()

function SM_Common_RedeemRewardUI:OnInitialize(MainModuleConfig)
end

function SM_Common_RedeemRewardUI:OnUnInitialize()
end

function SM_Common_RedeemRewardUI:SetRedeemRewardPopupUIShow(bShow)
  if bShow then
    self:OpenWidget("UMG_RedeemRewardMain")
  else
    self:CloseWidget("UMG_RedeemRewardMain")
  end
end

return SM_Common_RedeemRewardUI
