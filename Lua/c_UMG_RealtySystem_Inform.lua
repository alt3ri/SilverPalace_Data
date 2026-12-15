local c_UMG_RealtySystem_Inform = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_Inform:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Keyboard_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.GetPreciousItemTipSystem = self:GetSubModuleSystem("PreciousItemGet")
  self.Info = {}
  self.IconLoad = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HouseModule = _SP.ModuleManager.CurrentModule.SubModules.House
end

function c_UMG_RealtySystem_Inform:OnUnInitialize()
  if self.IconLoad then
    self.IconLoad:UnInitializeIconLoader()
    self.IconLoad = nil
  end
end

function c_UMG_RealtySystem_Inform:OnLoadData(TipInfo)
  local HouseID = TipInfo.id
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  local C_HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  local Info = {}
  Info.HouseID = HouseID
  Info.HouseName = _SP.MultiLanguageManager:GetLanguageTransData(C_HouseData.BusinessName)
  if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.LandMark then
    Info.IconIndex = 0
  else
    Info.IconIndex = 1
  end
  self.Info = Info
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_RealtySystem_Inform:OnImageLoadedFinish(Image)
  self.Info.Image = Image
  self.GetPreciousItemTipSystem:OnLoadDataFinished()
end

function c_UMG_RealtySystem_Inform:OnShow()
  self:SetInfo(self.Info)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.ParentSubModule:DisableHudSFT(self.WidgetName)
end

function c_UMG_RealtySystem_Inform:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.ParentSubModule:ResetHudSFT(self.WidgetName)
end

function c_UMG_RealtySystem_Inform:SetInfo(Info)
  self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", self.ParentSubModule.SubModuleConfig.TextID_DiscoverHouse)
  self:SetWidgetLuaBindingValue("Text_Name_Text", Info.HouseName)
  self:SetWidgetLuaBindingValue("SW_Icon_ActiveWidgetIndex", Info.IconIndex)
end

function c_UMG_RealtySystem_Inform:BindEvent_Btn_View_OnClicked()
  if self.Info and self.Info.HouseID then
    self.HouseModule:OpenHouseDetailByID(self.Info.HouseID)
  end
end

function c_UMG_RealtySystem_Inform:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:SetWidgetLuaBindingLocalizedText("Text_Keyboard_Text", 1000001009)
  else
    self.WidgetBinding.Text_Keyboard_Text = "<img id=\"H\"/>"
  end
end

function c_UMG_RealtySystem_Inform:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_View then
      self:BindEvent_Btn_View_OnClicked()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_H then
      self:BindEvent_Btn_View_OnClicked()
      return true
    end
  end
  return false
end

return c_UMG_RealtySystem_Inform
