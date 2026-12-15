local c_UMG_CharacterShow_CharList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShow_CharList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Filter_Char_WBP_Common_Filter_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Char_WBP_Common_Sort_Txt_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Filter_Menu_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Filter_Char_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Filter_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Filter_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Sort_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Sort_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShow_CharList_Base:BindEvent_Filter_Char_WBP_Common_Reverse_Cell_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterShow_CharList_Base
