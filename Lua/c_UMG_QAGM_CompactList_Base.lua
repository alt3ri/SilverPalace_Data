local c_UMG_QAGM_CompactList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_CompactList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_EmptyState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EmptyState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EmptyState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EmptyState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EmptyState_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EmptyState_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_GMItems_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_GMItems_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_GMItems_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_GMItems_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_GMList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_GMList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_GMList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_GMList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CompactList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CompactList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactList_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_CompactList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactList_Base:OnHidden Please override this function on Controller")
end

return c_UMG_QAGM_CompactList_Base
