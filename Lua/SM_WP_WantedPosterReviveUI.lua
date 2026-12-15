local SM_WP_WantedPosterReviveUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterReviveUI.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterReviveUI/SMC_WP_WantedPosterReviveUI"):New()
SM_WP_WantedPosterReviveUI.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterReviveUI/SL_WP_WantedPosterReviveUI"):New()

function SM_WP_WantedPosterReviveUI:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterReviveUI:OnUnInitialize()
end

function SM_WP_WantedPosterReviveUI:SetReviveUIShow(bShow)
  if bShow then
    self:OpenWidget("UMG_BW_WPUI_RolePopup")
  else
    self:CloseWidget("UMG_BW_WPUI_RolePopup")
  end
end

return SM_WP_WantedPosterReviveUI
