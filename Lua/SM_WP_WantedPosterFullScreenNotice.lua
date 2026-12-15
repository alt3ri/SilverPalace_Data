local SM_WP_WantedPosterFullScreenNotice = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterFullScreenNotice.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterFullScreenNotice/SMC_WP_WantedPosterFullScreenNotice"):New()
SM_WP_WantedPosterFullScreenNotice.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterFullScreenNotice/SL_WP_WantedPosterFullScreenNotice"):New()

function SM_WP_WantedPosterFullScreenNotice:OnInitialize(MainModuleConfig)
  self.FullScreenNoticeProxyHandle = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterFullScreenNotice
  })
  self.AudioIdTab = {14074}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.bIsEventEnd = false
end

function SM_WP_WantedPosterFullScreenNotice:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function SM_WP_WantedPosterFullScreenNotice:OnSystemFunctionActive(Params, SystemFunctionType)
  if Params then
    if Params.ActiveParams and Params.ActiveParams.Normal and Params.ActiveParams.Normal.IsEventEnd == true then
      self.bIsEventEnd = true
    else
      self.bIsEventEnd = false
    end
    self.ViewModel:OpenWidget("UMG_WPUI_Start")
  end
end

function SM_WP_WantedPosterFullScreenNotice:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self.ViewModel:CloseWidget("UMG_WPUI_Start")
end

function SM_WP_WantedPosterFullScreenNotice:Exit()
  if self.FullScreenNoticeProxyHandle then
    self.FullScreenNoticeProxyHandle:TryExitSystem()
  end
end

return SM_WP_WantedPosterFullScreenNotice
