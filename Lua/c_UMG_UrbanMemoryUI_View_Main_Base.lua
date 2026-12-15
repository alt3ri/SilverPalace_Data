local c_UMG_UrbanMemoryUI_View_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UrbanMemoryUI_View_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Quality_Line_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Quality_Line_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    WidgetSwitcher_Type_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Image_Infomation_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    WidgetSwitcher_Prop_Text_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Bg_Image_bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_SPRichTextBlock_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_SPRichTextBlock_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Infomation_Text_Text_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Infomation_Text_Text_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPTextBlock_Author_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPTextBlock_Author_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Book_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Book_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPTextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPTextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Letter_Text_SPTextBlock_Author_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Letter_Text_SPTextBlock_Author_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    StoneTablet_Text_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StoneTablet_Text_SPRichTextBlock_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MI_UIFX_Glow_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_View_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_View_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_View_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_UrbanMemoryUI_View_Main_Base:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_UrbanMemoryUI_View_Main_Base:BindEvent_Btn_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_UrbanMemoryUI_View_Main_Base
