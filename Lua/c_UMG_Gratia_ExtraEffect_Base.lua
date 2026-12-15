local c_UMG_Gratia_ExtraEffect_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gratia_ExtraEffect_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CP_Shield_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Energy_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HightLight_Smoke_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HightLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Gratia_ExtraEffect_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gratia_ExtraEffect_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gratia_ExtraEffect_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gratia_ExtraEffect_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gratia_ExtraEffect_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gratia_ExtraEffect_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gratia_ExtraEffect_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Gratia_ExtraEffect_Base
