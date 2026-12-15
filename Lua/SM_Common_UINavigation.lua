local SM_Common_UINavigation = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_UINavigation.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UINavigation/SMC_Common_UINavigation"):New()
SM_Common_UINavigation.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UINavigation/SL_Common_UINavigation"):New()

function SM_Common_UINavigation:OnInitialize(MainModuleConfig)
end

function SM_Common_UINavigation:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    _SP.UIManager:ActiveUINavigation("SM_Common_UINav")
  elseif 1 == InputDeviceType then
    _SP.UIManager:DeactiveUINavigation("SM_Common_UINav")
  end
end

function SM_Common_UINavigation:OnSubModuleActive()
end

function SM_Common_UINavigation:OnUnInitialize()
  local InputSubModule = self:GetOtherSubModule("InputSystem")
  if nil ~= InputSubModule then
    for k, v in pairs(self.BindTbl) do
      InputSubModule:UnBindLogicKeyEvent(v)
    end
  end
  _SP.UIManager:DeactiveUINavigation("SM_Common_UINav", true)
end

function SM_Common_UINavigation:OnUnInitialize()
end

return SM_Common_UINavigation
