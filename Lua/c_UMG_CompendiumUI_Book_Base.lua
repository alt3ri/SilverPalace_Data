local c_UMG_CompendiumUI_Book_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Book_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_InfoState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_BookInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Img_LandSite_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Txt_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Horizontal_Explain_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_PaintingInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Panel_InfoState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyState_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:OnShow Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_3_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_3_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_2_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_2_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_1_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CompendiumUI_Book_Base:BindEvent_BookTag_1_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_CompendiumUI_Book_Base
