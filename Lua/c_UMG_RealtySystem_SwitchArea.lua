local c_UMG_RealtySystem_SwitchArea = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_SwitchArea:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_SW_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_2_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_3_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_4_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseModule = self:GetOtherSubModule("House")
  self.RealtyMainUI = self:GetSubModuleSystem("RealtyMainUI")
  self.Popup = self:GetOtherSubModule("Popup")
  self.MainRegionTabBindEvents = {}
  self.SubRegionTabBindEvents = {}
  self.UILoadHandleTable = {}
  self.HouseIconControllerID = nil
  self.HouseIconControllerIDList = {}
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.HouseRegionZoneMap, self.MainRegionIDList = self.RealtyMainUI:GetHouseMapID2SubRegionIDs()
  self.CurrMainRegionID = nil
  self.CurrSubRegionID = nil
  self.CurrMainRegionIndex = nil
  self.CurrSubRegionIndex = nil
  self.ValidSubRegionIDs = {}
  self.MainRegionTabList = self.WidgetBP.UniFallView_Tab_1
  self.SubRegionTabList = self.WidgetBP.UniFallView_Tab_2
  self:InitUniFallView()
  self.DynamicWidgetInfo = {
    WidgetName = "UMG_RealtySystem_AreaInfo",
    WindowLayer = UE.ESPGameUIWindowLayer.LayerHigh,
    WidgetPath = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_RealtySystem/MainInterface/UMG_RealtySystem_AreaInfo.UMG_RealtySystem_AreaInfo_C",
    ZOrder = 0,
    LuaFile = "Module/CommonSubModule/SubModule_RealtySystem/MainInterface/Controller/c_UMG_RealtySystem_AreaInfo"
  }
  self.SwitchAreaHouseIconNavMap = self.RealtyMainUI:GetSwitchAreaHouseIconNavMap()
  self.ValidNavInputKeyList = {
    UE.EUINavigationInputKey.LThumbstick_Top,
    UE.EUINavigationInputKey.LThumbstick_Bottom,
    UE.EUINavigationInputKey.LThumbstick_Left,
    UE.EUINavigationInputKey.LThumbstick_Right
  }
  self:InitDynamicHouseIconLoadHandle()
  self:RegisterDelegateEvent()
end

function c_UMG_RealtySystem_SwitchArea:OnUnInitialize()
  self:UnInitUniFallView()
  self:UnBindMainRegionTabEvents()
  self:UnBindSubRegionTabEvents()
  self:UnInitDynamicHouseIconLoadHandle()
  self:UnRegisterDelegateEvent()
  self:ClearIconLoader()
end

function c_UMG_RealtySystem_SwitchArea:OnShow()
  self:ResetRegionIndex()
  self:InitUIBasicState()
  self:InitGamepadBtnText()
  self:RefreshTabList()
  self:InitDeviceHandle()
end

function c_UMG_RealtySystem_SwitchArea:OnHidden()
  self:ResetRegionIndex()
  self:UnInitDeviceHandle()
end

function c_UMG_RealtySystem_SwitchArea:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_RealtySystem_SwitchArea:OnMainRegionTabListInitialized(DelegateID, Index, Widget)
  local CurrMainRegionID = self.MainRegionIDList[Index + 1]
  local MainRegionData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, CurrMainRegionID)
  if MainRegionData then
    local RegionNameID = MainRegionData.NameID
    if RegionNameID then
      Widget.Text_Area:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RegionNameID))
    end
  end
  Widget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:BindMainRegionTabEvent(Index + 1, Widget)
end

function c_UMG_RealtySystem_SwitchArea:OnMainRegionTabListReleased(DelegateID, Index, Widget)
  self:UnBindMainRegionTabEvent(Index + 1)
end

function c_UMG_RealtySystem_SwitchArea:OnMainRegionTabListInitFinished()
  local CurrZoneIndex = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(CurrZoneIndex) or {}
  local SubRegionID = HouseZoneData.MapID or 0
  local TargetRegionIndex = 1
  for MapID, SubRegionIDs in pairs(self.HouseRegionZoneMap) do
    if _SP.SPUtil.TableContains(SubRegionIDs, SubRegionID) then
      for Index, MainRegionID in pairs(self.MainRegionIDList) do
        if MapID == MainRegionID then
          TargetRegionIndex = Index
        end
      end
    end
  end
  self:OnMainRegionClicked(_, TargetRegionIndex)
end

function c_UMG_RealtySystem_SwitchArea:BindMainRegionTabEvent(TabIndex, Widget)
  self:UnBindMainRegionTabEvent(TabIndex)
  self.MainRegionTabBindEvents[TabIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnMainRegionClicked, TabIndex)
  }
end

function c_UMG_RealtySystem_SwitchArea:UnBindMainRegionTabEvent(TabIndex)
  local BindEvent = self.MainRegionTabBindEvents[TabIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.MainRegionTabBindEvents[TabIndex] = nil
end

function c_UMG_RealtySystem_SwitchArea:UnBindMainRegionTabEvents()
  if _SP.SPUtil.CountTableNum(self.MainRegionTabBindEvents) <= 0 then
    return
  end
  for TabIndex, _ in pairs(self.MainRegionTabBindEvents) do
    self:UnBindMainRegionTabEvent(TabIndex)
  end
  self.MainRegionTabBindEvents = {}
end

function c_UMG_RealtySystem_SwitchArea:OnMainRegionClicked(DelegateID, TabIndex)
  local CurrMainRegionID = self.MainRegionIDList[TabIndex]
  _SP.Logger.LogFormat("c_UMG_RealtySystem_SwitchArea:OnMainRegionClicked - TabIndex:%s, MainRegionID:%s", TabIndex, tostring(CurrMainRegionID))
  if CurrMainRegionID then
    if CurrMainRegionID ~= self.CurrMainRegionID then
      local PrevMainRegionItem = self.MainRegionTabList:GetEntryWidgetFromItem(self.CurrMainRegionIndex and self.CurrMainRegionIndex - 1 or -1)
      if PrevMainRegionItem then
        PrevMainRegionItem.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    local CurrMainRegionItem = self.MainRegionTabList:GetEntryWidgetFromItem(TabIndex - 1)
    if CurrMainRegionItem then
      CurrMainRegionItem.Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self.CurrMainRegionID = CurrMainRegionID
    self.CurrMainRegionIndex = TabIndex
    local SubRegionIDList = self.HouseRegionZoneMap[CurrMainRegionID] or {}
    local ValidSubRegionIDs = {}
    for _, SubRegionID in ipairs(SubRegionIDList) do
      local HouseZoneMapID2Data = self.RealtyMainUI:GetHouseZoneMapID2Data(SubRegionID)
      if _SP.SPUtil.CountTableNum(HouseZoneMapID2Data) > 0 then
        ValidSubRegionIDs[#ValidSubRegionIDs + 1] = SubRegionID
      end
    end
    self.ValidSubRegionIDs = ValidSubRegionIDs
    self.SubRegionTabList:BP_SetListItems(#ValidSubRegionIDs)
  else
    _SP.Logger.LogFormat("c_UMG_RealtySystem_SwitchArea \229\189\147\229\137\141\233\128\137\228\184\173\228\184\187\229\140\186\229\159\159ID\228\184\186nil\239\188\140TabIndex:%s", TabIndex)
  end
end

function c_UMG_RealtySystem_SwitchArea:OnSubRegionTabListInitialized(DelegateID, Index, Widget)
  local SubRegionID = self.ValidSubRegionIDs[Index + 1]
  if SubRegionID then
    local SubRegionNameID = self.RealtyMainUI:GetMapName(SubRegionID)
    Widget.Text_Area:SetText(_SP.MultiLanguageManager:GetLanguageTransData(SubRegionNameID))
    local InteriorPurchasedCount, InteriorAllCount = self.HouseModule:GetRegionFinishRateByHouseType(SubRegionID, _SP.DataManager.DataEnumTypeConfig.HouseType.Interior)
    Widget.SW_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Icon_CurrentlyArea:SetVisibility(self:_IsPlayerInSubRegion(SubRegionID) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    Widget.HorizontalBox_InteriorEstate:SetVisibility(InteriorAllCount > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    local PurchaseRate = self.HouseModule:GetRegionFinishRate(SubRegionID)
    local FormattedPurchaseRate = string.format("%d%%", math.floor(PurchaseRate * 100))
    local prefix = string.format("%s: ", _SP.MultiLanguageManager:GetLanguageTransData(1920100254))
    Widget.Text_PurchaseRate:SetText(prefix .. FormattedPurchaseRate)
    if InteriorAllCount > 0 then
      Widget.Text_Stat:SetText(string.format("%s/%s", InteriorPurchasedCount, InteriorAllCount))
    end
  end
  Widget.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
  local SlateColor = UE.FSlateColor()
  SlateColor.SpecifiedColor = Widget.Text_Color[1]
  Widget.Text_Area:SetColorAndOpacity(SlateColor)
  self:BindSubRegionTabEvent(Index + 1, Widget)
end

function c_UMG_RealtySystem_SwitchArea:OnSubRegionTabListReleased(DelegateID, Index, Widget)
  self:UnBindSubRegionTabEvent(Index + 1)
end

function c_UMG_RealtySystem_SwitchArea:OnSubRegionTabListInitFinished()
  local CurrZoneIndex = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
  local HouseZoneData = self.RealtyMainUI:GetHouseZoneData(CurrZoneIndex) or {}
  local SubRegionID = HouseZoneData.MapID or 0
  local TargetRegionIndex = 1
  for Index, SubID in pairs(self.ValidSubRegionIDs) do
    if SubID == SubRegionID then
      TargetRegionIndex = Index
      break
    end
  end
  self:OnSubRegionClicked(_, TargetRegionIndex)
end

function c_UMG_RealtySystem_SwitchArea:BindSubRegionTabEvent(TabIndex, Widget)
  self:UnBindSubRegionTabEvent(TabIndex)
  self.SubRegionTabBindEvents[TabIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnSubRegionClicked, TabIndex)
  }
end

function c_UMG_RealtySystem_SwitchArea:UnBindSubRegionTabEvent(TabIndex)
  local BindEvent = self.SubRegionTabBindEvents[TabIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.SubRegionTabBindEvents[TabIndex] = nil
end

function c_UMG_RealtySystem_SwitchArea:UnBindSubRegionTabEvents()
  if _SP.SPUtil.CountTableNum(self.SubRegionTabBindEvents) <= 0 then
    return
  end
  for TabIndex, BindEvent in pairs(self.SubRegionTabBindEvents) do
    self:UnBindSubRegionTabEvent(TabIndex)
  end
  self.SubRegionTabBindEvents = {}
end

function c_UMG_RealtySystem_SwitchArea:OnSubRegionClicked(DelegateID, TabIndex)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_SwitchArea:OnSubRegionClicked - TabIndex:%s, SubRegionID:%s", TabIndex, tostring(self.ValidSubRegionIDs[TabIndex]))
  if self.CurrSubRegionIndex ~= TabIndex then
    local PrevSubRegionItem = self.SubRegionTabList:GetEntryWidgetFromItem(self.CurrSubRegionIndex and self.CurrSubRegionIndex - 1 or -1)
    if PrevSubRegionItem then
      PrevSubRegionItem.Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
      local PrevSlateColor = UE.FSlateColor()
      PrevSlateColor.SpecifiedColor = PrevSubRegionItem.Text_Color[1]
      PrevSubRegionItem.Text_Area:SetColorAndOpacity(PrevSlateColor)
    end
  end
  local CurrSubRegionItem = self.SubRegionTabList:GetEntryWidgetFromItem(TabIndex - 1)
  if CurrSubRegionItem then
    CurrSubRegionItem.Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local CurrSlateColor = UE.FSlateColor()
    CurrSlateColor.SpecifiedColor = CurrSubRegionItem.Text_Color[2]
    CurrSubRegionItem.Text_Area:SetColorAndOpacity(CurrSlateColor)
  end
  self.CurrSubRegionIndex = TabIndex
  self.CurrSubRegionID = self.ValidSubRegionIDs[TabIndex]
  self:RefreshBgTexture()
  self:RefreshHouseIcons()
end

function c_UMG_RealtySystem_SwitchArea:OnSwitchAreaHouseIconLoadedFinish(MapID)
  self:_Switch2TargetHouseIcon(MapID)
end

function c_UMG_RealtySystem_SwitchArea:OnInputDeviceChanged(DeviceType)
  if DeviceType == UE.EHardwareDevicePrimaryType.Gamepad then
    self:_Switch2TargetHouseIcon()
  end
end

function c_UMG_RealtySystem_SwitchArea:_Switch2TargetHouseIcon(MapID)
  MapID = MapID or self.CurrSubRegionID
  if MapID then
    local ZoneDataList = self.RealtyMainUI:GetHouseZoneMapID2Data(MapID) or {}
    local CurrZoneID = self.RealtyMainUI:GetCurrentZoneIDByAreaIndex()
    local DefaultZoneIndex
    for i, ZoneData in pairs(ZoneDataList) do
      if ZoneData.ID == CurrZoneID then
        DefaultZoneIndex = i
        break
      elseif 1 == ZoneData.Zone2DPos then
        DefaultZoneIndex = i
      end
    end
    for Index, ControllerID in pairs(self.HouseIconControllerIDList) do
      local IconWidgetBP = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if IconWidgetBP and IconWidgetBP.WidgetBP:GetVisibility() ~= UE.ESlateVisibility.Collapsed and DefaultZoneIndex and IconWidgetBP.ZoneID == ZoneDataList[DefaultZoneIndex].ID then
        _SP.UIManager:SwitchFocus(IconWidgetBP.WidgetBP)
      end
    end
  end
end

function c_UMG_RealtySystem_SwitchArea:ResetRegionIndex()
  self.CurrMainRegionID = nil
  self.CurrSubRegionID = nil
  self.CurrMainRegionIndex = nil
  self.CurrSubRegionIndex = nil
end

function c_UMG_RealtySystem_SwitchArea:InitUniFallView()
  self.MainRegionTabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MainRegionTabList.BP_OnEntryInitialized, self, self.OnMainRegionTabListInitialized)
  self.MainRegionTabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MainRegionTabList.BP_OnEntryReleased, self, self.OnMainRegionTabListReleased)
  self.MainRegionTabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.MainRegionTabList.BP_OnListInitFinished, self, self.OnMainRegionTabListInitFinished)
  self.SubRegionTabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.SubRegionTabList.BP_OnEntryInitialized, self, self.OnSubRegionTabListInitialized)
  self.SubRegionTabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.SubRegionTabList.BP_OnEntryReleased, self, self.OnSubRegionTabListReleased)
  self.SubRegionTabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.SubRegionTabList.BP_OnListInitFinished, self, self.OnSubRegionTabListInitFinished)
end

function c_UMG_RealtySystem_SwitchArea:UnInitUniFallView()
  if self.MainRegionTabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainRegionTabListInitHandle)
    self.MainRegionTabListInitHandle = nil
  end
  if self.MainRegionTabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainRegionTabListReleaseHandle)
    self.MainRegionTabListReleaseHandle = nil
  end
  if self.MainRegionTabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MainRegionTabListInitFinishedHandle)
    self.MainRegionTabListInitFinishedHandle = nil
  end
  if self.SubRegionTabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionTabListInitHandle)
    self.SubRegionTabListInitHandle = nil
  end
  if self.SubRegionTabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionTabListReleaseHandle)
    self.SubRegionTabListReleaseHandle = nil
  end
  if self.SubRegionTabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubRegionTabListInitFinishedHandle)
    self.SubRegionTabListInitFinishedHandle = nil
  end
end

function c_UMG_RealtySystem_SwitchArea:InitUIBasicState()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
  self:InitTopBarBranding()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.LocID.SwitchAreaSubTitle)
end

function c_UMG_RealtySystem_SwitchArea:InitTopBarBranding()
  local TopBarBranding = self.ParentSubModule.SubModuleConfig.TopBarBranding
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(TopBarBranding.TitleLocID))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
  if self.IconLoader and TopBarBranding.IconPath then
    self.IconLoader:LoadIcon(TopBarBranding.IconPath, self, self.OnLoadTopTitleIcon)
  end
end

function c_UMG_RealtySystem_SwitchArea:InitGamepadBtnText()
  self:SetWidgetLuaBindingValue("InputPrompt_SW_1_Txt_Key_Text", "<img id=\"Gamepad_LeftShoulder\"/>")
  self:SetWidgetLuaBindingValue("InputPrompt_SW_2_Txt_Key_Text", "<img id=\"Gamepad_RightShoulder\"/>")
  self:SetWidgetLuaBindingValue("InputPrompt_SW_3_Txt_Key_Text", "<img id=\"Gamepad_LeftTrigger\"/>")
  self:SetWidgetLuaBindingValue("InputPrompt_SW_4_Txt_Key_Text", "<img id=\"Gamepad_RightTrigger\"/>")
end

function c_UMG_RealtySystem_SwitchArea:InitDeviceHandle()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_RealtySystem_SwitchArea:UnInitDeviceHandle()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_RealtySystem_SwitchArea:RefreshTabList()
  local MainRegionCount = _SP.SPUtil.CountTableNum(self.HouseRegionZoneMap)
  self.MainRegionTabList:BP_ResetItems(MainRegionCount)
end

function c_UMG_RealtySystem_SwitchArea:RegisterDelegateEvent()
  self.OnSwitchAreaHouseIconLoadedFinishDeleID = self.RealtyMainUI:RegisterSwitchAreaHouseIconLoadedFinishDelegate(self, self.OnSwitchAreaHouseIconLoadedFinish)
end

function c_UMG_RealtySystem_SwitchArea:UnRegisterDelegateEvent()
  if self.OnSwitchAreaHouseIconLoadedFinishDeleID then
    self.RealtyMainUI:UnRegisterSwitchAreaHouseIconLoadedFinishDelegate(self.OnSwitchAreaHouseIconLoadedFinishDeleID)
    self.OnSwitchAreaHouseIconLoadedFinishDeleID = nil
  end
end

function c_UMG_RealtySystem_SwitchArea:InitDynamicHouseIconLoadHandle()
  local WidgetList = self.DynamicWidgetInfo
  local WidgetName = WidgetList.WidgetName
  local UILoadHandle
  if not self.UILoadHandleTable[WidgetName] then
    UILoadHandle = _SP.UIManager:RequestUILoadHandle({WidgetList}, self.ParentSubModule, WidgetName)
    self.UILoadHandleTable[WidgetName] = UILoadHandle
  else
    UILoadHandle = self.UILoadHandleTable[WidgetName]
  end
  if UILoadHandle then
    UILoadHandle:BindWidgetCreatedEvent(self, self.OnDynamicHouseIconCreated)
    UILoadHandle:LoadWidget()
  end
end

function c_UMG_RealtySystem_SwitchArea:UnInitDynamicHouseIconLoadHandle()
  for _, UIHandle in pairs(self.UILoadHandleTable) do
    if UIHandle then
      UIHandle:ReleaseAll()
    end
  end
  self.UILoadHandleTable = {}
end

function c_UMG_RealtySystem_SwitchArea:OnDynamicHouseIconCreated(ControllerIDList, Params)
  if not self.WidgetBP then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea:OnDynamicHouseIconCreated - WidgetBP is nil, widget may be destroyed")
    return
  end
  local CP_AreaInfo = self.WidgetBP.CP_AreaInfo
  if not CP_AreaInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea:OnDynamicHouseIconCreated - CP_AreaInfo is nil")
    return
  end
  local ControllerID = ControllerIDList[1]
  table.insert(self.HouseIconControllerIDList, ControllerID)
  local Controller = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if not Controller then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea:OnDynamicHouseIconCreated - Controller is nil for ControllerID: %s", ControllerID)
    return
  end
  Controller:SetBasicInfo(Params)
  local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
  if not WidgetBP then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea:OnDynamicHouseIconCreated - WidgetBP is nil for ControllerID: %s", ControllerID)
    return
  end
  _SP.UIUtil.AddChildToPanel(CP_AreaInfo, self.WidgetBP, self.ControllerID, WidgetBP, ControllerID)
  WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Controller:RefreshUI()
end

function c_UMG_RealtySystem_SwitchArea:_GetSubRegionIconState(SubRegionID)
  local HouseTypePriority = self.ParentSubModule.SubModuleConfig.ZoneHouseTypePriority
  local SubRegionIconStateByHouseType = self.ParentSubModule.SubModuleConfig.SubRegionIconStateByHouseType
  local TopPriorityHouseType = 0
  local TopPriorityValue = 0
  local ZoneIDList = self.HouseModule:GetCurrentMapZoneListConst(SubRegionID) or {}
  for _, ZoneID in ipairs(ZoneIDList) do
    local ZoneTopPriorityHouseType = self.RealtyMainUI:GetZoneTopPriorityHouseType(ZoneID)
    local PriorityValue = HouseTypePriority[ZoneTopPriorityHouseType] or 0
    if not TopPriorityValue or TopPriorityValue < PriorityValue then
      TopPriorityHouseType = ZoneTopPriorityHouseType
      TopPriorityValue = PriorityValue
    end
  end
  return SubRegionIconStateByHouseType[TopPriorityHouseType]
end

function c_UMG_RealtySystem_SwitchArea:_IsPlayerInSubRegion(SubRegionID)
  local _, PlayerMapID = self.HouseModule:GetCurrentZoneIDAndMapID()
  return PlayerMapID == SubRegionID
end

function c_UMG_RealtySystem_SwitchArea:RefreshHouseIcon(ControllerID, ZoneID)
  if ControllerID then
    local IconController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
    if IconController then
      IconController:SetBasicInfo({
        ZoneID = ZoneID,
        MapID = self.CurrSubRegionID
      })
      IconController:RefreshUI()
    end
  else
    local UILoadHandle = self.UILoadHandleTable[self.DynamicWidgetInfo.WidgetName]
    if UILoadHandle then
      UILoadHandle:CreateWidget({
        ZoneID = ZoneID,
        MapID = self.CurrSubRegionID
      })
    end
  end
end

function c_UMG_RealtySystem_SwitchArea:RefreshHouseIcons()
  self.RealtyMainUI:ClearSwitchAreaHouseIconControllerIDMap()
  local HouseZoneMapID2DataList = self.RealtyMainUI:GetHouseZoneMapID2Data(self.CurrSubRegionID) or {}
  local ValidHouseZoneCount = _SP.SPUtil.CountTableNum(HouseZoneMapID2DataList)
  for index, data in pairs(HouseZoneMapID2DataList) do
    local ControllerID = self.HouseIconControllerIDList[index]
    self:RefreshHouseIcon(ControllerID, data.ID)
  end
  for Index, ControllerID in pairs(self.HouseIconControllerIDList) do
    local IconWidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(ControllerID)
    if IconWidgetBP then
      IconWidgetBP:SetVisibility(Index <= ValidHouseZoneCount and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_RealtySystem_SwitchArea:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_SwitchArea:RefreshBgTexture()
  if self.CurrMainRegionID and self.CurrSubRegionID then
    local SubRegionPicture = self.RealtyMainUI:GetSubRegionPicture(self.CurrMainRegionID, self.CurrSubRegionID)
    if SubRegionPicture then
      self.IconLoader:LoadIcon(SubRegionPicture, self, self.OnLoadBgIcon, self.WidgetBP.Img_Bg)
    end
  end
end

function c_UMG_RealtySystem_SwitchArea:OnLoadBgIcon(Image, Widget)
  if Image and Widget then
    Widget:SetBrushFromTexture(Image, true)
  end
end

function c_UMG_RealtySystem_SwitchArea:OnLoadTopTitleIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

function c_UMG_RealtySystem_SwitchArea:ClearIconLoader()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_RealtySystem_SwitchArea:IsValidHouseIcon()
  if self.HouseIconControllerID then
    local WidgetBP = self.ViewModel:GetWidgetBlueprintObjectByID(self.HouseIconControllerID)
    if WidgetBP and WidgetBP:IsVisible() then
      return true
    end
  end
  return false
end

function c_UMG_RealtySystem_SwitchArea:GetFocusZoneID()
  local bIsHouseIconHovered, HoveredControllerID, HoveredHouseIconZoneID = false, 0, 0
  if self.CurrSubRegionID then
    local ZoneDataList = self.RealtyMainUI:GetHouseZoneMapID2Data(self.CurrSubRegionID) or {}
    local ZoneCount = _SP.SPUtil.CountTableNum(ZoneDataList)
    for Index, ControllerID in pairs(self.HouseIconControllerIDList) do
      if Index <= ZoneCount then
        local IconWidgetBP = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
        if IconWidgetBP and IconWidgetBP.WidgetBP.Hover:GetRenderOpacity() >= 1 then
          bIsHouseIconHovered = true
          HoveredControllerID = ControllerID
          HoveredHouseIconZoneID = IconWidgetBP.ZoneID or 0
          break
        end
      end
    end
  end
  return bIsHouseIconHovered, HoveredControllerID, HoveredHouseIconZoneID
end

function c_UMG_RealtySystem_SwitchArea:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if true == bIsTrigger then
    if _SP.SPUtil.TableContains(self.ValidNavInputKeyList, UIInputEvent.NavInputKey) then
      local _, _, FocusZoneID = self:GetFocusZoneID()
      local CurrNavData = self.SwitchAreaHouseIconNavMap[FocusZoneID]
      if not CurrNavData then
        _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea \230\151\160\229\175\185\229\186\148\229\155\190\230\160\135\229\175\188\232\136\170\230\149\176\230\141\174, \229\189\147\229\137\141ZoneID\228\184\186: %s", FocusZoneID)
        return false
      end
      local NextZoneID
      if UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Top then
        NextZoneID = CurrNavData.Up
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Bottom then
        NextZoneID = CurrNavData.Down
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Left then
        NextZoneID = CurrNavData.Left
      elseif UIInputEvent.NavInputKey == UE.EUINavigationInputKey.LThumbstick_Right then
        NextZoneID = CurrNavData.Right
      end
      if NextZoneID then
        for Index, ControllerID in pairs(self.HouseIconControllerIDList) do
          local IconWidgetBP = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
          if IconWidgetBP and IconWidgetBP.ZoneID == NextZoneID and IconWidgetBP.WidgetBP:GetVisibility() ~= UE.ESlateVisibility.Collapsed then
            _SP.UIManager:SwitchFocus(IconWidgetBP.WidgetBP)
            return true
          end
        end
      end
    end
    return false
  end
  return false
end

return c_UMG_RealtySystem_SwitchArea
