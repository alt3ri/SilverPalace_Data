local NoRidingIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_focusbutton_horse_down.icon_submodule_focusbutton_horse_down"
local RidingIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/icon_submodule_focusbutton_horse_up.icon_submodule_focusbutton_horse_up"
local c_UMG_MobileOperation_EnterRide = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_EnterRide:OnInitialize()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:OnRidingChanged(false)
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
    if self.HorseRidingSystem and self.HorseRidingSystem.OnRidingChanged then
      self.OnRidingChangedHandle = self.HorseRidingSystem.OnRidingChanged:Register(self, self.OnRidingChanged)
    end
  end
end

function c_UMG_MobileOperation_EnterRide:OnUnInitialize()
  self.IconLoader:UnInitializeIconLoader()
  if self.OnRidingChangedHandle then
    self.HorseRidingSystem.OnRidingChanged:UnRegister(self.OnRidingChangedHandle)
    self.OnRidingChangedHandle = nil
  end
end

function c_UMG_MobileOperation_EnterRide:OnRidingChanged(bIsRiding)
  if bIsRiding then
    self.IconLoader:LoadIcon(RidingIconPath, self, self.OnIconLoaded)
  else
    self.IconLoader:LoadIcon(NoRidingIconPath, self, self.OnIconLoaded)
  end
end

function c_UMG_MobileOperation_EnterRide:OnIconLoaded(Texture)
  if not Texture then
    return
  end
  self:SetIconTexture(Texture)
end

return c_UMG_MobileOperation_EnterRide
