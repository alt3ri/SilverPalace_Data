local SMC_WP_WantedPosterFullScreenNotice_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function SMC_WP_WantedPosterFullScreenNotice_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StaticText_WantedPosterStart = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("SMC_WP_WantedPosterFullScreenNotice_Base:OnInitialize Please override this function on Controller")
end

function SMC_WP_WantedPosterFullScreenNotice_Base:OnUnInitialize()
  _SP.Logger.LogWarn("SMC_WP_WantedPosterFullScreenNotice_Base:OnUnInitialize Please override this function on Controller")
end

function SMC_WP_WantedPosterFullScreenNotice_Base:OnShow()
  _SP.Logger.LogWarn("SMC_WP_WantedPosterFullScreenNotice_Base:OnShow Please override this function on Controller")
end

function SMC_WP_WantedPosterFullScreenNotice_Base:OnHidden()
  _SP.Logger.LogWarn("SMC_WP_WantedPosterFullScreenNotice_Base:OnHidden Please override this function on Controller")
end

return SMC_WP_WantedPosterFullScreenNotice_Base
