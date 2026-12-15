local c_UMG_GeneralShopUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GeneralShopUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_TabLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Tab_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GeneralShopUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GeneralShopUI_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_GeneralShopUI_Main_Base
