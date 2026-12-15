local c_UMG_ObtainRareItem_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ObtainRareItem_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Character_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Character_While_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Weapon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_NameBoard_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_NameBoard_L_Txt_Type_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Txt_Type_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_L_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_L_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_L_Img_ElementIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_S_Txt_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_NameBoard_S_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_NameBoard_S_Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BG_FX_Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Identity_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_Light_Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_LoadingBlack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ObtainRareItem_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ObtainRareItem_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_ObtainRareItem_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ObtainRareItem_Popup_Base:BindEvent_Btn_Continue_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:BindEvent_Btn_Continue_OnClicked Please override this function on Controller")
end

function c_UMG_ObtainRareItem_Popup_Base:BindEvent_Btn_Skip_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ObtainRareItem_Popup_Base:BindEvent_Btn_Skip_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_ObtainRareItem_Popup_Base
