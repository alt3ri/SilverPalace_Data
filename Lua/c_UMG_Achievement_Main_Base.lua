local c_UMG_Achievement_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Achievement_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Affirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Affirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Affirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Achievement_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Achievement_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_GoldMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_SilverMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_BronzeMedal_integral_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:BindEvent_UMG_Common_Btn_Affirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:BindEvent_UMG_Common_Btn_Affirm_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Achievement_Main_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Achievement_Main_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Achievement_Main_Base
