local c_UMG_BattleDynamicUI_NumberPop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_NumberPop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BattleNumericWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattleNumericWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BattleNumericWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BattleNumericWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_NumberPop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_NumberPop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_NumberPop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_NumberPop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_NumberPop_Base:OnShow Please override this function on Controller")
end

function c_UMG_BattleDynamicUI_NumberPop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BattleDynamicUI_NumberPop_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BattleDynamicUI_NumberPop_Base
