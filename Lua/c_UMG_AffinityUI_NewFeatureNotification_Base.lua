local c_UMG_AffinityUI_NewFeatureNotification_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AffinityUI_NewFeatureNotification_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Des_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_CharacterIllustration_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_AffinityUI_NewFeatureNotification_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_NewFeatureNotification_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_NewFeatureNotification_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AffinityUI_NewFeatureNotification_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_NewFeatureNotification_Base:OnShow Please override this function on Controller")
end

function c_UMG_AffinityUI_NewFeatureNotification_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AffinityUI_NewFeatureNotification_Base:OnHidden Please override this function on Controller")
end

return c_UMG_AffinityUI_NewFeatureNotification_Base
