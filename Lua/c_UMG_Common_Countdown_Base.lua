local c_UMG_Common_Countdown_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Countdown_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Time_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Time_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  _SP.Logger.LogWarn("c_UMG_Common_Countdown_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Countdown_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Countdown_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Countdown_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Countdown_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Countdown_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Countdown_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_Countdown_Base
