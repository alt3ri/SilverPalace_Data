local InteriorEstateContext = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")

function InteriorEstateContext:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
  self.HouseType = _SP.CommonEnumType.EnmHouseType.Interior
  self.MiddleName = "InteriorEstate"
  self.SlotName = "Slot_InteriorEstate"
  self.TopNavIndex = 5
  self.CurrHouseID = nil
  self.MaxSkillCount = 10
  self.CohabitantConfig = nil
  self.InteriorReward_BtnBindList = nil
  self.InteriorCohabitant_BtnBindList = nil
  self.InteriorStewardSkill_BtnBindList = nil
  self.InteriorRewardListBindEvents = {}
  self.InteriorCohabitantListBindEvents = {}
  self.InteriorStewardSkillListBindEvents = {}
  self.HouseInteriorInfo = {}
end

function InteriorEstateContext:OnInit()
  local Controller = self.Controller
  local Widget = Controller.WidgetBP.UMG_RS_Details_InteriorEstate
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_Reward.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRewardList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_Reward.UniFallView_Require.BP_OnEntryReleased, self, self.ReleasedRewardList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_Cohabitant_List.UniFallView_Avatar.BP_OnEntryInitialized, self, self.RefreshCohabitantItem)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_Cohabitant_List.UniFallView_Avatar.BP_OnEntryReleased, self, self.ReleasedCohabitantItem)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_StewardSkills_List.UniFallView_Skill.BP_OnEntryInitialized, self, self.RefreshStewardSkillItem)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UMG_RS_Item_StewardSkills_List.UniFallView_Skill.BP_OnEntryReleased, self, self.ReleasedStewardSkillItem)
end

function InteriorEstateContext:OnShow()
  self.InteriorReward_BtnBindList = {}
  self.InteriorCohabitant_BtnBindList = {}
  self.InteriorStewardSkill_BtnBindList = {}
  local Controller = self.Controller
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Show.Btn_Location, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Cohabitant_List, 0)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_StewardSkills_List, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Reward, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_Purchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_GoHome, 1)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Cohabitant_List)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_StewardSkills_List)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Reward)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_Purchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_GoHome)
end

function InteriorEstateContext:OnHidden()
  self:_UnRegisterBtnBindList("InteriorReward_BtnBindList")
  self:_UnRegisterBtnBindList("InteriorCohabitant_BtnBindList")
  self:_UnRegisterBtnBindList("InteriorStewardSkill_BtnBindList")
  self:UnBindAllRewardListEvents()
  self:UnBindAllCohabitantListEvents()
  self:UnBindAllStewardSkillListEvents()
  local Controller = self.Controller
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Cohabitant_List)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_StewardSkills_List)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Reward)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_Purchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_InteriorEstate.Btn_GoHome)
end

function InteriorEstateContext:OnUnInit()
  local Base = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")
  if Base then
    Base.OnUnInit(self)
  end
  self.InteriorReward_BtnBindList = nil
  self.InteriorCohabitant_BtnBindList = nil
  self.InteriorStewardSkill_BtnBindList = nil
end

function InteriorEstateContext:OnLoadIcon(Texture, Widget, bIsMaterial)
  if Texture and Widget then
    if true == bIsMaterial then
      local Material = Widget:GetDynamicMaterial()
      if Material then
        Material:SetTextureParameterValue("BaseColorTexture", Texture)
      end
    else
      Widget:SetBrushFromTexture(Texture)
    end
  end
end

function InteriorEstateContext:OnBtnPurchasableClicked(HouseID)
  HouseID = HouseID or self.CurrHouseID
  if HouseID then
    local SubModuleConfig = self.Controller.RealtySystemModule.SubModuleConfig
    local bIsPurchased = self:_DetectState(HouseID) == self.EState.Purchased
    if not bIsPurchased then
      local ErrCode = self.Controller.HouseModule:CheckCanBuyHouse(HouseID)
      local bCanBuy = ErrCode == SubModuleConfig.EBuyValidationCode.Ok
      local TID, Params = nil, {}
      if ErrCode == SubModuleConfig.EBuyValidationCode.PriceNotEnough then
        TID = 1910000223
        Params = {
          _SP.MultiLanguageManager:GetLanguageTransData(1890000061)
        }
      elseif ErrCode == SubModuleConfig.EBuyValidationCode.InvestConditionNotEnough then
        TID = SubModuleConfig.TextID_InvestConditionNotEnough
      elseif ErrCode == SubModuleConfig.EBuyValidationCode.Both then
        local IntelCoinNotEnoughText = _SP.MultiLanguageManager:TryGetLocalizedText(1910000223, nil, _SP.MultiLanguageManager:GetLanguageTransData(1890000061))
        local InvestConditionNotEnoughText = _SP.MultiLanguageManager:GetLanguageTransData(1890100015)
        Params = {IntelCoinNotEnoughText, InvestConditionNotEnoughText}
        TID = 1030000320
      end
      if not bCanBuy then
        local PopupModule = self:_GetPopupModule()
        if PopupModule and TID then
          PopupModule:ShowToastWidgetByID(TID, nil, table.unpack(Params))
          return
        end
      end
      local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
      local Price = HouseData and tonumber(HouseData.Price) or 0
      local PriceText = self.Controller.HouseModule:FormatNumber(Price)
      local HouseName = self.Controller:GetHouseInfoName(HouseID)
      self.Controller:HandleSecondConfirm(1910000019, SubModuleConfig.InteriorLocID.BuyHouseConfirm, self.Controller._HandleInteriorPurchaseConfirmEvent, self.Controller._HandleInteriorPurchaseCancelEvent, PriceText, HouseName)
    end
  end
end

function InteriorEstateContext:Open(HouseID)
  local Controller = self.Controller
  Controller:RenderDetailsCommonSlotsExclusive(self.SlotName)
  Controller:StopUserWidgetAnimation(Controller.WidgetBP.UMG_RS_Details_InteriorEstate, "Common_Out")
  local args = {
    WidgetBP = Controller.WidgetBP.UMG_RS_Details_InteriorEstate,
    AnimationName = "Common_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  Controller:PlayUserWidgetAnimation(args)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP, self.TopNavIndex, false, false)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_Reward, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_InteriorEstate.UMG_RS_Item_StewardSkills_List, 1)
  local HeadArgs = self:_BuildHeadInfoArgs(HouseID)
  Controller.RealtyDetailSystem:RefreshRightHeadInfo(Controller, self.MiddleName, HeadArgs.InputHouseID, HeadArgs.TextLevel, HeadArgs.IsMaxLevel)
  local bIsPurchased = self:_DetectState(HouseID) == self.EState.Purchased
  Controller.RealtyDetailSystem:RefreshPurchasedState(Controller, self.MiddleName, HouseID)
  Controller:RenderDetailsCommonBg(self.MiddleName, bIsPurchased)
  if bIsPurchased then
    self:ShowPurchased(HouseID)
  else
    self:ShowNotPurchased(HouseID)
  end
  self:RefreshPurchasedState(HouseID)
  self:RefreshCohabitantInputPrompt(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function InteriorEstateContext:OnInputDeviceChanged(DeviceType)
  self:RefreshCohabitantInputPrompt(DeviceType)
end

function InteriorEstateContext:RefreshCohabitantInputPrompt(DeviceType)
  local bIsPurchased = self.Controller.HouseModule:IsOwnedHouse(self.CurrHouseID)
  local bIsGamepad = DeviceType == UE.EHardwareDevicePrimaryType.Gamepad
  local Visibility = bIsPurchased and bIsGamepad and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.Controller:SetWidgetLuaBindingValue("UMG_RS_Details_InteriorEstate_UMG_RS_Item_Cohabitant_List_InputPrompt_Visibility", Visibility)
end

function InteriorEstateContext:_BuildHeadInfoArgs(HouseID)
  self:_GenHouseInteriorInfo(HouseID)
  self:_GenCohabitantConfig()
  return {InputHouseID = HouseID}
end

function InteriorEstateContext:ShowNotPurchased(HouseID)
  local ItemRewardList = self.HouseInteriorInfo.ItemRewardList
  self.Controller:RenderInteriorEstateRewardList(_SP.SPUtil.CountTableNum(ItemRewardList))
  local ActivatedCount, TotalCount = self:_GetActivatedSkillCount()
  self.Controller:RenderInteriorEstateStewardSkillList(false, ActivatedCount, TotalCount, self.MaxSkillCount)
  self.Controller:RenderInteriorEstateCohabitantList(self.CohabitantConfig)
  self.Controller:RenderInteriorEstatePurchaseRequirement(HouseID)
  self.Controller:RenderInteriorEstatePrice(HouseID)
  self.Controller:RenderInteriorEstatePurchaseValidation(HouseID)
  self.Controller:RenderInteriorEstateInteriorPicture(HouseID)
  self.Controller.RealtyDetailSystem:RefreshPurchasedState(self.Controller, self.MiddleName, HouseID)
  self:RefreshPurchasedState(HouseID)
  _SP.UIManager:SetNavigationContextId(self.Controller.WidgetBP.UMG_RS_Details_InteriorEstate, 0)
end

function InteriorEstateContext:ShowPurchased(HouseID)
  local ItemRewardList = self.HouseInteriorInfo.ItemRewardList
  self.Controller:RenderInteriorEstateRewardList(_SP.SPUtil.CountTableNum(ItemRewardList))
  local ActivatedCount, TotalCount = self:_GetActivatedSkillCount()
  self.Controller:RenderInteriorEstateStewardSkillList(true, ActivatedCount, TotalCount, self.MaxSkillCount)
  self.Controller:RenderInteriorEstateCohabitantList(self.CohabitantConfig)
  self.Controller:RenderInteriorEstateInteriorPicture(HouseID)
  self.Controller:RenderInteriorEstatePurchaseValidation(HouseID)
  self.Controller:UpdateGoHomeBtnState(HouseID)
  self.Controller.RealtyDetailSystem:RefreshPurchasedState(self.Controller, self.MiddleName, HouseID)
  self:RefreshPurchasedState(HouseID)
  _SP.UIManager:SetNavigationContextId(self.Controller.WidgetBP.UMG_RS_Details_InteriorEstate, 1)
end

function InteriorEstateContext:RefreshPurchasedState(HouseID)
  local bIsPurchased = self.Controller.HouseModule:IsOwnedHouse(HouseID)
  local bCanTeleport = self.Controller.HouseModule:CanTeleportToHouseInterior(HouseID)
  local UMG_RS_Details_InteriorEstate = self.Controller.WidgetBP.UMG_RS_Details_InteriorEstate
  UMG_RS_Details_InteriorEstate.Notpurchased:SetVisibility(bIsPurchased and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  UMG_RS_Details_InteriorEstate.Purchased:SetVisibility(bIsPurchased and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  UMG_RS_Details_InteriorEstate.Btn_GoHome:SetIsEnabled(bCanTeleport)
end

function InteriorEstateContext:RefreshRewardList(DelegateID, Index, Widget)
  local RewardIndex = Index + 1
  self:BindRewardListEvents(RewardIndex, Widget)
end

function InteriorEstateContext:ReleasedRewardList(DelegateID, Index, Widget)
  local RewardIndex = Index + 1
  self:UnBindRewardListEvents(RewardIndex)
end

function InteriorEstateContext:RefreshCohabitantItem(DelegateID, Index, Widget)
  local CohabitantIndex = Index + 1
  if self.CohabitantConfig then
    local ButlerCharacterID = self.CohabitantConfig.ButlerCharacterID or 0
    local AllResidentCharacterIDList = self.CohabitantConfig.AllResidentCharacterIDList or {}
    local CurrResidentCharacterID = AllResidentCharacterIDList[CohabitantIndex]
    local ResidentCount = self.CohabitantConfig.ResidentCount
    local StateIndex, AvatarWidget, BgQualityWidget, CharacterHeadIconPath, CharacterQualityFramePath = 1 == CohabitantIndex and 3 or 1
    local StateVisibility = UE.ESlateVisibility.SelfHitTestInvisible
    if nil ~= CurrResidentCharacterID then
      StateIndex = 0
      AvatarWidget = Widget.Img_Avatar_NotSteward
      BgQualityWidget = Widget.Img_Bg_Quality_NotSteward
      if CurrResidentCharacterID == ButlerCharacterID then
        StateIndex = 2
        AvatarWidget = Widget.Img_Avatar_Steward
        BgQualityWidget = Widget.Img_Bg_Quality_Steward
      end
      local PlayerDetailDataModule = self:_GetPlayerDetailDataModule()
      if PlayerDetailDataModule then
        local CurrResidentCharacterInstID = PlayerDetailDataModule:GetInstIDByCharacterID(CurrResidentCharacterID, nil, true)
        CharacterHeadIconPath = PlayerDetailDataModule:GetCharacterHeadIcon(CurrResidentCharacterInstID)
        CharacterQualityFramePath = PlayerDetailDataModule:GetCharacterQualityFramePath(CurrResidentCharacterInstID)
      end
    elseif CohabitantIndex > ResidentCount then
      StateVisibility = UE.ESlateVisibility.Collapsed
    end
    if AvatarWidget then
      self.Controller.IconLoader:LoadIcon(CharacterHeadIconPath, self, self.OnLoadIcon, AvatarWidget, true)
    end
    if BgQualityWidget then
      self.Controller.IconLoader:LoadIcon(CharacterQualityFramePath, self, self.OnLoadIcon, BgQualityWidget)
    end
    Widget.SW_State:SetVisibility(StateVisibility)
    Widget.SW_State:SetActiveWidgetIndex(StateIndex)
  end
  self:BindCohabitantListEvents(CohabitantIndex, Widget)
end

function InteriorEstateContext:ReleasedCohabitantItem(DelegateID, Index, Widget)
  local CohabitantIndex = Index + 1
  self:UnBindCohabitantListEvents(CohabitantIndex)
end

function InteriorEstateContext:RefreshStewardSkillItem(DelegateID, Index, Widget)
  local SkillIndex, CurrSkillData, SkillConfig = Index + 1
  local DisplayLevelCap = 0
  local ButlerConfig = self:GetHouseButlerConfig() or {}
  local SkillGroupIDList = ButlerConfig.SkillGroupIDList or {}
  local CurrSkillGroupID = SkillGroupIDList[SkillIndex]
  local bIsHouseButlerValid = self:CheckHouseButlerIsValid(self.CurrHouseID)
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  if CurrSkillGroupID then
    local HomesteadButlerSystem = self:_GetHomesteadButlerSystem()
    if HomesteadButlerSystem then
      CurrSkillData = HomesteadButlerSystem:GetSkillDataBySkillGroup(CurrSkillGroupID)
      DisplayLevelCap = HomesteadButlerSystem:GetSkillGroupLevelCap(self.CurrHouseID, CurrSkillGroupID)
    end
    SkillConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseInteriorButlerSkillTable, CurrSkillGroupID)
  end
  Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.Collapsed)
  if not CurrSkillData then
    Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Img_NoSkill:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Skill:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local StateActiveIndex, bCanSkillGroupUpgrade, bCanSkillGroupUnlock, bSkillUpgradeCostEnough = 0, false, false, false
    if CurrSkillData.Level > 0 then
      local bHaveOwnedHouse = self.Controller.HouseModule:IsOwnedHouse(self.CurrHouseID)
      if bHaveOwnedHouse then
        StateActiveIndex = bIsHouseButlerValid and 2 or 1
        Widget.Panel_SkillLevel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      local LevelText = _SP.MultiLanguageManager:TryGetLocalizedText(1920100183, nil, tostring(CurrSkillData.Level))
      local bIsMaxLevel = DisplayLevelCap <= CurrSkillData.Level
      Widget.Text_Level:SetText(bIsMaxLevel and "Max" or LevelText)
      local TextColorTable = Widget.TextColor:ToTable()
      local LinearColor = TextColorTable[bIsMaxLevel and 1 or 2]
      if LinearColor then
        local SlateColor = UE.FSlateColor()
        SlateColor.SpecifiedColor = LinearColor
        Widget.Text_Level:SetColorAndOpacity(SlateColor)
      end
    end
    if HomesteadButlerModule and CurrSkillGroupID then
      bCanSkillGroupUpgrade = HomesteadButlerModule:CanSkillGroupUpgrade(self.CurrHouseID, CurrSkillGroupID)
      bCanSkillGroupUnlock = HomesteadButlerModule:CanSkillGroupUnlock(self.CurrHouseID, CurrSkillGroupID)
      bSkillUpgradeCostEnough = HomesteadButlerModule:CheckSkillGroupUngradeCostEnough(CurrSkillGroupID)
    end
    local bShowImgLight = (bCanSkillGroupUpgrade or bCanSkillGroupUnlock) and bSkillUpgradeCostEnough and 0 ~= StateActiveIndex
    Widget.SW_State:SetActiveWidgetIndex(StateActiveIndex)
    Widget.Img_Light:SetVisibility(bShowImgLight and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if SkillConfig then
    local SkillIcon = SkillConfig.SkillIcon
    if SkillIcon then
      self.Controller.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_Lock)
      self.Controller.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_NotActivated)
      self.Controller.IconLoader:LoadIcon(SkillIcon, self, self.OnLoadIcon, Widget.Img_Icon_Activated)
    end
  end
  self:BindStewardSkillListEvents(SkillIndex, Widget, nil ~= CurrSkillData)
end

function InteriorEstateContext:ReleasedStewardSkillItem(DelegateID, Index, Widget)
  local SkillIndex = Index + 1
  self:UnBindStewardSkillListEvents(SkillIndex)
end

function InteriorEstateContext:BindRewardListEvents(RewardIndex, Widget)
  self:UnBindRewardListEvents(RewardIndex)
  if not Widget then
    _SP.Logger.LogWarn("InteriorEstateContext:BindRewardListEvents Widget is nil, RewardIndex is %s", RewardIndex)
    return
  end
  local ItemRewardList, ItemRewardCountList = self:GetItemRewardInfoList()
  self.InteriorRewardListBindEvents[RewardIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.InteriorEstateRewardClickedEvent, RewardIndex)
  }
  local RewardID, RewardCount = (ItemRewardList or {})[RewardIndex], (ItemRewardCountList or {})[RewardIndex]
  if RewardID then
    self.InteriorRewardListBindEvents[RewardIndex].ListDelegateID = {
      _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.Controller.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardID, tostring(RewardCount or 0), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
    }
  end
end

function InteriorEstateContext:UnBindRewardListEvents(RewardIndex)
  local BindEvents = self.InteriorRewardListBindEvents[RewardIndex]
  if _SP.SPUtil.CountTableNum(BindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvents.OnClicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(BindEvents.ListDelegateID)
  end
  self.InteriorRewardListBindEvents[RewardIndex] = nil
end

function InteriorEstateContext:UnBindAllRewardListEvents()
  for RewardIndex, _ in pairs(self.InteriorRewardListBindEvents) do
    self:UnBindRewardListEvents(RewardIndex)
  end
  self.InteriorRewardListBindEvents = {}
end

function InteriorEstateContext:BindStewardSkillListEvents(SkillIndex, Widget, bHasSkill)
  self:UnBindStewardSkillListEvents(SkillIndex)
  if not Widget then
    _SP.Logger.LogWarn("InteriorEstateContext:BindStewardSkillListEvents Widget is nil, SkillIndex is %s", SkillIndex)
    return
  end
  self.InteriorStewardSkillListBindEvents[SkillIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.InteriorEstateStewardSkillClickedEvent, SkillIndex, bHasSkill)
  }
end

function InteriorEstateContext:UnBindStewardSkillListEvents(SkillIndex)
  local BindEvents = self.InteriorStewardSkillListBindEvents[SkillIndex]
  if _SP.SPUtil.CountTableNum(BindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvents.OnClicked)
  end
  self.InteriorStewardSkillListBindEvents[SkillIndex] = nil
end

function InteriorEstateContext:UnBindAllStewardSkillListEvents()
  for SkillIndex, _ in pairs(self.InteriorStewardSkillListBindEvents) do
    self:UnBindStewardSkillListEvents(SkillIndex)
  end
  self.InteriorStewardSkillListBindEvents = {}
end

function InteriorEstateContext:BindCohabitantListEvents(CohabitantIndex, Widget)
  self:UnBindCohabitantListEvents(CohabitantIndex)
  if not Widget then
    _SP.Logger.LogWarn("InteriorEstateContext:BindCohabitantListEvents Widget is nil, CohabitantIndex is %s", CohabitantIndex)
    return
  end
  self.InteriorCohabitantListBindEvents[CohabitantIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.InteriorEstateCohabitantClickedEvent, CohabitantIndex)
  }
end

function InteriorEstateContext:UnBindCohabitantListEvents(CohabitantIndex)
  local BindEvents = self.InteriorCohabitantListBindEvents[CohabitantIndex]
  if _SP.SPUtil.CountTableNum(BindEvents) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvents.OnClicked)
  end
  self.InteriorCohabitantListBindEvents[CohabitantIndex] = nil
end

function InteriorEstateContext:UnBindAllCohabitantListEvents()
  for CohabitantIndex, _ in pairs(self.InteriorCohabitantListBindEvents) do
    self:UnBindCohabitantListEvents(CohabitantIndex)
  end
  self.InteriorCohabitantListBindEvents = {}
end

function InteriorEstateContext:InteriorEstateCohabitantClickedEvent(DelegateID, CohabitantIndex)
  _SP.Logger.Log("InteriorEstateContext:InteriorEstateCohabitantClickedEvent CohabitantIndex is %s", CohabitantIndex)
  if self.CohabitantConfig then
    local AllResidentCharacterIDList = self.CohabitantConfig.AllResidentCharacterIDList or {}
    local CurrResidentCharacterID = AllResidentCharacterIDList[CohabitantIndex]
    local ResidentCount = self.CohabitantConfig.ResidentCount
    if not CurrResidentCharacterID and CohabitantIndex <= ResidentCount then
      if self.Controller.HouseModule:CanTeleportToHouseInterior(self.CurrHouseID) then
        if self.CurrHouseID then
          self.Controller.HouseModule:TeleportToHouseInterior(self.CurrHouseID)
        end
      else
        self.Controller:BindEvent_UMG_RS_Details_InteriorEstate_UMG_RS_Show_Btn_Location_Btn_Click_OnClicked()
      end
    end
  end
end

function InteriorEstateContext:InteriorEstateRewardClickedEvent(DelegateID, RewardIndex)
  if self.HouseInteriorInfo then
    local ItemRewardList = self.HouseInteriorInfo.ItemRewardList
    if _SP.SPUtil.CountTableNum(ItemRewardList) > 0 then
      local Args = {
        ItemListIds = ItemRewardList,
        CurClickIndex = RewardIndex,
        isShowJumpLocked = false
      }
      local PopupModule = self:_GetPopupModule()
      if not PopupModule then
        _SP.Logger.LogWarn("InteriorEstateContext:InteriorEstateRewardClickedEvent PopupModule is nil")
        return
      end
      PopupModule:OnShowPropsTips(Args, "RealtySystemDetailUI")
    end
  end
end

function InteriorEstateContext:InteriorEstateStewardSkillClickedEvent(DelegateID, SkillIndex, bHasSkill)
  _SP.Logger.Log("InteriorEstateContext:InteriorEstateStewardSkillClickedEvent SkillIndex is %s bHasSkill is %s", SkillIndex, bHasSkill)
  local ButlerConfig = self:GetHouseButlerConfig() or {}
  local SkillGroupIDList = ButlerConfig.SkillGroupIDList or {}
  local CurrSkillGroupID = SkillGroupIDList[SkillIndex]
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  if HomesteadButlerModule and bHasSkill then
    HomesteadButlerModule:OpenButlerSkillUI(self.CurrHouseID, CurrSkillGroupID)
  end
end

function InteriorEstateContext:_GenHouseInteriorInfo(HouseID)
  self.HouseInteriorInfo = {}
  local DetailSystem = self.Controller.RealtyDetailSystem
  if not DetailSystem then
    _SP.Logger.LogWarn("InteriorEstateContext:_GenHouseInteriorInfo DetailSystem is nil")
  else
    local HouseInteriorInfo = DetailSystem:GetHouseInteriorTableInfo(HouseID)
    local ItemReward, ItemRewardCount = HouseInteriorInfo.ItemReward, HouseInteriorInfo.ItemRewardCount
    local ItemRewardList = _SP.SPUtil.split(ItemReward, "#")
    local ItemRewardCountList = _SP.SPUtil.split(ItemRewardCount, "#")
    HouseInteriorInfo.ItemRewardList = ItemRewardList
    HouseInteriorInfo.ItemRewardCountList = ItemRewardCountList
    HouseInteriorInfo.State = self:_DetectState(HouseID)
    self.HouseInteriorInfo = HouseInteriorInfo
  end
  self.CurrHouseID = HouseID
end

function InteriorEstateContext:_GetPopupModule()
  if not self.PopupModule then
    self.PopupModule = self.Controller:GetOtherSubModule("Popup")
  end
  return self.PopupModule
end

function InteriorEstateContext:_GetHomesteadButlerSystem()
  if not self.HomesteadButlerSystem then
    local HomesteadButlerModule = self:_GetHomesteadButlerModule()
    if HomesteadButlerModule then
      self.HomesteadButlerSystem = HomesteadButlerModule:GetSubModuleSystem("HomesteadButler")
    end
  end
  return self.HomesteadButlerSystem
end

function InteriorEstateContext:_GetHomesteadButlerModule()
  if not self.HomesteadButlerModule then
    self.HomesteadButlerModule = self.Controller:GetOtherSubModule("HomesteadButler")
  end
  return self.HomesteadButlerModule
end

function InteriorEstateContext:_GetPlayerDetailDataModule()
  if not self.PlayerDetailDataModule then
    self.PlayerDetailDataModule = self.Controller:GetOtherSubModule("PlayerDetailDataModule")
  end
  return self.PlayerDetailDataModule
end

function InteriorEstateContext:GetItemRewardInfoList()
  return self.HouseInteriorInfo.ItemRewardList, self.HouseInteriorInfo.ItemRewardCountList
end

function InteriorEstateContext:GetHouseButlerConfig(HouseID)
  HouseID = HouseID or self.CurrHouseID
  if not HouseID then
    _SP.Logger.LogWarn("InteriorEstateContext:GetCurrHouseButlerConfig HouseID:%s", HouseID)
    return
  end
  local ButlerSys = self:_GetHomesteadButlerSystem()
  if not ButlerSys then
    _SP.Logger.LogWarn("InteriorEstateContext:GetCurrHouseButlerConfig ButlerSys is nil")
    return
  end
  local ButlerConfig = ButlerSys:GetButlerConfigByHouseId(HouseID)
  return ButlerConfig
end

function InteriorEstateContext:CheckHouseButlerIsValid(HouseID)
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  if HomesteadButlerModule then
    return HomesteadButlerModule:GetHouseButlerCharacterIDByHouseID(HouseID) ~= nil
  end
  return false
end

function InteriorEstateContext:_GenCohabitantConfig()
  local HomesteadButlerModule = self:_GetHomesteadButlerModule()
  local CohabitantConfig = {}
  if self.CurrHouseID and HomesteadButlerModule then
    CohabitantConfig.ButlerCharacterID = HomesteadButlerModule:GetHouseButlerCharacterIDByHouseID(self.CurrHouseID)
    CohabitantConfig.ResidentCharacterIDList = HomesteadButlerModule:GetHouseResidentCharacterIDListByHouseID(self.CurrHouseID)
  end
  CohabitantConfig.ResidentCount = self.HouseInteriorInfo.ResidentCount or 0
  CohabitantConfig.State = self.HouseInteriorInfo.State
  CohabitantConfig.AllResidentCharacterIDList = {}
  _SP.CopyTable(CohabitantConfig.ResidentCharacterIDList or {}, CohabitantConfig.AllResidentCharacterIDList)
  local ButlerCharacterID = CohabitantConfig.ButlerCharacterID
  if ButlerCharacterID and 0 ~= ButlerCharacterID then
    local OrderedResidentCharacterIDList = {}
    local bHasButler = false
    for _, CharacterID in ipairs(CohabitantConfig.AllResidentCharacterIDList) do
      if CharacterID == ButlerCharacterID then
        bHasButler = true
      else
        OrderedResidentCharacterIDList[#OrderedResidentCharacterIDList + 1] = CharacterID
      end
    end
    if bHasButler then
      table.insert(OrderedResidentCharacterIDList, 1, ButlerCharacterID)
      CohabitantConfig.AllResidentCharacterIDList = OrderedResidentCharacterIDList
    end
  end
  if self.HouseInteriorInfo.State ~= self.EState.Purchased then
    CohabitantConfig.ShownResidentCount = tostring(CohabitantConfig.ResidentCount)
  else
    local ResidentCount = _SP.SPUtil.CountTableNum(CohabitantConfig.AllResidentCharacterIDList)
    CohabitantConfig.ShownResidentCount = string.format("%s/%s", ResidentCount, CohabitantConfig.ResidentCount)
  end
  self.CohabitantConfig = CohabitantConfig
end

function InteriorEstateContext:GetCohabitantConfig()
  return self.CohabitantConfig
end

function InteriorEstateContext:ClearCohabitantConfig()
  self.CohabitantConfig = nil
end

function InteriorEstateContext:_GetActivatedSkillCount()
  local ButlerConfig = self:GetHouseButlerConfig() or {}
  local SkillGroupIDList = ButlerConfig.SkillGroupIDList or {}
  local HomesteadButlerSystem = self:_GetHomesteadButlerSystem()
  local ActivatedCount = 0
  if HomesteadButlerSystem then
    for _, SkillGroupID in ipairs(SkillGroupIDList) do
      local SkillData = HomesteadButlerSystem:GetSkillDataBySkillGroup(SkillGroupID)
      if SkillData and (SkillData.Level or 0) > 0 then
        ActivatedCount = ActivatedCount + 1
      end
    end
  end
  return ActivatedCount, _SP.SPUtil.CountTableNum(SkillGroupIDList)
end

return InteriorEstateContext
