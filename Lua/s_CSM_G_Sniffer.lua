local s_CSM_G_Sniffer = _SP.MakeClass("Module/CommonSubModule/SubModule_Guide/GuideStepObjects/s_CSM_G_StepBase")
local SubModuleConfig = require("Module/CommonSubModule/SubModule_Guide/SMC_Common_Guide")
local GuideStepBlockReason = SubModuleConfig.GuideStepBlockReason

function s_CSM_G_Sniffer:OnConstruct(guide_cfg)
  self._guide_step_cfg = guide_cfg
end

function s_CSM_G_Sniffer:OnUnInitialize()
  self._guide_step_cfg = false
end

function s_CSM_G_Sniffer:CheckGuideStepExecute(WidgetFinder)
  if not self._guide_step_cfg then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if not WidgetFinder then
    return false, GuideStepBlockReason.InvalidSetup
  end
  if not self._guide_step_cfg.UMG_Widget or 0 == #self._guide_step_cfg.UMG_Widget then
    return true, GuideStepBlockReason.None
  end
  local bValid, invalidReason = WidgetFinder:IsUMGValid(self._guide_step_cfg)
  if not bValid then
    return false, invalidReason
  end
  WidgetFinder:_TryExpandActivityButtonList(self._guide_step_cfg)
  local HighlightValid, HighlightReason = WidgetFinder:IsHighlightWidgetValid(self._guide_step_cfg)
  if not HighlightValid then
    return false, HighlightReason
  end
  return true, GuideStepBlockReason.None
end

return s_CSM_G_Sniffer
