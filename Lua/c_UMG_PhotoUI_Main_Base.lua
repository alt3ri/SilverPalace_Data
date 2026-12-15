local c_UMG_PhotoUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TaskCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_NormalCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PhonePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Photo_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Photo_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_34_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_FindTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Photo_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_FindTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Photo_PC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Slider_ChangeScale_Hor_Progress_Map_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Slider_ChangeScale_Hor_Slider_Map_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Hide_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Menu_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Hide_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Setting_PC_Image_Icon_Collapse_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_Image_Icon_Collapse_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Menu_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Menu_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Operation_NormalCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Photo_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Operation_TaskCamera_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Minus_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Slider_ChangeScale_Hor_UMG_InputPrompt_Add_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Slider_ChangeScale_Hor_Btn_Add_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Image_Icon_Collapse_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Setting_Phone_Image_Icon_Collapse_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Phone_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_Image_Bg_Phone_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_Image_Bg_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_Info_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_Info_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Hide_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Menu_Phone_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Reset_PC_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Photo_PC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Photo_PC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Hide_Phone_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Hide_Phone_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_Phone_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_Phone_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Menu_Phone_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Menu_Phone_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Hide_PC_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Hide_PC_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_PC_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Menu_PC_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Menu_PC_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Photo_Phone_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Photo_Phone_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Photo_PC_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Photo_PC_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Minus_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Slider_Map_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Slider_Map_OnValueChanged Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_UMG_Common_Slider_ChangeScale_Hor_Btn_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_Info_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Main_Base:BindEvent_Button_Reset_Info_Button_Click_OnClicked Please override this function on Controller")
end

return c_UMG_PhotoUI_Main_Base
