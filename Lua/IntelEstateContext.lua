local IntelEstateContext = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")

function IntelEstateContext:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
  self.HouseType = _SP.CommonEnumType.EnmHouseType.Intel
  self.MiddleName = "IntelEstate"
  self.SlotName = "Slot_IntelEstate"
  self.TopNavIndex = 4
  self.IntelCharacterList_BtnBindList = nil
end

function IntelEstateContext:OnInit()
  local Controller = self.Controller
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info.UniFallView.BP_OnEntryInitialized, self, self.RefreshFragmentItem)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_GetMethod.UniFallView.BP_OnEntryInitialized, self, self.RefreshGetMethodItem)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Attribute.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Require.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRequireAttrList)
  if Controller.WidgetBP.UMG_RS_Details_IntelEstate.List_Character then
    self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.List_Character.BP_OnEntryInitialized, self, self.RefreshPurchasedCharacterItem)
    self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_IntelEstate.List_Character.BP_OnEntryReleased, self, self.ReleasePurchasedCharacterItem)
  end
  self.GetMethodBtnBindList = {}
end

function IntelEstateContext:OnShow()
  self.IntelCharacterList_BtnBindList = {}
  local Controller = self.Controller
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Show.Btn_Location, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_NotPurchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Purchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Manage, 1)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_NotPurchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Purchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Manage)
end

function IntelEstateContext:OnHidden()
  self:_UnRegisterBtnBindList("IntelCharacterList_BtnBindList")
  local Controller = self.Controller
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Show.Btn_Location)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_NotPurchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Purchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_IntelEstate.Btn_Manage)
end

function IntelEstateContext:OnUnInit()
  local Base = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")
  Base.OnUnInit(self)
  self.Controller.IntelFragmentList = nil
  self.Controller.IntelGetMethodSourceList = nil
  if self.GetMethodBtnBindList then
    for _, BindID in pairs(self.GetMethodBtnBindList) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
    self.GetMethodBtnBindList = nil
  end
  self.IntelCharacterList_BtnBindList = nil
  self.Controller.IntelDispatchedCharacterList = nil
end

function IntelEstateContext:Open(HouseID)
  local Controller = self.Controller
  Controller:RenderDetailsCommonSlotsExclusive(self.SlotName)
  Controller:RenderIntelRootShow()
  Controller:StopUserWidgetAnimation(Controller.WidgetBP.UMG_RS_Details_IntelEstate, "Common_Out")
  local args = {
    WidgetBP = Controller.WidgetBP.UMG_RS_Details_IntelEstate,
    AnimationName = "Common_In",
    AnimationParams = {
      PlayMode = UE.EUMGSequencePlayMode.Forward
    }
  }
  Controller:PlayUserWidgetAnimation(args)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP, SubModuleConfig.TopNavIndex.IntelEstate, false, false)
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  if not HouseV2Data then
    _SP.Logger.LogWarn("IntelEstateContext:Open HouseV2Data is nil! HouseID:%s", HouseID)
    return
  end
  if HouseV2Data.State >= UE.ESPHouseItemState.ToBeOpened then
    self:ShowPurchased(HouseID)
  else
    self:ShowNotPurchased(HouseID)
  end
end

function IntelEstateContext:_SetRootVisibility(InActiveState)
  self.Controller:RenderIntelRootVisibility(InActiveState)
end

function IntelEstateContext:_RenderItemInfo(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderIntelItemInfoTitle(SubModuleConfig.LocID.IntelFragmentProgressTitle)
  local Data = Controller.RealtySystemModule:GetIntelFragmentDisplayDataConst(HouseID)
  Controller:RenderIntelNotFoundProgress(Data.Max > 0 and string.format(SubModuleConfig.IntelFragmentProgressFormat, Data.Cur, Data.Max) or "", Data.Max > 0)
  local AllFragMeta = Controller.HouseModule:GetAllFragmentMetaConst()
  local FragMeta = AllFragMeta and AllFragMeta[HouseID]
  if FragMeta and FragMeta.frag_id then
    local FragRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseFragment, FragMeta.frag_id)
    local Itemid = FragRow and FragRow.Itemid or 0
    if 0 ~= Itemid and Controller.ItemTableReader then
      local ItemData = Controller.ItemTableReader:GetItemInfoById(Itemid)
      if ItemData and ItemData.Icon then
        Controller.IconLoader:LoadIcon(ItemData.Icon, Controller, Controller.OnLoadIcon, nil, Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info, "Img_Coin")
      end
    end
  end
  Controller.IntelFragmentList = Data.FragList
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info.UniFallView, #Data.FragList)
end

function IntelEstateContext:ShowNotFound(HouseID)
  local Controller = self.Controller
  self:_SetRootVisibility("NotFound")
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderIntelHeadVisibility(true)
  Controller:RenderIntelLockedHeadInfo(HouseID, SubModuleConfig.LocID.IntelEstateLockedProperty)
  self:_RenderItemInfo(HouseID)
  Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info.Img_Coin:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:RenderIntelGetMethodTitle(SubModuleConfig.LocID.IntelFragmentGetMethodTitle)
  if self.GetMethodBtnBindList then
    for _, BindID in pairs(self.GetMethodBtnBindList) do
      if BindID then
        _SP.DelegateEntry:UnRegisterCppDelegate(BindID)
      end
    end
    self.GetMethodBtnBindList = {}
  end
  local SourceDatas = {}
  local AllFragMeta = Controller.HouseModule:GetAllFragmentMetaConst()
  local FragMeta = AllFragMeta and AllFragMeta[HouseID]
  if FragMeta and FragMeta.frag_id then
    local FragRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseFragment, FragMeta.frag_id)
    local Itemid = FragRow and FragRow.Itemid or 0
    if Itemid and 0 ~= Itemid and Controller.ItemTableReader then
      local ItemData = Controller.ItemTableReader:GetItemInfoById(Itemid)
      if ItemData then
        local AccessPath = Controller:GetOtherSubModule("AccessPath")
        if AccessPath then
          AccessPath:BuildAccessPathDataList(ItemData.AccessPathIDs, SourceDatas)
        end
      end
    end
  end
  Controller.IntelGetMethodSourceList = SourceDatas
  if #SourceDatas > 0 then
    Controller:RenderIntelGetMethodVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_GetMethod.UniFallView, #SourceDatas)
  else
    Controller:RenderIntelGetMethodVisibility(UE.ESlateVisibility.Collapsed)
  end
  Controller:RenderIntelNotFoundButton()
  Controller:RenderIntelPurchasableButtonText(SubModuleConfig.LocID.IntelFragmentGotoBtn)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate, SubModuleConfig.IntelEstateNavContextId.NotFound, false)
end

function IntelEstateContext:ShowNotPurchased(HouseID)
  local Controller = self.Controller
  self:_SetRootVisibility("Notpurchased")
  Controller:RenderIntelHeadVisibility(false)
  Controller:RenderIntelCommonHeadLocationVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:_RenderItemInfo(HouseID)
  Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info.Img_Coin:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:RenderIntelGetMethodVisibility(UE.ESlateVisibility.Collapsed)
  local MiddleName = "IntelEstate"
  Controller.RealtyDetailSystem:RefreshRightHeadInfo(Controller, MiddleName, nil, nil, false)
  Controller.RealtyDetailSystem:RefreshPurchasedState(Controller, MiddleName, HouseID)
  self:_RenderIntelDesc(HouseID, false)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderIntelNotPurchasedTitles(SubModuleConfig.TextID_AttrUp, SubModuleConfig.TextID_BuyRequirement, SubModuleConfig.TextID_Price, SubModuleConfig.TextID_InvestmentIncome)
  local IntelIncomePerMinute = Controller.HouseModule:GetIntelIncomePerMinute(HouseID) or 0
  if IntelIncomePerMinute <= 0 then
    Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Earnings:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
    if intervalMin <= 0 then
      intervalMin = 1
    end
    local EarningsValue = IntelIncomePerMinute * intervalMin
    Controller:RenderIntelNotPurchasedEarnings("+" .. Controller.IntelCenterModule:FormatMoneyPerInterval(EarningsValue, _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin))
  end
  local HouseData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, HouseID)
  local Price = HouseData and tonumber(HouseData.Price) or 0
  local PriceWidget = Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Price
  if PriceWidget then
    local PriceMoneyType = Controller.HouseModule:GetHousePriceMoneyType(HouseID)
    local CoinCount = Controller.HouseModule:GetHousePriceMoneyAmount(HouseID)
    local Color = Price > CoinCount and PriceWidget.TextColor[2] or PriceWidget.TextColor[1]
    Controller:RenderIntelNotPurchasedPrice(Controller.HouseModule:FormatNumber(Price), Color)
    local CurrencyIconPath = Controller:GetIconPathByCurrencyType(PriceMoneyType)
    Controller.IconLoader:LoadIcon(CurrencyIconPath, Controller, Controller.OnLoadIcon, nil, PriceWidget, "Icon_Currency")
    Controller:RefreshTopCurrencyByHouse(HouseID)
  end
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  local Attribute = HouseData and HouseData.Attribute or nil
  if HouseV2Data and HouseV2Data:IsCentralHouse() then
    Attribute = HouseV2Data.Properties
  end
  local AttrList = Controller.RealtyDetailSystem:FilterZeroAttr(Attribute)
  Controller.IntelEstateAttrList = AttrList
  Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Attribute:SetVisibility(0 == #AttrList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Attribute.UniFallView_Attr, #AttrList)
  local RequireList = Controller.RealtyDetailSystem:FilterZeroAttr(HouseData and HouseData.AttrRequired or nil)
  Controller.IntelEstateRequireList = RequireList
  Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Require:SetVisibility(0 == #RequireList and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Require.UniFallView_Require, #RequireList)
  self:_RenderInvestCondition(HouseID, HouseV2Data)
  self:_UpdateNotPurchasedBuyValidation(HouseID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate, SubModuleConfig.IntelEstateNavContextId.NotPurchased, false)
end

function IntelEstateContext:_UpdateNotPurchasedBuyValidation(HouseID)
  local Controller = self.Controller
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  local bFragReady = nil ~= HouseV2Data and HouseV2Data.State == UE.ESPHouseItemState.ToBePurchased
  local IsEnoughMoney = Controller.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local IsEnoughCondition = Controller.HouseModule:IsSatisfyHouseBuyUnlockCondition(HouseID)
  local bCanBuy = bFragReady and IsEnoughMoney and IsEnoughCondition
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local TipWidget = Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_Tip_Purchase
  if bCanBuy then
    Controller:RenderIntelPurchaseTipVisibility(UE.ESlateVisibility.Collapsed)
    if TipWidget then
      TipWidget:WBPSetState(0)
    end
  else
    Controller:RenderIntelPurchaseTipVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if TipWidget then
      TipWidget:WBPSetState(1)
      local bCondTextSet = false
      if not bFragReady and IsEnoughMoney then
        local CondText = self:_GetUnlockConditionUnFinishText(HouseID)
        if CondText and TipWidget.Text_Limit then
          TipWidget.Text_Limit:SetText(CondText)
          bCondTextSet = true
        end
      end
      if not bCondTextSet and TipWidget.Text_Limit then
        local TID
        if not bFragReady and not IsEnoughMoney then
          TID = SubModuleConfig.LocID.IntelInvestConditionCurrencyNotEnough
        elseif not bFragReady then
          TID = SubModuleConfig.LocID.IntelInvestConditionNotEnough
        elseif not IsEnoughMoney then
          TID = SubModuleConfig.TextID_CurrencyNotEnough
        else
          TID = SubModuleConfig.TextID_InvestConditionNotEnough
        end
        TipWidget.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TID))
      end
    end
  end
  Controller:_RefreshSWBtnNotpurchased("UMG_RS_Details_IntelEstate", HouseID)
  if not bFragReady then
    Controller:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_SW_Btn_Notpurchased_ActiveWidgetIndex", 0)
    local Root = Controller.WidgetBP.UMG_RS_Details_IntelEstate
    if Root and Root.Btn_NotPurchasable then
      Root.Btn_NotPurchasable:WBPSetDisable(true)
    end
  end
end

function IntelEstateContext:_RenderInvestCondition(HouseID, HouseV2Data)
  local Controller = self.Controller
  local RequirementWidget = Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Requirement
  if not RequirementWidget then
    return
  end
  local GetMethodText = self:_GetUnlockConditionUnFinishText(HouseID)
  if not GetMethodText or "" == GetMethodText then
    RequirementWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  RequirementWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:SetWidgetLuaBindingLocalizedText("UMG_RS_Details_IntelEstate_UMG_RS_Item_Requirement_Text_Title_Text", SubModuleConfig.InteriorLocID.PurchaseCondition)
  Controller:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Requirement_Text_Requirement_Text", GetMethodText)
  if RequirementWidget.TextColor and RequirementWidget.TextColor[2] then
    Controller:SetWidgetLuaBindingValue("UMG_RS_Details_IntelEstate_UMG_RS_Item_Requirement_Text_Requirement_ColorAndOpacity", _SP.TypeConversion.toLuaLinearColor(RequirementWidget.TextColor[2]))
  end
end

function IntelEstateContext:_RenderIntelDesc(HouseID, bPurchased)
  local Controller = self.Controller
  local BindingPrefix = bPurchased and "UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text_1" or "UMG_RS_Details_IntelEstate_UMG_RS_Desc_Text"
  local HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  local IntelDes = HouseTableRow and HouseTableRow.IntelDes
  if type(IntelDes) == "number" and IntelDes > 0 then
    Controller:SetWidgetLuaBindingLocalizedText(BindingPrefix .. "_Text_Deso_Text", IntelDes)
    Controller:SetWidgetLuaBindingValue(BindingPrefix .. "_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Controller:SetWidgetLuaBindingValue(BindingPrefix .. "_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function IntelEstateContext:_GetFirstFragmentSourceTitle(HouseID)
  local Controller = self.Controller
  local AllFragMeta = Controller.HouseModule:GetAllFragmentMetaConst()
  local FragMeta = AllFragMeta and AllFragMeta[HouseID]
  if not FragMeta or not FragMeta.frag_id then
    return nil
  end
  local FragRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseFragment, FragMeta.frag_id)
  local Itemid = FragRow and FragRow.Itemid or 0
  if 0 == Itemid or not Controller.ItemTableReader then
    return nil
  end
  local ItemData = Controller.ItemTableReader:GetItemInfoById(Itemid)
  if not ItemData then
    return nil
  end
  local AccessPath = Controller:GetOtherSubModule("AccessPath")
  if not AccessPath then
    return nil
  end
  return AccessPath:GetAccessPathOuterTitleByParams(ItemData.AccessPathIDs)
end

function IntelEstateContext:_GetUnlockConditionUnFinishText(HouseID)
  local HouseV2Data = self.Controller.HouseModule:GetHouseV2Data(HouseID)
  local UnlockCondition = HouseV2Data and HouseV2Data.UnlockCondition
  if type(UnlockCondition) ~= "number" or UnlockCondition <= 0 then
    return nil
  end
  local GlobalEventModule = self.Controller:GetOtherSubModule("GlobalEvent")
  if not GlobalEventModule then
    return nil
  end
  local UnFinishDesc, Params = GlobalEventModule:GetUnlockConditionUnFinishDesc(UnlockCondition)
  if type(UnFinishDesc) ~= "number" or UnFinishDesc <= 0 then
    return nil
  end
  local DescText = _SP.MultiLanguageManager:GetLanguageTransData(UnFinishDesc)
  if DescText and Params and #Params > 0 then
    DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(Params))
  end
  return DescText and "" ~= DescText and DescText or nil
end

function IntelEstateContext:ShowPurchased(HouseID)
  local Controller = self.Controller
  self:_SetRootVisibility("Purchased")
  Controller:RenderIntelHeadVisibility(false)
  Controller:RenderIntelCommonHeadLocationVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self:_RenderItemInfo(HouseID)
  Controller:RenderIntelNotFoundProgress("", false)
  Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Info.Img_Coin:SetVisibility(UE.ESlateVisibility.Collapsed)
  Controller:RenderIntelGetMethodVisibility(UE.ESlateVisibility.Collapsed)
  local HouseInfo = Controller.RealtyMainUISystem:GetHouseInfoByID(HouseID)
  if HouseInfo then
    Controller:RenderIntelPurchasedName(HouseInfo.BusinessName or "")
  end
  self:_RenderIntelDesc(HouseID, true)
  Controller.RealtyDetailSystem:RefreshRightHeadInfo(Controller, "IntelEstate", nil, nil, false)
  local IntelIncomePerMinute = Controller.HouseModule:GetIntelIncomePerMinute(HouseID) or 0
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  if IntelIncomePerMinute <= 0 then
    Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Item_Earnings_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    Controller:RenderIntelPurchasedCollectVisibility(UE.ESlateVisibility.Collapsed)
  else
    local intervalMin = tonumber(_SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_IntelCenterConfig, _SP.DataManager.DataEnumTypeConfig.IntelCommType.IntelIncomeInterval)) or 1
    if intervalMin <= 0 then
      intervalMin = 1
    end
    local EarningsValue = IntelIncomePerMinute * intervalMin
    Controller:RenderIntelPurchasedEarnings("+" .. Controller.IntelCenterModule:FormatMoneyPerInterval(EarningsValue, _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin), SubModuleConfig.TextID_InvestmentIncome)
    Controller:RenderIntelPurchasedCollectVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Controller:RenderIntelPurchasedCollectEfficiencyTitle(SubModuleConfig.TextID_Efficiency)
    Controller:RenderIntelPurchasedCollectPrice(Controller.IntelCenterModule:FormatMoneyPerInterval(EarningsValue, _SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin, intervalMin))
    local CurrencyIconPath = Controller:GetIconPathByCurrencyType(_SP.DataManager.DataEnumTypeConfig.MoneyType.IntelCoin)
    if CurrencyIconPath and Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Collect then
      Controller.IconLoader:LoadIcon(CurrencyIconPath, Controller, Controller.OnLoadIcon, nil, Controller.WidgetBP.UMG_RS_Details_IntelEstate.UMG_RS_Collect, "Img_Horse")
    end
  end
  self:_RefreshPurchasedCollect(HouseID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_IntelEstate, SubModuleConfig.IntelEstateNavContextId.NotDispatched, false)
end

function IntelEstateContext:_RefreshPurchasedCollect(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local IntelEstateWidget = Controller.WidgetBP.UMG_RS_Details_IntelEstate
  if IntelEstateWidget.UMG_RS_Details_SettleIn then
    IntelEstateWidget.UMG_RS_Details_SettleIn:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if IntelEstateWidget.UMG_RS_StationedTeam then
    IntelEstateWidget.UMG_RS_StationedTeam:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  Controller:RenderIntelPurchasedArchitectureTitle(SubModuleConfig.TextID_StationCharacter)
  Controller:RenderIntelPurchasedManageBtnText(SubModuleConfig.TextID_SelectAssistant)
  local DispatchInfo = Controller.HouseModule:GetDispatchInfoConst(HouseID)
  local DispatchedCharacterList = DispatchInfo and DispatchInfo.DispatchedCharacterList or {}
  local MaxSlotNum = Controller.HouseDispatch and Controller.HouseDispatch.SlotNum or 0
  Controller:RenderIntelPurchasedCharacterCount(string.format("%s/%s", #DispatchedCharacterList, MaxSlotNum))
  if not DispatchInfo or not next(DispatchInfo) then
    Controller.IntelDispatchedCharacterList = {}
    Controller:RenderIntelPurchasedCharacterList(0)
    Controller:RenderIntelPurchasedCharacterEmpty(SubModuleConfig.TextID_NoAssistant)
    return
  end
  local IntelDispatchedCharacterList = {}
  local FirstValidIndex
  local FirstValidInstID = 0
  for Index = 1, MaxSlotNum do
    local CharacterInstID = DispatchedCharacterList[Index] or 0
    local CharacterID = 0 ~= CharacterInstID and (Controller.PlayerDetailDataModule:GetCharacterIDByInstID(CharacterInstID) or 0) or 0
    if 0 ~= CharacterInstID and not FirstValidIndex then
      FirstValidIndex = Index
      FirstValidInstID = CharacterInstID
    end
    IntelDispatchedCharacterList[Index] = {
      CharacterInstID = CharacterInstID,
      CharacterID = CharacterID,
      bSelected = Index == FirstValidIndex
    }
  end
  Controller.IntelDispatchedCharacterList = IntelDispatchedCharacterList
  Controller:RenderIntelPurchasedCharacterList(MaxSlotNum)
  if 0 ~= FirstValidInstID then
    local SkillName, SkillEffectDesc = Controller.HouseModule:GetCharacterEffectDisplayByInstID(FirstValidInstID, HouseID)
    Controller:RenderIntelPurchasedCharacterSkill(SkillName or "", SkillEffectDesc or "")
  else
    Controller:RenderIntelPurchasedCharacterEmpty(SubModuleConfig.TextID_NoAssistant)
  end
end

function IntelEstateContext:RefreshPurchasedCharacterItem(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local CharacterInfo = Controller.IntelDispatchedCharacterList and Controller.IntelDispatchedCharacterList[LuaIndex]
  if not CharacterInfo or not Widget then
    return
  end
  if self.IntelCharacterList_BtnBindList and self.IntelCharacterList_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.IntelCharacterList_BtnBindList[LuaIndex])
    self.IntelCharacterList_BtnBindList[LuaIndex] = nil
  end
  local AvatarIconPath
  if CharacterInfo.CharacterInstID and 0 ~= CharacterInfo.CharacterInstID then
    AvatarIconPath = Controller.PlayerDetailDataModule:GetCharacterCardIcon(CharacterInfo.CharacterInstID)
  elseif CharacterInfo.CharacterID and 0 ~= CharacterInfo.CharacterID then
    AvatarIconPath = Controller.PlayerDetailDataModule:GetCharacterCardIconFromTable(CharacterInfo.CharacterID)
  end
  if Widget.UMG_Intelligence_Center_Avatar and Widget.UMG_Intelligence_Center_Avatar.Switcher_None then
    Widget.UMG_Intelligence_Center_Avatar.Switcher_None:SetActiveWidgetIndex(AvatarIconPath and 0 or 1)
    if AvatarIconPath and Widget.UMG_Intelligence_Center_Avatar.Image_PlayerHead then
      Controller.IconLoader:LoadIcon(AvatarIconPath, self, self.OnLoadPurchasedCharacterIcon, Widget.UMG_Intelligence_Center_Avatar, "Image_PlayerHead", LuaIndex, CharacterInfo.CharacterInstID)
    end
  end
  local CharacterName = 0 ~= CharacterInfo.CharacterInstID and Controller.PlayerDetailDataModule:GetCharacterName(CharacterInfo.CharacterInstID) or nil
  if Controller.PlayerDetailDataModule:IsMainCharacterInstID(CharacterInfo.CharacterInstID) then
    local PlayerInfo = _SP.NetWork:GetPlayerInfo()
    if PlayerInfo and PlayerInfo.role_name and PlayerInfo.role_name ~= "" then
      CharacterName = PlayerInfo.role_name
    end
  end
  local EmptyName = _SP.MultiLanguageManager:GetLanguageTransData(Controller.RealtySystemModule.SubModuleConfig.TextID_NoAssistant)
  if Widget.Txt_Name then
    Widget.Txt_Name:SetText(CharacterName or EmptyName)
    Widget.Txt_Name:SetVisibility(CharacterInfo.bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
  if Widget.Btn_Switch then
    if not self.IntelCharacterList_BtnBindList then
      self.IntelCharacterList_BtnBindList = {}
    end
    self.IntelCharacterList_BtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Switch.OnClicked, self, self.OnPurchasedCharacterItemClicked, LuaIndex)
  end
end

function IntelEstateContext:OnLoadPurchasedCharacterIcon(Texture, AvatarWidget, WidgetName, LuaIndex, CharacterInstID)
  if not (Texture and AvatarWidget and WidgetName) or not AvatarWidget[WidgetName] then
    return
  end
  local CurrentInfo = self.Controller.IntelDispatchedCharacterList and self.Controller.IntelDispatchedCharacterList[LuaIndex]
  if not CurrentInfo or CurrentInfo.CharacterInstID ~= CharacterInstID then
    return
  end
  AvatarWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function IntelEstateContext:ReleasePurchasedCharacterItem(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.IntelCharacterList_BtnBindList and self.IntelCharacterList_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.IntelCharacterList_BtnBindList[LuaIndex])
    self.IntelCharacterList_BtnBindList[LuaIndex] = nil
  end
end

function IntelEstateContext:OnPurchasedCharacterItemClicked(DelegateID, LuaIndex)
  local Controller = self.Controller
  local CharacterInfo = Controller.IntelDispatchedCharacterList and Controller.IntelDispatchedCharacterList[LuaIndex]
  local TabInfo = Controller.CustomViewTabList and Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex]
  if TabInfo and TabInfo.HouseID then
    Controller:OpenIntelEstateDispatchUI(TabInfo.HouseID)
  end
end

function IntelEstateContext:RefreshFragmentItem(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local Frag = Controller.IntelFragmentList and Controller.IntelFragmentList[LuaIndex]
  if not Frag then
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Frag is nil! Index:%s", Index)
    return
  end
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  if Widget.SW_State then
    Widget.SW_State:SetActiveWidgetIndex(Frag.bUnlocked and SubModuleConfig.EFragmentItemState.Unlocked or SubModuleConfig.EFragmentItemState.Locked)
  else
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Widget.SW_State not found")
  end
  if Widget.Img_Intel then
    if Frag.bUnlocked and Frag.UnLockIcon and Frag.UnLockIcon ~= "" then
      Widget.Img_Intel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Controller.IconLoader:LoadIcon(Frag.UnLockIcon, Controller, Controller.OnLoadIcon, -1, Widget, "Img_Intel")
    else
      Widget.Img_Intel:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Widget.Img_Intel not found")
  end
  local IndexStr = tostring(LuaIndex)
  if Widget.Text_Num_Locked then
    Widget.Text_Num_Locked:SetText(IndexStr)
  else
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Widget.Text_Num_Locked not found")
  end
  if Widget.Text_Num_UnLocked then
    Widget.Text_Num_UnLocked:SetText(IndexStr)
  else
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Widget.Text_Num_UnLocked not found")
  end
  local DisplayText
  if Frag.bUnlocked then
    DisplayText = _SP.MultiLanguageManager:GetLanguageTransData(Frag.Description)
  else
    local TextFormat = _SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.IntelFragmentUnlockHintTextFallback)
    DisplayText = string.format(TextFormat, Frag.LimitNum)
  end
  if Widget.Text_Content then
    Widget.Text_Content:SetText(DisplayText)
  else
    _SP.Logger.LogWarn("IntelEstateContext:RefreshFragmentItem Widget.Text_Content not found")
  end
end

function IntelEstateContext:RefreshGetMethodItem(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local SourceData = Controller.IntelGetMethodSourceList and Controller.IntelGetMethodSourceList[LuaIndex]
  if not SourceData or not Widget then
    _SP.Logger.LogWarn("IntelEstateContext:RefreshGetMethodItem SourceData is nil! Index:%s", Index)
    return
  end
  if self.GetMethodBtnBindList and self.GetMethodBtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.GetMethodBtnBindList[LuaIndex])
    self.GetMethodBtnBindList[LuaIndex] = nil
  end
  local Desc = SourceData.Title or ""
  if not SourceData:HasJump() then
    if Widget.Text_GetMethod_1 then
      Widget.Text_GetMethod_1:SetText(Desc)
    end
    if Widget.Normal then
      Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if Widget.Locked then
      Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Widget.Btn_Select then
      Widget.Btn_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if Widget.Image_Arrow then
      Widget.Image_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  else
    local bUnlocked = SourceData:CanJump()
    if Widget.Text_GetMethod_1 then
      Widget.Text_GetMethod_1:SetText(Desc or "")
    end
    if Widget.Normal and Widget.Locked then
      if bUnlocked then
        Widget.Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        Widget.Normal:SetVisibility(UE.ESlateVisibility.Collapsed)
        Widget.Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    if Widget.Btn_Select then
      Widget.Btn_Select:SetVisibility(SourceData:HasJump() and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
      self.GetMethodBtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self._OnGetMethodItemClicked, LuaIndex)
    end
    if Widget.Image_Arrow then
      Widget.Image_Arrow:SetVisibility(SourceData:HasJump() and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function IntelEstateContext:_OnGetMethodItemClicked(DelegateID, LuaIndex)
  local SourceData = self.Controller.IntelGetMethodSourceList and self.Controller.IntelGetMethodSourceList[LuaIndex]
  if not SourceData then
    return
  end
  local bUnlocked = SourceData:CanJump()
  if bUnlocked then
    SourceData:ExecuteJump()
  else
    local Popup = self.Controller:GetOtherSubModule("Popup")
    if Popup then
      Popup:ShowToastWidgetByID(1010700122)
    end
  end
end

function IntelEstateContext:OnBtnPurchasableClicked(HouseID)
  local Controller = self.Controller
  local HouseV2Data = Controller.HouseModule:GetHouseV2Data(HouseID)
  if HouseV2Data and HouseV2Data.State == UE.ESPHouseItemState.ToBePurchased then
    Controller.HouseModule:Req_HouseV2Buy(HouseID)
  end
end

function IntelEstateContext:RefreshTrackButtonText(ButtonText)
  self.Controller:RenderIntelTrackButtonText(ButtonText)
end

function IntelEstateContext:RefreshAttrList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local AttrInfo = Controller.IntelEstateAttrList and Controller.IntelEstateAttrList[LuaIndex]
  Controller.RealtyDetailSystem:RefreshAttrList(Controller, AttrInfo, Widget, LuaIndex)
end

function IntelEstateContext:RefreshRequireAttrList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local AttrInfo = Controller.IntelEstateRequireList and Controller.IntelEstateRequireList[LuaIndex]
  Controller.RealtyDetailSystem:RefreshRequireAttrList(Controller, AttrInfo, Widget, LuaIndex)
end

return IntelEstateContext
