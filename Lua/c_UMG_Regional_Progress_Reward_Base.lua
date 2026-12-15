local c_UMG_Regional_Progress_Reward_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Regional_Progress_Reward_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Introduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Introduction_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Introduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Introduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Introduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Introduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Regional_Progress_Reward_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Regional_Progress_Reward_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward_Base:OnShow Please override this function on Controller")
end

function c_UMG_Regional_Progress_Reward_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Regional_Progress_Reward_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Regional_Progress_Reward_Base
