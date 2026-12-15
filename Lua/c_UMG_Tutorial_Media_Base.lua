local c_UMG_Tutorial_Media_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Tutorial_Media_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Movie_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Button_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Right_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Left_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Tutorial_Media_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Tutorial_Media_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:OnShow Please override this function on Controller")
end

function c_UMG_Tutorial_Media_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Tutorial_Media_Base:BindEvent_Button_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:BindEvent_Button_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Tutorial_Media_Base:BindEvent_Button_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Tutorial_Media_Base:BindEvent_Button_Right_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Tutorial_Media_Base
