local c_UMG_BigMap_IntelligenceCenter_GameList = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_BigMap/Controller/SideController/c_UMG_BigMap_Comp_Base")
local EntryId2MapTag = {
  _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelGame,
  _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelGame,
  _SP.DataManager.DataEnumTypeConfig.MapTagType.HorseNpc,
  _SP.DataManager.DataEnumTypeConfig.MapTagType.IntelExpose
}

function c_UMG_BigMap_IntelligenceCenter_GameList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IntelCenterSys = self:GetOtherSubModule("IntelCenter")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:SetWidgetLuaBindingLocalizedText("Text_Name_Text", 1890000168)
  self.ListHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_MapSelect.BP_OnEntryInitialized, self, self.OnListEntryInitialized)
  self.ListReleasedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_MapSelect.BP_OnEntryReleased, self, self.OnListEntryReleased)
  self.ItemClickBind = {}
  self.ImgWaitWidgetList = {}
  self.IsLoadingIcon = false
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.ListHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListHandle)
    self.ListHandle = nil
  end
  if self.ListReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListReleasedHandle)
    self.ListReleasedHandle = nil
  end
  for Index, Handle in pairs(self.ItemClickBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    self.ItemClickBind[Index] = nil
  end
  self.ItemClickBind = nil
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
  self.IconAsset = nil
  self.IsLoadingIcon = false
  self.ImgWaitWidgetList = {}
  self.NpcConfigList = {}
  self.SelectIndex = 1
  local CurNpcId = TagInfo.TagID
  local NpcConfig = self.IntelCenterSys:GetGameplayNPCConfig(CurNpcId)
  if not NpcConfig then
    self.WidgetBP.List_MapSelect:BP_SetListItems(0)
    return
  end
  self.NpcList = self.IntelCenterSys:GetGameplayNPCList(NpcConfig.EntryID)
  if not self.NpcList or 0 == #self.NpcList then
    self.WidgetBP.List_MapSelect:BP_SetListItems(0)
    return
  end
  for Idx, NpcId in pairs(self.NpcList) do
    self.NpcConfigList[NpcId] = self.IntelCenterSys:GetGameplayNPCConfig(NpcId)
    if NpcId == CurNpcId then
      self.SelectIndex = Idx
    end
  end
  self.WidgetBP.List_MapSelect:BP_SetListItems(#self.NpcList)
  self.WidgetBP.List_MapSelect:BP_SetSelectedItem(self.SelectIndex - 1)
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnListEntryInitialized(delegateID, itemIndex, itemWidget)
  local Index = itemIndex + 1
  local NpcId = self.NpcList and self.NpcList[Index]
  if not NpcId then
    return
  end
  itemWidget:PlayAnimation(itemWidget.Common_Reset)
  itemWidget.Panel_Select:SetVisibility(Index == self.SelectIndex and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  local NpcConfig = self.NpcConfigList[NpcId]
  if not NpcConfig then
    return
  end
  itemWidget.Txt_Unlocked:SetText(_SP.LocalizeUtil.GetLocalizeText(NpcConfig.Title))
  self:SetIcon(itemWidget.Img_Icon)
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index])
    self.ItemClickBind[Index] = nil
  end
  self.ItemClickBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(itemWidget.Btn_Floor.OnClicked, self, self.OnItemClick, Index)
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnListEntryReleased(delegateID, itemIndex, itemWidget)
  local Index = itemIndex + 1
  if self.ItemClickBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ItemClickBind[Index])
    self.ItemClickBind[Index] = nil
  end
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnIconLoad(IconAsset)
  self.IsLoadingIcon = false
  if not IconAsset then
    self.ImgWaitWidgetList = {}
    return
  end
  self.IconAsset = IconAsset
  for _, WaitingImg in pairs(self.ImgWaitWidgetList) do
    if WaitingImg and WaitingImg:IsValid() then
      WaitingImg:SetBrushFromTexture(self.IconAsset)
    end
  end
  self.ImgWaitWidgetList = {}
end

function c_UMG_BigMap_IntelligenceCenter_GameList:SetIcon(ImgWidget)
  if not ImgWidget then
    return
  end
  if self.IconAsset then
    ImgWidget:SetBrushFromTexture(self.IconAsset)
  else
    self.ImgWaitWidgetList[#self.ImgWaitWidgetList + 1] = ImgWidget
    if not self.IsLoadingIcon then
      self.IconLoader:LoadIcon(self.TagInfo.IconPath, self, self.OnIconLoad)
      self.IsLoadingIcon = true
    end
  end
end

function c_UMG_BigMap_IntelligenceCenter_GameList:OnItemClick(delegateID, Index)
  local NpcId = self.NpcList and self.NpcList[Index]
  if not NpcId or Index == self.SelectIndex then
    return
  end
  local FunctionalNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if not FunctionalNPCModule then
    return
  end
  local NpcWorldId = FunctionalNPCModule:GetNPCWorldID(NpcId)
  if not NpcWorldId then
    return
  end
  local NpcConf = self.NpcConfigList[NpcId]
  if not NpcConf then
    return
  end
  local TagType = EntryId2MapTag[NpcConf.EntryID]
  if not TagType then
    return
  end
  local CurWidget = self.WidgetBP.List_MapSelect:GetEntryWidgetFromItem(Index - 1)
  if CurWidget then
    CurWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  local LastWidget = self.WidgetBP.List_MapSelect:GetEntryWidgetFromItem(self.SelectIndex - 1)
  if LastWidget then
    LastWidget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.SelectIndex = Index
  self.ParentController:CloseSidePanel()
  self.ParentSubModule.SubSystems.BigMap:TryJumpToTag(NpcWorldId, TagType, NpcId)
end

return c_UMG_BigMap_IntelligenceCenter_GameList
