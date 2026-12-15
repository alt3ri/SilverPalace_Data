local c_UMG_BigMonthCard_WeaponCheck_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_WeaponCheck_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Preview_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Preview_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharMotive_Info_CharShow_EquipState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Preview_Txt_Title_R_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ViewPortrait_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_WeaponCheck_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_WeaponCheck_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_WeaponCheck_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_WeaponCheck_Base:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:BindEvent_Btn_Preview_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_BigMonthCard_WeaponCheck_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_WeaponCheck_Base:BindEvent_Btn_ViewPortrait_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BigMonthCard_WeaponCheck_Base
