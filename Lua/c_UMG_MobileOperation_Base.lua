local c_UMG_MobileOperation_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MobileOperation_Base:ShouldOpenWidget()
  return true
end

function c_UMG_MobileOperation_Base:TryOpenWidget()
  local MobileOperationSystem = self:GetSubModuleSystem("MobileOperation")
  if MobileOperationSystem then
    MobileOperationSystem:TryOpenWidgetByWidgetName(self.WidgetName)
  end
end

function c_UMG_MobileOperation_Base:GetMobileOperationSystem()
  return self:GetSubModuleSystem("MobileOperation")
end

function c_UMG_MobileOperation_Base:OnSystemFunctionEnableChanged(bIsEnabled)
end

function c_UMG_MobileOperation_Base:NotifyParentShownChanged(bIsShow)
  if not self.WidgetBP.GenericTouchWidget then
    return
  end
  if bIsShow then
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.WidgetBP.GenericTouchWidget:OnParentVisibilityChanged(UE.ESlateVisibility.Collapsed)
  end
end

return c_UMG_MobileOperation_Base
