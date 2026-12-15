local c_UMG_DragSurfaceTest_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DragSurfaceTest_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    DragSurface_51_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_51_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DragSurface_51_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    DragSurface_51_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_36_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_36_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_36_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_36_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_36_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_DragSurfaceTest_Main:OnUnInitialize()
end

function c_UMG_DragSurfaceTest_Main:OnShow()
end

function c_UMG_DragSurfaceTest_Main:BindEvent_Button_36_OnClicked()
  _SP.Logger.LogWithGFrameNumber("Button_36 Clicked")
end

function c_UMG_DragSurfaceTest_Main:OnHidden()
end

return c_UMG_DragSurfaceTest_Main
