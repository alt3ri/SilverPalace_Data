local SM_WP_WantedPosterViewBuild = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterViewBuild.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuild/SMC_WP_WantedPosterViewBuild"):New()
SM_WP_WantedPosterViewBuild.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterViewBuild/SL_WP_WantedPosterViewBuild"):New()

function SM_WP_WantedPosterViewBuild:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterViewBuild:OnUnInitialize()
end

function SM_WP_WantedPosterViewBuild:SetBlessingUIShow(bShow)
  if bShow then
    self:OpenWidget("UMG_WP_Hilbert_Souvenir_V2")
  else
    self:CloseWidget("UMG_WP_Hilbert_Souvenir_V2")
  end
end

return SM_WP_WantedPosterViewBuild
