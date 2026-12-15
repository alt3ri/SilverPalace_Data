local lt_DGD_EntryController_Dungeon_Monster = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuide/Controller/EntryController/lt_DG_EntryController_Base")

function lt_DGD_EntryController_Dungeon_Monster:OnConstruct_Extend(DungeonGroupID)
  self.DungeonGroupID = DungeonGroupID
  self.DungeonSystem = self.ParentController.DungeonSystem
  self.DungeonGroupConfig = self.DungeonSystem:GetDungeonGroupConfig(DungeonGroupID)
  self.RedDotUIModule = self.ParentController.RedDotUIModule
  self.Cost = 0
  local DungeonTypeConfig = self.DungeonSystem:GetCurDungeonTypeConfig()
  if DungeonTypeConfig and DungeonTypeConfig.VitalityCost and DungeonTypeConfig.VitalityCost > 0 then
    self.Cost = DungeonTypeConfig.VitalityCost
  end
  self.RewardItemHandleList = {}
  self.RewardEntryHandleMap = {}
  self.ImageHandleList = {}
  self.HandleList = {}
end

function lt_DGD_EntryController_Dungeon_Monster:OnDestruct_Extend()
end

function lt_DGD_EntryController_Dungeon_Monster:BindDelegate()
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Item.BP_OnEntryInitialized, self, self.OnEntryInitialized_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Item.BP_OnEntryReleased, self, self.OnEntryReleased_Reward)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Item.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Click.OnClicked, self, self.OnButtonClicked_Btn_Enter)
  if self.RedDotUIModule then
    self.RedDotHandle_Unlock = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, self.WidgetBP.UMG_Common_RedDot, self.DungeonGroupID)
  end
end

function lt_DGD_EntryController_Dungeon_Monster:UnBindDelegate()
  if self.RedDotUIModule and self.RedDotHandle_Unlock then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle_Unlock)
    self.RedDotHandle_Unlock = nil
  end
  for _, Handle in pairs(self.HandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.HandleList = {}
  for _, Handle in pairs(self.RewardItemHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.RewardItemHandleList = {}
  for _, Handle in pairs(self.RewardEntryHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.RewardEntryHandleMap = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
end

function lt_DGD_EntryController_Dungeon_Monster:InitView()
  self.DungeonSystem:LoadIcon(self.DungeonGroupConfig.ListIcon, self, self.OnMonsterIconLoadedFinish)
  self.WidgetBP.List_Item:BP_ResetItems(#self.DungeonGroupConfig.RewardShow)
  self.WidgetBP.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.DungeonGroupConfig.DungeonGroupName))
  self.WidgetBP.Txt_Des:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.DungeonGroupConfig.ListDesc))
  self.WidgetBP.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600028))
  local CurDungeonTypeUIStyle = self.DungeonSystem:GetCurDungeonTypeUIStyle()
  if CurDungeonTypeUIStyle == _SP.DataManager.DataEnumTypeConfig.DungeonTypeUIStyle.Week then
    self.WidgetBP.WidgetSwitcher:SetActiveWidgetIndex(0)
  else
    self.WidgetBP.WidgetSwitcher:SetActiveWidgetIndex(1)
  end
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum_Color[3]
  self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetDefaultColorAndOpacity(SlateColor)
  if self.Cost > 0 then
    self.WidgetBP.Overlay_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local PlayerDetailDataModule = self.ParentController:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local ItemTableReader = self.ParentController:GetOtherSubModule("ItemTableReader")
      if ItemTableReader then
        local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
        if itemData and itemData.Icon then
          self.DungeonSystem:LoadIcon(itemData.Icon, self, self.OnStaminaIconLoadedFinish)
        end
      end
    end
    self:UpdateCostText(_SP.NetWork:GetStaminaCur())
  else
    self.WidgetBP.Overlay_Num:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  if self.WidgetBP.Umg_MultipleReward then
    self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Umg_MultipleReward.Text_Limited:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600087))
    if self.DungeonSystem then
      local MultiRewardActivityData = self.DungeonSystem:GetCurTabMultiRewardActivityData()
      if MultiRewardActivityData then
        self.WidgetBP.Umg_MultipleReward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
  end
end

function lt_DGD_EntryController_Dungeon_Monster:OnListInitFinished()
  self.WidgetBP.List_Item:BP_ScrollItemIntoTop(0)
end

function lt_DGD_EntryController_Dungeon_Monster:OnStaminaIconLoadedFinish(Texture)
  if not Texture then
    return
  end
  self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Img_PowerIcon:SetBrushFromTexture(Texture)
end

function lt_DGD_EntryController_Dungeon_Monster:OnMonsterIconLoadedFinish(Texture)
  if not Texture or not self.WidgetBP then
    return
  end
  local DynamicMaterial = self.WidgetBP.Img_Monster:GetDynamicMaterial()
  if nil == DynamicMaterial then
    _SP.Logger.LogWarn("lt_DGD_EntryController_Dungeon_Monster:OnMonsterIconLoadedFinish: get Img_Monster dynamic material failed")
    return
  end
  DynamicMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
end

function lt_DGD_EntryController_Dungeon_Monster:OnEntryInitialized_Reward(DelegateID, WidgetIndex, Widget)
  self:SetRewardItemBP(Widget, WidgetIndex)
  self.RewardEntryHandleMap[WidgetIndex + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnButtonClicked_RewardItem, WidgetIndex)
end

function lt_DGD_EntryController_Dungeon_Monster:OnEntryReleased_Reward(DelegateID, WidgetIndex)
  if self.RewardEntryHandleMap[WidgetIndex + 1] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardEntryHandleMap[WidgetIndex + 1])
    self.RewardEntryHandleMap[WidgetIndex + 1] = nil
  end
end

function lt_DGD_EntryController_Dungeon_Monster:SetRewardItemBP(WidgetBP, WidgetIndex)
  local RewardIDList = self.DungeonGroupConfig.RewardShow
  local ItemID = RewardIDList[WidgetIndex + 1]
  self.RewardItemHandleList[#self.RewardItemHandleList + 1] = _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, WidgetBP, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, ItemID, "", _SP.UIManager.UIManagerConfig.CommonItemTagGroup.Comsumables, true)
end

function lt_DGD_EntryController_Dungeon_Monster:OnButtonClicked_RewardItem(DelegateID, WidgetIndex)
  self.ParentController:OpenRewardItemTip(self.DungeonGroupID, WidgetIndex + 1)
end

function lt_DGD_EntryController_Dungeon_Monster:OnButtonClicked_Btn_Enter(DelegateID)
  self.DungeonSystem:TryOpenDungeonLevel(self.DungeonGroupID)
end

function lt_DGD_EntryController_Dungeon_Monster:UpdateCostText(CurStamina)
  if not self.WidgetBP or self.Cost <= 0 then
    return
  end
  if CurStamina >= self.Cost then
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText(self.Cost)
  else
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText("<_N_Warn34>" .. tostring(self.Cost) .. "</>")
  end
end

return lt_DGD_EntryController_Dungeon_Monster
