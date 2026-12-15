local c_UMG_BuffShopUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BuffShopUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_66_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_66_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_66_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_66_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyBegin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_Button_Delete_DeleteKeyEnd_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_Img_Preview_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_FunctionTip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_FunctionTip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_Common_Btn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SatietyShopUI_Panel_1_Common_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BuffListTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BoxBuffListTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_TextNoBuff_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_BoxNoBuffShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SatietyShopUI_Panel_1_CartTextNone_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SatietyShopUI_Panel_1_TextShoppingCart_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_Common_Top_66_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_Common_Top_66_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_SatietyShopUI_Panel_1_Button_Delete_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_SatietyShopUI_Panel_1_Button_Delete_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_SatietyShopUI_Panel_1_Common_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BuffShopUI_Main_Base:BindEvent_UMG_SatietyShopUI_Panel_1_Common_Btn_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BuffShopUI_Main_Base
