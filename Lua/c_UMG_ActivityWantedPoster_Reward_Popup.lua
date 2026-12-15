local c_UMG_ActivityWantedPoster_Reward_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SuspensionPrompt_ItemBase)

function c_UMG_ActivityWantedPoster_Reward_Popup:OnInitialize()
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnUnInitialize()
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnShow()
  self.RewardBindHandler = {}
  self.RewardList = {}
  self.RewardList.RewardIdList = {}
  self.RewardList.RewardNumList = {}
  self:BindOnEntryInitialized()
  self:SetInputPromptData()
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnHidden()
  self:ClearItemInitialized()
end

function c_UMG_ActivityWantedPoster_Reward_Popup:SetShowData(...)
  local data, IsClaimed = ...
  if type(data) ~= "table" then
    return
  end
  self.IsClaimed = IsClaimed
  self.RewardList = data
  self.WidgetBP.List_Reward:BP_SetListItems(#self.RewardList)
end

function c_UMG_ActivityWantedPoster_Reward_Popup:InterfaceDisplay()
end

function c_UMG_ActivityWantedPoster_Reward_Popup:BindOnEntryInitialized()
  self.RewardBindHandler.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnRewardItemInitialized)
  self.RewardBindHandler.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardItemReleased)
  self.CloseBtnHandler = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.CloseFloatingWindow)
  self.RewardBindHandler.Item = {}
end

function c_UMG_ActivityWantedPoster_Reward_Popup:ClearItemInitialized()
  for i, v in ipairs(self.RewardBindHandler.Item) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.RewardBindHandler.Item = {}
  if self.RewardBindHandler.Bind ~= nil then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardBindHandler.Bind)
    self.RewardBindHandler.Bind = nil
  end
  if nil ~= self.RewardBindHandler.UnBind then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardBindHandler.UnBind)
    self.RewardBindHandler.UnBind = nil
  end
  if nil ~= self.CloseBtnHandler then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.CloseBtnHandler)
    self.CloseBtnHandler = nil
  end
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnRewardItemInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, self.RewardList[Index].ItemID, 0 ~= self.RewardList[Index].ItemCount and self.RewardList[Index].ItemCount or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  local state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.None
  if self.IsClaimed then
    state = _SP.UIManager.UIManagerConfig.CommonItemSpecialState.Received
  end
  _SP.UIManager.UIItemBPManager:SetItemSpecialState(Widget, state)
  self.RewardBindHandler.Item[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnRewardItemClicked, Index)
  _SP.UIManager:SetNavigationContextId(Widget, 2)
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnRewardItemReleased(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardBindHandler.Item[Index])
  self.RewardBindHandler.Item[Index] = nil
end

function c_UMG_ActivityWantedPoster_Reward_Popup:OnRewardItemClicked(DelegateID, Index)
  local RewardIdList = {}
  local RewardNumList = {}
  for i, v in ipairs(self.RewardList) do
    RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    RewardNumList[#RewardNumList + 1] = tonumber(v.ItemCount)
  end
  local args = {
    ItemListIds = RewardIdList,
    CurClickIndex = Index,
    ItemNumList = RewardNumList
  }
  self:CloseFloatingWindow()
  local Popup = self:GetOtherSubModule("Popup")
  self.PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  self.PopupSystem:OnShowPropsTips(args)
end

function c_UMG_ActivityWantedPoster_Reward_Popup:SetInputPromptData()
  self.WidgetBP.InputPrompt_1.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_LeftThumbstick\"/>")
  self.WidgetBP.InputPrompt_2.UMG_InputPrompt:WBPSetText("<img id=\"Gamepad_FaceButton_Right\"/>")
  self.WidgetBP.InputPrompt_1.Text_InputPrompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1970000032))
  self.WidgetBP.InputPrompt_2.Text_InputPrompt:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1970000033))
end

return c_UMG_ActivityWantedPoster_Reward_Popup
