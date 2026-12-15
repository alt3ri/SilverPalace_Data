local c_UMG_WPUI_ProgressTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_ProgressTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Ending_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Schedule_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon3_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon3_Num_Default_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Num_Default_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Num_Default_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Kill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WPUI_ProgressTips_Base
