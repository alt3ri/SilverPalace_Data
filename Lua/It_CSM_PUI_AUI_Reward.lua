local It_CSM_PUI_AUI_Reward = _SP.MakeClass("Module/CommonSubModule/SubModule_PlatformUI/Controller/Common/lt_CSM_PUI_ControllerBase")

function It_CSM_PUI_AUI_Reward:OnConstruct_Extend()
  self.ActivitySubModule = self:GetOtherSubModule("Activity")
  self.RewardHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnEntryRewardInitialized)
  self.RewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryReleased, self, self.OnEntryRewardReleased)
  self.RewardClickBind = {}
  self.RewardData = {}
  self.OnRewardClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function It_CSM_PUI_AUI_Reward:OnDestruct_Extend()
  if self.RewardHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardHandle)
    self.RewardHandle = nil
  end
  if self.RewardReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardReleasedHandle)
    self.RewardReleasedHandle = nil
  end
  for k, v in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardClickBind = {}
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:RemoveAll()
    self.OnRewardClickedDelegate = nil
  end
end

function It_CSM_PUI_AUI_Reward:OnEntryRewardInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local RewardInfo = self.RewardData[Index]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.ItemCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, 0 ~= ItemNum and ItemNum or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local ActiveTagName = self.IsClaimRewards and "Received" or "None"
  if Widget.Slot_State then
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_State:SetActiveByTag(ActiveTagName)
  end
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Widget])
  end
  self.RewardClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, Index)
  _SP.UIManager:SetNavigationContextId(Widget, self.NavigationContext and self.NavigationContext or 0, false)
end

function It_CSM_PUI_AUI_Reward:OnEntryRewardReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.RewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[Index])
    self.RewardClickBind[Index] = nil
  end
  if Widget.Slot_State then
    Widget.Slot_State:SetActiveByTag("None")
  end
end

function It_CSM_PUI_AUI_Reward:OnClicked_RewardListChild(DelegateID, Index)
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:Broadcast(Index)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("It_CSM_PUI_AUI_Reward : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {}
  for i, v in ipairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  PopupSystem:OnShowPropsTips(args, "WantedPosterEnterUI")
end

function It_CSM_PUI_AUI_Reward:RegisterOnRewardClicked(LuaObject, Callback, ...)
  if self.OnRewardClickedDelegate == nil then
    return -1
  end
  return self.OnRewardClickedDelegate:Register(LuaObject, Callback, ...)
end

function It_CSM_PUI_AUI_Reward:UnRegisterOnRewardClicked(BindID)
  if self.OnRewardClickedDelegate ~= nil then
    self.OnRewardClickedDelegate:UnRegister(BindID)
  end
end

function It_CSM_PUI_AUI_Reward:SetRewardData(ItemTable, RewardTitleTextID, NavigationContext)
  self.RewardData = ItemTable
  self.NavigationContext = NavigationContext or 0
  local RewardCount = _SP.CountOfTableValue(self.RewardData)
  self.WidgetBP.UniFallView_Item:BP_ResetItems(RewardCount)
  self.WidgetBP.UMG_Common_IntroductionTitle.Text_Introduction:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RewardTitleTextID or 1030000104))
end

function It_CSM_PUI_AUI_Reward:SetClaimState(IsClaim)
  self.IsClaimRewards = IsClaim
  local ActiveTagName = self.IsClaimRewards and "Received" or "None"
  local RewardListView = self.WidgetBP.UniFallView_Item
  if RewardListView then
    local listTArray = _SP.TypeConversion.toLuaTArray(RewardListView:GetEntryIndexArray())
    for _, Index in ipairs(listTArray) do
      local Widget = RewardListView:GetEntryWidgetFromItem(Index)
      if Widget and Widget.Slot_State then
        Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Slot_State:SetActiveByTag(ActiveTagName)
      end
    end
  end
end

return It_CSM_PUI_AUI_Reward
