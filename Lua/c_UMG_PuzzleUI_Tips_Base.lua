local c_UMG_PuzzleUI_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PuzzleUI_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Tips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    SPTextBlock_Tips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTextBlock_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTextBlock_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTextBlock_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_PuzzleUI_Tips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PuzzleUI_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PuzzleUI_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PuzzleUI_Tips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PuzzleUI_Tips_Base:OnShow Please override this function on Controller")
end

function c_UMG_PuzzleUI_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PuzzleUI_Tips_Base:OnHidden Please override this function on Controller")
end

return c_UMG_PuzzleUI_Tips_Base
