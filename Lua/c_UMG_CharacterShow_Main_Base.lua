local c_UMG_CharacterShow_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShow_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_UMG_InputPrompt_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Barrier_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_L_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_UMG_Common_Character_Tab_PC_Key_Console_R_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_Main_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterShow_Main_Base
