local c_UMG_GuideUI_FullScreenMask_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_FullScreenMask_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_HighLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_HighLight_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_HighLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_HighLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnClicked()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnClicked Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnPressed()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnPressed Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnReleased()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnReleased Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnHovered()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnHovered Please override this function on Controller")
end

function c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_GuideUI_FullScreenMask_Base:BindEvent_Btn_HighLight_OnUnhovered Please override this function on Controller")
end

return c_UMG_GuideUI_FullScreenMask_Base
