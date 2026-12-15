local c_UMG_ActivityExpose_Rewards_Weapon = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_ActivityExpose_Rewards_Weapon:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Check_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_IconWeapon_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Star_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.RewardHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnEntryRewardInitialized)
  self.RewardReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnEntryRewardReleased)
  self.RewardClickBind = {}
  self.RewardData = {}
  self.OnRewardClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_ActivityExpose_Rewards_Weapon:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Txt_Key_Text", 1000001025)
end

function c_UMG_ActivityExpose_Rewards_Weapon:OnHidden()
end

function c_UMG_ActivityExpose_Rewards_Weapon:OnUnInitialize()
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

function c_UMG_ActivityExpose_Rewards_Weapon:OnEntryRewardInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  local RewardInfo = self.RewardData[Index]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.ItemCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, 0 ~= ItemNum and ItemNum or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Widget])
  end
  self.RewardClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, Index)
  local ActiveTagName = self.IsClaimRewards and "Received" or "None"
  if Widget.Slot_State then
    Widget.Slot_State:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_State:SetActiveByTag(ActiveTagName)
  end
  _SP.UIManager:SetNavigationContextId(Widget, self.NavigationContext and self.NavigationContext or 0, false)
end

function c_UMG_ActivityExpose_Rewards_Weapon:OnEntryRewardReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardClickBind[Widget])
    self.RewardClickBind[Widget] = nil
  end
  if Widget.Slot_State then
    Widget.Slot_State:SetActiveByTag("None")
  end
end

function c_UMG_ActivityExpose_Rewards_Weapon:OnClicked_RewardListChild(DelegateID, Index)
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:Broadcast(Index)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_ActivityExpose_Rewards_Weapon : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  local ItemListIds = {
    [1] = self.MotiveRewardData.ItemID
  }
  for i, v in ipairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {
    ItemListIds = ItemListIds,
    CurClickIndex = Index + 1
  }
  PopupSystem:OnShowPropsTips(args, "ActivityExposeRewardsWeaponUI")
end

function c_UMG_ActivityExpose_Rewards_Weapon:RegisterOnRewardClicked(LuaObject, Callback, ...)
  if self.OnRewardClickedDelegate == nil then
    return -1
  end
  return self.OnRewardClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_ActivityExpose_Rewards_Weapon:UnRegisterOnRewardClicked(BindID)
  if self.OnRewardClickedDelegate ~= nil then
    self.OnRewardClickedDelegate:UnRegister(BindID)
  end
end

function c_UMG_ActivityExpose_Rewards_Weapon:SetClaimState(IsClaim)
  local Visibility = IsClaim and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Img_Check_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("Img_IconWeapon_Mask_Visibility", Visibility)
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

function c_UMG_ActivityExpose_Rewards_Weapon:DisPlayMotiveInfo(MotiveItemID)
  local ItemInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ItemUITable, MotiveItemID)
  if ItemInfo then
    self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_Text", ItemInfo.Name)
    local RareType = tonumber(ItemInfo.Rare or 0)
    local RareTypeList = _SP.DataManager.DataEnumTypeConfig.ItemRare
    for _, i in pairs(RareTypeList) do
      local ImgWidget = self.WidgetBP["Img_Star_" .. tostring(i)]
      if ImgWidget then
        local Visibility = i <= RareType and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
        self:SetWidgetLuaBindingValue(string.format("Img_Star_%d_Visibility", i), Visibility)
      end
    end
  end
end

function c_UMG_ActivityExpose_Rewards_Weapon:BindEvent_Btn_ClickArea_OnClicked()
  self:OnClicked_RewardListChild(nil, 0)
end

function c_UMG_ActivityExpose_Rewards_Weapon:SetRewardData(ItemTable, MotiveItemID, IsClaim, RewardTitleTextID, NavigationContext)
  local RewardTable = {}
  _SP.DeepCopyTable(ItemTable, RewardTable)
  for i = #RewardTable, 1, -1 do
    if RewardTable[i].ItemID == MotiveItemID then
      self.MotiveRewardData = RewardTable[i]
      table.remove(RewardTable, i)
    end
  end
  self.RewardData = RewardTable
  self.NavigationContext = NavigationContext or 0
  local RewardCount = _SP.CountOfTableValue(self.RewardData)
  self.WidgetBP.List_Reward:BP_ResetItems(RewardCount)
  self:SetWidgetLuaBindingLocalizedText("Text_Subtitle_1_Text", RewardTitleTextID or 1030000104)
  self:DisPlayMotiveInfo(MotiveItemID)
  self:SetClaimState(IsClaim)
end

return c_UMG_ActivityExpose_Rewards_Weapon
