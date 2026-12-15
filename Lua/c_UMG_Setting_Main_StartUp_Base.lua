local c_UMG_Setting_Main_StartUp_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Setting_Main_StartUp_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Tab_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Tab_Moblie_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_GamePad_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Setting_GamePad_Switcher_Input_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Reset_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Reset_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Reset_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reset_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Reset_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Blank_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:OnShow Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:BindEvent_Btn_Reset_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:BindEvent_Btn_Reset_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Setting_Main_StartUp_Base:BindEvent_Btn_Blank_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Setting_Main_StartUp_Base:BindEvent_Btn_Blank_OnClicked Please override this function on Controller")
end

return c_UMG_Setting_Main_StartUp_Base
