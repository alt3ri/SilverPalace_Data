local EstateContextBase = {}
EstateContextBase.EState = {
  NotFound = 1,
  NotPurchased = 2,
  Purchased = 3
}
EstateContextBase.AllSlotNames = {
  "Slot_Landmark",
  "Slot_PrimaryEstate",
  "Slot_NearbyEstate",
  "Slot_IntelEstate",
  "Slot_InteriorEstate"
}

function EstateContextBase:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
end

function EstateContextBase:_DetectState(HouseID)
  if self.Controller.HouseModule:IsOwnedHouse(HouseID) then
    return EstateContextBase.EState.Purchased
  end
  return EstateContextBase.EState.NotPurchased
end

function EstateContextBase:_BuildHeadInfoArgs(HouseID)
  return {
    InputHouseID = nil,
    TextLevel = nil,
    IsMaxLevel = nil
  }
end

function EstateContextBase:ShowNotFound(HouseID)
end

function EstateContextBase:ShowNotPurchased(HouseID)
  error("EstateContextBase:ShowNotPurchased is abstract, must be overridden by subclass")
end

function EstateContextBase:ShowPurchased(HouseID)
  error("EstateContextBase:ShowPurchased is abstract, must be overridden by subclass")
end

function EstateContextBase:RefreshTrackButtonText(ButtonText)
end

function EstateContextBase:OnInit()
end

function EstateContextBase:OnShow()
end

function EstateContextBase:OnHidden()
end

function EstateContextBase:OnInputDeviceChanged(DeviceType)
end

function EstateContextBase:Open(HouseID)
  self:_SwitchSlotsExclusive()
  self:_PlayInAnimation()
  self:_SetTopNavigationContextId()
  local HeadArgs = self:_BuildHeadInfoArgs(HouseID)
  self.Controller.RealtyDetailSystem:RefreshRightHeadInfo(self.Controller, self.MiddleName, HeadArgs.InputHouseID, HeadArgs.TextLevel, HeadArgs.IsMaxLevel)
  local State = self:_DetectState(HouseID)
  local InputHouseID = HeadArgs.InputHouseID
  if State == EstateContextBase.EState.NotFound then
    self:ShowNotFound(HouseID)
  elseif State == EstateContextBase.EState.NotPurchased then
    self.Controller.RealtyDetailSystem:RefreshPurchasedState(self.Controller, self.MiddleName, InputHouseID)
    self.Controller.RealtyDetailSystem:RefreshRightNotPurchasedInfo(self.Controller, self.MiddleName, InputHouseID)
    self:ShowNotPurchased(HouseID)
  else
    self.Controller.RealtyDetailSystem:RefreshPurchasedState(self.Controller, self.MiddleName, InputHouseID)
    self:ShowPurchased(HouseID)
  end
end

function EstateContextBase:_SwitchSlotsExclusive()
  self.Controller:RenderDetailsCommonSlotsExclusive(self.SlotName)
end

function EstateContextBase:_PlayInAnimation()
  local AnimRoot = self.AnimRoot or self.Controller.WidgetBP["UMG_RS_Details_" .. self.MiddleName]
  if not AnimRoot then
    return
  end
  self.Controller:StopUserWidgetAnimation(AnimRoot, "Common_Out")
  local args = {
    WidgetBP = AnimRoot,
    AnimationName = "Common_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self.Controller:PlayUserWidgetAnimation(args)
end

function EstateContextBase:_SetTopNavigationContextId()
  if self.TopNavIndex then
    _SP.UIManager:SetNavigationContextId(self.Controller.WidgetBP, self.TopNavIndex, false, false)
  end
end

function EstateContextBase:OnUnInit()
  if self.EntryBindIDs then
    for _, v in ipairs(self.EntryBindIDs) do
      if nil ~= v then
        _SP.DelegateEntry:UnRegisterCppDelegate(v)
      end
    end
    self.EntryBindIDs = nil
  end
  self:OnHidden()
end

function EstateContextBase:_UnRegisterBtnBindList(listFieldName)
  local list = self[listFieldName]
  if list then
    for _, value in ipairs(list) do
      if nil ~= value then
        _SP.DelegateEntry:UnRegisterCppDelegate(value)
      end
    end
    self[listFieldName] = {}
  end
end

return EstateContextBase
