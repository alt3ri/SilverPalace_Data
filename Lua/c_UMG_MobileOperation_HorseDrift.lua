local c_UMG_MobileOperation_HorseDrift = _SP.MakeClass("Module/CommonSubModule/SubModule_MobileOperation/Button/c_UMG_MobileOperation_JoystickButton_Base")

function c_UMG_MobileOperation_HorseDrift:OnInitialize()
  self:OnInitialize_Base()
  self.InputSystemModule = self:GetOtherSubModule("InputSystem")
  self.bIsSimulateDrift = false
  if _SP.ModuleManager.CurrentModule.ModuleType == _SP.CommonDefine.ModuleType.HorseRace then
    self.HorseRacHUDeModule = self:GetOtherSubModule("HorseRaceHUD")
    if self.HorseRacHUDeModule then
      self.OnHorseRaceDriftChangedHandle = self.HorseRacHUDeModule:RegisterOnHorseRaceDriftChanged(self, self.OnDriftStateChanged)
    end
  else
    local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
    if CommonUISubModule then
      self.RideSystem = CommonUISubModule:GetSubModuleSystem("HorseRiding")
      if self.RideSystem and self.RideSystem.OnRideDriftChanged then
        self.OnRideDriftChangedHandle = self.RideSystem.OnRideDriftChanged:Register(self, self.OnDriftStateChanged)
      end
    end
  end
end

function c_UMG_MobileOperation_HorseDrift:OnUnInitialize()
  self:StopSimulateDriftLogicKey()
  if self.OnRideDriftChangedHandle and self.RideSystem and self.RideSystem.OnRideDriftChanged then
    self.RideSystem.OnRideDriftChanged:UnRegister(self.OnRideDriftChangedHandle)
    self.OnRideDriftChangedHandle = nil
  end
  if self.OnHorseRaceDriftChangedHandle and self.HorseRacHUDeModule then
    self.HorseRacHUDeModule:UnRegisterOnHorseRaceDriftChanged(self.OnHorseRaceDriftChangedHandle)
    self.OnHorseRaceDriftChangedHandle = nil
  end
  self:OnUnInitialize_Base()
end

function c_UMG_MobileOperation_HorseDrift:OnShow()
end

function c_UMG_MobileOperation_HorseDrift:OnHidden()
  self:StopSimulateDriftLogicKey()
  self:OnHidden_Base()
end

function c_UMG_MobileOperation_HorseDrift:OnTouchedStart()
  self:StartSimulateDriftLogicKey()
end

function c_UMG_MobileOperation_HorseDrift:OnTouchedEnd()
  self:StopSimulateDriftLogicKey()
end

function c_UMG_MobileOperation_HorseDrift:StartSimulateDriftLogicKey()
  if not self.bIsSimulateDrift then
    self.bIsSimulateDrift = true
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Drive_Drift, 1, 1, true, UE.ESPInputTriggerType.Pressed)
  end
end

function c_UMG_MobileOperation_HorseDrift:StopSimulateDriftLogicKey()
  if self.bIsSimulateDrift then
    self.bIsSimulateDrift = false
    self.InputSystemModule:SimulateLogicKeyInput(UE.ELogicKey.LK_Drive_Drift, 0, 0, true, UE.ESPInputTriggerType.Released)
    _SP.Logger.Log("c_UMG_MobileOperation_HorseDrift:StopSimulateDriftLogicKey")
  end
end

function c_UMG_MobileOperation_HorseDrift:OnDriftStateChanged(bIsDrift)
  self:SetShowSkillsButton(bIsDrift)
end

function c_UMG_MobileOperation_HorseDrift:OnSystemFunctionEnableChanged(bIsEnabled)
  if self.WidgetBP.Image_Icon then
    self.WidgetBP.Image_Icon:SetRenderOpacity(bIsEnabled and 1 or 0.2)
  end
end

return c_UMG_MobileOperation_HorseDrift
