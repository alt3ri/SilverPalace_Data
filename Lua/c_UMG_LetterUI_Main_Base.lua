local c_UMG_LetterUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LetterUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_LetterUI_Tab_UMG_LetterUI_Tab_Item_CP_Crow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_UnReadLetter_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LetterUI_Tab_UMG_LetterUI_Tab_Item_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_LetterUI_Tab_UMG_LetterUI_Tab_Item_Txt_Title_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_UnReadLetter_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_UnReadLetter_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:BindEvent_UMG_LetterUI_Tab_UMG_LetterUI_Tab_Item_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:BindEvent_UMG_LetterUI_Tab_UMG_LetterUI_Tab_Item_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_LetterUI_Main_Base:BindEvent_Btn_UnReadLetter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_LetterUI_Main_Base:BindEvent_Btn_UnReadLetter_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_LetterUI_Main_Base
