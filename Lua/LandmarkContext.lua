local LandmarkContext = _SP.MakeClass("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")

function LandmarkContext:OnConstruct(Controller)
  self.Controller = Controller
  self.EntryBindIDs = {}
  self.HouseType = _SP.CommonEnumType.EnmHouseType.LandMark
  self.MiddleName = "Landmark"
  self.SlotName = "Slot_Landmark"
  self.TopNavIndex = 1
  self.LandmarkReward_BtnBindList = nil
  self.LandmarkPatrolRole_BtnBindList = nil
  self.LandmarkPatrolReward_BtnBindList = nil
end

function LandmarkContext:OnInit()
  local Controller = self.Controller
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Attribute.UniFallView_Attr.BP_OnEntryInitialized, self, self.RefreshAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRewardList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward.UniFallView_Require.BP_OnEntryReleased, self, self.ReleasedRewardList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Require.UniFallView_Require.BP_OnEntryInitialized, self, self.RefreshRequireAttrList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView.BP_OnEntryInitialized, self, self.RefreshPatrolElementList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView_Team.BP_OnEntryInitialized, self, self.RefreshPatrolRoleList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView_Team.BP_OnEntryReleased, self, self.ReleasedPatrolRoleList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward.UniFallView.BP_OnEntryInitialized, self, self.RefreshPatrolRewardList)
  self.EntryBindIDs[#self.EntryBindIDs + 1] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward.UniFallView.BP_OnEntryReleased, self, self.ReleasedPatrolRewardList)
  Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward.InputPrompt:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001025))
end

function LandmarkContext:OnUnInit()
  local Base = require("Module/CommonSubModule/SubModule_RealtySystem/Details/Handler/EstateContextBase")
  Base.OnUnInit(self)
  self.LandmarkReward_BtnBindList = nil
  self.LandmarkPatrolRole_BtnBindList = nil
  self.LandmarkPatrolReward_BtnBindList = nil
  local Controller = self.Controller
  Controller.LandmarkAttrList = nil
  Controller.LandmarkRewardList = nil
  Controller.LandmarkRequireList = nil
  Controller.LandmarkPatrolElementList = nil
  Controller.LandmarkPatrolTeamList = nil
  Controller.LandmarkPatrolRewardList = nil
end

function LandmarkContext:OnShow()
  self.LandmarkReward_BtnBindList = {}
  self.LandmarkPatrolRole_BtnBindList = {}
  self.LandmarkPatrolReward_BtnBindList = {}
  local Controller = self.Controller
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Show.Btn_Location, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_NotPurchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Purchasable, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UMG_Common_Label, 2)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward, 1)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch, 1)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Show.Btn_Location)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_NotPurchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Purchasable)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UMG_Common_Label)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward)
  _SP.UIManager:AddSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch)
end

function LandmarkContext:OnHidden()
  local Controller = self.Controller
  if self.LandmarkReward_BtnBindList then
    for _, value in pairs(self.LandmarkReward_BtnBindList) do
      if nil ~= value then
        if value.Clicked then
          _SP.DelegateEntry:UnRegisterCppDelegate(value.Clicked)
        end
        if value.ListDelegateID then
          _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value.ListDelegateID)
        end
      end
    end
    self.LandmarkReward_BtnBindList = {}
  end
  if self.LandmarkPatrolRole_BtnBindList then
    for _, value in ipairs(self.LandmarkPatrolRole_BtnBindList) do
      if nil ~= value then
        _SP.DelegateEntry:UnRegisterCppDelegate(value)
      end
    end
    self.LandmarkPatrolRole_BtnBindList = {}
  end
  if self.LandmarkPatrolReward_BtnBindList then
    for _, value in ipairs(self.LandmarkPatrolReward_BtnBindList) do
      if nil ~= value then
        _SP.DelegateEntry:UnRegisterCppDelegate(value.Clicked)
        _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(value.ListDelegateID)
      end
    end
    self.LandmarkPatrolReward_BtnBindList = {}
    local LandMarkPatrolFallView = Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView_Team
    local AllNum = LandMarkPatrolFallView:GetEntryListNum()
    for i = 1, AllNum do
      local Widget = LandMarkPatrolFallView:GetEntryWidgetFromItem(i - 1)
      if Widget then
        Widget.Btn_Click:SetIsEnabled(true)
      end
    end
  end
  local Controller = self.Controller
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Show.Btn_Location)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_NotPurchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Purchasable)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UMG_Common_Label)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward)
  _SP.UIManager:RemoveSelfFocusObserverView(Controller.WidgetBP.CustomView, Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch)
end

function LandmarkContext:ShowNotPurchased(HouseID)
  local Controller = self.Controller
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller.LandmarkRewardList = Controller.RealtySystemModule:GetRewardItemListByHouseID(HouseID)
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Item_Reward.UniFallView_Require, #Controller.LandmarkRewardList)
  Controller:RenderLandmarkNotPurchasedTitles(SubModuleConfig.TextID_PatrolReward, SubModuleConfig.TextID_DispatchReward, SubModuleConfig.TextID_InvestmentIncome)
  self:_UpdateNotPurchasedBuyValidation(HouseID)
  _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark, 1, false)
end

function LandmarkContext:_UpdateNotPurchasedBuyValidation(HouseID)
  local Controller = self.Controller
  local IsEnoughMoney = Controller.HouseModule:IsSatisfyHouseBuyPrice(HouseID)
  local IsEnoughCondition = Controller.HouseModule:IsSatisfyHouseBuyUnlockCondition(HouseID)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  Controller:RenderLandmarkPurchaseTipVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_Tip_Purchase:WBPSetState(1)
  if IsEnoughMoney and IsEnoughCondition then
    Controller:RenderLandmarkPurchaseTipVisibility(UE.ESlateVisibility.Collapsed)
  elseif IsEnoughMoney then
    Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_InvestConditionNotEnough))
  elseif IsEnoughCondition then
    Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_CurrencyNotEnough))
  else
    Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_Tip_Purchase.Text_Limit:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.TextID_InvestCurrencyNotEnough))
  end
  Controller:_RefreshSWBtnNotpurchased("UMG_RS_Details_Landmark", HouseID)
end

function LandmarkContext:ShowPurchased(HouseID)
  local Controller = self.Controller
  Controller:RenderLandmarkPurchasedTitles(Controller.RealtySystemModule.SubModuleConfig.TextID_PatrolTeam, Controller.RealtySystemModule.SubModuleConfig.TextID_DispatchReward)
  self:_UpdatePurchased(HouseID)
  Controller:RenderLandmarkPatrolTipShow()
end

function LandmarkContext:_UpdatePurchased(HouseID)
  local Controller = self.Controller
  local DispatchInfo = Controller.HouseModule:GetDispatchInfoConst(HouseID)
  local MaxSlotNum = Controller.HouseDispatch.SlotNum or 3
  Controller.LandmarkPatrolElementList = Controller:GetDispatchIdentityByHouseID(HouseID) or {}
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView, #Controller.LandmarkPatrolElementList)
  Controller.LandmarkPatrolTeamList = Controller.PlayerDetailDataModule:GetCharacterIDListByInstIDList(DispatchInfo.DispatchedCharacterList or {})
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolTeam.UniFallView_Team, MaxSlotNum)
  Controller.LandmarkPatrolRewardList = Controller.RealtySystemModule:GetRewardItemListByHouseID(HouseID)
  Controller:SetEntryList(Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_PatrolReward.UniFallView, #Controller.LandmarkPatrolRewardList)
  local LimitDispatchNum = Controller.HouseModule:GetCurrentHouseCount()
  local CurDispatchNum = Controller.HouseModule:GetCurrentDispatchCount()
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local IsCanContinueDispatch = LimitDispatchNum > CurDispatchNum
  local TipTextID = IsCanContinueDispatch and SubModuleConfig.TextID_PatrolLimitInfo or SubModuleConfig.TextID_PatroledLimitInfo
  Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_Tip_Patrol:WBPSetState(IsCanContinueDispatch and 0 or 1)
  Controller:RenderLandmarkPatrolLimitText(TipTextID, CurDispatchNum, LimitDispatchNum)
  local ButtonText
  local CurLandmarkState = Controller.RealtyDetailSystem:GetCurrentLandMarkState(Controller, HouseID)
  local IsSetDisbale = not IsCanContinueDispatch and CurLandmarkState == SubModuleConfig.BottomLandmarkState.NotDeployed
  if CurLandmarkState == SubModuleConfig.BottomLandmarkState.NotDeployed then
    local RemainTime = Controller.HouseDispatch.DispatchTime
    Controller:RenderLandmarkPatrolNotDeployed(Controller:GetTimeFormat(RemainTime), IsSetDisbale and 0.4 or 1)
    ButtonText = SubModuleConfig.LocID.Patrol
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark, 2, false)
  elseif CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deploying then
    self:UpdateDeploying()
    ButtonText = SubModuleConfig.LocID.Recall
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark, 3, false)
  elseif CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deployed then
    Controller:RenderLandmarkPatrolDeployed(SubModuleConfig.TextID_Completed)
    ButtonText = SubModuleConfig.LocID.Receive
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark, 4, false)
  end
  Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch.Btn_ClickArea:SetVisibility(IsSetDisbale and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.Visible)
  Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch:WBPSetDisable(IsSetDisbale)
  if ButtonText then
    Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(ButtonText))
  end
  Controller:RenderLandmarkPatrolButtonState(CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deployed and 0 or 1, CurLandmarkState == SubModuleConfig.BottomLandmarkState.NotDeployed and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  if Controller.HouseModule:IsDispatchingHouse(HouseID) then
    Controller.TimerEvent:Start(true, 1)
  else
    Controller.TimerEvent:Reset()
  end
end

function LandmarkContext:UpdateDeploying()
  local Controller = self.Controller
  local HouseID = Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex].HouseID
  local DispatchInfo = Controller.HouseModule:GetDispatchInfoConst(HouseID)
  local startTime = DispatchInfo.StartDispatchTime
  local endTime = DispatchInfo.EndDispatchTime
  local CurTime = Controller.GlobalTimeSystemCPP:GetSPServerGameTime()
  local remain = endTime - CurTime
  local CurLandmarkState = Controller.RealtyDetailSystem:GetCurrentLandMarkState(Controller, HouseID)
  if remain < 0 then
    remain = 0
  end
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  if 0 == remain and CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deployed then
    Controller.WidgetBP.UMG_RS_Details_Landmark.Btn_Dispatch:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(SubModuleConfig.LocID.Receive))
    Controller.TimerEvent:Reset()
    Controller:RenderLandmarkDeployingComplete(SubModuleConfig.TextID_Completed)
    _SP.UIManager:SetNavigationContextId(Controller.WidgetBP.UMG_RS_Details_Landmark, 4, false)
  else
    local total = endTime - startTime
    local elapsed = CurTime - startTime
    if elapsed < 0 then
      elapsed = 0
    end
    if total < elapsed then
      elapsed = total
    end
    local progress = 0
    if total > 0 then
      progress = elapsed / total
    end
    Controller:RenderLandmarkDeployingProgress(progress, Controller:GetTimeFormat(remain))
  end
end

function LandmarkContext:_ReleaseRewardEntry(LuaIndex)
  if not self.LandmarkReward_BtnBindList then
    return
  end
  local BindInfo = self.LandmarkReward_BtnBindList[LuaIndex]
  if not BindInfo then
    return
  end
  if BindInfo.Clicked then
    _SP.DelegateEntry:UnRegisterCppDelegate(BindInfo.Clicked)
  end
  if BindInfo.ListDelegateID then
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(BindInfo.ListDelegateID)
  end
  self.LandmarkReward_BtnBindList[LuaIndex] = nil
end

function LandmarkContext:_RefreshRewardCornerTag(RewardInfo, Widget)
  if not (RewardInfo and Widget) or not Widget.Slot_CornerTag then
    return
  end
  local Controller = self.Controller
  local SlotCornerTag = Widget.Slot_CornerTag
  local Text
  local BgColorIndex = 1
  if RewardInfo.IsFragment and RewardInfo.FragHouseID and Controller.HouseModule:IsFragmentFull(RewardInfo.FragHouseID) then
    Text = _SP.MultiLanguageManager:GetLanguageTransData(Controller.RealtySystemModule.SubModuleConfig.LocID.FragmentFull)
    BgColorIndex = 3
  elseif RewardInfo.Probability then
    Text = string.format("%.0f%%", RewardInfo.Probability * 100)
    BgColorIndex = 2
  elseif RewardInfo.IsExtra then
    Text = _SP.MultiLanguageManager:GetLanguageTransData(Controller.ParentSubModule.SubModuleConfig.LocID.ExtraTag)
    BgColorIndex = 1
  end
  if Text then
    SlotCornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = SlotCornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      if CornerTagWidget.Text_CornerTag then
        CornerTagWidget.Text_CornerTag:SetText(Text)
      end
      if CornerTagWidget.Img_Bg and CornerTagWidget.ImgBgColor and CornerTagWidget.ImgBgColor[BgColorIndex] then
        CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[BgColorIndex])
      end
    end
    SlotCornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    SlotCornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function LandmarkContext:RefreshAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.LandmarkAttrList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function LandmarkContext:RefreshRewardList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local RewardInfo = Controller.LandmarkRewardList[LuaIndex]
  local ItemID = RewardInfo.ItemID
  local Count = RewardInfo.Count
  self:_ReleaseRewardEntry(LuaIndex)
  self.LandmarkReward_BtnBindList[LuaIndex] = {}
  self.LandmarkReward_BtnBindList[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(Controller.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, tostring(Count), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  self:_RefreshRewardCornerTag(RewardInfo, Widget)
  self.LandmarkReward_BtnBindList[LuaIndex].Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.LandmarkRewardClickedEvent, LuaIndex)
end

function LandmarkContext:LandmarkRewardClickedEvent(DelegateID, LuaIndex)
  local Controller = self.Controller
  local Popup = Controller:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("LandmarkContext.LandmarkRewardClickedEvent : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIDList = {}
  for _, v in pairs(Controller.LandmarkRewardList) do
    table.insert(ItemIDList, v.ItemID)
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = LuaIndex}
  PopupSystem:OnShowPropsTips(args)
end

function LandmarkContext:ReleasedRewardList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  self:_ReleaseRewardEntry(LuaIndex)
end

function LandmarkContext:RefreshRequireAttrList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  local AttrInfo = self.Controller.LandmarkRequireList[LuaIndex]
  self.Controller.RealtyDetailSystem:RefreshRequireAttrList(self.Controller, AttrInfo, Widget, LuaIndex)
end

function LandmarkContext:RefreshPatrolElementList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local EntryData = Controller.LandmarkPatrolElementList[LuaIndex]
  local IconPath = EntryData[1]
  Controller.IconLoader:LoadIcon(IconPath, Controller, Controller.OnLoadIcon, -1, Widget, "Icon")
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  local AttrNum = Controller:GetTextUseID(SubModuleConfig.TextID_RequimentCount, EntryData[2])
  Widget.Text_Num:SetColorAndOpacity(Widget.TextColor[1])
  Widget.Text_Num:SetText(AttrNum)
end

function LandmarkContext:RefreshPatrolRoleList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local TabInfo = Controller.CustomViewTabList and Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex]
  local HouseID = TabInfo and TabInfo.HouseID
  if not HouseID then
    return
  end
  local LuaIndex = Index + 1
  local CharacterID = Controller.LandmarkPatrolTeamList[LuaIndex] or 0
  if 0 == CharacterID then
    Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
    Widget.Badge:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
    Widget.Badge:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local IconPath = _SP.UIManager.UIIconManager:GetCharacterHeadIcon(CharacterID)
    Controller.IconLoader:LoadIcon(IconPath, Controller, Controller.OnLoadIcon, -1, Widget, "Icon_Avatar")
  end
  Widget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  local CurLandmarkState = Controller.RealtyDetailSystem:GetCurrentLandMarkState(Controller, HouseID)
  Widget.Btn_Click:SetIsEnabled(CurLandmarkState == Controller.RealtySystemModule.SubModuleConfig.BottomLandmarkState.NotDeployed)
  Widget.Badge:SetIsEnabled(CurLandmarkState == Controller.RealtySystemModule.SubModuleConfig.BottomLandmarkState.NotDeployed)
  Widget.Img_Highlight:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if self.LandmarkPatrolRole_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LandmarkPatrolRole_BtnBindList[LuaIndex])
  end
  self.LandmarkPatrolRole_BtnBindList[LuaIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.LandmarkPatrolRoleClickedEvent, LuaIndex, 0 == CharacterID)
end

function LandmarkContext:LandmarkPatrolRoleClickedEvent(DelegateID, LuaIndex, IsEmpty)
  local Controller = self.Controller
  local TabInfo = Controller.CustomViewTabList and Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex]
  local HouseID = TabInfo and TabInfo.HouseID
  if not HouseID then
    return
  end
  Controller.RealtyPatrolSystem:OpenCharacterListView(HouseID)
end

function LandmarkContext:ReleasedPatrolRoleList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.LandmarkPatrolRole_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LandmarkPatrolRole_BtnBindList[LuaIndex])
    self.LandmarkPatrolRole_BtnBindList[LuaIndex] = nil
  end
  Widget.Btn_Click:SetIsEnabled(true)
end

function LandmarkContext:RefreshPatrolRewardList(DelegateID, Index, Widget)
  local Controller = self.Controller
  local LuaIndex = Index + 1
  local RewardInfo = Controller.LandmarkPatrolRewardList[LuaIndex]
  local ItemID = RewardInfo.ItemID
  local Count = RewardInfo.Count
  if self.LandmarkPatrolReward_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LandmarkPatrolReward_BtnBindList[LuaIndex].Clicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.LandmarkPatrolReward_BtnBindList[LuaIndex].ListDelegateID)
  end
  self.LandmarkPatrolReward_BtnBindList[LuaIndex] = {}
  self.LandmarkPatrolReward_BtnBindList[LuaIndex].ListDelegateID = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(Controller.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Large_Common, ItemID, tostring(Count), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
  if RewardInfo.IsFragment and RewardInfo.FragHouseID and Controller.HouseModule:IsFragmentFull(RewardInfo.FragHouseID) then
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Controller.RealtySystemModule.SubModuleConfig.LocID.FragmentFull))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[3])
    end
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif RewardInfo.Probability then
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(string.format("%.0f%%", RewardInfo.Probability * 100))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[2])
    end
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  elseif RewardInfo.IsExtra then
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(Controller.ParentSubModule.SubModuleConfig.LocID.ExtraTag))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[1])
    end
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.LandmarkPatrolReward_BtnBindList[LuaIndex].Clicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.LandmarkPatrolRewardClickedEvent, LuaIndex)
  _SP.UIManager:SetNavigationContextId(Widget, 1, false)
end

function LandmarkContext:LandmarkPatrolRewardClickedEvent(DelegateID, LuaIndex)
  local Controller = self.Controller
  local Popup = Controller:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("LandmarkContext.LandmarkPatrolRewardClickedEvent : Popup is nil")
    return
  end
  Controller.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemIDList = {}
  for _, v in pairs(Controller.LandmarkPatrolRewardList) do
    table.insert(ItemIDList, v.ItemID)
  end
  local args = {ItemListIds = ItemIDList, CurClickIndex = LuaIndex}
  Controller.PopupSystem:OnShowPropsTips(args)
end

function LandmarkContext:ReleasedPatrolRewardList(DelegateID, Index, Widget)
  local LuaIndex = Index + 1
  if self.LandmarkPatrolReward_BtnBindList[LuaIndex] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.LandmarkPatrolReward_BtnBindList[LuaIndex].Clicked)
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(self.LandmarkPatrolReward_BtnBindList[LuaIndex].ListDelegateID)
    self.LandmarkPatrolReward_BtnBindList[LuaIndex] = nil
  end
end

function LandmarkContext:OnPatrolTeamClicked()
  local HouseID = self.Controller.CustomViewTabList[self.Controller.CurSelectCustomViewIndex].HouseID
  self.Controller.RealtyPatrolSystem:OpenCharacterListView(HouseID)
end

function LandmarkContext:OnBtnDispatchClicked()
  local Controller = self.Controller
  local HouseID = Controller.CustomViewTabList[Controller.CurSelectCustomViewIndex].HouseID
  local CurLandmarkState = Controller.RealtyDetailSystem:GetCurrentLandMarkState(Controller, HouseID)
  local SubModuleConfig = Controller.RealtySystemModule.SubModuleConfig
  if CurLandmarkState == SubModuleConfig.BottomLandmarkState.NotDeployed then
    local LimitDispatchNum = Controller.HouseModule:GetCurrentHouseCount()
    local CurDispatchNum = Controller.HouseModule:GetCurrentDispatchCount()
    if LimitDispatchNum > CurDispatchNum then
      Controller.RealtyPatrolSystem:OpenCharacterListView(HouseID)
    end
  elseif CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deploying then
    Controller:HandleSecondConfirm(1920100191, 1920100192, Controller.HandleRecallEvent, Controller.HandleCancellEvent)
  elseif CurLandmarkState == SubModuleConfig.BottomLandmarkState.Deployed then
    Controller.HouseModule:GetDispatchReward(HouseID)
  end
end

function LandmarkContext:RefreshTrackButtonText(ButtonText)
  self.Controller.WidgetBP.UMG_RS_Details_Landmark.UMG_RS_Show.Btn_Location:WBPSetText(ButtonText)
end

return LandmarkContext
