local c_UMG_WP_HilbertHotelExploreHUD_V3 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HilbertHUD_Btn_Img_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HilbertHUD_Btn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HilbertHUD_Btn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.StepTypeMap = {}
  self.MainSystem = self:GetSubModuleSystem("Main")
  if self.MainSystem then
    self.OnInitDataFinishHandle = self.MainSystem.MultiCastDelegate_InitDataFinish:Register(self, self.OnInitDataFinish)
  end
  self.WantedPosterGameplayModule = self:GetOtherSubModule("WantedPosterGameplay")
  if self.WantedPosterGameplayModule then
    self.OnWantedPosterStepUpdateHandle = self.WantedPosterGameplayModule:RegisterStepUpdateEvent(self, self.UpdateProgress)
  end
  self.PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  self.CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.WantedPosterGemSystemModule = self:GetOtherSubModule("WantedPosterGemSystem")
  if self.PlatformUIModule then
    self.HUDInfoController = self.PlatformUIModule:GetWidgetController("WantedPoster_HUDInfo", self.WidgetBP.HUD_Info)
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnUnInitialize()
  if self.WantedPosterGameplayModule then
    self.WantedPosterGameplayModule:UnregisterStepUpdateEvent(self.OnWantedPosterStepUpdateHandle)
  end
  if self.MainSystem then
    self.MainSystem.MultiCastDelegate_InitDataFinish:UnRegister(self.OnInitDataFinishHandle)
  end
  if self.HUDInfoController then
    self.HUDInfoController:Release()
    self.HUDInfoController = nil
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnShow()
  self.HandleInputDeviceChanged = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  if self.HUDInfoController then
    self.HUDInfoController:SetIsShow(true)
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnHidden()
  if self.HandleInputDeviceChanged then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.HandleInputDeviceChanged)
    self.HandleInputDeviceChanged = nil
  end
  if self.HUDInfoController then
    self.HUDInfoController:SetIsShow(false)
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnInitDataFinish()
  self:InitStepTypeMap()
  self:UpdateProgress()
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:BindEvent_HilbertHUD_Btn_Btn_ClickArea_OnClicked()
  _SP.SystemFunctionController:SwitchDependentGroup("HilbertActivatorBagDependent", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Normal", {BagType = 1}, false)
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:OnInputDeviceChanged(DeviceType)
  if 1 == DeviceType then
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_Img_Arrow_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("HilbertHUD_Btn_UMG_InputPrompt_Txt_Key_Text", 1000001201)
  elseif 2 == DeviceType then
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_UMG_InputPrompt_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_Img_Arrow_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingLocalizedText("HilbertHUD_Btn_UMG_InputPrompt_Txt_Key_Text", 1000001009)
  elseif 3 == DeviceType then
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_UMG_InputPrompt_Visibility", UE.ESlateVisibility.Collapsed)
    self:SetWidgetLuaBindingValue("HilbertHUD_Btn_Img_Arrow_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:InitStepTypeMap()
  self.StepTypeMap = {}
  local WantedStepInfo = self.WantedPosterGameplayModule:GetWantedStepInfo()
  local RouteID = WantedStepInfo.RouterID
  local P_WantedPosterProcessTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterProcessTable)
  if not P_WantedPosterProcessTable then
    return
  end
  for _, Config in pairs(P_WantedPosterProcessTable) do
    if Config.RouteID == RouteID and Config.StepCount then
      self.StepTypeMap[Config.StepCount] = Config.StepType
    end
  end
end

function c_UMG_WP_HilbertHotelExploreHUD_V3:UpdateProgress()
  if self.HUDInfoController then
    self.HUDInfoController:RefreshProgress()
  end
end

return c_UMG_WP_HilbertHotelExploreHUD_V3
