local c_UMG_Common_Operation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Operation_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Operation5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Operation1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation5 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation4 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Vis_Operation1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Operation6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation6 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Operation7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Vis_Operation7 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OperationButton7 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton6 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton5 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton4 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_OperationButton1 = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_Operation_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Operation_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Operation_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Operation_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Operation_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Operation_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Operation_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Common_Operation_Base
