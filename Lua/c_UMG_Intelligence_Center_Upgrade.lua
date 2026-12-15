local c_UMG_Intelligence_Center_Upgrade = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Upgrade:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_SPTxt_Lv_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_VictoryFrame_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.DataModule = self:GetOtherSubModule("IntelCenter")
  self.SysEntranceUI = self:GetSubModuleSystem("SysEntranceUI")
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RewardList = self.WidgetBP.List_Reward
  self.RewardListBindEvents = {}
  self.ValidRewardList = {}
  self.ValidRewardIDList = {}
  self:InitListHandle()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_Text_InputPrompt_Text", 1000002006)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text", 1000001025)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002003)
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text", 1000001002)
end

function c_UMG_Intelligence_Center_Upgrade:OnUnInitialize()
  self:UnBindRewardListEvents()
  self:UnInitListHandle()
end

function c_UMG_Intelligence_Center_Upgrade:OnShow()
  self:RefreshBaseInfo()
  self:RefreshRewardList()
end

function c_UMG_Intelligence_Center_Upgrade:OnHidden()
end

function c_UMG_Intelligence_Center_Upgrade:OnExitKeyExecute()
  self:BindEvent_Btn_Close_OnClicked()
  return true
end

function c_UMG_Intelligence_Center_Upgrade:InitListHandle()
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardList.BP_OnEntryInitialized, self, self.OnRewardListInitialized)
  self.RewardListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardList.BP_OnEntryReleased, self, self.OnRewardListReleased)
end

function c_UMG_Intelligence_Center_Upgrade:UnInitListHandle()
  if self.RewardListInitHandle ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
    self.RewardListInitHandle = nil
  end
  if nil ~= self.RewardListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListReleaseHandle)
    self.RewardListReleaseHandle = nil
  end
end

function c_UMG_Intelligence_Center_Upgrade:OnRewardListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local Reward = self.ValidRewardList[ItemIndex]
  if Reward then
    _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Middle_Common, Reward.item_id, tostring(Reward.count), _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
    self:BindRewardListEvent(ItemIndex, Widget)
  else
    _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Upgrade \230\131\133\230\138\165\228\184\173\229\191\131\229\141\135\231\186\167\229\165\150\229\138\177\233\161\181\233\157\162\231\172\172%s\228\184\170\229\165\150\229\138\177\230\151\160\229\175\185\229\186\148\230\149\176\230\141\174", ItemIndex)
  end
end

function c_UMG_Intelligence_Center_Upgrade:OnRewardListReleased(DelegateID, Index, Widget)
  self:UnBindRewardListEvent(Index + 1)
end

function c_UMG_Intelligence_Center_Upgrade:BindRewardListEvent(ItemIndex, Widget)
  self:UnBindRewardListEvent(ItemIndex)
  self.RewardListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardIconClicked, ItemIndex)
  }
end

function c_UMG_Intelligence_Center_Upgrade:UnBindRewardListEvent(ItemIndex)
  local BindEvent = self.RewardListBindEvents[ItemIndex]
  if BindEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.RewardListBindEvents[ItemIndex] = nil
end

function c_UMG_Intelligence_Center_Upgrade:UnBindRewardListEvents()
  for Index, _ in pairs(self.RewardListBindEvents) do
    self:UnBindRewardListEvent(Index)
  end
  self.RewardListBindEvents = {}
end

function c_UMG_Intelligence_Center_Upgrade:OnRewardIconClicked(DelegateID, ItemIndex)
  local Reward = self.ValidRewardList[ItemIndex]
  if Reward then
    local Args = {
      ItemListIds = self.ValidRewardIDList,
      CurClickIndex = ItemIndex,
      isShowJumpLocked = false
    }
    if self.PopupModule then
      self.PopupModule:OnShowPropsTips(Args, "IntelCenterUI")
    end
  end
end

function c_UMG_Intelligence_Center_Upgrade:RefreshBaseInfo()
  local IntelUpgradeResponseData = self.SysEntranceUI:GetIntelUpgradeResponseData()
  if IntelUpgradeResponseData then
    self:SetWidgetLuaBindingValue("UMG_Common_BattleResults_VictoryFrame_SPTxt_Lv_Text", IntelUpgradeResponseData.new_level)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_BattleResults_VictoryFrame_Text_Title_Text", 1890000063)
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_BattleResults_VictoryFrame_VX_Text_Title_Gow_Text", 1890000063)
  end
  self:SetWidgetLuaBindingLocalizedText("Txt_Close_Text", 1900999014)
end

function c_UMG_Intelligence_Center_Upgrade:RefreshRewardList()
  local ValidRewardList, ValidRewardIDList = self:GetValidRewardList()
  self.ValidRewardList, self.ValidRewardIDList = ValidRewardList, ValidRewardIDList
  self.RewardList:BP_ResetItems(_SP.SPUtil.CountTableNum(ValidRewardList))
end

function c_UMG_Intelligence_Center_Upgrade:GetValidRewardList()
  local ValidRewardList, ValidRewardIDList = {}, {}
  local IntelUpgradeResponseData = self.SysEntranceUI:GetIntelUpgradeResponseData()
  if IntelUpgradeResponseData then
    local Rewards = IntelUpgradeResponseData.rewards or {}
    for index, reward in ipairs(Rewards) do
      if reward.count > 0 then
        table.insert(ValidRewardList, {
          item_id = reward.item_id,
          count = reward.count
        })
        table.insert(ValidRewardIDList, reward.item_id)
      end
    end
  end
  return ValidRewardList, ValidRewardIDList
end

function c_UMG_Intelligence_Center_Upgrade:BindEvent_Btn_Close_OnClicked()
  self.ViewModel:CloseWidget("UMG_Intelligence_Center_Upgrade")
end

function c_UMG_Intelligence_Center_Upgrade:BindEvent_Btn_Details_OnClicked()
  if self.PopupModule then
    self.PopupModule:OnShowPropsTips({
      ItemListIds = self.ValidRewardIDList,
      isShowJumpLocked = false
    }, "IntelCenterUI")
  end
end

return c_UMG_Intelligence_Center_Upgrade
