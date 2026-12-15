local c_UMG_CoffeeMake_Settlement_Info_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CoffeeMake_Settlement_Info_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_CoffeeMake_Settlement_Info_Right_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Left_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Left_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CoffeeMake_Settlement_Info_Right_Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Settlement_Info_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_Settlement_Info_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Settlement_Info_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CoffeeMake_Settlement_Info_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Settlement_Info_Base:OnShow Please override this function on Controller")
end

function c_UMG_CoffeeMake_Settlement_Info_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CoffeeMake_Settlement_Info_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CoffeeMake_Settlement_Info_Base
