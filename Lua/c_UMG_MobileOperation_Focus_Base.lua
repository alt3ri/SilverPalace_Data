local c_UMG_MobileOperation_Focus_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_Focus_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Roulette_CanvasPanel_Yellow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_CanvasPanel_Red_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Roulette_Image_Ring_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Roulette_Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Focus_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Focus_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Focus_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MobileOperation_Focus_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Focus_Base:OnShow Please override this function on Controller")
end

function c_UMG_MobileOperation_Focus_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MobileOperation_Focus_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MobileOperation_Focus_Base
