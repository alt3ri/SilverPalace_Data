local c_UMG_CharacterMotive_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharMotive_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyMotive_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyMotive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ButtonChangeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ShowWeapon = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HasMotive = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharMotive_Card_WidgetSwitcher_WeaponState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharMotive_Card_Icon_Motive_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharMotive_Card_Text_MotiveName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Card_Text_CharacterName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ViewPortrait_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Switch_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Info_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_SwitchCard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_SwitchCard_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_BtnView_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_BtnView_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_Btn_Switch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_Btn_Switch_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_Btn_Deepen_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_Btn_Deepen_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_CharMotive_Card_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_CharMotive_Card_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterMotive_Base:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Base:BindEvent_Btn_SwitchCard_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterMotive_Base
