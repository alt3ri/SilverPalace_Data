local c_UMG_GuideUI_HighlightDesc_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_HighlightDesc_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HighlightArrowTopVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowLeftVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowRightVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightArrowBottomVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightPercent = _SP.CommonDefine.WidgetLuaBindingType.float,
    HighlightProgressBarVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HighlightDescText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HighLightFinishImageVis = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Pro_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Continue_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Avatar_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Top_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightDesc_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightDesc_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightDesc_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightDesc_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightDesc_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightDesc_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightDesc_Base:OnHidden Please override this function on Controller")
end

return c_UMG_GuideUI_HighlightDesc_Base
