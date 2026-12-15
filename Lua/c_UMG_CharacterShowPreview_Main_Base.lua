local c_UMG_CharacterShowPreview_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterShowPreview_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_Character_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Character_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Top_Character_Btn_View_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Top_Character_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:BindEvent_UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterShowPreview_Main_Base:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterShowPreview_Main_Base:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterShowPreview_Main_Base
