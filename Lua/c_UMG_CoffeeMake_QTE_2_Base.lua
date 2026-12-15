local c_UMG_CoffeeMake_QTE_2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_QTE_2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QTE_Arrow_Rotate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_QTE_ImageBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_QTE_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Cup_Small_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Cup_Middle_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Cup_Big_Txt_Cup_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_Img_Remimd_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2_Base:OnShow Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_2_Base:BindEvent_Btn_QTE_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_2_Base:BindEvent_Btn_QTE_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_CoffeeMake_QTE_2_Base
