local c_UMG_RealEstate_Buy_House = _SP.MakeClass("Module/CommonSubModule/SubModule_SceneWidgetManager/Controller/SceneWidgetControllerBase")

function c_UMG_RealEstate_Buy_House:OnInitialize()
  self.HouseInfoWidgetSystem = self.ParentSubModule:GetSubModuleSystem("HouseInfoWidgetSystem")
  self.HouseModule = self:GetOtherSubModule("House")
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.HouseInfoWidgetSystem:RegisterBuySuccessDelegate(self, self.OnHouseStateChanged)
  self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self, self.OnActionInFocusPress)
  self.InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self, self.OnActionInFocusRelease)
  self.HouseIcons = {}
  self.HouseState = nil
  self.HouseIconDelegate = nil
  self.IconLoadHandle = nil
  self.DynamicCreatedControllerID = nil
  self.DynamicCreatedLoadHandles = nil
  self.DynamicCreatedBinds = {}
end

function c_UMG_RealEstate_Buy_House:OnUnInitialize()
  self.HouseInfoWidgetSystem:UnregisterBuySuccessDelegate()
  self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, true, self)
  self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.ActionInFocus, false, self)
  if self.IconLoadHandle then
    _SP.LoadManager:ReleaseLoadHandle(self.IconLoadHandle)
    self.IconLoadHandle = nil
  end
  self.HouseIcons = {}
end

function c_UMG_RealEstate_Buy_House:OnShow()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshUI()
end

function c_UMG_RealEstate_Buy_House:OnPlayReversedLevelMaxInAnimEnd()
  self:OnHouseStateChanged()
end

function c_UMG_RealEstate_Buy_House:OnHidden()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealEstate_Buy_House:OnHouseStateChanged(HouseID, CurrentState)
  if not HouseID then
    return
  end
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    return
  end
  local OwnerNameID = self.HouseModule:GetHousePropertyOwnerName(HouseID)
  local OwnerName = _SP.MultiLanguageManager:GetLanguageTransData(OwnerNameID)
  local Switch_State_Index = 3
  _SP.Logger.Log("c_UMG_RealEstate_Buy_House>>>OnHouseStateChanged>>>SetTargetText")
  self.WidgetBP.Txt_Property_Describe:SetTargetText(OwnerName)
  self.WidgetBP.Switch_State:SetActiveWidgetIndex(Switch_State_Index)
  self.WidgetBP.VerticalBox_Task:SetRenderOpacity(0)
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "GotIt_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayGotItInAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
  self.WidgetBP.Panel_Click:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:CreateHouseIcon()
  self.HouseBoughtFlag = true
end

function c_UMG_RealEstate_Buy_House:OnPlayGotItInAnimEnd()
  self:RefreshUI()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Switch_In",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlaySwitchInAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_RealEstate_Buy_House:OnPlaySwitchInAnimEnd()
  local Args = {
    WidgetBP = self.WidgetBP,
    AnimationName = "Common_Out",
    bIsReusable = false,
    LuaObject = self,
    Callback = self.OnPlayCommonOutAnimEnd,
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  self:PlayUserWidgetAnimation(Args)
end

function c_UMG_RealEstate_Buy_House:OnPlayCommonOutAnimEnd()
  self.HouseInfoWidgetSystem:FinishBuyHouse()
end

function c_UMG_RealEstate_Buy_House:OnLoadHouseIcon(DelegateID, Image, Widget, IconPath, ErrorCode)
  _SP.LoadManager:ReleaseLoadHandle(DelegateID)
  if DelegateID == self.IconLoadHandle then
    self.IconLoadHandle = nil
  end
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_RealEstate_Buy_House:OnLoadHouseIcon load failed, IconPath=%s, ErrorCode=%s", tostring(IconPath), tostring(ErrorCode))
    return
  end
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  else
    _SP.Logger.LogError("c_UMG_RealEstate_Buy_House:OnLoadHouseIcon Image or Widget is nil, IconPath=%s", tostring(IconPath))
  end
end

function c_UMG_RealEstate_Buy_House:RefreshUI(FakeHouseState)
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseState = self.HouseInfoWidgetSystem:GetHouseState(HouseID)
  if FakeHouseState then
    HouseState = FakeHouseState
  end
  _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>RefreshUI>>>HouseState:%s>>>FakeHouseState:%s>>>HouseID:%d", HouseState, FakeHouseState, HouseID)
  local HouseData = self.HouseModule:GetHouseV2Data(HouseID) or {}
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>RefreshUI>>>HouseData:%s", _SP.SPUtil.print_r_dump(HouseData or {}))
  _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>RefreshUI>>>HouseBuyData:%s", _SP.SPUtil.print_r_dump(HouseBuyData or {}))
  _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>RefreshUI>>>CoreHouseData:%s", _SP.SPUtil.print_r_dump(self.HouseModule:GetHouseV2Data(1) or {}))
  if not HouseBuyData then
    return
  end
  local EnoughCoin = self.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local TxtColorIndex = EnoughCoin and 0 or 1
  local PriceColor = UE.FSlateColor()
  PriceColor.SpecifiedColor = self:GetFundTextColor(EnoughCoin)
  local BuySuccessColor = UE.FSlateColor()
  BuySuccessColor.SpecifiedColor = self:GetFundTextColor(true)
  local PropertyNameID = self.HouseModule:GetHousePropertyOwnerName(HouseID)
  local RealEstateName = _SP.MultiLanguageManager:GetLanguageTransData(PropertyNameID)
  local _, ShopSubAddress = self:GetShopFullAddress(HouseBuyData)
  local BusinessName = HouseBuyData.BusinessName ~= nil and _SP.MultiLanguageManager:GetLanguageTransData(HouseBuyData.BusinessName) or ""
  local LevelText = string.format("%s%s", _SP.MultiLanguageManager:GetLanguageTransData(1920100081), HouseData.Level or 1)
  self.WidgetBP.Txt_Position:SetText(ShopSubAddress)
  if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Central and HouseState == UE.ESPHouseItemState.Opening then
    self.WidgetBP.Txt_Position:SetText(BusinessName)
    self.WidgetBP.Rh_Txt_Num:SetText(ShopSubAddress)
  end
  self.WidgetBP.Txt_Tittle_Lv:SetText(LevelText)
  self.WidgetBP.Txt_Property:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100007))
  self.WidgetBP.Txt_Property_Describe:SetCurText(RealEstateName)
  self.WidgetBP.Txt_Price_Num_Small:SetText(self.HouseInfoWidgetSystem:GetFormattedPrice(HouseData.EstimateIncome))
  self.WidgetBP.Txt_Price_Num_Yellow:SetText(self.HouseModule:FormatNumber(HouseBuyData.HousePrice))
  self.WidgetBP.Txt_Price_Num_Red:SetText(self.HouseModule:FormatNumber(HouseBuyData.HousePrice))
  self.WidgetBP.Switch_Txt_Color:SetActiveWidgetIndex(TxtColorIndex)
  self.WidgetBP.Txt_Describe_CurrentFunds:SetText(self.HouseModule:FormatNumber(MyCoinNum))
  self.WidgetBP.Txt_Describe_PlayerCoins:SetText(self.HouseModule:FormatNumber(MyCoinNum))
  self.WidgetBP.Txt_Describe_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100111))
  local PurchaseTxt = _SP.MultiLanguageManager:GetLanguageTransData(1920100013)
  self.WidgetBP.Txt_Purchase:SetText(_SP.RichTextUtil.TryRichTextConversation(PurchaseTxt))
  if self.WidgetBP.Txt_Price_Describe_Top then
    self.WidgetBP.Txt_Price_Describe_Top:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100078))
    self.WidgetBP.Txt_Price_Describe_Top:SetDefaultColorAndOpacity(BuySuccessColor)
    self.WidgetBP.Txt_Price_Describe_Top:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.Txt_Price_Describe_Gotit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100078))
  self.WidgetBP.Txt_NotOpen:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1920100062))
  self.WidgetBP.HandleKey_Btn_Mouse:SetVisibility(UE.ESlateVisibility.Collapsed)
  local PropertyStateTextMap = {
    [UE.ESPHouseItemState.Opening] = 1920100071,
    [UE.ESPHouseItemState.ToBeOpened] = 1920100091
  }
  local PropertyStateTextID = PropertyStateTextMap[HouseState] or 1920100011
  local PropertyStateText = _SP.MultiLanguageManager:GetLanguageTransData(PropertyStateTextID)
  local TaskDescText = self:GetTaskNameFromFullTaskDesc(_SP.MultiLanguageManager:GetLanguageTransData(1920100049))
  self.WidgetBP.Txt_Task:SetText(PropertyStateText)
  self.WidgetBP.Txt_Task_Describe:SetText(TaskDescText)
  local SizeBoxPriceVisibility = HouseState ~= UE.ESPHouseItemState.ToBeOpened and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local BtnClickAreaVisibility = UE.ESlateVisibility.Visible
  local RhTxtNumVisibility = UE.ESlateVisibility.Collapsed
  local SizeBoxNumVisibility = UE.ESlateVisibility.Collapsed
  if HouseState == UE.ESPHouseItemState.ToBeOpened or HouseState == UE.ESPHouseItemState.Opening then
    BtnClickAreaVisibility = UE.ESlateVisibility.Collapsed
    if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
      SizeBoxNumVisibility = UE.ESlateVisibility.SelfHitTestInvisible
    end
  end
  if HouseState == UE.ESPHouseItemState.Opening and HouseBuyData.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
    RhTxtNumVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  local ToBeOpenedVisibility = HouseState == UE.ESPHouseItemState.ToBeOpened and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  local HouseLevelVisibility = UE.ESlateVisibility.Collapsed
  if HouseBuyData.HouseType == _SP.CommonEnumType.EnmHouseType.Central and HouseState == UE.ESPHouseItemState.Opening then
    HouseLevelVisibility = UE.ESlateVisibility.SelfHitTestInvisible
  end
  if EnoughCoin then
    self.WidgetBP.Panel_Describe:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Panel_Describe_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    self.WidgetBP.Panel_Describe:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Panel_Describe_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.Txt_Task_Describe:SetVisibility(ToBeOpenedVisibility)
  self.WidgetBP.Panel_Click:SetVisibility(BtnClickAreaVisibility)
  self.WidgetBP.SizeBox_Num:SetVisibility(SizeBoxNumVisibility)
  self.WidgetBP.Txt_Tittle_Lv:SetVisibility(HouseLevelVisibility)
  self.WidgetBP.Rh_Txt_Num:SetVisibility(RhTxtNumVisibility)
  self.WidgetBP.Txt_NotOpen:SetVisibility(ToBeOpenedVisibility)
  local Switch_State_Index = HouseState ~= UE.ESPHouseItemState.Opening and 1 or 0
  if HouseState == UE.ESPHouseItemState.ToBeOpened then
    Switch_State_Index = 4
  end
  _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>RefreshUI>>>Switch_State_Index:%d", Switch_State_Index)
  self.WidgetBP.Switch_State:SetActiveWidgetIndex(Switch_State_Index)
  self.WidgetBP.Img_Btn_BG_Golden:SetVisibility(EnoughCoin and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Txt_Purchase:SetRenderOpacity(EnoughCoin and 1.0 or 0.4)
  self:CreateHouseIcon()
  self.HouseState = HouseState
end

function c_UMG_RealEstate_Buy_House:GetShopFullAddress(HouseBuyData)
  local ShopFullAddressText = self:GetLocalShopFullAddress(HouseBuyData)
  local ShopSubAddressText = self:GetLocalShopFullAddress(HouseBuyData, true)
  return ShopFullAddressText, ShopSubAddressText
end

function c_UMG_RealEstate_Buy_House:GetLocalShopFullAddress(HouseInfo, bIsSub)
  local ShopAddressList, ShopFullAddress = {}, ""
  local ShopAddress = bIsSub and HouseInfo.ShopAddressSub or HouseInfo.ShopAddress
  if ShopAddress then
    if type(ShopAddress) == "table" then
      ShopAddressList = _SP.SPUtil.clone(ShopAddress)
    else
      ShopAddressList[#ShopAddressList + 1] = ShopAddress
    end
    local ShopAddressSuffixList = {}
    local ShopAddressNum, ShopAddressNote = HouseInfo.ShopAddressNum, HouseInfo.ShopAddressNote
    if ShopAddressNum then
      table.insert(ShopAddressSuffixList, "{" .. ShopAddressNum .. "}")
    end
    if ShopAddressNote then
      table.insert(ShopAddressSuffixList, ShopAddressNote)
    end
    table.insert(ShopAddressList, table.concat(ShopAddressSuffixList))
    local ShopAddressListText = string.format("<Address %s></Address>", table.concat(ShopAddressList, "|"))
    ShopFullAddress = _SP.RichTextUtil.TryRichTextConversation(ShopAddressListText)
    _SP.Logger.LogFormat("c_UMG_RealEstate_Buy_House>>>GetLocalShopFullAddress>>>ShopAddressSuffixList:%s>>>ShopFullAddress:%s>>>bIsSub:%s", ShopAddressSuffixList, ShopFullAddress, bIsSub)
  end
  return ShopFullAddress
end

function c_UMG_RealEstate_Buy_House:GetTaskNameFromFullTaskDesc(TaskTips)
  local Result = ""
  local MatchStr = string.match(TaskTips, "<[^>]+>(.-)</>")
  if MatchStr then
    Result = "<S_Highlight36>" .. MatchStr .. "</>"
  end
  return Result
end

function c_UMG_RealEstate_Buy_House:GetFundTextColor(EnoughCoin)
  local DefaultColor = _SP.UIUtil.HexToFLinearColor("E0A12CFF")
  local NotEnoughColor = _SP.UIUtil.HexToFLinearColor("730F0CFF")
  return EnoughCoin and DefaultColor or NotEnoughColor
end

function c_UMG_RealEstate_Buy_House:CreateHouseIcon()
  local IconPath = self.HouseInfoWidgetSystem:GetHouseIconPath()
  if nil ~= IconPath then
    if self.IconLoadHandle then
      _SP.LoadManager:ReleaseLoadHandle(self.IconLoadHandle)
      self.IconLoadHandle = nil
    end
    self.IconLoadHandle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadHouseIcon, {
      self.WidgetBP.Img_Tittle_Icon,
      IconPath
    }, "RealEstate")
  end
end

function c_UMG_RealEstate_Buy_House:OnActionInFocusPress()
  local HouseID = self.HouseInfoWidgetSystem:GetFocusOnHouseId()
  local HouseState = self.HouseInfoWidgetSystem:GetHouseState(HouseID)
  if HouseState == UE.ESPHouseItemState.ToBeOpened or HouseState == UE.ESPHouseItemState.Opening then
    return
  end
  local HouseBuyData = self.HouseInfoWidgetSystem:GetHouseBuyData()
  if not HouseBuyData then
    return
  end
  local HouseData = self.HouseModule:GetHouseV2Data(HouseID) or {}
  local EnoughCoin = self.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local PopupModule = self:GetOtherSubModule("Popup")
  if not EnoughCoin then
    self.WidgetBP:PlayAnimation(self.WidgetBP.Insufficient)
    if HouseData.HouseType == _SP.CommonEnumType.EnmHouseType.Central then
      PopupModule:ShowToastWidgetByID(1920100108)
    else
      PopupModule:ShowToastWidgetByID(1920100087)
    end
    return
  end
  self.HouseInfoWidgetSystem:StartBuyHouse(self.HouseInfoWidgetSystem:GetFocusOnHouseId())
end

function c_UMG_RealEstate_Buy_House:OnActionInFocusRelease()
end

function c_UMG_RealEstate_Buy_House:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    self:OnRemoveGamepadOperation()
  end
end

function c_UMG_RealEstate_Buy_House:OnEnterGamepadOperation()
  self.WidgetBP.HandleKey_Btn_Mouse:SetText("<img id=\"Gamepad_RightShoulder\"/>")
end

function c_UMG_RealEstate_Buy_House:OnRemoveGamepadOperation()
  self.WidgetBP.HandleKey_Btn_Mouse:SetText("<img id=\"LeftMouseButton\"/>")
end

function c_UMG_RealEstate_Buy_House:LoadMobileBuyHouseWidget()
  local WidgetList = {
    {
      WidgetName = "UMG_RealEstate_Buy_House_Mian_Mobile",
      WindowLayer = UE.ESPGameUIWindowLayer.LayerDefault,
      WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealEstate/UMG_RealEstate_Buy_House_Mian_Mobile.UMG_RealEstate_Buy_House_Mian_Mobile_C",
      ZOrder = 0,
      LuaFile = "Module/CommonSubModule/SubModule_RealEstate/Controller/c_UMG_RealEstate_Buy_House_Mian_Mobile"
    }
  }
  self.DynamicCreatedLoadHandles = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self.ParentSubModule, WidgetList, "UMG_RealEstate_Buy_House_Mian_Mobile", self, self.OnMobileBuyHouseWidgetAssetLoaded, "UMG_RealEstate_Buy_House_Mian_Mobile")
end

function c_UMG_RealEstate_Buy_House:OnMobileBuyHouseWidgetAssetLoaded(HandleID, LoadedAssetList, Tag)
  self.DynamicCreatedControllerID = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, self.ParentSubModule, self.ParentSubModule:GetViewModel().ViewModelID, self, self.OnMobileBuyHouseWidgetCreated, Tag)
end

function c_UMG_RealEstate_Buy_House:OnMobileBuyHouseWidgetCreated(ControllerIDList)
  local WidgetController = self.ViewModel:GetWidgetLuaObjectByID(ControllerIDList[1])
  if not WidgetController then
    _SP.Logger.LogWarn("Cannot Find Controller UMG_RealEstate_Buy_House_Mian_Mobile")
    return
  end
  self.ViewModel:OpenWidget("UMG_RealEstate_Buy_House_Mian_Mobile")
  self.MobileBuyWidget = WidgetController
end

function c_UMG_RealEstate_Buy_House:DestroyMobileBuyHouseWidgetCreated()
  if _SP.SPUtil.CountTableNum(self.DynamicCreatedControllerID) > 0 then
    for _, ControllerID in pairs(self.DynamicCreatedControllerID) do
      _SP.UIManager.UILoader:DestroyCreatedUserWidget(ControllerID)
    end
    self.DynamicCreatedControllerID = nil
  end
  if _SP.SPUtil.CountTableNum(self.DynamicCreatedLoadHandles) > 0 then
    for _, HandleID in pairs(self.DynamicCreatedLoadHandles) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
    self.DynamicCreatedLoadHandles = nil
  end
end

return c_UMG_RealEstate_Buy_House
