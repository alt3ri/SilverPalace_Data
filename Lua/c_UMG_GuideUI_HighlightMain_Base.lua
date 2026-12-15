local c_UMG_GuideUI_HighlightMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_HighlightMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Mask_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GuideUI_Mask_WidgetSwitcher_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    GuideUI_Mask_WidgetSwitcher_Mask_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightMain_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GuideUI_HighlightMain_Base:BindEvent_Mask_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GuideUI_HighlightMain_Base:BindEvent_Mask_Button_OnClicked Please override this function on Controller")
end

return c_UMG_GuideUI_HighlightMain_Base
