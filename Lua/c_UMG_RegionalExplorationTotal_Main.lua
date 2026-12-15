local c_UMG_RegionalExplorationTotal_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalExplorationTotal_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.UISystem = self.ParentSubModule.SubSystems.RegionalExplorationTotalUISystem
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RegionListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.RegionListDelayShow, 0.05)
  self.SubRegionListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.SubRegionListDelayShow, 0.02)
end

function c_UMG_RegionalExplorationTotal_Main:OnUnInitialize()
  if self.RegionListAnimController then
    self.RegionListAnimController:OnDestruct()
  end
  if self.SubRegionListAnimController then
    self.SubRegionListAnimController:OnDestruct()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnShow()
  self:InitTop()
  self:InitListBind()
  self.RegionOnClickedBind = {}
  self.RegionButtonBind = {}
  self.SubRegionOnClickedBind = {}
  self.SubRegionButtonBind = {}
  self.curSelectRegionIndex = 1
  self.RegionListAnimController:OnShow()
  self.SubRegionListAnimController:OnShow()
  self:ShowExplorationLists()
  self:RefreshExplorationLists()
  self:AddTabList()
end

function c_UMG_RegionalExplorationTotal_Main:OnHidden()
  self.RegionListAnimController:OnHidden()
  self.SubRegionListAnimController:OnHidden()
  self:ClearSubRegionBind()
  self:ClearRegionBind()
  self:ClearListBind()
  self:RemoveTabList()
  self:RemoveOperation()
end

function c_UMG_RegionalExplorationTotal_Main:InitTop()
  local commonTop = self.WidgetBP.UMG_Common_Top
  if not commonTop or not commonTop.WBP_Common_Title then
    _SP.Logger.LogWarn("c_UMG_RegionalExplorationTotal_Main:InitTop WBP_Common_Title is nil")
    return
  end
  commonTop.WBP_Common_Title:WBPSetText_System(_SP.MultiLanguageManager:GetLanguageTransData(1010100022))
end

function c_UMG_RegionalExplorationTotal_Main:GetAreaTabWidget()
  local tabWidget
  tabWidget = self.WidgetBP.UMG_Tab_PC
  return tabWidget
end

function c_UMG_RegionalExplorationTotal_Main:AddTabList()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  local tabWidget = self:GetAreaTabWidget()
  if not PlatformUIModule or not tabWidget then
    _SP.Logger.LogWarn("c_UMG_RegionalExplorationTotal_Main:AddTabList tab widget is nil")
    return
  end
  self.TabController = PlatformUIModule:GetWidgetController("GeneralToolbar", tabWidget)
  if not self.TabController then
    return
  end
  self.TabController.bNeedCheckInputDevice = false
  if tabWidget.Key_Console_L then
    tabWidget.Key_Console_L:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if tabWidget.Key_Console_R then
    tabWidget.Key_Console_R:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.TabInfoList = {}
  local iconList = {}
  for _, zoneInfo in pairs(self.UISystem.ZoneTable) do
    local bHas, IconPath = self.UISystem:ConcatIconPath(zoneInfo.ZoneIcon .. "_White")
    if not bHas then
      IconPath = "/Game/UI/Common/Atlas/Sprites/CommonSubModule/RegionalExploration/Img_RegionalExploration_Icon_FoggyArea_White.Img_RegionalExploration_Icon_FoggyArea_White"
    end
    table.insert(self.TabInfoList, {
      TabName = zoneInfo.ID,
      IconPath = IconPath
    })
    iconList[#iconList + 1] = IconPath
  end
  self.NowTopIndex = 1
  for index, info in ipairs(self.TabInfoList) do
    if info.TabName == self.UISystem.curAreaID then
      self.NowTopIndex = index
      break
    end
  end
  self.TabController:BindEventOnTabSelected(self, self.OnTabSelected)
  self.TabController:SetTabIconList(iconList, self.NowTopIndex)
end

function c_UMG_RegionalExplorationTotal_Main:OnTabSelected(TabIndex)
  local info = self.TabInfoList and self.TabInfoList[TabIndex]
  if not info then
    return
  end
  self.NowTopIndex = TabIndex
  self.UISystem:OnAreaChanged(info.TabName)
end

function c_UMG_RegionalExplorationTotal_Main:RemoveTabList()
  if self.TabController then
    self.TabController:UnBindEventOnTabSelected()
    self.TabController:Release()
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnExitKeyExecute()
  self:Btn_Close_OnButtonClicked()
  return true
end

function c_UMG_RegionalExplorationTotal_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:OnExitKeyExecute()
end

function c_UMG_RegionalExplorationTotal_Main:Btn_Close_OnButtonClicked()
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_RegionalExplorationTotal_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB) then
    return true
  end
end

function c_UMG_RegionalExplorationTotal_Main:AddHeaderTabOffset(InOffset)
  if not self.TabController then
    return
  end
  local maxLength = #self.TabInfoList
  if maxLength <= 0 then
    return
  end
  local countTopIndex = self.Clamp(self.NowTopIndex + InOffset, 1, maxLength)
  self.TabController:SelectTabByIndex(countTopIndex)
end

function c_UMG_RegionalExplorationTotal_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_RegionalExplorationTotal_Main:SetOperationOnGamepad(InOperationListGamepad)
  if self.OperationController then
    self.OperationController:SetOperationOnGamepad(InOperationListGamepad)
  else
    self.OperationListGamepad = InOperationListGamepad
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local OverlaySlot = self.WidgetBP.OverlaySlot_HandleDisplay:AddChild(Controller.WidgetBP)
  OverlaySlot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  OverlaySlot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  local OperationListGamepad = {
    {DescID = 1010700007},
    {DescID = 1000012122}
  }
  self.OperationController:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_RegionalExplorationTotal_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_RegionalExplorationTotal_Main:ShowExplorationLists()
  local listWidgets = {
    self.WidgetBP.List_Tab,
    self.WidgetBP.List_Content
  }
  for _, listWidget in ipairs(listWidgets) do
    if listWidget then
      listWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      listWidget:SetRenderOpacity(1)
    end
  end
end

function c_UMG_RegionalExplorationTotal_Main:ShowListEntry(Widget)
  if not Widget then
    return
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget:SetRenderOpacity(1)
  Widget:SetRenderScale(UE.FVector2D(1, 1))
  self:SetEntryVisible(Widget, "PanelItem", true)
  if Widget.PanelItem and Widget.PanelItem.SetRenderOpacity then
    Widget.PanelItem:SetRenderOpacity(1)
  end
end

function c_UMG_RegionalExplorationTotal_Main:SetEntryVisible(Widget, WidgetName, bVisible)
  local child = Widget and Widget[WidgetName]
  if not child or not child.SetVisibility then
    return
  end
  if bVisible then
    child:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    child:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalExplorationTotal_Main:PlayEntryAnim(Widget, AnimName)
  local anim = Widget and Widget[AnimName]
  if anim then
    Widget:PlayAnimation(anim)
  end
end

function c_UMG_RegionalExplorationTotal_Main:InitListBind()
  self.ListRegionBtn = self.WidgetBP.List_Tab
  self.ListSubRegionBtn = self.WidgetBP.List_Content
  self.ListRegionHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListRegionBtn.BP_OnEntryInitialized, self, self.OnListRegionEntryInitialized)
  self.ListRegionReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListRegionBtn.BP_OnEntryReleased, self, self.OnListRegionEntryReleased)
  self.ListSubRegionHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListSubRegionBtn.BP_OnEntryInitialized, self, self.OnListSubRegionEntryInitialized)
  self.ListSubRegionReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListSubRegionBtn.BP_OnEntryReleased, self, self.OnListSubRegionEntryReleased)
end

function c_UMG_RegionalExplorationTotal_Main:ClearListBind()
  if self.ListRegionHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListRegionHandle)
    self.ListRegionHandle = nil
  end
  if self.ListRegionReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListRegionReleasedHandle)
    self.ListRegionReleasedHandle = nil
  end
  if self.ListSubRegionHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListSubRegionHandle)
    self.ListSubRegionHandle = nil
  end
  if self.ListSubRegionReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListSubRegionReleasedHandle)
    self.ListSubRegionReleasedHandle = nil
  end
end

function c_UMG_RegionalExplorationTotal_Main:ClearRegionBind()
  for _, delegate in pairs(self.RegionOnClickedBind or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate)
  end
  self.RegionOnClickedBind = {}
  for _, binds in pairs(self.RegionButtonBind or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnReleased)
  end
  self.RegionButtonBind = {}
end

function c_UMG_RegionalExplorationTotal_Main:ClearSubRegionBind()
  for _, delegate in pairs(self.SubRegionOnClickedBind or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegate)
  end
  self.SubRegionOnClickedBind = {}
  for _, binds in pairs(self.SubRegionButtonBind or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(binds.OnReleased)
  end
  self.SubRegionButtonBind = {}
end

function c_UMG_RegionalExplorationTotal_Main:RefreshExplorationLists()
  local areaInfo = self.UISystem.ZoneTable[self.UISystem.curAreaID]
  local regionInfo = self.UISystem.RegionTable[self.UISystem.curRegionID]
  local regionCount = areaInfo and areaInfo.RegionID and #areaInfo.RegionID or 0
  local subRegionCount = regionInfo and regionInfo.SubRegionID and #regionInfo.SubRegionID or 0
  self:ShowExplorationLists()
  self.ListRegionBtn:BP_SetListItems(regionCount)
  self.ListSubRegionBtn:BP_SetListItems(subRegionCount)
  self.RegionListAnimController:BeginTick(regionCount)
  self.SubRegionListAnimController:BeginTick(subRegionCount)
end

function c_UMG_RegionalExplorationTotal_Main:OnListRegionEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  self:ShowListEntry(Widget)
  Index = Index + 1
  local areaInfo = self.UISystem.ZoneTable[self.UISystem.curAreaID]
  local regionID = areaInfo and areaInfo.RegionID and areaInfo.RegionID[Index]
  local regionInfo = regionID and self.UISystem:GetRegionInfo(regionID)
  if not regionInfo or not regionInfo.tableData then
    return
  end
  if Widget.SPTex_Item_Name then
    Widget.SPTex_Item_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(regionInfo.tableData.RegionName))
  end
  self:SetEntryVisible(Widget, "Img_Mask", regionInfo.isLocked)
  local bHas, IconPath = self.UISystem:ConcatIconPath(regionInfo.tableData.RegionIcon, "left")
  if bHas then
    self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListRegionBtn, Index, "Img_Icon")
  end
  self:SetEntryVisible(Widget, "Img_Icon_Reward", regionInfo.hasUngetReward)
  if self.RegionOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionOnClickedBind[Index])
  end
  if Widget.Btn_ClickArea then
    self.RegionOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnRegionBtnClicked(Index)
    end)
  end
  local deviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  local bSelected = regionID == self.UISystem.curRegionID
  self:SetEntryVisible(Widget, "Img_Selected", bSelected)
  if 2 == deviceType then
    self:SetEntryVisible(Widget, "Box_Focus", bSelected)
  end
  if bSelected then
    self.curSelectRegionIndex = Index
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnListRegionEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.RegionOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionOnClickedBind[Index])
    self.RegionOnClickedBind[Index] = nil
  end
  if self.RegionButtonBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnReleased)
    self.RegionButtonBind[Index] = nil
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnRegionBtnClicked(regionIndex)
  if self.curSelectRegionIndex == regionIndex then
    return
  end
  local deviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.curSelectRegionIndex then
    local preWidget = self.ListRegionBtn:GetEntryWidgetFromItem(self.curSelectRegionIndex - 1)
    if preWidget then
      self:SetEntryVisible(preWidget, "Img_Selected", false)
      if 2 == deviceType then
        self:SetEntryVisible(preWidget, "Box_Focus", false)
      end
    end
  end
  local curWidget = self.ListRegionBtn:GetEntryWidgetFromItem(regionIndex - 1)
  local areaInfo = self.UISystem.ZoneTable[self.UISystem.curAreaID]
  local regionID = areaInfo and areaInfo.RegionID and areaInfo.RegionID[regionIndex]
  if curWidget and regionID then
    self:SetEntryVisible(curWidget, "Img_Selected", true)
    if 2 == deviceType then
      self:SetEntryVisible(curWidget, "Box_Focus", true)
    end
    self.curSelectRegionIndex = regionIndex
    self.UISystem:OnRegionChanged(regionID)
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnListSubRegionEntryInitialized(DelegateID, Index, Widget)
  if not Widget then
    return
  end
  self:ShowListEntry(Widget)
  Index = Index + 1
  local regionInfo = self.UISystem.RegionTable[self.UISystem.curRegionID]
  local subRegionID = regionInfo and regionInfo.SubRegionID and regionInfo.SubRegionID[Index]
  local subRegionInfo = subRegionID and self.UISystem:GetSubRegionInfo(subRegionID)
  if not subRegionInfo or not subRegionInfo.tableData then
    return
  end
  local nameText = _SP.MultiLanguageManager:GetLanguageTransData(subRegionInfo.tableData.SubRegionName)
  local percentText = string.format("%.2f%%", subRegionInfo.ProgressPercent or 0)
  if Widget.SPTex_Item_Name then
    Widget.SPTex_Item_Name:SetText(nameText)
  end
  if Widget.SPTex_Item_Percent then
    Widget.SPTex_Item_Percent:SetText(percentText)
  end
  self:SetEntryVisible(Widget, "Panel_Name", nil ~= nameText and "" ~= nameText)
  self:SetEntryVisible(Widget, "Panel_Percent", not subRegionInfo.isLocked and "" ~= percentText)
  local areaInfo = self.UISystem:GetCurAreaInfo()
  if areaInfo and areaInfo.ZoneIcon then
    local bHasPic, picPath = self.UISystem:ConcatIconPath(areaInfo.ZoneIcon .. "_Black")
    if bHasPic then
      self.IconLoader:LoadIcon(picPath, self, self.OnListLoadIcon, self.ListSubRegionBtn, Index, "Img_Icon_Pic")
    end
  end
  self:SetEntryVisible(Widget, "Img_Icon", not subRegionInfo.isLocked)
  self:SetEntryVisible(Widget, "SPTex_Item_Percent", not subRegionInfo.isLocked)
  self:SetEntryVisible(Widget, "Img_TXT_bg", not subRegionInfo.isLocked)
  self:SetEntryVisible(Widget, "Img_Item_Line_Gold", not subRegionInfo.isLocked)
  self:SetEntryVisible(Widget, "Img_Item_Line", subRegionInfo.isLocked)
  self:SetEntryVisible(Widget, "Image_Mask", subRegionInfo.isLocked)
  if not subRegionInfo.isLocked then
    local bHas, iconPath = self.UISystem:ConcatIconPath(subRegionInfo.tableData.RegionIcon, "right")
    if bHas then
      self.IconLoader:LoadIcon(iconPath, self, self.OnListLoadIcon, self.ListSubRegionBtn, Index, "Img_Icon")
    end
  end
  self:SetEntryVisible(Widget, "Img_Icon_Reward", subRegionInfo.hasUngetReward)
  self:SetEntryVisible(Widget, "Img_Hover", false)
  if self.SubRegionOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionOnClickedBind[Index])
  end
  if Widget.Btn_ClickArea then
    self.SubRegionOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnSubRegionBtnClicked(Index)
    end)
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnListSubRegionEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.SubRegionOnClickedBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionOnClickedBind[Index])
    self.SubRegionOnClickedBind[Index] = nil
  end
  if self.SubRegionButtonBind[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnReleased)
    self.SubRegionButtonBind[Index] = nil
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local imgWidget = ListWidget and ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not (imgWidget and imgWidget[WidgetName]) or not Texture then
    return
  end
  imgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_RegionalExplorationTotal_Main:OnSubRegionBtnClicked(subRegionIndex)
  local regionInfo = self.UISystem.RegionTable[self.UISystem.curRegionID]
  local subRegionID = regionInfo and regionInfo.SubRegionID and regionInfo.SubRegionID[subRegionIndex]
  if subRegionID then
    self.UISystem:OpenSubRegionDetailUI(subRegionID, subRegionIndex)
  end
end

function c_UMG_RegionalExplorationTotal_Main:OnAreaChanged()
  self.curSelectRegionIndex = 1
  self:ClearSubRegionBind()
  self:ClearRegionBind()
  self:RefreshExplorationLists()
end

function c_UMG_RegionalExplorationTotal_Main:OnRegionChanged()
  self:ClearSubRegionBind()
  local regionInfo = self.UISystem.RegionTable[self.UISystem.curRegionID]
  local subRegionCount = regionInfo and regionInfo.SubRegionID and #regionInfo.SubRegionID or 0
  self.ListSubRegionBtn:BP_SetListItems(subRegionCount)
  self.SubRegionListAnimController:BeginTick(subRegionCount)
end

function c_UMG_RegionalExplorationTotal_Main:RegionListDelayShow(Index)
  local curWidget = self.ListRegionBtn:GetEntryWidgetFromItem(Index - 1)
  self:ShowListEntry(curWidget)
end

function c_UMG_RegionalExplorationTotal_Main:SubRegionListDelayShow(Index)
  local curWidget = self.ListSubRegionBtn:GetEntryWidgetFromItem(Index - 1)
  self:ShowListEntry(curWidget)
end

function c_UMG_RegionalExplorationTotal_Main.Clamp(index, min, max)
  if max < index then
    return max
  elseif index < min then
    return min
  end
  return index
end

return c_UMG_RegionalExplorationTotal_Main
