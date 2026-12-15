local c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SuspensionPrompt_ItemBase)

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPRichText_OperateText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichText_OperateText_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self:SetWidgetLuaBindingLocalizedText("SPRichText_OperateText_Text", 1000012150)
  self:SetWidgetLuaBindingLocalizedText("SPRichText_OperateText_1_Text", 1951000112)
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnUnInitialize()
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnShow()
  self.RewardBindHandler = {}
  self.ImgHandler = {}
  self.RewardList = {}
  self.RewardList.RewardIdList = {}
  self.RewardList.RewardNumList = {}
  self:BindOnEntryInitialized()
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnHidden()
  for i, v in ipairs(self.ImgHandler) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(v)
  end
  self:ClearItemInitialized()
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:SetShowData(...)
  local data, IsClaimed = ...
  if type(data) ~= "table" then
    return
  end
  self.IsClaimed = IsClaimed
  self.RewardList = data
  self.WidgetBP.List_Reward:BP_SetListItems(#self.RewardList)
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:InterfaceDisplay()
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:BindOnEntryInitialized()
  self.RewardBindHandler.Bind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryInitialized, self, self.OnRewardItemInitialized)
  self.RewardBindHandler.UnBind = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Reward.BP_OnEntryReleased, self, self.OnRewardItemReleased)
  self.CloseBtnHandler = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_ClickArea.OnClicked, self, self.CloseFloatingWindow)
  self.RewardBindHandler.Item = {}
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:ClearItemInitialized()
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

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnRewardItemInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  self.RewardBindHandler.Item[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UMG_Common_Item.Button_OnSele.OnClicked, self, self.OnRewardItemClicked, Index)
  local args = {
    bShowMarkers = false,
    bShowItemNum = true,
    bShowSatiety = false,
    Num = self.RewardList[Index].ItemNum
  }
  self.ImgHandler[Index] = _SP.UIManager.UIItemBPManager:OnShowItemBP(self.ControllerID, Widget.UMG_Common_Item, self.RewardList[Index].ItemID, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Mini_2K, args)
  Widget.BoxCompleted:SetVisibility(self.IsClaimed and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnRewardItemReleased(DelegateID, Index, Widget)
  Index = Index + 1
  _SP.DelegateEntry:UnRegisterCppDelegate(self.RewardBindHandler.Item[Index])
  self.RewardBindHandler.Item[Index] = nil
end

function c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New:OnRewardItemClicked(DelegateID, Index)
  local RewardIdList = {}
  local RewardNumList = {}
  for i, v in ipairs(self.RewardList) do
    RewardIdList[#RewardIdList + 1] = tonumber(v.ItemID)
    RewardNumList[#RewardNumList + 1] = tonumber(v.ItemNum)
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

return c_UMG_DetectiveGuide_DailyActive_Reward_Popup_New
