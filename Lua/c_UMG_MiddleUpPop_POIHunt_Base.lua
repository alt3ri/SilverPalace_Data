local c_UMG_MiddleUpPop_POIHunt_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MiddleUpPop_POIHunt_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_POIHunt_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MiddleUpPop_POIHunt_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_POIHunt_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MiddleUpPop_POIHunt_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_POIHunt_Base:OnShow Please override this function on Controller")
end

function c_UMG_MiddleUpPop_POIHunt_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_POIHunt_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MiddleUpPop_POIHunt_Base
