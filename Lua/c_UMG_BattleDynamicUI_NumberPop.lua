local c_UMG_BattleDynamicUI_NumberPop = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BattleDynamicUI_NumberPop:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BattleNumericWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BattleNumericWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    BattleNumericWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    BattleNumericWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.RegisteredNumericWidget = nil
end

function c_UMG_BattleDynamicUI_NumberPop:OnShow()
  self:RegisterToNumberPopSystem()
end

function c_UMG_BattleDynamicUI_NumberPop:OnHidden()
  self:UnregisterFromNumberPopSystem()
end

function c_UMG_BattleDynamicUI_NumberPop:OnUnInitialize()
  self:UnregisterFromNumberPopSystem()
end

function c_UMG_BattleDynamicUI_NumberPop:GetNumberPopSystem()
  local SystemManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance)
  if nil == SystemManager then
    return nil
  end
  return SystemManager:GetGameSystem(UE.UNumberPopSystem.StaticClass())
end

function c_UMG_BattleDynamicUI_NumberPop:RegisterToNumberPopSystem()
  local NumericWidget = self.WidgetBP and self.WidgetBP.BattleNumericWidget
  if nil == NumericWidget then
    _SP.Logger.LogError("c_UMG_BattleDynamicUI_NumberPop:RegisterToNumberPopSystem:: BattleNumericWidget is nil.")
    return
  end
  local NumberPopSystem = self:GetNumberPopSystem()
  if nil == NumberPopSystem then
    _SP.Logger.LogError("c_UMG_BattleDynamicUI_NumberPop:RegisterToNumberPopSystem:: NumberPopSystem is nil.")
    return
  end
  NumericWidget:Prepare()
  NumberPopSystem:RegisterUIWidget(NumericWidget)
  self.RegisteredNumericWidget = NumericWidget
end

function c_UMG_BattleDynamicUI_NumberPop:UnregisterFromNumberPopSystem()
  if self.RegisteredNumericWidget == nil then
    return
  end
  local NumberPopSystem = self:GetNumberPopSystem()
  if nil ~= NumberPopSystem then
    NumberPopSystem:UnregisterUIWidget(self.RegisteredNumericWidget)
  end
  self.RegisteredNumericWidget = nil
end

return c_UMG_BattleDynamicUI_NumberPop
