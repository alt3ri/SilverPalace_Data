local c_UMG_Collection_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Collection_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Bg_Left_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Bg_Quality_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Item_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    MI_UIFX_Light_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Desc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Collection_Tips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Collection_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Collection_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Collection_Tips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Collection_Tips_Base:OnShow Please override this function on Controller")
end

function c_UMG_Collection_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Collection_Tips_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Collection_Tips_Base:BindEvent_Button_Item_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Collection_Tips_Base:BindEvent_Button_Item_OnClicked Please override this function on Controller")
end

return c_UMG_Collection_Tips_Base
