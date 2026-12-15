local c_UMG_WPUI_ProgressTips_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_ProgressTips_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Ending_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Schedule_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Kill_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_ProgressTips_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_ProgressTips_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_WPUI_ProgressTips_V2_Base
