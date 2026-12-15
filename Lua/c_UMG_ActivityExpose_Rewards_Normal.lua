local c_UMG_ActivityExpose_Rewards_Normal = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityExpose_Rewards_Normal:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RewardHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnEntryRewardInitialized)
  self.RewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnEntryRewardReleased)
  self.RewardClickBind = {}
  self.RewardData = {}
  self.OnRewardClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_ActivityExpose_Rewards_Normal:OnUnInitialize()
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

function c_UMG_ActivityExpose_Rewards_Normal:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_ActivityExpose_Rewards_Normal:OnHidden()
end

function c_UMG_ActivityExpose_Rewards_Normal:OnEntryRewardInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local RewardInfo = self.RewardData[Index] or {}
  local ItemID = tonumber(RewardInfo.ItemID or 0)
  local ItemNum = tonumber(RewardInfo.ItemCount or 0)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, 0 ~= ItemNum and ItemNum or nil, nil, true)
  if self.RewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Index])
  end
  self.RewardClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, Index)
  local ActiveTagName = self.IsClaimRewards and "Received" or "None"
  if Widget.Slot_State then
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_State:SetActiveByTag(ActiveTagName)
  end
  _SP.UIManager:SetNavigationContextId(Widget, self.NavigationContext and self.NavigationContext or 0, false)
end

function c_UMG_ActivityExpose_Rewards_Normal:OnEntryRewardReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.RewardClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[Index])
    self.RewardClickBind[Index] = nil
  end
  if Widget.Slot_State then
    Widget.Slot_State:SetActiveByTag("None")
  end
end

function c_UMG_ActivityExpose_Rewards_Normal:OnClicked_RewardListChild(DelegateID, Index)
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:Broadcast(Index)
  end
  local Popup = self:GetOtherSubModule("Popup")
  local PopupSystem = Popup and Popup:GetSubModuleSystem("PopupSystem")
  if not Popup or not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Normal : Popup or PopupSystem is nil")
    return
  end
  local ItemListIds = {}
  for i, v in ipairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID or 0)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  PopupSystem:OnShowPropsTips(args, "ActivityExposeRewardsWeaponUI")
end

function c_UMG_ActivityExpose_Rewards_Normal:RegisterOnRewardClicked(LuaObject, Callback, ...)
  if self.OnRewardClickedDelegate == nil then
    return -1
  end
  return self.OnRewardClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_ActivityExpose_Rewards_Normal:UnRegisterOnRewardClicked(BindID)
  if self.OnRewardClickedDelegate ~= nil then
    self.OnRewardClickedDelegate:UnRegister(BindID)
  end
end

function c_UMG_ActivityExpose_Rewards_Normal:SetClaimState(IsClaim)
  if self.IsClaimRewards == IsClaim then
    return
  end
  local Visibility = IsClaim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self.IsClaimRewards = IsClaim
  local ActiveTagName = self.IsClaimRewards and "Received" or "None"
  local RewardListView = self.WidgetBP.List_Reward
  local listTArray = _SP.TypeConversion.toLuaTArray(RewardListView:GetEntryIndexArray())
  for _, Index in ipairs(listTArray) do
    if Index then
      local Widget = RewardListView:GetEntryWidgetFromItem(Index)
      if Widget and Widget.Slot_State then
        Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        Widget.Slot_State:SetActiveByTag(ActiveTagName)
      end
    end
  end
end

function c_UMG_ActivityExpose_Rewards_Normal:SetRewardData(ItemTable, IsClaim, RewardTitleTextID, NavigationContext)
  local RewardTable = {}
  _SP.DeepCopyTable(ItemTable, RewardTable)
  self.RewardData = RewardTable
  self.NavigationContext = NavigationContext or 0
  local RewardCount = _SP.CountOfTableValue(self.RewardData)
  self.WidgetBP.List_Reward:BP_ResetItems(RewardCount)
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_1_Text", RewardTitleTextID or 1030000104)
  self:SetClaimState(IsClaim)
end

return c_UMG_ActivityExpose_Rewards_Normal
