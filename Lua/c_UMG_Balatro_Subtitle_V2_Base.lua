local c_UMG_Balatro_Subtitle_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Subtitle_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Points_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CanvasPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Nightmare_Text_Nightmare_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Balatro_Subtitle_V2_Base
