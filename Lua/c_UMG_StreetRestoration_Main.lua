local c_UMG_StreetRestoration_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StreetRestoration_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Dynamic_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture
  }
  self.System = self:GetSubModuleSystem("MainSystem")
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
end

function c_UMG_StreetRestoration_Main:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
end

function c_UMG_StreetRestoration_Main:OnShow()
  local Path = self.System:GetImgPath()
  self.IconLoad:LoadIcon(Path, self, self.OnLoadIcon)
  local Scale = 1
  Scale = self.WidgetBP.User_Scale_PC and self.WidgetBP.User_Scale_PC or 1
  self.WidgetBP.SPScaleBox_MainPhoto:SetUserSpecifiedScale(Scale)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.UpdateInputDevice)
  self:UpdateInputDevice(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_StreetRestoration_Main:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_StreetRestoration_Main:OnLoadIcon(Texture)
  if not Texture then
    return
  end
  local photoMaterial = self.WidgetBP.Img_Dynamic:GetDynamicMaterial()
  photoMaterial:SetTextureParameterValue("FGTexture", Texture)
end

function c_UMG_StreetRestoration_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_StreetRestoration_Main:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.System:TryExitSystem()
  self.System:OpenStreetRestorationPopupUI()
end

function c_UMG_StreetRestoration_Main:UpdateInputDevice(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingValue("UMG_Close_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("UMG_Close_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_StreetRestoration_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_StreetRestoration_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  if self.WidgetBP.Overlay_Operation then
    local OverlaySlot = self.WidgetBP.Overlay_Operation:AddChild(Controller.WidgetBP)
    OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
    OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  end
  local OperationList_Gamepad = {
    {DescID = 1000012122}
  }
  Controller:SetOperationOnGamepad(OperationList_Gamepad)
end

function c_UMG_StreetRestoration_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

return c_UMG_StreetRestoration_Main
