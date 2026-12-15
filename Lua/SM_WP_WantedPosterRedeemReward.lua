local SM_WP_WantedPosterRedeemReward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterRedeemReward.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRedeemReward/SMC_WP_WantedPosterRedeemReward"):New()
SM_WP_WantedPosterRedeemReward.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRedeemReward/SL_WP_WantedPosterRedeemReward"):New()

function SM_WP_WantedPosterRedeemReward:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterRedeemReward:OnUnInitialize()
end

function SM_WP_WantedPosterRedeemReward:SetWantedPosterRedeemRewardPopupUIShow(bShow)
  if bShow then
    self:OpenWidget("UMG_BW_WPU_RedeemPopup")
  else
    self:CloseWidget("UMG_BW_WPU_RedeemPopup")
  end
end

return SM_WP_WantedPosterRedeemReward
