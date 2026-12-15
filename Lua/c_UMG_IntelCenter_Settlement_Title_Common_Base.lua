local c_UMG_IntelCenter_Settlement_Title_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_Settlement_Title_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Icon_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Icon_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VFX_Icon_Title_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    VFX_Icon_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Title_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Title_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Title_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Title_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Title_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Title_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Title_Common_Base:OnHidden Please override this function on Controller")
end

return c_UMG_IntelCenter_Settlement_Title_Common_Base
