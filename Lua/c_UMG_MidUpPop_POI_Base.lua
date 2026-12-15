local c_UMG_MidUpPop_POI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MidUpPop_POI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    POI_Txt_Event = _SP.CommonDefine.WidgetLuaBindingType.FText,
    POI_Txt_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Shadow_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Shadow_Text_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Event_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  _SP.Logger.LogWarn("c_UMG_MidUpPop_POI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MidUpPop_POI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MidUpPop_POI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MidUpPop_POI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MidUpPop_POI_Base:OnShow Please override this function on Controller")
end

function c_UMG_MidUpPop_POI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MidUpPop_POI_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MidUpPop_POI_Base
