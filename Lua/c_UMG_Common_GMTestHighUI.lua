local c_UMG_Common_GMTestHighUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_GMTestHighUI:ReleaseWidgetDelegate()
  if self.bind1 == nil then
    return true
  end
  local ok, result = pcall(_SP.DelegateEntry.UnRegisterCppMulticastDelegate, _SP.DelegateEntry, self.bind1)
  if ok and false ~= result then
    self.bind1 = nil
    return true
  end
  _SP.Logger.LogWarn("[GMTestHighUI] failed to release widget delegate: %s", tostring(result))
  return false
end

function c_UMG_Common_GMTestHighUI:OnInitialize()
  if (self.bind1 or self.CloseHighUIEvent) and self:OnUnInitialize() == false then
    return false
  end
  self.IsTearingDown = false
  self.GeneratedVMBindInfo_ReadOnly = {
    bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  self.CloseHighUIEvent = self.ParentSubModule.SubSystems.GMSys.OnCloseHighUIWidgetEvent
  self.CloseHighUIEvent:Bind(self, self.closeHighUI)
  local w = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  self.bind1 = _SP.DelegateEntry:RegisterMulticastCPPDelegate(w.NewEventDispatcher, self, function()
    if self.IsTearingDown or not self:ReleaseWidgetDelegate() then
      return
    end
    self:closeUI()
  end)
end

function c_UMG_Common_GMTestHighUI:OnUnInitialize()
  self.IsTearingDown = true
  local released = self:ReleaseWidgetDelegate()
  if self.CloseHighUIEvent then
    local ok, result = pcall(self.CloseHighUIEvent.UnBind, self.CloseHighUIEvent)
    if ok and false ~= result then
      self.CloseHighUIEvent = nil
    else
      released = false
      _SP.Logger.LogWarn("[GMTestHighUI] failed to release close event: %s", tostring(result))
    end
  end
  return released
end

function c_UMG_Common_GMTestHighUI:closeHighUI()
  if self.IsTearingDown then
    return
  end
  local w = self.ViewModel:GetWidgetBlueprintObject(self.WidgetName)
  w:PlayAnimation(w.FadeOut)
end

function c_UMG_Common_GMTestHighUI:OnShow()
  local w = self.ViewModel:GetWidgetBlueprintObject("UMG_Common_GMTestHighUI")
  w:PlayAnimation(w.FadeIn)
  w:PlayAnimation(w.Angle, 0, 0, nil, 0.5)
end

function c_UMG_Common_GMTestHighUI:OnHidden()
end

function c_UMG_Common_GMTestHighUI:closeUI()
  self.ViewModel:CloseWidget(self.WidgetName)
end

return c_UMG_Common_GMTestHighUI
