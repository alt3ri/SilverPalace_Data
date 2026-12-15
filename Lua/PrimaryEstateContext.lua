local PrimaryEstateContext = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")

function PrimaryEstateContext:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
  self.HouseType = _SP.CommonEnumType.EnmHouseType.Central
  self.MiddleName = "PrimaryEstate"
  self.SlotName = "Slot_PrimaryEstate"
  self.TopNavIndex = 2
  self.PrimaryEstatePatrolRole_BtnBindList = nil
end

function PrimaryEstateContext:_BuildHeadInfoArgs(HouseID)
  local HouseV2Data = self.Controller.HouseModule:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    return {
      InputHouseID = nil,
      TextLevel = nil,
      IsMaxLevel = false
    }
  end
  return {
    InputHouseID = nil,
    TextLevel = HouseV2Data.Level,
    IsMaxLevel = HouseV2Data:IsAtMaxLevel()
  }
end

function PrimaryEstateContext:OnInit()
  local Controller = self.Controller
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Attribute.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Require.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRequireAttrList)
end

function PrimaryEstateContext:OnShow()
  self.PrimaryEstatePatrolRole_BtnBindList = {}
  if self.HousePropertyDelegateID then
    self.Controller.HouseModule:UnRegisterHousePropertyChangeDelegate(self.HousePropertyDelegateID)
    self.HousePropertyDelegateID = nil
  end
  self.HousePropertyDelegateID = self.Controller.HouseModule:RegisterHousePropertyChangeDelegate(self, self.OnHousePropertyChanged)
  local Controller = self.Controller
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Show.Btn_Location, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_NotPurchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Purchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade, 1)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_NotPurchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Purchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade)
end

function PrimaryEstateContext:OnHidden()
  if self.PrimaryEstatePatrolRole_BtnBindList then
    for _, value in ipairs(self.PrimaryEstatePatrolRole_BtnBindList) do
      if nil ~= value then
        _SP.DelegateEntry:UnRegisterCppDelegate(value)
      end
    end
    self.PrimaryEstatePatrolRole_BtnBindList = {}
  end
  if self.HousePropertyDelegateID then
    self.Controller.HouseModule:UnRegisterHousePropertyChangeDelegate(self.HousePropertyDelegateID)
    self.HousePropertyDelegateID = nil
  end
  self._LastInAnimHouseID = nil
  local Controller = self.Controller
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_NotPurchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Purchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade)
end

function PrimaryEstateContext:_PlayInAnimation()
  local HouseID = self.Controller.CustomViewTabList and self.Controller.CustomViewTabList[self.Controller.CurSelectCustomViewIndex] and self.Controller.CustomViewTabList[self.Controller.CurSelectCustomViewIndex].HouseID
  if HouseID and self._LastInAnimHouseID == HouseID then
    return
  end
  self._LastInAnimHouseID = HouseID
  local AnimRoot = self.AnimRoot or self.Controller.WidgetBP["UMG_RS_Details_" .. self.MiddleName]
  if not AnimRoot then
    return
  end
  self.Controller:StopUserWidgetAnimation(AnimRoot, "Common_Out")
  self.Controller:PlayUserWidgetAnimation({
    WidgetBP = AnimRoot,
    AnimationName = "Common_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  })
  if AnimRoot.Btn_LimitedText then
    self.Controller:PlayUserWidgetAnimation({
      WidgetBP = AnimRoot.Btn_LimitedText,
      AnimationName = "Common_In",
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    })
  end
end

function PrimaryEstateContext:ShowNotPurchased(HouseID)
  local Controller = self.Controller
  Controller:RenderPrimaryShowLevelVisibility(UE.ESlateVisibility.Collapsed)
  self:UpdateNotPurchased_BuyValidation(HouseID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate, 1, false)
end

function PrimaryEstateContext:ShowPurchased(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderPrimaryPurchasedTitles(SubModuleConfig.TextID_Stationed, SubModuleConfig.TextID_InitialIncome, SubModuleConfig.TextID_Upgrade)
  Controller:RenderPrimaryShowLevelVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:UpdatePurchased(HouseID)
end

function PrimaryEstateContext:UpdateNotPurchased_BuyValidation(HouseID)
  local Controller = self.Controller
  local IsEnoughMoney = Controller.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local IsEnoughCondition = Controller.HouseModule:IsSatisfyHouseBuyUnlockCondition(HouseID)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderPrimaryPurchaseTipVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_Tip_Purchase:WBPSetState(1)
  if IsEnoughMoney and IsEnoughCondition then
    Controller:RenderPrimaryPurchaseTipVisibility(UE.ESlateVisibility.Collapsed)
  elseif IsEnoughMoney then
    Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_InvestConditionNotEnough))
  elseif IsEnoughCondition then
    Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_CurrencyNotEnough))
  else
    Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_InvestCurrencyNotEnough))
  end
  Controller:_RefreshSWBtnNotpurchased("UMG_RS_Details_PrimaryEstate", HouseID)
end

function PrimaryEstateContext:UpdatePurchased(HouseID)
  local Controller = self.Controller
  self:_RefreshUpgradePanel(HouseID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate, 2, false)
  local StationedTeamWidget = Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_StationedTeam
  if not next(Controller.HouseDispatch) then
    StationedTeamWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  StationedTeamWidget:SetVisibility(UE.ESlateVisibility.Visible)
  local DispatchInfo = Controller.HouseModule:GetDispatchInfoConst(HouseID)
  Controller.PrimaryEstatePatrolElementList = Controller:GetDispatchIdentityByHouseID(HouseID) or {}
  local DispatchedCharacterList = DispatchInfo.DispatchedCharacterList or {}
  Controller.PrimaryEstatePatrolTeamList = Controller.PlayerDetailDataModule:GetCharacterIDListByInstIDList(DispatchedCharacterList)
  local CharacterID = Controller.PrimaryEstatePatrolTeamList[1] or 0
  if 0 == CharacterID then
    StationedTeamWidget.SW_State:SetActiveWidgetIndex(0)
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.WidgetSwitcher:SetActiveWidgetIndex(1)
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Badge:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate, 2, false)
  else
    StationedTeamWidget.SW_State:SetActiveWidgetIndex(1)
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.WidgetSwitcher:SetActiveWidgetIndex(0)
    local IconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterID)
    Controller.IconLoader:LoadIcon(IconPath, Controller, Controller.OnLoadIcon, -1, StationedTeamWidget.UMG_RealtySystem_AvatarBtn, "Icon_Avatar")
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Btn_Click:SetVisibility(UE.ESlateVisibility.Visible)
    StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Badge:SetVisibility(UE.ESlateVisibility.Visible)
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_PrimaryEstate, 3, false)
  end
  StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Img_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.PrimaryEstatePatrolRole_BtnBindList[1] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PrimaryEstatePatrolRole_BtnBindList[1])
  end
  if self.PrimaryEstatePatrolRole_BtnBindList[2] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.PrimaryEstatePatrolRole_BtnBindList[2])
  end
  self.PrimaryEstatePatrolRole_BtnBindList[1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Btn_Click.OnClicked, self, self.PrimaryEstatePatrolRoleClickedEvent, 1, 0 == CharacterID)
  self.PrimaryEstatePatrolRole_BtnBindList[2] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(StationedTeamWidget.UMG_RealtySystem_AvatarBtn.Badge.Btn_ClickArea.OnClicked, self, self.PrimaryEstatePatrolRoleClickedEvent, 1, 0 == CharacterID)
  local CurIncome = Controller.HouseModule:GetSingleIncomePerMinute(HouseID)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local MinuteText = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_PerMinute)
  Controller:RenderPrimaryPurchasedEarningsValue("+" .. CurIncome .. MinuteText, SubModuleConfig.TextID_InvestmentIncome)
  local FirstInstID = DispatchedCharacterList and DispatchedCharacterList[1] or 0
  if FirstInstID and 0 ~= FirstInstID then
    local HouseDispatchSystem = Controller.HouseModule:GetSubModuleSystem("HouseDispatch")
    local GlobalEffectList = HouseDispatchSystem:GetCharacterGlobalEffectListByInstID(FirstInstID, HouseID)
    local EffectDesc
    for _, SkillInfo in pairs(GlobalEffectList) do
      if SkillInfo.IsActive and SkillInfo.Description and SkillInfo.Description ~= "" then
        EffectDesc = SkillInfo.Description
        break
      end
    end
    if EffectDesc then
      Controller:RenderPrimaryStationedTextRaw(EffectDesc)
    else
      Controller:RenderPrimaryStationedTextLocalized(SubModuleConfig.LocID.StationReward)
    end
  else
    Controller:RenderPrimaryStationedTextLocalized(SubModuleConfig.LocID.StationReward)
  end
end

function PrimaryEstateContext:_RefreshUpgradePanel(HouseID)
  local Controller = self.Controller
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    return
  end
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local bIsMaxLevel = HouseV2Data:IsAtMaxLevel()
  local bGradeOk = Controller.HouseModule:IsSatisfyHouseUpgradeRequiredGrade(HouseID)
  local bAttrOk = Controller.HouseModule:IsSatisfyHouseUpgradeAttribute(HouseID)
  Controller:RenderPrimaryUpgradeBtnRootShow()
  if bIsMaxLevel then
    Controller:RenderPrimaryUpgradePanelMaxLevel(SubModuleConfig.TextID_LimitedTextMaxLevel)
  elseif not bGradeOk or not bAttrOk then
    local LimitedText = self:_BuildLimitedTextContent(HouseID)
    Controller:RenderPrimaryUpgradePanelLevelInsufficientRaw(LimitedText)
    Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade:WBPSetDisable(true)
  else
    Controller:RenderPrimaryUpgradePanelUpgradable(SubModuleConfig.TextID_Upgrade)
    Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.Btn_Upgrade:WBPSetDisable(false)
  end
  self:_RefreshCurrency(HouseID, HouseV2Data, bIsMaxLevel, bGradeOk, bAttrOk)
  Controller:RenderPrimaryItemLevel(HouseV2Data.Level, HouseV2Data.Level + 1, bIsMaxLevel)
  Controller:RenderPrimaryItemLevelMaxToggle(bIsMaxLevel)
  if bIsMaxLevel then
    local LevelWidget = Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Level
    if LevelWidget and LevelWidget.Text_Level_Max then
      local Template = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_HouseSingleLevel)
      local LevelText = string.gsub(Template, "{0}", tostring(HouseV2Data.Level))
      LevelWidget.Text_Level_Max:SetText(LevelText)
    end
  end
  Controller:RenderPrimaryItemEarningsState()
  local EarningsWidget = Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Item_Earnings_1
  if EarningsWidget then
    EarningsWidget.NotMax:SetVisibility(bIsMaxLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
    EarningsWidget.Max:SetVisibility(bIsMaxLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  local CurIncome = HouseV2Data.LevelBaseIncome or 0
  local NextIncome = HouseV2Data.NextLevelBaseIncome or 0
  if bIsMaxLevel then
    Controller:RenderPrimaryItemEarningsMaxLevel(CurIncome)
  else
    Controller:RenderPrimaryItemEarningsNotMax(CurIncome, NextIncome)
  end
end

function PrimaryEstateContext:_RefreshCurrency(HouseID, HouseV2Data, bIsMaxLevel, bGradeOk, bAttrOk)
  local Controller = self.Controller
  if not (not bIsMaxLevel and bGradeOk) or not bAttrOk then
    Controller:RenderPrimaryCurrencyHide()
    return
  end
  Controller:RenderPrimaryCurrencyShow(Controller.HouseModule:FormatNumber(HouseV2Data.LevelUpCost or 0))
  local CurrencyWidget = Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Details_Currency
  if CurrencyWidget and Controller.IconLoader then
    local CurrencyIconPath = Controller:GetIconPathByCurrencyType(Controller.HouseModule:GetHouseUpgradeMoneyType(HouseID))
    Controller.IconLoader:LoadIcon(CurrencyIconPath, Controller, Controller.OnLoadIcon, nil, CurrencyWidget, "Img_Icon")
  end
  self:_RefreshCurrencyColor(HouseID, HouseV2Data)
end

function PrimaryEstateContext:_RefreshCurrencyColor(HouseID, HouseV2Data)
  local Controller = self.Controller
  if not Controller or not Controller.WidgetBP then
    return
  end
  local DetailsRoot = Controller.WidgetBP.UMG_RS_Details_PrimaryEstate
  if not DetailsRoot then
    return
  end
  local ColorWidget = DetailsRoot.UMG_RS_Details_Currency
  if not ColorWidget or not ColorWidget.TextColor then
    return
  end
  local bMoneyOk = Controller.HouseModule:IsSatisfyHouseUpgradePrice(HouseID)
  local Color = bMoneyOk and ColorWidget.TextColor[1] or ColorWidget.TextColor[2]
  if not Color then
    return
  end
  Controller:RenderPrimaryCurrencyColor(Color, bMoneyOk)
end

function PrimaryEstateContext:OnBtnUpgradeClicked()
  local HouseID = self.Controller.CustomViewTabList[self.Controller.CurSelectCustomViewIndex].HouseID
  self.Controller.HouseModule:Rep_HouseV2LevelUp(HouseID)
end

function PrimaryEstateContext:RefreshAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.PrimaryEstateAttrList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function PrimaryEstateContext:RefreshRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.PrimaryEstateRequireList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshRequireAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function PrimaryEstateContext:PrimaryEstatePatrolRoleClickedEvent(DelegateID, LuaIndex, IsEmpty)
  local HouseID = self.Controller.CustomViewTabList[self.Controller.CurSelectCustomViewIndex].HouseID
  self.Controller.RealtyPatrolSystem:OpenCharacterListView(HouseID)
end

function PrimaryEstateContext:RefreshTrackButtonText(ButtonText)
  self.Controller.WidgetBP.UMG_RS_Details_PrimaryEstate.UMG_RS_Show.Btn_Location:WBPSetText(ButtonText)
end

function PrimaryEstateContext:_BuildLimitedTextContent(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  local Segments = {}
  if HouseV2Data and 0 ~= (HouseV2Data.LevelUpRequiredGrade or 0) then
    local Seg1 = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_LimitedTextLevelInsufficient)
    if Seg1 and "" ~= Seg1 then
      Seg1 = string.gsub(Seg1, "{0}", tostring(HouseV2Data.LevelUpRequiredGrade))
      Segments[#Segments + 1] = Seg1
    end
  end
  local NeedAttribute = Controller.HouseModule:GetUpgradeRequiredAttribute(HouseID)
  if NeedAttribute then
    local FilteredEntries = {}
    for PropertyID, NeedNum in pairs(NeedAttribute) do
      if NeedNum and NeedNum > 0 then
        FilteredEntries[#FilteredEntries + 1] = {PropertyID, NeedNum}
      end
    end
    if #FilteredEntries > 0 then
      local AttrParts = {}
      local Prefix = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_BuyRequirement)
      if Prefix and "" ~= Prefix then
        AttrParts[#AttrParts + 1] = Prefix
      end
      local PropertyNameText = Controller.HouseModule.SubModuleConfig.PropertyNameText
      for _, Entry in ipairs(FilteredEntries) do
        local PropertyID, NeedNum = Entry[1], Entry[2]
        local NameTID = PropertyNameText and PropertyNameText[PropertyID]
        local PropName = NameTID and _SP.MultiLanguageManager:GetLanguageTransData(NameTID) or ""
        local CurValue = Controller.HouseModule:GetPropertyValue(PropertyID) or 0
        AttrParts[#AttrParts + 1] = PropName
        AttrParts[#AttrParts + 1] = tostring(CurValue) .. "/" .. tostring(NeedNum)
      end
      Segments[#Segments + 1] = table.concat(AttrParts, " ")
    end
  end
  return table.concat(Segments, " ")
end

function PrimaryEstateContext:OnHousePropertyChanged(ChangedProperties)
  local Controller = self.Controller
  if not Controller or not Controller.CustomViewTabList then
    return
  end
  local CurTab = Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex]
  local HouseID = CurTab and CurTab.HouseID
  if not HouseID then
    return
  end
  self:_RefreshUpgradePanel(HouseID)
end

return PrimaryEstateContext
