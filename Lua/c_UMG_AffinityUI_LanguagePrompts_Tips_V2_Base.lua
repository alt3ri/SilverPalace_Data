local c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Dialogue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Dialogue_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Dialogue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Dialogue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Dialogue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Dialogue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Dialogue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_AffinityUI_LanguagePrompts_Tips_V2_Base
