local c_UMG_Setting_Color_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Setting_Color_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Rent_Collection_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Prompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Brightness_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Brightness_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Brightness_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Saturation_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Saturation_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Saturation_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Saturation_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Switcher_Settings_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_Contrast_Ratio_Panel_Sound_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Contrast_Ratio_Txt_Sound_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Txt_Key_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Contrast_Ratio_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Setting_Contrast_Ratio_Txt_Key_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Go_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Rent_Collection_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_Brightness_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Saturation_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Contrast_Ratio_Overlay_944_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:OnShow Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:BindEvent_Btn_Go_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:BindEvent_Btn_Go_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Color_Base:BindEvent_Btn_Rent_Collection_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Color_Base:BindEvent_Btn_Rent_Collection_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Setting_Color_Base
