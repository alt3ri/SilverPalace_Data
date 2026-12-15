local SM_Common_GuideUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_GuideUI.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideUI/SMC_Common_GuideUI"):New()
SM_Common_GuideUI.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_GuideUI/SL_Common_GuideUI"):New()

function SM_Common_GuideUI:OnInitialize(MainModuleConfig)
  self.UISystem = self:GetSubModuleSystem("UISystem")
  _SP.AudioUtil.LoadAudioEventAssetAsyncByTab(self.SubModuleConfig.AudioIDs, "GuideUIModule")
end

function SM_Common_GuideUI:OnUnInitialize()
  _SP.AudioUtil.ReleaseAudioEventAssetByTab(self.SubModuleConfig.AudioIDs)
end

function SM_Common_GuideUI:NeedAutoTickSystem()
  if self.UISystem then
    return self.UISystem.CurActiveUICount > 0
  end
  return false
end

function SM_Common_GuideUI:GMTestHighlightArea(HighlightAreaType, ArrowDirection, ArrowAlignment, ShowMask)
  local UISystem = self:GetSubModuleSystem("UISystem")
  if UISystem then
    UISystem:GMTestHighlightArea(HighlightAreaType, ArrowDirection, ArrowAlignment, ShowMask)
  end
end

function SM_Common_GuideUI:GMTestHighlightAreaPath(UMGPath, HighLightWidgets, HighlightWidgetFindType, HighLightBoxOffsetX, HighLightBoxOffsetY, ShowMask)
  local UISystem = self:GetSubModuleSystem("UISystem")
  if UISystem then
    UISystem:GMTestHighlightAreaPath(UMGPath, HighLightWidgets, HighlightWidgetFindType, HighLightBoxOffsetX, HighLightBoxOffsetY, ShowMask)
  end
end

return SM_Common_GuideUI
