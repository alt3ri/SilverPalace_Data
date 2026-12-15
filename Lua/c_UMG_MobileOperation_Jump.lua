local c_UMG_MobileOperation_Jump = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_Jump:OnInitialize()
  self.JumpIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Jump.T_HUDOperation_Jump"
  self.EnterFlyHorseIconPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_Pegasus.T_HUDOperation_Pegasus"
  self.EnterVaultOrMantleManualPath = "/Game/UI/Common/Atlas/Icon/HUDOperation/T_HUDOperation_ClimbOver.T_HUDOperation_ClimbOver"
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.MobileOperationDefaultDispatcher = self:GetSubModuleSystem("MobileOperationDefaultDispatcher")
  if self.MobileOperationDefaultDispatcher ~= nil then
    self.OnCanEnterFlyingHorseChangeHandle = self.MobileOperationDefaultDispatcher:RegisterOnCanEnterFlyingHorseChange(self, self.OnCanEnterFlyingHorseChange)
    self.OnEnterVaultOrMantleManualValidHandle = self.MobileOperationDefaultDispatcher:RegisterOnEnterVaultOrMantleManualValid(self, self.OnEnterVaultOrMantleManualValid)
  end
  self:OnCanEnterFlyingHorseChange(false)
end

function c_UMG_MobileOperation_Jump:OnUnInitialize()
  if self.OnEnterVaultOrMantleManualValidHandle ~= nil then
    self.MobileOperationDefaultDispatcher:UnRegisterOnEnterVaultOrMantleManualValid(self.OnEnterVaultOrMantleManualValidHandle)
    self.OnEnterVaultOrMantleManualValidHandle = nil
  end
  if nil ~= self.OnCanEnterFlyingHorseChangeHandle then
    self.MobileOperationDefaultDispatcher:UnRegisterOnCanEnterFlyingHorseChange(self.OnCanEnterFlyingHorseChangeHandle)
    self.OnCanEnterFlyingHorseChangeHandle = nil
  end
  self.IconLoader:UnInitializeIconLoader()
end

function c_UMG_MobileOperation_Jump:OnCanEnterFlyingHorseChange(CanEnterFlyingHorse)
  self._CanEnterFlyingHorse = CanEnterFlyingHorse and _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.Ride) and _SP.SystemFunctionController:IsSystemFunctionEnable(_SP.SystemFunctionController.Config.SystemFunctionType.Ride)
  self:RefreshMultiHighlight()
end

function c_UMG_MobileOperation_Jump:OnEnterVaultOrMantleManualValid(IsVaultOrMantleManualValid)
  self._IsVaultOrMantleManualValid = IsVaultOrMantleManualValid
  self:RefreshMultiHighlight()
end

function c_UMG_MobileOperation_Jump:OnIconLoaded(Texture)
  if not Texture then
    return
  end
  self:SetIconTexture(Texture)
end

function c_UMG_MobileOperation_Jump:RefreshMultiHighlight()
  if self._IsVaultOrMantleManualValid then
    self.IconLoader:LoadIcon(self.EnterVaultOrMantleManualPath, self, self.OnIconLoaded)
    self:SetIsCombo(true)
  elseif self._CanEnterFlyingHorse then
    self:SetIsCombo(true)
    self.IconLoader:LoadIcon(self.EnterFlyHorseIconPath, self, self.OnIconLoaded)
  else
    self:SetIsCombo(false)
    self.IconLoader:LoadIcon(self.JumpIconPath, self, self.OnIconLoaded)
  end
end

return c_UMG_MobileOperation_Jump
