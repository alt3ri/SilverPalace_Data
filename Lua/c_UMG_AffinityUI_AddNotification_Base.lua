local c_UMG_AffinityUI_AddNotification_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_AddNotification_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_GradeNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_GradeNumber_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    S_Txt_Check_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    S_Txt_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_IconColor_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_IconColor_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AddNotification_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_AddNotification_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_AddNotification_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AffinityUI_AddNotification_Base:BindEvent_Button_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_AddNotification_Base:BindEvent_Button_ClickArea_OnClicked Please override this function on Controller")
end

return c_UMG_AffinityUI_AddNotification_Base
