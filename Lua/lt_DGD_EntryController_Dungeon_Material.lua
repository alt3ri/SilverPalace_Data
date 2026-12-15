local lt_DGD_EntryController_Dungeon_Material = _SP.MakeClass("Module/CommonSubModule/SubModule_DetectiveGuide/Controller/EntryController/lt_DG_EntryController_Base")

function lt_DGD_EntryController_Dungeon_Material:OnConstruct_Extend(DungeonGroupID)
  self.DungeonGroupID = DungeonGroupID
  self.DungeonSystem = self.ParentController.DungeonSystem
  self.DungeonGroupConfig = self.DungeonSystem:GetDungeonGroupConfig(DungeonGroupID)
  self.RedDotUIModule = self.ParentController.RedDotUIModule
  self.Cost = 0
  local DungeonTypeConfig = self.DungeonSystem:GetCurDungeonTypeConfig()
  if DungeonTypeConfig and DungeonTypeConfig.VitalityCost and DungeonTypeConfig.VitalityCost > 0 then
    self.Cost = DungeonTypeConfig.VitalityCost
  end
  self.ImageHandleList = {}
  self.HandleList = {}
end

function lt_DGD_EntryController_Dungeon_Material:OnDestruct_Extend()
end

function lt_DGD_EntryController_Dungeon_Material:BindDelegate()
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_Common_Btn_CircleL.Btn_ClickArea.OnClicked, self, self.OnButtonClicked_Btn_Search)
  self.HandleList[#self.HandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Level.OnClicked, self, self.OnButtonClicked_Btn_Enter)
  if self.RedDotUIModule then
    self.RedDotHandle_Unlock = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.RepeatedDungeon_DungeonGroupID_Unlock, self.WidgetBP.UMG_Common_RedDot, self.DungeonGroupID)
  end
end

function lt_DGD_EntryController_Dungeon_Material:UnBindDelegate()
  if self.RedDotUIModule and self.RedDotHandle_Unlock then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotHandle_Unlock)
    self.RedDotHandle_Unlock = nil
  end
  for _, Handle in pairs(self.HandleList) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.HandleList = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
end

function lt_DGD_EntryController_Dungeon_Material:InitView()
  self.WidgetBP.Text_Name:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Text_SecondaryName:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Text_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.DungeonGroupConfig.DungeonGroupName))
  self.WidgetBP.Text_SecondaryName:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.DungeonGroupConfig.ListDesc))
  self.WidgetBP.Text_Go:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1010600028))
  local ItemTableReader = self.ParentController:GetOtherSubModule("ItemTableReader")
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum_Color[2]
  self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetDefaultColorAndOpacity(SlateColor)
  if self.Cost > 0 then
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local PlayerDetailDataModule = self.ParentController:GetOtherSubModule("PlayerDetailDataModule")
    if PlayerDetailDataModule then
      local itemData = ItemTableReader:GetItemInfoById(_SP.DataManager.DataEnumTypeConfig.PlayerDataType.Stamina)
      if itemData and itemData.Icon then
        self.DungeonSystem:LoadIcon(itemData.Icon, self, self.OnStaminaIconLoadedFinish)
      end
    end
    self:UpdateCostText(_SP.NetWork:GetStaminaCur())
  else
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local FirstRewardItemID = self.DungeonGroupConfig.RewardShow[1]
  local itemData = ItemTableReader:GetItemInfoById(FirstRewardItemID)
  if itemData and itemData.Icon then
    self.DungeonSystem:LoadIcon(itemData.Icon, self, self.OnLoadPotentialIcon)
  end
  self.DungeonSystem:LoadIcon(self.DungeonGroupConfig.ListIcon, self, self.OnLoadBackgroundIcon)
end

function lt_DGD_EntryController_Dungeon_Material:OnLoadPotentialIcon(Texture)
  if not Texture or not self.WidgetBP then
    return
  end
  self.WidgetBP.Img_Potential_Icon:SetBrushFromTexture(Texture)
end

function lt_DGD_EntryController_Dungeon_Material:OnLoadBackgroundIcon(Texture)
  if not Texture or not self.WidgetBP then
    return
  end
  self.WidgetBP.ImgLevel:SetBrushFromTexture(Texture)
end

function lt_DGD_EntryController_Dungeon_Material:OnStaminaIconLoadedFinish(Texture)
  if not Texture or not self.WidgetBP then
    return
  end
  self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Img_PowerIcon:SetBrushFromTexture(Texture)
end

function lt_DGD_EntryController_Dungeon_Material:OnButtonClicked_Btn_Search(DelegateID)
  self.ParentController:OpenRewardItemTip(self.DungeonGroupID)
end

function lt_DGD_EntryController_Dungeon_Material:OnButtonClicked_Btn_Enter(DelegateID)
  self.DungeonSystem:TryOpenDungeonLevel(self.DungeonGroupID)
end

function lt_DGD_EntryController_Dungeon_Material:UpdateCostText(CurStamina)
  if not self.WidgetBP or self.Cost <= 0 then
    return
  end
  if CurStamina >= self.Cost then
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText(self.Cost)
  else
    self.WidgetBP.UMG_DetectiveGuideUI_Common_Power.Text_PowerNum:SetText("<_N_Warn34>" .. tostring(self.Cost) .. "</>")
  end
end

return lt_DGD_EntryController_Dungeon_Material
