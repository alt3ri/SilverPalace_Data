local c_UMG_MobileOperation_RideSprint = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_ComboButton_Base")

function c_UMG_MobileOperation_RideSprint:OnInitialize()
  if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.HorseRace then
    self.HorseRacHUDeModule = self:GetOtherSubModule("HorseRaceHUD")
    if self.HorseRacHUDeModule then
      self.OnHorseRaceSprintChanged = self.HorseRacHUDeModule:RegisterOnHorseRaceSprintChanged(self, self.OnRideSprintChanged)
    end
  else
    local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
    if CommonUISubModule then
      self.HorseRidingSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
      if self.HorseRidingSystem and self.HorseRidingSystem.OnRideSprintChanged then
        self.OnRideSprintChangedHandle = self.HorseRidingSystem.OnRideSprintChanged:Register(self, self.OnRideSprintChanged)
      end
    end
  end
end

function c_UMG_MobileOperation_RideSprint:OnUnInitialize()
  if self.OnRideSprintChangedHandle then
    self.HorseRidingSystem.OnRideSprintChanged:UnRegister(self.OnRideSprintChangedHandle)
    self.OnRideSprintChangedHandle = nil
  end
  if self.OnHorseRaceSprintChanged then
    self.HorseRacHUDeModule:UnRegisterOnHorseRaceSprintChanged(self.OnHorseRaceSprintChanged)
    self.OnHorseRaceSprintChanged = nil
  end
end

function c_UMG_MobileOperation_RideSprint:OnShow()
  if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.HorseRace then
  elseif self.HorseRidingSystem then
    self:SetIsActive(self.HorseRidingSystem.bIsSprinting)
  end
end

function c_UMG_MobileOperation_RideSprint:OnRideSprintChanged(bInSprint)
  self:SetIsActive(bInSprint)
end

return c_UMG_MobileOperation_RideSprint
