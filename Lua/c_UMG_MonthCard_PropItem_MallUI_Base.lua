local c_UMG_MonthCard_PropItem_MallUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_PropItem_MallUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Num2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_Num1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_MonthCard_PropItem_MallUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_PropItem_MallUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MonthCard_PropItem_MallUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_PropItem_MallUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MonthCard_PropItem_MallUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_MonthCard_PropItem_MallUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MonthCard_PropItem_MallUI_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MonthCard_PropItem_MallUI_Base
