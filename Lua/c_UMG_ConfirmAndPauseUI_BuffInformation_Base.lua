local c_UMG_ConfirmAndPauseUI_BuffInformation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Buff_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Buff_3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnShow Please override this function on Controller")
end

function c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ConfirmAndPauseUI_BuffInformation_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ConfirmAndPauseUI_BuffInformation_Base
