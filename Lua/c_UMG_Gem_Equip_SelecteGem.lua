local c_UMG_Gem_Equip_SelecteGem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function BuildFilterContent(GemEffectTagTab)
  if not GemEffectTagTab then
    return "", 0
  end
  local ids = {}
  for tagId in pairs(GemEffectTagTab) do
    ids[#ids + 1] = tagId
  end
  table.sort(ids, function(a, b)
    return a < b
  end)
  local seqParts = {}
  for seq, tagId in ipairs(ids) do
    if 1 == GemEffectTagTab[tagId] then
      seqParts[#seqParts + 1] = tostring(seq)
    end
  end
  return table.concat(seqParts, "_"), #seqParts
end

function c_UMG_Gem_Equip_SelecteGem:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    GemLimitTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamCostTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TeamCost = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_CheckAllGem = _SP.CommonDefine.WidgetLuaBindingType.FText,
    KeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnFilterVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DragHover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HandleKey_Filter_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Checkbox_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HighLightGuideCheck = false
  self.GemUISystem = self.ParentSubModule.SubSystems.GemUISystem
  self.Binds_BtnOnClick = {}
  self.Binds_BtnOnHover = {}
  self.Binds_BtnOnUnHover = {}
  self.Binds_BtnOnPress = {}
  self.Binds_BtnOnRelease = {}
  self.RefreshGemPanelHandle = self.GemUISystem.OnEventRefreshGemPanel:Register(self, self.RefreshGemListInfo)
  self.SelectCharacterGemSlotHandle = self.GemUISystem.OnEventSelectCharacterGemSlot:Register(self, self.OnSelectButtonGem)
  self.NavigationNotifyHandle = self.GemUISystem.OnEventGemNavigationNotify:Register(self, self.SetNaivgationToGemList)
  self.OnCheckStateChangedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CheckBox_AllJeweled.OnCheckStateChanged, self, self.OnCheckAllStateChanged)
  self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_JeweledList.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_JeweledList.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.UniFallViewInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_JeweledList.BP_OnListInitFinished, self, self.OnJeweledListInitFinished)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self._GemNewRedDotHandleMap = {}
end

function c_UMG_Gem_Equip_SelecteGem:OnUnInitialize()
  if self.RefreshGemPanelHandle then
    self.GemUISystem.OnEventRefreshGemPanel:UnRegister(self.RefreshGemPanelHandle)
    self.RefreshGemPanelHandle = nil
  end
  if self.SelectCharacterGemSlotHandle then
    self.GemUISystem.OnEventSelectCharacterGemSlot:UnRegister(self.SelectCharacterGemSlotHandle)
    self.SelectCharacterGemSlotHandle = nil
  end
  if self.NavigationNotifyHandle then
    self.GemUISystem.OnEventGemNavigationNotify:UnRegister(self.NavigationNotifyHandle)
    self.NavigationNotifyHandle = nil
  end
  if self.OnCheckStateChangedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.OnCheckStateChangedHandle)
  end
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  if self.UniFallViewInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.UniFallViewInitFinishedHandle)
    self.UniFallViewInitFinishedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, v in pairs(self.Binds_BtnOnClick) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Binds_BtnOnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Binds_BtnOnUnHover) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Binds_BtnOnPress) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  for _, v in pairs(self.Binds_BtnOnRelease) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self:_UnRegisterAllGemNewRedDot()
end

function c_UMG_Gem_Equip_SelecteGem:OnShow()
  self.GemUISystem:SetShowAllGemState(false)
  self:InitStaticTrans()
  self:RefreshGemListInfo()
end

function c_UMG_Gem_Equip_SelecteGem:InitStaticTrans()
  self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("GemListTitle", 1700000013)
  self:SetWidgetLuaBindingLocalizedText("TeamCostTitle", 1700000035)
  self:SetWidgetLuaBindingLocalizedText("Text_CheckAllGem", 1700000036)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Filter_Text", 1000001062)
  self:SetWidgetLuaBindingLocalizedText("HandleKey_Checkbox_Text", 1000001055)
end

function c_UMG_Gem_Equip_SelecteGem:OnHidden()
  self:_UnRegisterAllGemNewRedDot()
end

function c_UMG_Gem_Equip_SelecteGem:_RegisterGemNewRedDot(Index, Widget, GemID)
  self:_UnRegisterGemNewRedDot(Index)
  if self.RedDotUIModule and Widget.RedDot and GemID then
    self._GemNewRedDotHandleMap[Index] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Gem_New, Widget.RedDot, GemID)
  end
end

function c_UMG_Gem_Equip_SelecteGem:_UnRegisterGemNewRedDot(Index)
  local Handle = self._GemNewRedDotHandleMap[Index]
  if Handle and self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handle)
  end
  self._GemNewRedDotHandleMap[Index] = nil
end

function c_UMG_Gem_Equip_SelecteGem:_UnRegisterAllGemNewRedDot()
  if self.RedDotUIModule then
    for _, Handle in pairs(self._GemNewRedDotHandleMap) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(Handle)
    end
  end
  self._GemNewRedDotHandleMap = {}
end

function c_UMG_Gem_Equip_SelecteGem:OnClickedButtonGem(Index, IsClickedByUser, NotPlayAudio)
  if not NotPlayAudio then
  end
  if 0 == Index and IsClickedByUser then
    Index = 1
  end
  if self.HighLightGuideCheck then
    self.ParentSubModule:OnGuideAction("GemGuide_Step4")
    self.HighLightGuideCheck = false
  end
  local ItemIndex, ItemId = self.GemUISystem:FindSelectedGemItemInfo()
  if ItemIndex == Index then
    self.GemUISystem:SwitchListGem(Index)
    return
  end
  local curGemWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(ItemIndex - 1)
  if curGemWidget then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      curGemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      curGemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
      curGemWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  if Index > 0 then
    local selectGemWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(Index - 1)
    if selectGemWidget then
      if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
        selectGemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        self.WidgetBP.UniFallView_JeweledList:BP_SetSelectedItem(Index - 1)
      else
        selectGemWidget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        selectGemWidget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
        selectGemWidget:PlayAnimation(selectGemWidget.Select_In)
      end
    end
  end
  if Index < 0 then
    Index = 0
  end
  self.GemUISystem:SwitchListGem(Index)
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnClickedButtonItem " .. Index)
end

function c_UMG_Gem_Equip_SelecteGem:OnHoveredButtonGem(GemIndex)
  local ChildWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget.Image_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ChildWidget:PlayAnimation(ChildWidget.Hover)
  end
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnHoveredButtonGem " .. GemIndex)
end

function c_UMG_Gem_Equip_SelecteGem:OnUnHoveredButtonGem(GemIndex)
  local ChildWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget:PlayAnimationReverse(ChildWidget.Hover)
  end
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnUnHoveredButtonGem " .. GemIndex)
end

function c_UMG_Gem_Equip_SelecteGem:OnPressedButtonGem(GemIndex)
  local ChildWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget:PlayAnimation(ChildWidget.Pressed)
    local GemEquipLuaObject = self.ViewModel:GetWidgetLuaObject("UMG_Gem_Equip")
    if GemEquipLuaObject then
      local CurFilterGemIndexTab = self.GemUISystem:GetCurFilterGemIndexTab()
      local GemInfoIndex = CurFilterGemIndexTab[GemIndex]
      local GemInfo = self.GemUISystem:GetAllGemInfo()
      local curGemInfo = GemInfo[GemInfoIndex]
      if self.GemUISystem:CheckGemCanDragByGemID(curGemInfo.GemData.ID) then
        local gemIconPath = self.GemUISystem:OnGetIconByGemID(curGemInfo.GemData.ID)
        GemEquipLuaObject:OnPressedDragWidget(gemIconPath, UE.EDragDirection.X)
        self.GemUISystem:DragFromGemList(curGemInfo.GemData.ID)
      end
    end
  end
end

function c_UMG_Gem_Equip_SelecteGem:OnOnReleasedButtonGem(GemIndex)
  local ChildWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(GemIndex - 1)
  if ChildWidget then
    ChildWidget:PlayAnimationReverse(ChildWidget.Pressed)
  end
end

function c_UMG_Gem_Equip_SelecteGem:RefreshGemListInfo()
  local teamCost = self.GemUISystem:GetPreviewTeamGemCost()
  local maxCost = self.GemUISystem:GetGemCostMax()
  self:SetWidgetLuaBindingValue("TeamCost", table.concat({
    teamCost,
    "/",
    maxCost
  }))
  local ListItemsLen = 0
  local CurFilterGemIndexTab = self.GemUISystem:GetCurFilterGemIndexTab()
  ListItemsLen = #CurFilterGemIndexTab
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : RefreshGemInfo Gem num " .. ListItemsLen)
  self.WidgetBP.UniFallView_JeweledList:BP_SetListItems(ListItemsLen)
  if 0 == ListItemsLen then
    self.ViewModel:SetWidgetLuaBindingValueNoControllerID("InfoShowIndex", 0)
  end
end

function c_UMG_Gem_Equip_SelecteGem:OnEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  Index = Index + 1
  local CurFilterGemIndexTab = self.GemUISystem:GetCurFilterGemIndexTab()
  local GemInfoIndex = CurFilterGemIndexTab[Index]
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnEntryInitialized init " .. Index)
  if self.Binds_BtnOnClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnClick[Index])
  end
  if self.Binds_BtnOnHover[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnHover[Index])
  end
  if self.Binds_BtnOnUnHover[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnUnHover[Index])
  end
  if self.Binds_BtnOnPress[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnPress[Index])
  end
  if self.Binds_BtnOnRelease[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnRelease[Index])
  end
  Widget.SizeBox_JeweledIcon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Image_Grag_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Overlay_Head:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_Gray:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_JeweledIcon:SetRenderOpacity(1)
  local GemInfo = self.GemUISystem:GetAllGemInfo()
  local curGemInfo = GemInfo[GemInfoIndex]
  local GemNameStr = _SP.MultiLanguageManager:GetLanguageTransData(curGemInfo.GemData.GemName)
  Widget.TextBlock_JeweledName:SetText(GemNameStr)
  self.Binds_BtnOnClick[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnClicked, self, function()
    self:OnClickedButtonGem(Index)
    self.GemUISystem:MarkListGemNewRead(Index)
  end)
  self.Binds_BtnOnHover[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnHovered, self, function()
    self:OnHoveredButtonGem(Index)
  end)
  self.Binds_BtnOnUnHover[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnUnHovered, self, function()
    self:OnUnHoveredButtonGem(Index)
  end)
  self.Binds_BtnOnPress[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnPressed, self, function()
    self:OnPressedButtonGem(Index)
  end)
  self.Binds_BtnOnRelease[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Click.OnReleased, self, function()
    self:OnOnReleasedButtonGem(Index)
  end)
  self:_RegisterGemNewRedDot(Index, Widget, curGemInfo.GemData.ID)
  local GemIconM = Widget.Image_JeweledIcon:GetDynamicMaterial()
  local GemIconM_DesaturationV = 0
  local gemIconPath = self.GemUISystem:OnGetIconByGemID(curGemInfo.GemData.ID)
  self.IconLoader:LoadIcon(gemIconPath, self, self.OnGemLoadIcon, Index)
  if not curGemInfo.hasGem then
    Widget.Overlay_Locked:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_JeweledIcon:SetRenderOpacity(0.4)
    GemIconM_DesaturationV = 1
  end
  if not curGemInfo.canUse then
    GemIconM_DesaturationV = 1
    if curGemInfo.hasGem then
      Widget.Image_Gray:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  GemIconM:SetScalarParameterValue("Desaturation", GemIconM_DesaturationV)
  if curGemInfo.characterID > 0 then
    local headIconPath = self.GemUISystem:GetCharacterHeadIcon(curGemInfo.instID)
    if headIconPath then
      Widget.Overlay_Head:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.IconLoader:LoadIcon(headIconPath, self, self.OnListLoadMaterialIcon, self.WidgetBP.UniFallView_JeweledList, Index, "Image_HeadIcon", "BaseTexture")
    end
  end
  local selectedGemListIndex = self.GemUISystem.curSelectGemInfo.previewGemListIndex
  if Index == selectedGemListIndex then
    if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      Widget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.BoxSelected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    Widget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.BoxSelected:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Overlay_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnEntryInitialized finish " .. Index)
end

function c_UMG_Gem_Equip_SelecteGem:OnEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.Binds_BtnOnClick[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnClick[Index])
    self.Binds_BtnOnClick[Index] = nil
  end
  if self.Binds_BtnOnHover[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnHover[Index])
    self.Binds_BtnOnHover[Index] = nil
  end
  if self.Binds_BtnOnUnHover[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnUnHover[Index])
    self.Binds_BtnOnUnHover[Index] = nil
  end
  if self.Binds_BtnOnPress[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnPress[Index])
    self.Binds_BtnOnPress[Index] = nil
  end
  if self.Binds_BtnOnRelease[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.Binds_BtnOnRelease[Index])
    self.Binds_BtnOnRelease[Index] = nil
  end
  self:_UnRegisterGemNewRedDot(Index)
end

function c_UMG_Gem_Equip_SelecteGem:OnJeweledListInitFinished()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    local IsCheckedState = self.WidgetBP.CheckBox_AllJeweled:IsChecked()
    if not IsCheckedState then
      local NowSelectIndex = math.max(self.GemUISystem:FindSelectedGemItemInfo() - 1, 0)
      if NowSelectIndex then
        local MaxIndex = math.max(self.WidgetBP.UniFallView_JeweledList:GetListItems() - 1, 0)
        if NowSelectIndex > MaxIndex or NowSelectIndex < 0 then
          self.WidgetBP.UniFallView_JeweledList:BP_SetSelectedItem(MaxIndex)
        end
      end
    end
  end
end

function c_UMG_Gem_Equip_SelecteGem:OnGemLoadIcon(Texture, Index)
  local GemWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(Index - 1)
  if not GemWidget then
    return
  end
  local gemIconM = GemWidget.Image_JeweledIcon:GetDynamicMaterial()
  gemIconM:SetTextureParameterValue("BaseTexture", Texture)
end

function c_UMG_Gem_Equip_SelecteGem:OnListLoadMaterialIcon(Texture, ListWidget, Index, WidgetName, MaterialName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  local ImgWidgetM = ImgWidget[WidgetName]:GetDynamicMaterial()
  ImgWidgetM:SetTextureParameterValue(MaterialName, Texture)
end

function c_UMG_Gem_Equip_SelecteGem:OnSelectButtonGem(GemID, IsClickedByUser)
  local isFindGem, Index = false, 0
  if GemID > 0 then
    isFindGem, Index = self.GemUISystem:GetGemListIndexByID(GemID)
  else
    isFindGem, Index = self.GemUISystem:GetFirstUnsetRecommendGemIndex()
  end
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnSelectButtonGem GemID = " .. GemID)
  if not isFindGem then
    Index = -1
  end
  self:OnClickedButtonGem(Index, IsClickedByUser)
  self.HighLightGuideCheck = true
  _SP.Logger.Log("c_UMG_Gem_Equip_SelecteGem : OnSelectButtonGem Index = " .. Index)
end

function c_UMG_Gem_Equip_SelecteGem:Button_CostRule_OnButtonClicked()
  self.ViewModel:OpenWidget("UMG_Gem_Popup_CostRule")
end

function c_UMG_Gem_Equip_SelecteGem:OnCheckAllStateChanged()
  self:OnClickCheckBox()
  local IsCheckedState = self.WidgetBP.CheckBox_AllJeweled:IsChecked()
  self.GemUISystem:SetShowAllGemState(IsCheckedState)
  self:RefreshGemListInfo()
end

function c_UMG_Gem_Equip_SelecteGem:OnClickCheckBox()
  if self.WidgetBP.CheckBox_AllJeweled:GetVisibility() == UE.ESlateVisibility.Visible then
    _SP.AudioUtil.PlayAudioAt2DSync(14005)
  end
end

function c_UMG_Gem_Equip_SelecteGem:OnClick_FilterBtn()
  local args = {}
  args.luaObject = self
  args.titleId = 1010800020
  args.cancelCallBack = self.Clear_CallBack
  args.confirmCallBack = self.FilterBtn_CallBack
  args.closeCallBack = self.Close_CallBack
  local GemEffectTagTab = self.GemUISystem:GetGemEffectTagTab()
  args.filterListTab = {}
  local IndexFilterListTab = 0
  for GemTransId, isShowInt in pairs(GemEffectTagTab) do
    IndexFilterListTab = IndexFilterListTab + 1
    args.filterListTab[IndexFilterListTab] = {Id = GemTransId, Val = isShowInt}
  end
  table.sort(args.filterListTab, function(a, b)
    return a.Id < b.Id
  end)
  _SP.SystemFunctionController:SwitchGroupByUserOperation("GemFilterUI", args)
end

function c_UMG_Gem_Equip_SelecteGem:FilterBtn_CallBack(GemEffectTagIdTab)
  self.GemUISystem:SetGemEffectTagTab(GemEffectTagIdTab)
  self:RefreshGemListInfo()
  local filterContent, filterCount = BuildFilterContent(self.GemUISystem:GetGemEffectTagTab())
  self.GemUISystem:TrackDataReport_CatalystSystem_CatalystFilter({
    TeamNum = self.GemUISystem.PreviewTeamID,
    ButtonName = "3",
    FilterContent = filterContent,
    FilterCount = filterCount
  })
end

function c_UMG_Gem_Equip_SelecteGem:Clear_CallBack()
  local filterContent, filterCount = BuildFilterContent(self.GemUISystem:GetGemEffectTagTab())
  self.GemUISystem:TrackDataReport_CatalystSystem_CatalystFilter({
    TeamNum = self.GemUISystem.PreviewTeamID,
    ButtonName = "1",
    FilterContent = filterContent,
    FilterCount = filterCount
  })
end

function c_UMG_Gem_Equip_SelecteGem:Close_CallBack()
  local filterContent, filterCount = BuildFilterContent(self.GemUISystem:GetGemEffectTagTab())
  self.GemUISystem:TrackDataReport_CatalystSystem_CatalystFilter({
    TeamNum = self.GemUISystem.PreviewTeamID,
    ButtonName = "2",
    FilterContent = filterContent,
    FilterCount = filterCount
  })
end

function c_UMG_Gem_Equip_SelecteGem:SetNaivgationToGemList(bToCharacterList, curSelectGemInfo)
  if true == bToCharacterList then
    return
  end
  local ItemIndex, ItemId = self.GemUISystem:FindSelectedGemItemInfo()
  local NavIndex = ItemIndex - 1
  if NavIndex > 0 then
    _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_JeweledList, NavIndex, true)
    return
  end
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.UniFallView_JeweledList, nil, true)
end

function c_UMG_Gem_Equip_SelecteGem:Button_Filter_OnButtonHovered()
  self:SetWidgetLuaBindingValue("BtnFilterVisi", UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_Gem_Equip_SelecteGem:Button_Filter_OnButtonUnhovered()
  self:SetWidgetLuaBindingValue("BtnFilterVisi", UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gem_Equip_SelecteGem:BindEvent_Btn_DragHover_OnHovered()
  _SP.Logger.LogFormat("c_UMG_Gem_Equip_SelecteGem:DragTest BindEvent_Btn_DragHover_OnHovered!!!")
  if self.GemUISystem:IsInDragMode() then
    _SP.Logger.LogFormat("c_UMG_Gem_Equip_SelecteGem:DragTest BindEvent_Btn_DragHover_OnHovered IsInDragMode!!!")
    self.GemUISystem:DragToGemList()
    self.GemUISystem.LastHoverBtn = self.WidgetBP.Btn_DragHover
  end
end

function c_UMG_Gem_Equip_SelecteGem:BindEvent_Btn_DragHover_OnUnhovered()
  _SP.Logger.LogFormat("c_UMG_Gem_Equip_SelecteGem:DragTest BindEvent_Btn_DragHover_OnUnhovered!!!")
  if self.GemUISystem:IsInDragMode() then
    _SP.Logger.LogFormat("c_UMG_Gem_Equip_SelecteGem:DragTest BindEvent_Btn_DragHover_OnUnhovered IsInDragMode!!!")
    self.GemUISystem:ClearDragTo()
  end
end

function c_UMG_Gem_Equip_SelecteGem:SetDragHoverVisi(bVisible)
  _SP.Logger.LogFormat("c_UMG_Gem_Equip_SelecteGem:SetDragHoverVisi " .. tostring(bVisible))
  self:SetWidgetLuaBindingValue("Btn_DragHover_Visibility", bVisible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

function c_UMG_Gem_Equip_SelecteGem:SetDragFromIcon(bShow, GemID)
  local isFindGem, Index = self.GemUISystem:GetGemListIndexByID(GemID)
  if isFindGem then
    local ChildWidget = self.WidgetBP.UniFallView_JeweledList:GetEntryWidgetFromItem(Index - 1)
    if ChildWidget then
      ChildWidget.SizeBox_JeweledIcon:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      ChildWidget.Image_Grag_Bg:SetVisibility(bShow and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
      local selectedGemListIndex = self.GemUISystem.curSelectGemInfo.previewGemListIndex
      if Index == selectedGemListIndex then
        ChildWidget.BoxSelected:SetVisibility(bShow and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      end
    end
  end
end

function c_UMG_Gem_Equip_SelecteGem:FocusToGemByIndex(GemIndex)
  self.WidgetBP.UniFallView_JeweledList:BP_SetSelectedItem(GemIndex)
  _SP.UIManager:SwitchFocus(self.WidgetBP.UniFallView_JeweledList)
end

return c_UMG_Gem_Equip_SelecteGem
