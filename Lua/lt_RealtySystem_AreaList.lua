local lt_RealtySystem_AreaList = {}

function lt_RealtySystem_AreaList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.AreaUniFallView = WidgetBP.UniFallView_Tab
  self.AreaUniFallViewBindEvents = {}
  self.AreaListBindEvents = {}
  self.HouseModule = self.ParentController:GetOtherSubModule("House")
  self.RealtyMainUI = self.ParentController:GetSubModuleSystem("RealtyMainUI")
  self.MapExplorationManger = self.ParentController:GetOtherSubModule("MapExplorationManger")
  self.C_HouseZone = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseZone)
  self.HouseZoneCount = 0
  self:CalcHouseZoneCount()
  self:InitUniFallView()
  self:BindAreaListEvents()
end

function lt_RealtySystem_AreaList:OnDestruct()
  self:UnInitUniFallView()
  self:UnBindAreaListEvents()
  self:UnBindAllAreaUniFallViewEvents()
end

function lt_RealtySystem_AreaList:CalcHouseZoneCount()
  local HouseZoneCount = _SP.SPUtil.CountTableNum(self.C_HouseZone)
  if 0 == HouseZoneCount then
    _SP.Logger.LogWarn("lt_RealtySystem_AreaList CalcHouseZoneCount C_HouseZone\232\161\168\233\149\191\229\186\166\228\184\1860")
  end
  self.HouseZoneCount = HouseZoneCount
end

function lt_RealtySystem_AreaList:BindAreaListEvents()
  self:UnBindAreaListEvents()
  self.AreaListBindEvents = {
    OnPrevClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Previous.Btn_ClickArea.OnClicked, self, self.OnDirBtnClicked, -1),
    OnNextClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Btn_Next.Btn_ClickArea.OnClicked, self, self.OnDirBtnClicked, 1)
  }
end

function lt_RealtySystem_AreaList:UnBindAreaListEvents()
  for _, delegateId in pairs(self.AreaListBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegateId)
  end
  self.AreaListBindEvents = {}
end

function lt_RealtySystem_AreaList:OnDirBtnClicked(_, Dir)
  local SwitchArea_Lua = self.ParentController.ViewModel:GetWidgetLuaObject("UMG_RealtySystem_SwitchArea")
  if SwitchArea_Lua and SwitchArea_Lua.bIsShow then
    _SP.Logger.LogWarn("lt_RealtySystem_AreaList:OnDirBtnClicked Dir is %s; UMG_RealtySystem_SwitchArea is show!", Dir)
    return
  end
  local CurrAreaIndex = self.RealtyMainUI:GetSelectedAreaIndex()
  local TargetAreaIndex, HouseZoneDataLen = CurrAreaIndex + Dir, 0
  if self.TargetMapID then
    HouseZoneDataLen = _SP.SPUtil.CountTableNum(self.RealtyMainUI:GetHouseZoneMapID2Data(self.TargetMapID))
  end
  if HouseZoneDataLen > 0 then
    TargetAreaIndex = math.min(math.max(1, TargetAreaIndex), HouseZoneDataLen)
  end
  self:OnAreaClicked(_, TargetAreaIndex)
end

function lt_RealtySystem_AreaList:RefreshUI(TargetMapID)
  self.TargetMapID = TargetMapID
  self:RefreshAreaUniFallView(TargetMapID)
end

function lt_RealtySystem_AreaList:RefreshAreaUniFallView(MapID)
  local HouseZoneMapID2DataList = self.RealtyMainUI:GetHouseZoneMapID2Data(MapID)
  local HouseZoneCount = _SP.SPUtil.CountTableNum(HouseZoneMapID2DataList)
  self.AreaUniFallView:BP_ResetItems(HouseZoneCount)
end

function lt_RealtySystem_AreaList:InitUniFallView()
  self.AreaUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AreaUniFallView.BP_OnEntryInitialized, self, self.OnAreaUniFallViewInitialized)
  self.AreaUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.AreaUniFallView.BP_OnEntryReleased, self, self.OnAreaUniFallViewReleased)
  self.AreaUniFallViewInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.AreaUniFallView.BP_OnListInitFinished, self, self.OnAreaUniFallViewInitFinished)
end

function lt_RealtySystem_AreaList:UnInitUniFallView()
  if self.AreaUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaUniFallViewInitHandle)
    self.AreaUniFallViewInitHandle = nil
  end
  if self.AreaUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaUniFallViewReleaseHandle)
    self.AreaUniFallViewReleaseHandle = nil
  end
  if self.AreaUniFallViewInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.AreaUniFallViewInitFinishedHandle)
    self.AreaUniFallViewInitFinishedHandle = nil
  end
end

function lt_RealtySystem_AreaList:OnAreaUniFallViewInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local FinishRate = 0
  local bIsUnLocked = false
  local _, MapID = self.HouseModule:GetCurrentZoneIDAndMapID()
  MapID = self.TargetMapID and self.TargetMapID or MapID
  local HouseZoneMapID2DataList = self.RealtyMainUI:GetHouseZoneMapID2Data(MapID) or {}
  local HouseZoneMapID2Data = HouseZoneMapID2DataList[ItemIndex]
  if HouseZoneMapID2Data then
    FinishRate = self.HouseModule:GetRegionFinishRate(HouseZoneMapID2Data.MapID)
    bIsUnLocked = self.MapExplorationManger:IsSubRegionUnLock(HouseZoneMapID2Data.MapID)
    local AreaName = HouseZoneMapID2Data.ZoneName and _SP.MultiLanguageManager:GetLanguageTransData(HouseZoneMapID2Data.ZoneName) or ""
    Widget.Text_Area_Selected:SetText(AreaName)
    Widget.Text_Area_Locked:SetText(AreaName)
    Widget.Text_Area_Unlocked:SetText(AreaName)
    self:RefreshAreaIcon(Widget, HouseZoneMapID2Data.ID)
  end
  Widget.Unlocked:SetVisibility(bIsUnLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Icon_Unlocked:SetVisibility(bIsUnLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Locked:SetVisibility(not bIsUnLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  Widget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  local PurchaseRatePrefix = _SP.MultiLanguageManager:GetLanguageTransData(self.ParentController.ParentSubModule.SubModuleConfig.TextID_AreaPurchaseRate)
  Widget.Text_PurchaseRate:SetText(string.format("%s: %.0f%%", PurchaseRatePrefix, FinishRate * 100))
  local SelectedAreaIndex = self.RealtyMainUI:GetSelectedAreaIndex()
  local LinearColor = SelectedAreaIndex == ItemIndex and _SP.UIUtil.HexToFLinearColor("EBD993FF") or _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = LinearColor
  Widget.Text_Area_Selected:SetColorAndOpacity(SlateColor)
  self:BindAreaUniFallViewEvents(ItemIndex, Widget)
end

function lt_RealtySystem_AreaList:RefreshAreaIcon(Widget, ZoneID)
  local IconPath, HouseID, HouseType, bAnyOwned = self.RealtyMainUI:GetZonePriorityHouseIconInfo(ZoneID)
  if not IconPath or "" == IconPath then
    _SP.Logger.LogWarn("lt_RealtySystem_AreaList RefreshAreaIcon ZoneID=%s \230\151\160\229\143\175\231\148\168\229\155\190\230\160\135\232\181\132\230\186\144", tostring(ZoneID))
    return
  end
  local IconLoader = self.ParentController and self.ParentController.IconLoader
  if not IconLoader then
    _SP.Logger.LogWarn("lt_RealtySystem_AreaList RefreshAreaIcon \231\188\186\229\176\145 IconLoader\239\188\140ZoneID=%s", tostring(ZoneID))
    return
  end
  if not bAnyOwned then
    _SP.Logger.LogFormat("lt_RealtySystem_AreaList RefreshAreaIcon ZoneID=%s \230\156\170\229\145\189\228\184\173\229\183\178\232\180\173\230\136\191\228\186\167\239\188\140\228\189\191\231\148\168\228\187\163\232\161\168\229\155\190\230\160\135 HouseID=%s HouseType=%s", tostring(ZoneID), tostring(HouseID), tostring(HouseType))
  end
  IconLoader:LoadIcon(IconPath, self, self.OnLoadAreaIcon, Widget.Icon_Unlocked)
end

function lt_RealtySystem_AreaList:OnLoadAreaIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image)
  end
end

function lt_RealtySystem_AreaList:OnAreaUniFallViewReleased(DelegateID, Index, Widget)
  self:UnBindAreaUniFallViewEvents(Index + 1)
end

function lt_RealtySystem_AreaList:OnAreaUniFallViewInitFinished()
  local SelectedAreaIndex = self.RealtyMainUI:GetSelectedAreaIndex()
  self:OnAreaClicked(_, math.max(SelectedAreaIndex, 1), self.TargetMapID, true)
end

function lt_RealtySystem_AreaList:BindAreaUniFallViewEvents(ItemIndex, Widget)
  self:UnBindAreaUniFallViewEvents(ItemIndex)
  local HouseZoneIDList = self.RealtyMainUI:GetHouseZoneIDList() or {}
  local HouseZoneID = HouseZoneIDList[ItemIndex] or -1
  self.AreaUniFallViewBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnAreaClicked, ItemIndex)
  }
end

function lt_RealtySystem_AreaList:UnBindAreaUniFallViewEvents(ItemIndex)
  local BindEvent = self.AreaUniFallViewBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.AreaUniFallViewBindEvents[ItemIndex] = nil
end

function lt_RealtySystem_AreaList:UnBindAllAreaUniFallViewEvents()
  for ItemIndex, BindEvent in pairs(self.AreaUniFallViewBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.AreaUniFallViewBindEvents = {}
end

function lt_RealtySystem_AreaList:OnAreaClicked(DelegateID, CurrAreaIndex, TargetMapID, bForce, ExternalPrevZoneID)
  local MapID = TargetMapID and TargetMapID or self.TargetMapID
  local PrevAreaIndex = self.RealtyMainUI:GetSelectedAreaIndex()
  local HouseZoneMapID2DataList = self.RealtyMainUI:GetHouseZoneMapID2Data(self.TargetMapID) or {}
  local TargetHouseZoneMapID2DataList = self.RealtyMainUI:GetHouseZoneMapID2Data(MapID) or {}
  local PrevHouseZoneData = HouseZoneMapID2DataList[PrevAreaIndex]
  local CurrHouseZoneData = TargetHouseZoneMapID2DataList[CurrAreaIndex]
  local PrevAreaIsUnlocked, CurrAreaIsUnLocked = false, false
  local PrevZoneID, CurrZoneID
  if ExternalPrevZoneID then
    PrevZoneID = ExternalPrevZoneID
    local ExternalPrevZoneData = self.RealtyMainUI:GetHouseZoneData(ExternalPrevZoneID)
    if ExternalPrevZoneData then
      PrevAreaIsUnlocked = self.MapExplorationManger:IsSubRegionUnLock(ExternalPrevZoneData.MapID)
    end
  elseif PrevHouseZoneData then
    PrevAreaIsUnlocked = self.MapExplorationManger:IsSubRegionUnLock(PrevHouseZoneData.MapID)
    PrevZoneID = PrevHouseZoneData.ID
  end
  if CurrHouseZoneData then
    CurrAreaIsUnLocked = self.MapExplorationManger:IsSubRegionUnLock(CurrHouseZoneData.MapID)
    CurrZoneID = CurrHouseZoneData.ID
  end
  if not CurrAreaIsUnLocked then
    _SP.Logger.LogFormat("lt_RealtySystem_AreaList OnAreaClicked \229\189\147\229\137\141\231\130\185\229\135\187\229\140\186\229\159\159%d\229\176\154\230\156\170\232\167\163\233\148\129", CurrAreaIndex)
    self.ParentController.PopupModule:ShowToastWidgetByID(1920100193)
    return
  end
  if PrevZoneID == CurrZoneID and not bForce then
    _SP.Logger.LogWarn("lt_RealtySystem_AreaList OnAreaClicked \229\183\178\229\164\132\229\156\168\229\189\147\229\137\141\231\130\185\229\135\187\229\140\186\229\159\159 \229\140\186\229\159\159ID:%s %s", PrevZoneID, CurrZoneID)
    return
  end
  if not self.RealtyMainUI:SyncCurrentZoneState(CurrZoneID, CurrAreaIndex, CurrHouseZoneData.MapID or MapID) then
    return
  end
  local PrevAreaItem = self.AreaUniFallView:GetEntryWidgetFromItem(PrevAreaIndex - 1)
  local CurrAreaItem = self.AreaUniFallView:GetEntryWidgetFromItem(CurrAreaIndex - 1)
  if PrevAreaIndex ~= CurrAreaIndex and PrevAreaItem then
    PrevAreaItem.Unlocked:SetVisibility(PrevAreaIsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    PrevAreaItem.Icon_Unlocked:SetVisibility(PrevAreaIsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    PrevAreaItem.Locked:SetVisibility(not PrevAreaIsUnlocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    PrevAreaItem.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = _SP.UIUtil.HexToFLinearColor("FFFFFFFF")
    PrevAreaItem.Text_Area_Selected:SetColorAndOpacity(SlateColor)
  end
  if CurrAreaItem then
    CurrAreaItem.Unlocked:SetVisibility(CurrAreaIsUnLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    CurrAreaItem.Icon_Unlocked:SetVisibility(UE.ESlateVisibility.Collapsed)
    CurrAreaItem.Locked:SetVisibility(not CurrAreaIsUnLocked and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    CurrAreaItem.Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local SlateColor = UE.FSlateColor()
    SlateColor.SpecifiedColor = _SP.UIUtil.HexToFLinearColor("EBD993FF")
    CurrAreaItem.Text_Area_Selected:SetColorAndOpacity(SlateColor)
  end
  if CurrHouseZoneData then
    self.ParentController:RefreshHouseIcon(CurrHouseZoneData.ID, true)
  end
  if PrevZoneID and CurrZoneID and PrevZoneID ~= CurrZoneID then
    self.HouseModule:MoveCameraFromZoneToZone(PrevZoneID, CurrZoneID)
  end
end

return lt_RealtySystem_AreaList
