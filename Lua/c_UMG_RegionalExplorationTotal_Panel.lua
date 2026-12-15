local waitinglist = require("Global.Common.WaitingList")
local c_UMG_RegionalExplorationTotal_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalExplorationTotal_Panel:OnInitialize()
  self.UISystem = self.ParentSubModule.SubSystems.RegionalExplorationTotalUISystem
  self.DataSysyem = self:GetOtherSubModule("MapExplorationManger")
  if not self.DataSysyem then
    _SP.Logger.LogError("c_UMG_RegionalExplorationTotal_Main: MapExplorationManger is nil")
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RegionListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.RegionListDelayShow, 0.05)
  self.SubRegionListAnimController = _SP.MakeClass("Module/CommonSubModule/SubModule_RegionalExplorationTotal/lt_ListAnimationIn").New(self, self.SubRegionListDelayShow, 0.02)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.RedDotSubRegionRegisterIdMap = {}
  self.RedDotRegionRegisterIdMap = {}
end

function c_UMG_RegionalExplorationTotal_Panel:OnUnInitialize()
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
  self:UnRegisterAllRedDot()
end

function c_UMG_RegionalExplorationTotal_Panel:OnShow()
  self:InitListBind()
  self.RegionOnClickedBind = {}
  self.RegionButtonBind = {}
  self.SubRegionOnClickedBind = {}
  self.SubRegionButtonBind = {}
  self.curSelectRegionIndex = 1
  self:ResetNavigation()
  self.RegionListAnimController:OnShow()
  self.SubRegionListAnimController:OnShow()
  self.ListRegionBtn:BP_SetListItems(#self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID)
  self.ListSubRegionBtn:BP_SetListItems(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
  self.RegionListAnimController:BeginTick(#self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID)
  self.SubRegionListAnimController:BeginTick(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
end

function c_UMG_RegionalExplorationTotal_Panel:OnHidden()
  self.RegionListAnimController:OnHidden()
  self.SubRegionListAnimController:OnHidden()
  self:ClearSubRegionBind()
  self:ClearRegionBind()
  self:ClearListBind()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = nil
end

function c_UMG_RegionalExplorationTotal_Panel:InitListBind()
  self.ListRegionBtn = self.WidgetBP.List_Tab_Btn
  self.ListSubRegionBtn = self.WidgetBP.List_Item_Btn
  self.ListRegionHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListRegionBtn.BP_OnEntryInitialized, self, self.OnListRegionEntryInitialized)
  self.ListRegionReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListRegionBtn.BP_OnEntryReleased, self, self.OnListRegionEntryReleased)
  self.ListSubRegionHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListSubRegionBtn.BP_OnEntryInitialized, self, self.OnListSubRegionEntryInitialized)
  self.ListSubRegionReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.ListSubRegionBtn.BP_OnEntryReleased, self, self.OnListSubRegionEntryReleased)
end

function c_UMG_RegionalExplorationTotal_Panel:ClearRegionBind()
  for k, v in pairs(self.RegionOnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.RegionOnClickedBind = {}
  for k, v in pairs(self.RegionButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnReleased)
  end
  self.RegionButtonBind = {}
end

function c_UMG_RegionalExplorationTotal_Panel:ClearSubRegionBind()
  for k, v in pairs(self.SubRegionOnClickedBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.SubRegionOnClickedBind = {}
  for k, v in pairs(self.SubRegionButtonBind) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnUnhovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnPressed)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v.OnReleased)
  end
  self.SubRegionButtonBind = {}
end

function c_UMG_RegionalExplorationTotal_Panel:ClearListBind()
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListRegionHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListRegionReleasedHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListSubRegionHandle)
  _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListSubRegionReleasedHandle)
end

function c_UMG_RegionalExplorationTotal_Panel:OnListRegionEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    Index = Index + 1
    local regionID = self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID[Index]
    local regionInfo = self.UISystem:GetRegionInfo(regionID)
    Widget.SPTex_Item_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(regionInfo.tableData.RegionName))
    if regionInfo.isLocked then
      Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    local bHas, IconPath = self.UISystem:ConcatIconPath(regionInfo.tableData.RegionIcon, "left")
    if bHas then
      self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListRegionBtn, Index, "Img_Icon")
    end
    if regionInfo.hasUngetReward then
      Widget.Img_Icon_Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_Icon_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.RegionOnClickedBind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionOnClickedBind[Index])
    end
    self.RegionOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnRegionBtnClicked(Index)
    end)
    if 3 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      if self.RegionButtonBind[Index] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnHovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnUnhovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnPressed)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RegionButtonBind[Index].OnReleased)
      end
      self.RegionButtonBind[Index] = {}
      self.RegionButtonBind[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, function()
        self:OnRegionHovered(Index, Widget, true)
      end)
      self.RegionButtonBind[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, function()
        self:OnRegionHovered(Index, Widget, false)
      end)
      self.RegionButtonBind[Index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, function()
        Widget:SetRenderOpacity(0.6)
      end)
      self.RegionButtonBind[Index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, function()
        Widget:SetRenderOpacity(1)
      end)
    end
    local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    if regionID == self.UISystem.curRegionID then
      Widget.Img_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      if 2 == DeviceType then
        Widget.Box_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      self.curSelectRegionIndex = Index
    else
      Widget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      if 2 == DeviceType then
        Widget.Box_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    if self.RegionListAnimController:CheckIsFirstIn(Index) then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_RegionalExplorationTotal_Panel:OnRegionBtnClicked(regionIndex)
  if self.curSelectRegionIndex and self.curSelectRegionIndex == regionIndex then
    return
  end
  local DeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.curSelectRegionIndex then
    local preWidget = self.ListRegionBtn:GetEntryWidgetFromItem(self.curSelectRegionIndex - 1)
    if preWidget then
      preWidget.Img_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      if 2 == DeviceType then
        preWidget.Box_Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
  end
  local curWidget = self.ListRegionBtn:GetEntryWidgetFromItem(regionIndex - 1)
  if curWidget then
    curWidget.Img_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    if 2 == DeviceType then
      curWidget.Box_Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.curSelectRegionIndex = regionIndex
    local regionID = self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID[regionIndex]
    self.UISystem:OnRegionChanged(regionID)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:OnRegionHovered(regionIndex, widget, bHovered)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bHovered then
    widget.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:OnRegionItemHovered(regionIndex, widget, bHovered)
  if 3 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if bHovered then
    self.NowRegionIndex = regionIndex
  end
  if bHovered then
    widget.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:OnListRegionEntryReleased(DelegateID, Index, Widget)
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

function c_UMG_RegionalExplorationTotal_Panel:OnListSubRegionEntryInitialized(DelegateID, Index, Widget)
  if Widget then
    Index = Index + 1
    local subRegionID = self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID[Index]
    local subRegionInfo = self.UISystem:GetSubRegionInfo(subRegionID)
    Widget.SPTex_Item_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(subRegionInfo.tableData.SubRegionName))
    Widget.SPTex_Item_Percent:SetText(string.format("%.2f%%", subRegionInfo.ProgressPercent or 0))
    local bHas, IconPath = self.UISystem:ConcatIconPath(self.UISystem:GetCurAreaInfo().ZoneIcon .. "_Black")
    if bHas then
      self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListSubRegionBtn, Index, "Img_Icon_Pic")
    end
    if not subRegionInfo.isLocked then
      Widget.Img_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.SPTex_Item_Percent:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_TXT_bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_Item_Line_Gold:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Img_Item_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Image_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
      local bHas, IconPath = self.UISystem:ConcatIconPath(subRegionInfo.tableData.RegionIcon, "right")
      if bHas then
        self.IconLoader:LoadIcon(IconPath, self, self.OnListLoadIcon, self.ListSubRegionBtn, Index, "Img_Icon")
      end
    else
      Widget.Img_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.SPTex_Item_Percent:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_TXT_bg:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Item_Line_Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Img_Item_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Image_Mask:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if subRegionInfo.hasUngetReward then
      Widget.Img_Icon_Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Img_Icon_Reward:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if self.SubRegionOnClickedBind[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionOnClickedBind[Index])
    end
    self.SubRegionOnClickedBind[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, function()
      self:OnSubRegionBtnClicked(Index)
    end)
    if 3 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
      if self.SubRegionButtonBind[Index] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnHovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnUnhovered)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnPressed)
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionButtonBind[Index].OnReleased)
      end
      self.SubRegionButtonBind[Index] = {}
      self.SubRegionButtonBind[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnHovered, self, function()
        self:OnRegionItemHovered(Index, Widget, true)
      end)
      self.SubRegionButtonBind[Index].OnUnhovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnUnhovered, self, function()
        self:OnRegionItemHovered(Index, Widget, false)
      end)
      self.SubRegionButtonBind[Index].OnPressed = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnPressed, self, function()
        Widget:SetRenderOpacity(0.6)
      end)
      self.SubRegionButtonBind[Index].OnReleased = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnReleased, self, function()
        Widget:SetRenderOpacity(1)
      end)
    end
    Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    if self.SubRegionListAnimController:CheckIsFirstIn(Index) then
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function c_UMG_RegionalExplorationTotal_Panel:OnListSubRegionEntryReleased(DelegateID, Index, Widget)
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

function c_UMG_RegionalExplorationTotal_Panel:OnListLoadIcon(Texture, ListWidget, Index, WidgetName)
  local ImgWidget = ListWidget:GetEntryWidgetFromItem(Index - 1)
  if not ImgWidget then
    return
  end
  ImgWidget[WidgetName]:SetBrushFromTexture(Texture)
end

function c_UMG_RegionalExplorationTotal_Panel:OnSubRegionBtnClicked(subRegionIndex)
  local subRegionID = self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID[subRegionIndex]
  self.UISystem:OpenSubRegionDetailUI(subRegionID, subRegionIndex)
end

function c_UMG_RegionalExplorationTotal_Panel:OnAreaChanged()
  self.curSelectRegionIndex = 1
  self:ClearSubRegionBind()
  self:ClearRegionBind()
  self.ListRegionBtn:BP_SetListItems(#self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID)
  self.ListSubRegionBtn:BP_SetListItems(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
  self.RegionListAnimController:BeginTick(#self.UISystem.ZoneTable[self.UISystem.curAreaID].RegionID)
  self.SubRegionListAnimController:BeginTick(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
end

function c_UMG_RegionalExplorationTotal_Panel:OnRegionChanged()
  self:ClearSubRegionBind()
  self.ListSubRegionBtn:BP_SetListItems(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
  self.SubRegionListAnimController:BeginTick(#self.UISystem.RegionTable[self.UISystem.curRegionID].SubRegionID)
end

function c_UMG_RegionalExplorationTotal_Panel:RegionListDelayShow(Index)
  local curWidget = self.ListRegionBtn:GetEntryWidgetFromItem(Index - 1)
  if curWidget then
    curWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget:PlayAnimation(curWidget.TabItem_In)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:SubRegionListDelayShow(Index)
  local curWidget = self.ListSubRegionBtn:GetEntryWidgetFromItem(Index - 1)
  if curWidget then
    curWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    curWidget:PlayAnimation(curWidget.ViewItem_In)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:ResetNavigation()
  if self.IsInRightList then
    self.WidgetBP:StopAnimation(self.WidgetBP.RightList_In)
    self.WidgetBP:PlayAnimation(self.WidgetBP.RightList_In, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
  self.IsInRightList = false
  self.NowRegionIndex = 0
end

function c_UMG_RegionalExplorationTotal_Panel:OnInputDeviceChanged(InputDeviceType)
  if 2 ~= InputDeviceType then
    self:ResetNavigation()
  end
end

function c_UMG_RegionalExplorationTotal_Panel:IsNeedOutRightSideList()
  local LineNumber = self.WidgetBP.List_Item_Btn:GetNumItemsPerLine()
  return 1 == LineNumber or 1 == self.NowRegionIndex % LineNumber
end

function c_UMG_RegionalExplorationTotal_Panel:EnterRightSideList()
  self.IsInRightList = true
  self.WidgetBP:StopAnimation(self.WidgetBP.RightList_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.RightList_In)
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Item_Btn, 0)
end

function c_UMG_RegionalExplorationTotal_Panel:OutRightSideList()
  self.IsInRightList = false
  self.WidgetBP:StopAnimation(self.WidgetBP.RightList_In)
  self.WidgetBP:PlayAnimation(self.WidgetBP.RightList_In, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  _SP.UIManager:SetNextNavigationTo(self.WidgetBP.List_Tab_Btn)
end

function c_UMG_RegionalExplorationTotal_Panel:RegisterRedDot_Region(itemIndex, CategoryId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRegionRegisterIdMap[itemIndex])
  end
  if itemWidget.UMG_Common_RedDot then
    self.RedDotRegionRegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MapExploration_Reward_Region, itemWidget.UMG_Common_RedDot, CategoryId)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:UnRegisterRedDot_Region(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotRegionRegisterIdMap[itemIndex])
    self.RedDotRegionRegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_RegionalExplorationTotal_Panel:ActiveRedDot_Region(itemIndex, show)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MapExploration_Reward_Region, itemIndex, show, "RegionalExplorationTotal_Panel")
  end
end

function c_UMG_RegionalExplorationTotal_Panel:RegisterRedDot_SubRegion(itemIndex, CategoryId, itemWidget)
  if not self.RedDotUIModule or not itemWidget then
    return
  end
  if self.RedDotSubRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotSubRegionRegisterIdMap[itemIndex])
  end
  if itemWidget.UMG_Common_RedDot then
    self.RedDotSubRegionRegisterIdMap[itemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MapExploration_Reward_SubRegion, itemWidget.UMG_Common_RedDot, CategoryId)
  end
end

function c_UMG_RegionalExplorationTotal_Panel:UnRegisterRedDot_SubRegion(itemIndex)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotSubRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotSubRegionRegisterIdMap[itemIndex])
    self.RedDotSubRegionRegisterIdMap[itemIndex] = nil
  end
end

function c_UMG_RegionalExplorationTotal_Panel:ActiveRedDot_SubRegion(itemIndex, show)
  if not self.RedDotUIModule then
    return
  end
  if self.RedDotSubRegionRegisterIdMap[itemIndex] then
    self.RedDotUIModule:SetRedDotActive(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.MapExploration_Reward_SubRegion, itemIndex, show, "RegionalExplorationTotal_Panel")
  end
end

function c_UMG_RegionalExplorationTotal_Panel:UnRegisterAllRedDot()
  for k, v in pairs(self.RedDotRegionRegisterIdMap) do
    self:UnRegisterRedDot_Region(k)
  end
  for k, v in pairs(self.RedDotSubRegionRegisterIdMap) do
    self:UnRegisterRedDot_SubRegion(k)
  end
  self.RedDotRegionRegisterIdMap = {}
  self.RedDotSubRegionRegisterIdMap = {}
end

return c_UMG_RegionalExplorationTotal_Panel
