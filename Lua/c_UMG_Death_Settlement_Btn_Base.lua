local c_UMG_Death_Settlement_Btn_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Death_Settlement_Btn_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Ring_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_Btn_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_Btn_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn_Base:OnShow Please override this function on Controller")
end

function c_UMG_Death_Settlement_Btn_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Btn_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Death_Settlement_Btn_Base
