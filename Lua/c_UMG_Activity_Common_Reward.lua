local c_UMG_Activity_Common_Reward = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_Activity_Common_Reward:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Reward_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.RewardListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Item.BP_OnEntryInitialized, self, self.OnRewardInitialized)
  self.RewardData = {}
  self.RewardClickBind = {}
  self.OnRewardClickedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function c_UMG_Activity_Common_Reward:OnUnInitialize()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardListInitHandle)
  for _, BindID in pairs(self.RewardClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindID)
  end
  self.RewardClickBind = {}
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:RemoveAll()
    self.OnRewardClickedDelegate = nil
  end
end

function c_UMG_Activity_Common_Reward:OnShow()
  local RewardCount = _SP.CountOfTableValue(self.RewardData)
  self.WidgetBP.UniFallView_Item:BP_SetListItems(RewardCount)
end

function c_UMG_Activity_Common_Reward:OnHidden()
end

function c_UMG_Activity_Common_Reward:OnRewardInitialized(DelegateID, Index, Widget)
  local IndexNum = Index + 1
  local RewardInfo = self.RewardData[IndexNum]
  local ItemID = tonumber(RewardInfo.ItemID)
  local ItemNum = tonumber(RewardInfo.ItemCount)
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, ItemNum > 1 and ItemNum or nil, _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Character, true)
  if self.RewardClickBind[Widget] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardClickBind[Widget])
  end
  self.RewardClickBind[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClicked_RewardListChild, IndexNum)
end

function c_UMG_Activity_Common_Reward:OnClicked_RewardListChild(DelegateID, Index)
  if self.OnRewardClickedDelegate then
    self.OnRewardClickedDelegate:Broadcast(Index)
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Reward : Popup is nil")
    return
  end
  local ItemListIds = {}
  for _, v in ipairs(self.RewardData) do
    ItemListIds[#ItemListIds + 1] = tonumber(v.ItemID)
  end
  local args = {ItemListIds = ItemListIds, CurClickIndex = Index}
  Popup:OnShowPropsTips(args, "ActivityMainEntry")
end

function c_UMG_Activity_Common_Reward:RegisterOnRewardClicked(LuaObject, Callback, ...)
  if self.OnRewardClickedDelegate == nil then
    return -1
  end
  return self.OnRewardClickedDelegate:Register(LuaObject, Callback, ...)
end

function c_UMG_Activity_Common_Reward:UnRegisterOnRewardClicked(BindID)
  if self.OnRewardClickedDelegate ~= nil then
    self.OnRewardClickedDelegate:UnRegister(BindID)
  end
end

function c_UMG_Activity_Common_Reward:SetItemDataByActivityID(ActivityID, RewardTitleTextID, InputPromptTextID)
  ActivityID = tonumber(ActivityID)
  if not ActivityID or ActivityID <= 0 or 0 ~= ActivityID % 1 then
    _SP.Logger.LogWarn("c_UMG_Activity_Common_Reward:SetItemDataByActivityID Invalid ActivityID")
    self:SetItemData({}, RewardTitleTextID, InputPromptTextID)
    return false
  end
  local ActivityRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_NewActivityTable, ActivityID)
  if not ActivityRow then
    _SP.Logger.LogCfgError("P_NewActivityTable", ActivityID, nil, "c_UMG_Activity_Common_Reward:SetItemDataByActivityID Activity config is nil, ActivityID:%d", ActivityID)
    self:SetItemData({}, RewardTitleTextID, InputPromptTextID)
    return false
  end
  local RewardPreview = ActivityRow.RewardPreview or {}
  local ItemTable = {}
  for i = 1, #RewardPreview // 2 do
    local ItemID = tonumber(RewardPreview[2 * i - 1]) or 0
    local ItemCount = tonumber(RewardPreview[2 * i]) or 0
    if ItemID > 0 then
      ItemTable[#ItemTable + 1] = {ItemID = ItemID, ItemCount = ItemCount}
    else
      _SP.Logger.LogCfgError("P_NewActivityTable", ActivityID, "RewardPreview", "c_UMG_Activity_Common_Reward:SetItemDataByActivityID Invalid reward item, ActivityID:%d, Index:%d", ActivityID, i)
    end
  end
  self:SetItemData(ItemTable, RewardTitleTextID, InputPromptTextID)
  return true
end

function c_UMG_Activity_Common_Reward:SetItemData(ItemTable, RewardTitleTextID, InputPromptTextID)
  self.RewardData = ItemTable
  local RewardCount = _SP.CountOfTableValue(self.RewardData)
  self.WidgetBP.UniFallView_Item:BP_ResetItems(RewardCount)
  self:SetWidgetLuaBindingLocalizedText("Text_Reward_Title_Text", RewardTitleTextID or 1030000104)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText", InputPromptTextID or 1000001025)
end

return c_UMG_Activity_Common_Reward
