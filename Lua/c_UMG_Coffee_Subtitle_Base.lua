local c_UMG_Coffee_Subtitle_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Coffee_Subtitle_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Star_1_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Star_2_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Star_3_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    HorizontalBox_50_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Coffee_Subtitle_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Coffee_Subtitle_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Coffee_Subtitle_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Coffee_Subtitle_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Coffee_Subtitle_Base:OnShow Please override this function on Controller")
end

function c_UMG_Coffee_Subtitle_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Coffee_Subtitle_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Coffee_Subtitle_Base
