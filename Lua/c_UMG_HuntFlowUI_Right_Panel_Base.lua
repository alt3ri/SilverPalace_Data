local c_UMG_HuntFlowUI_Right_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntFlowUI_Right_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Entrance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_FullClose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_HuntFlowUI_Right_Panel_Base:BindEvent_Btn_FullClose_OnClicked Please override this function on Controller")
end

return c_UMG_HuntFlowUI_Right_Panel_Base
