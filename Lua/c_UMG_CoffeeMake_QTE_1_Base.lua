local c_UMG_CoffeeMake_QTE_1_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_QTE_1_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_QTE_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Result_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_QTE_ImageBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Switcher_Quality_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Overlay_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Quality_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_Img_Remimd_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_QTE_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_1_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_1_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:OnShow Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_1_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_1_Base:BindEvent_Btn_QTE_Btn_Click_OnReleased()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:BindEvent_Btn_QTE_Btn_Click_OnReleased Please override this function on Controller")
end

function c_UMG_CoffeeMake_QTE_1_Base:BindEvent_Btn_QTE_Btn_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_QTE_1_Base:BindEvent_Btn_QTE_Btn_Click_OnPressed Please override this function on Controller")
end

return c_UMG_CoffeeMake_QTE_1_Base
