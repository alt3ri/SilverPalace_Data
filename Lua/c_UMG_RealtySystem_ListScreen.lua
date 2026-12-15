local c_UMG_RealtySystem_ListScreen = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_ListScreen:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_TravelingSalon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_108_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Patrol_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Dispatch_Tab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Dispatch_Tab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize HouseModule is nil!")
    return
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  if not self.PopupModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize PopupModule is nil!")
    return
  end
  self.RealtySystemModule = self:GetOtherSubModule("RealtySystem")
  if not self.RealtySystemModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize RealtySystemModule is nil!")
    return
  end
  self.RealtyMainUISystem = self.RealtySystemModule:GetSubModuleSystem("RealtyMainUI")
  self.PatrolOverview = self:GetSubModuleSystem("PatrolOverview")
  if not self.PatrolOverview then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize PatrolOverview is nil!")
    return
  end
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize PlayerDetailDataModule is nil!")
    return
  end
  self.GlobalTimeSystemCPP = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPGlobalTimeSystemSubFlow.StaticClass())
  if not self.GlobalTimeSystemCPP then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnInitialize self.GlobalTimeSystemCPP is nil!")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.PatrolEntryStateMap = {}
  self._TravelingSalonEntryControllerIDs = {}
  self.PatrolRewardEntryStateMap = {}
  self.PatrolAvatarEntryStateMap = {}
  self.EntryRenderVersion = 0
  self.TabPatrolHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Patrol.BP_OnEntryInitialized, self, self.OnPatrolEntryInitialized)
  self.TabPatrolReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Patrol.BP_OnEntryReleased, self, self.OnPatrolEntryReleased)
  self.DispatchTabBindEvents = {}
  self.CurrentDispatchTabIndex = self.ParentSubModule.SubModuleConfig.EDispatchTabType.DispatchPatrol
  self.DispatchTabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Dispatch_Tab.List_Tab.BP_OnEntryInitialized, self, self.OnDispatchTabInitialized)
  self.DispatchTabReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.Dispatch_Tab.List_Tab.BP_OnEntryReleased, self, self.OnDispatchTabReleased)
  self.DispatchTabInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Dispatch_Tab.List_Tab.BP_OnListInitFinished, self, self.OnDispatchTabInitFinished)
end

function c_UMG_RealtySystem_ListScreen:_NextEntryRenderVersion()
  self.EntryRenderVersion = (self.EntryRenderVersion or 0) + 1
  return self.EntryRenderVersion
end

function c_UMG_RealtySystem_ListScreen:_CleanupPatrolRewardEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolRewardEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    return
  end
  StateMap[Widget] = nil
  if State.ClickHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(State.ClickHandle)
  end
  if Widget then
    Widget:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_ListScreen:_CleanupPatrolAvatarEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolAvatarEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    return
  end
  StateMap[Widget] = nil
  if Widget and Widget.Icon_Avatar then
    Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_ListScreen:_CleanupPatrolEntry(Widget)
  if not Widget then
    return
  end
  local StateMap = self.PatrolEntryStateMap
  local State = StateMap and StateMap[Widget] or nil
  if not State then
    if Widget and Widget.Icon_Realty then
      Widget.Icon_Realty:SetVisibility(UE.ESlateVisibility.Hidden)
    end
    if Widget and Widget.Img_RealtyShow then
      Widget.Img_RealtyShow:SetVisibility(UE.ESlateVisibility.Hidden)
    end
    return
  end
  StateMap[Widget] = nil
  local RewardWidgetList = {}
  for RewardWidget, RewardState in pairs(self.PatrolRewardEntryStateMap or {}) do
    if RewardState.ParentWidget == Widget then
      table.insert(RewardWidgetList, RewardWidget)
    end
  end
  for _, RewardWidget in ipairs(RewardWidgetList) do
    self:_CleanupPatrolRewardEntry(RewardWidget)
  end
  local AvatarWidgetList = {}
  for AvatarWidget, AvatarState in pairs(self.PatrolAvatarEntryStateMap or {}) do
    if AvatarState.ParentWidget == Widget then
      table.insert(AvatarWidgetList, AvatarWidget)
    end
  end
  for _, AvatarWidget in ipairs(AvatarWidgetList) do
    self:_CleanupPatrolAvatarEntry(AvatarWidget)
  end
  local DelegateHandleList = {
    State.RewardInitHandle,
    State.RewardReleaseHandle,
    State.AvatarInitHandle,
    State.AvatarReleaseHandle
  }
  for _, Handle in pairs(DelegateHandleList) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
    end
  end
  local MulticastHandleList = {
    State.PatrolClickHandle,
    State.RecallClickHandle,
    State.ClaimClickHandle
  }
  for _, Handle in pairs(MulticastHandleList) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  if Widget and Widget.Icon_Realty then
    Widget.Icon_Realty:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  if Widget and Widget.Img_RealtyShow then
    Widget.Img_RealtyShow:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_ListScreen:_CleanupAllEntryStates()
  local PatrolWidgetList = {}
  for Widget in pairs(self.PatrolEntryStateMap or {}) do
    table.insert(PatrolWidgetList, Widget)
  end
  for _, Widget in ipairs(PatrolWidgetList) do
    self:_CleanupPatrolEntry(Widget)
  end
  local RewardWidgetList = {}
  for Widget in pairs(self.PatrolRewardEntryStateMap or {}) do
    table.insert(RewardWidgetList, Widget)
  end
  for _, Widget in ipairs(RewardWidgetList) do
    self:_CleanupPatrolRewardEntry(Widget)
  end
  local AvatarWidgetList = {}
  for Widget in pairs(self.PatrolAvatarEntryStateMap or {}) do
    table.insert(AvatarWidgetList, Widget)
  end
  for _, Widget in ipairs(AvatarWidgetList) do
    self:_CleanupPatrolAvatarEntry(Widget)
  end
end

function c_UMG_RealtySystem_ListScreen:OnUnInitialize()
  self:_UnRegisterIntelCenterInfoDelegate()
  self._TravelingSalonEntryControllerIDs = nil
  self.IntelCenterModule = nil
  self.HouseModule = nil
  self.PopupModule = nil
  self.RealtySystemModule = nil
  self.PatrolOverview = nil
  self.PlayerDetailDataModule = nil
  self.GlobalTimeSystemCPP = nil
  self.RealtyMainUISystem = nil
  self:_CleanupAllEntryStates()
  self.PatrolEntryStateMap = nil
  self.PatrolRewardEntryStateMap = nil
  self.PatrolAvatarEntryStateMap = nil
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.TabPatrolHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabPatrolHandle)
    self.TabPatrolHandle = nil
  end
  if self.TabPatrolReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabPatrolReleasedHandle)
    self.TabPatrolReleasedHandle = nil
  end
  if self.DispatchTabInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DispatchTabInitHandle)
    self.DispatchTabInitHandle = nil
  end
  if self.DispatchTabReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.DispatchTabReleaseHandle)
    self.DispatchTabReleaseHandle = nil
  end
  if self.DispatchTabInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DispatchTabInitFinishedHandle)
    self.DispatchTabInitFinishedHandle = nil
  end
end

function c_UMG_RealtySystem_ListScreen:OnShow()
  _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen OnShow CurrentDispatchTabIndex:%s", self.CurrentDispatchTabIndex)
  if not self._IntelCenterInfoDelegateID then
    self.IntelCenterModule = self:GetOtherSubModule("IntelCenter")
    if self.IntelCenterModule then
      self._IntelCenterInfoDelegateID = self.IntelCenterModule:RegisterIntelCenterInfoDelegate(self, self._OnIntelCenterInfoUpdated)
    else
      _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:OnShow IntelCenterModule is nil, skip income update registration")
    end
  end
  self:_UpdateDefaultNavigationChild()
  self:InitTransText()
  self:InitTopBarBranding()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolOverview)
  self:SetWidgetLuaBindingLocalizedText("EmptyPlaceHolder_TextBlock_NoItemTips_Text", self.ParentSubModule.SubModuleConfig.LocID.NoListScreenItemTips)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Btn_CloseGroup:WBPSetType_Static(1)
  self.CurrentDispatchInfo = self.HouseModule:GetCurrentDispatchInfo()
  self.CurrentDispatchCount = self.HouseModule:GetCurrentDispatchCount()
  self.PatrolOverviewUIDataList = self.PatrolOverview:GetPatrolOverviewUIDataList()
  local DispatchLimit = self.HouseModule:GetCurrentHouseCount() or 0
  if DispatchLimit > self.CurrentDispatchCount then
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = 0
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolLimitInfo, nil, self.CurrentDispatchCount, DispatchLimit)
  else
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = 1
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", self.ParentSubModule.SubModuleConfig.LocID.PatroledLimitInfo, nil, self.CurrentDispatchCount, DispatchLimit)
  end
  self.WidgetBP.Dispatch_Tab.List_Tab:BP_ResetItems(_SP.SPUtil.CountTableNum(self.ParentSubModule.SubModuleConfig.EDispatchTabType))
  if self.CoreTickHandle == nil then
    self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  end
  if self.TimerEvent then
    self.TimerEvent:UnBind()
    self.TimerEvent:Reset()
    self.TimerEvent = nil
  end
  self.TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  self.TimerEvent:Bind(self, self.UpdateTime)
  if self.DispatchChangedID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.DispatchChangedID)
    self.DispatchChangedID = nil
  end
  self.DispatchChangedID = self.HouseModule:RegisterOnDispatchChanged(self, self.OnDispatchChangedFunc)
end

function c_UMG_RealtySystem_ListScreen:_OnIntelCenterInfoUpdated()
  if self._IntelCenterInfoDelegateID and self.CurrentDispatchTabIndex == self.ParentSubModule.SubModuleConfig.EDispatchTabType.IntelZone then
    for _, ControllerID in pairs(self._TravelingSalonEntryControllerIDs or {}) do
      local Controller = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
      if Controller then
        Controller:RefreshIncome()
      end
    end
  end
end

function c_UMG_RealtySystem_ListScreen:_UnRegisterIntelCenterInfoDelegate()
  if self._IntelCenterInfoDelegateID then
    self.IntelCenterModule:UnRegisterIntelCenterInfoDelegate(self._IntelCenterInfoDelegateID)
    self._IntelCenterInfoDelegateID = nil
  end
end

function c_UMG_RealtySystem_ListScreen:OnDispatchChangedFunc(HouseSingleInfo)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen OnDispatchChangedFunc")
  self.PatrolOverview:OpenPatrolOverviewUI(true)
  self.CurrentDispatchInfo = self.HouseModule:GetCurrentDispatchInfo()
  self.CurrentDispatchCount = self.HouseModule:GetCurrentDispatchCount()
  self.PatrolOverviewUIDataList = self.PatrolOverview:GetPatrolOverviewUIDataList()
  local DispatchLimit = self.HouseModule:GetCurrentHouseCount() or 0
  if DispatchLimit > self.CurrentDispatchCount then
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = 0
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", self.ParentSubModule.SubModuleConfig.LocID.PatrolLimitInfo, nil, self.CurrentDispatchCount, DispatchLimit)
  else
    self.WidgetBinding.WidgetSwitcher_ActiveWidgetIndex = 1
    self:SetWidgetLuaBindingLocalizedText("Text_Tip_Text", self.ParentSubModule.SubModuleConfig.LocID.PatroledLimitInfo, nil, self.CurrentDispatchCount, DispatchLimit)
  end
  self:RefreshCurrentDispatchTabDisplay()
end

function c_UMG_RealtySystem_ListScreen:RefreshPatrolListDisplay()
  local PatrolCount = #self.PatrolOverviewUIDataList or 0
  local bHasPatrolData = PatrolCount > 0
  self:SetWidgetLuaBindingValue("EmptyPlaceHolder_Visibility", bHasPatrolData and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingValue("UniFallView_Patrol_Visibility", bHasPatrolData and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("UniFallView_TravelingSalon_Visibility", UE.ESlateVisibility.Collapsed)
  if bHasPatrolData then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen RefreshPatrolListDisplay BP_ResetItems PatrolCount:%s", PatrolCount)
    self.WidgetBP.UniFallView_Patrol:BP_ResetItems(PatrolCount)
    self.WidgetBinding.WidgetSwitcher_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Text_Tip_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.WidgetSwitcher_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Text_Tip_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_RealtySystem_ListScreen:RefreshTravelingSalonListDisplay()
  local IntelHouseInfoList = self.RealtyMainUISystem:GetHouseInfoListByType(_SP.DataManager.DataEnumTypeConfig.HouseType.Intel, true, true)
  local IntelHouseCount = _SP.SPUtil.CountTableNum(IntelHouseInfoList)
  local bHasIntelHouse = IntelHouseCount > 0
  self:SetWidgetLuaBindingValue("UniFallView_TravelingSalon_Visibility", bHasIntelHouse and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  self:SetWidgetLuaBindingValue("EmptyPlaceHolder_Visibility", bHasIntelHouse and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.UniFallView_TravelingSalon:BP_ResetItems(IntelHouseCount)
  self:SetWidgetLuaBindingValue("UniFallView_Patrol_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_RealtySystem_ListScreen:RefreshCurrentDispatchTabDisplay()
  if self.CurrentDispatchTabIndex == self.ParentSubModule.SubModuleConfig.EDispatchTabType.IntelZone then
    self:SetWidgetLuaBindingValue("Overlay_108_Visibility", UE.ESlateVisibility.Collapsed)
    self:RefreshTravelingSalonListDisplay()
  else
    self:SetWidgetLuaBindingValue("Overlay_108_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    self:RefreshPatrolListDisplay()
  end
end

function c_UMG_RealtySystem_ListScreen:_UpdateDefaultNavigationChild()
  local DefaultFocusList = self.WidgetBP.UniFallView_Patrol
  if self.CurrentDispatchTabIndex == self.ParentSubModule.SubModuleConfig.EDispatchTabType.IntelZone then
    DefaultFocusList = self.WidgetBP.UniFallView_TravelingSalon
  end
  _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, DefaultFocusList, true)
end

function c_UMG_RealtySystem_ListScreen:InitTransText()
  self:SetWidgetLuaBindingLocalizedText("Dispatch_Tab_Key_L_WBPText", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("Dispatch_Tab_Key_R_WBPText", 1000001006)
end

function c_UMG_RealtySystem_ListScreen:InitTopBarBranding()
  local TopBarBranding = self.ParentSubModule.SubModuleConfig.TopBarBranding
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(_SP.MultiLanguageManager:GetLanguageTransData(TopBarBranding.TitleLocID))
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetTitleVisable(true)
  if self.IconLoader and TopBarBranding.IconPath then
    self.IconLoader:LoadIcon(TopBarBranding.IconPath, self, self.OnLoadTopTitleIcon)
  end
end

function c_UMG_RealtySystem_ListScreen:OnLoadTopTitleIcon(Image)
  if Image then
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Image)
  end
end

function c_UMG_RealtySystem_ListScreen:OnHidden()
  self:_UnRegisterIntelCenterInfoDelegate()
  self._TravelingSalonEntryControllerIDs = {}
  if self.CoreTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
    self.CoreTickHandle = nil
  end
  if self.TimerEvent then
    self.TimerEvent:UnBind()
    self.TimerEvent:Reset()
    self.TimerEvent = nil
  end
  if self.DispatchChangedID then
    self.HouseModule:UnRegisterOnDispatchChanged(self.DispatchChangedID)
    self.DispatchChangedID = nil
  end
  self.CurrentDispatchTabIndex = self.ParentSubModule.SubModuleConfig.EDispatchTabType.DispatchPatrol
  self.WidgetBP.UniFallView_Patrol:ClearItems()
  self.WidgetBP.UniFallView_TravelingSalon:ClearItems()
end

function c_UMG_RealtySystem_ListScreen:GetImagePath(HouseID)
  local ImagePath
  local C_HouseTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
  if C_HouseTableRow then
    if C_HouseTableRow.ImagePath then
      ImagePath = C_HouseTableRow.ImagePath
    else
      _SP.Logger.LogCfgError("C_HouseTable", HouseID, "ImagePath", "c_UMG_RealtySystem_ListScreen:GetImagePath: C_HouseTableRow.ImagePath is nil! HouseID:%s", HouseID)
    end
  else
    _SP.Logger.LogCfgError("C_HouseTable", HouseID, nil, "c_UMG_RealtySystem_ListScreen:GetImagePath: C_HouseTableRow is nil! HouseID:%s", HouseID)
  end
  return ImagePath
end

function c_UMG_RealtySystem_ListScreen:GetHeadIconPath(CharacterInstID)
  local HeadIconPath
  local CharacterDataSource = _SP.DataManager.DataEnumTypeConfig.CharacterDataSource.Server
  local CharacterBaseData = self.PlayerDetailDataModule:GetCharacterData(CharacterInstID, CharacterDataSource)
  if not CharacterBaseData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:GetHeadIconPath CharacterBaseData is nil CharacterInstID:%s", CharacterInstID)
    return HeadIconPath
  end
  HeadIconPath = self.PlayerDetailDataModule:GetCharacterHeadIcon(CharacterInstID)
  return HeadIconPath
end

function c_UMG_RealtySystem_ListScreen:SetAvatarTextureAsset(Texture, Widget, CharacterInstID, HeadIconPath, RenderVersion)
  if not Texture or not Widget then
    return
  end
  local State = self.PatrolAvatarEntryStateMap and self.PatrolAvatarEntryStateMap[Widget] or nil
  if not State or State.RenderVersion ~= RenderVersion or State.CharacterInstID ~= CharacterInstID or State.HeadIconPath ~= HeadIconPath then
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[State.ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= State.ParentRenderVersion then
    return
  end
  Widget.Icon_Avatar:SetBrushFromTexture(Texture)
  Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_ListScreen:SetRealtyShowTextureAsset(Texture, Widget, HouseID, ImagePath, RenderVersion)
  if not Texture or not Widget then
    return
  end
  local State = self.PatrolEntryStateMap and self.PatrolEntryStateMap[Widget] or nil
  if not State or State.RenderVersion ~= RenderVersion or State.HouseID ~= HouseID or State.ImagePath ~= ImagePath then
    return
  end
  local ImageWidget = Widget.Img_RealtyShow
  local DynamicMaterial = ImageWidget and ImageWidget:GetDynamicMaterial() or nil
  if not DynamicMaterial then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:SetRealtyShowTextureAsset Img_RealtyShow DynamicMaterial is nil!")
    return
  end
  DynamicMaterial:SetTextureParameterValue("BaseColorTexture", Texture)
  ImageWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_ListScreen:SetRealtyIconTextureAsset(Texture, Widget, HouseID, HouseIconPath, RenderVersion)
  if not Texture or not Widget then
    return
  end
  local State = self.PatrolEntryStateMap and self.PatrolEntryStateMap[Widget] or nil
  if not State or State.RenderVersion ~= RenderVersion or State.HouseID ~= HouseID or State.HouseIconPath ~= HouseIconPath then
    return
  end
  local IconWidget = Widget.Icon_Realty
  if not IconWidget then
    _SP.Logger.LogError("c_UMG_RealtySystem_ListScreen:SetRealtyIconTextureAsset Icon_Realty is nil!")
    return
  end
  IconWidget:SetBrushFromTexture(Texture)
  IconWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_RealtySystem_ListScreen:GetTimeStr(Seconds)
  Seconds = tonumber(Seconds) or 0
  Seconds = math.max(Seconds, 0)
  local OneDayTime = 86400
  local OneHourTime = 3600
  local OneMinTime = 60
  local Days = math.floor(Seconds / OneDayTime)
  local RemainingSeconds = Seconds % OneDayTime
  local Hours = math.floor(RemainingSeconds / OneHourTime)
  RemainingSeconds = RemainingSeconds % OneHourTime
  local Minutes = math.floor(RemainingSeconds / OneMinTime)
  local Seconds = RemainingSeconds % OneMinTime
  local TimeStr = ""
  TimeStr = string.format("<Time h=%d m=%d s=%d></Time>", Hours, Minutes, Seconds)
  TimeStr = _SP.RichTextUtil.TryRichTextConversation(TimeStr)
  return TimeStr
end

function c_UMG_RealtySystem_ListScreen:OnPatrolEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolEntryInitialized Widget is nil!")
    return
  end
  self:_CleanupPatrolEntry(Widget)
  Widget.Icon_Realty:SetVisibility(UE.ESlateVisibility.Hidden)
  Widget.Img_RealtyShow:SetVisibility(UE.ESlateVisibility.Hidden)
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[Index]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolEntryInitialized PatrolOverviewUIData is nil! Index:%s", Index)
    return
  end
  local ImagePath = self:GetImagePath(PatrolOverviewUIData.HouseID)
  local HouseIconPath = self.HouseModule:GetHouseIconPath(PatrolOverviewUIData.HouseID)
  local RenderVersion = self:_NextEntryRenderVersion()
  local EntryState = {
    DataIndex = Index,
    HouseID = PatrolOverviewUIData.HouseID,
    ImagePath = ImagePath,
    HouseIconPath = HouseIconPath,
    RenderVersion = RenderVersion
  }
  self.PatrolEntryStateMap[Widget] = EntryState
  if ImagePath then
    self.IconLoader:LoadIcon(ImagePath, self, self.SetRealtyShowTextureAsset, Widget, PatrolOverviewUIData.HouseID, ImagePath, RenderVersion)
  end
  if HouseIconPath and "" ~= HouseIconPath then
    self.IconLoader:LoadIcon(HouseIconPath, self, self.SetRealtyIconTextureAsset, Widget, PatrolOverviewUIData.HouseID, HouseIconPath, RenderVersion)
  end
  local HouseInfoName = self:GetHouseInfoName(PatrolOverviewUIData.HouseID)
  if HouseInfoName then
    Widget.Text_Name:SetText(HouseInfoName)
  end
  local ItemListLen = #PatrolOverviewUIData.PatrolRawardItemList + #PatrolOverviewUIData.ExtraPatrolRawardItemList
  if ItemListLen > 0 then
    Widget.UniFallView_Reward:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    EntryState.RewardInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Reward.BP_OnEntryInitialized, self, self.OnPatrolRewardEntryInitialized, Widget, RenderVersion)
    EntryState.RewardReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Reward.BP_OnEntryReleased, self, self.OnPatrolRewardEntryReleased, Widget, RenderVersion)
    Widget.UniFallView_Reward:BP_ResetItems(ItemListLen)
  else
    Widget.UniFallView_Reward:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  EntryState.PatrolClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Patrol.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, Widget, RenderVersion)
  EntryState.RecallClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Recall.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, Widget, RenderVersion)
  EntryState.ClaimClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Claim.Btn_ClickArea.OnClicked, self, self.OnTabPatrolBtnClicked, Widget, RenderVersion)
  Widget.Btn_Patrol.Key_Console.Txt_Key:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  Widget.Btn_Recall.Key_Console.Txt_Key:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  Widget.Btn_Claim.Key_Console.Txt_Key:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001001))
  _SP.UIManager:SetNavigationContextId(Widget.Btn_Patrol, 3, false, false, false, false, true)
  _SP.UIManager:SetNavigationContextId(Widget.Btn_Recall, 3, false, false, false, false, true)
  _SP.UIManager:SetNavigationContextId(Widget.Btn_Claim, 1, false, false, false, false, true)
  if PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Empty then
    Widget.WidgetSwitcher:SetActiveWidgetIndex(2)
    Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Btn_Patrol:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Patrol))
  elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
    Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
    Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Recall:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Recall))
    local remain, percent = self:GetHouseCountdownRemain(PatrolOverviewUIData.HouseID)
    if remain > 0 then
      Widget.Text_CD:SetText(self:GetTimeFormat(remain))
    else
      Widget.Text_CD:SetText("")
    end
    Widget.ProgressBar:SetPercent(percent)
    if not self.TimerEvent:IsStart() then
      self.TimerEvent:Start(true, 1)
    end
  elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
    Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
    Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Btn_Claim:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Receive))
    Widget.Text_Patrolled:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PatrolSucessed))
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolEntryInitialized PatrolOverviewUIData.DispatchState invalid! PatrolOverviewUIData.DispatchState:%s", PatrolOverviewUIData.DispatchState)
    return
  end
  if PatrolOverviewUIData.DispatchState ~= _SP.CommonEnumType.HouseDispatchTypeEnum.Empty then
    if #PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList > 0 then
      Widget.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      EntryState.AvatarInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Avatar.BP_OnEntryInitialized, self, self.OnAvatarEntryInitialized, Widget, RenderVersion)
      EntryState.AvatarReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Avatar.BP_OnEntryReleased, self, self.OnAvatarEntryReleased, Widget, RenderVersion)
      Widget.UniFallView_Avatar:BP_ResetItems(#PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList)
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolEntryInitialized #PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList < 0!")
    end
  else
    Widget.UniFallView_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  end
end

function c_UMG_RealtySystem_ListScreen:OnPatrolEntryReleased(DelegateID, Index, Widget)
  self:_CleanupPatrolEntry(Widget)
end

function c_UMG_RealtySystem_ListScreen:OnCoreTick(DeltaTime)
  if self.TimerEvent then
    self.TimerEvent:TickEvent(DeltaTime)
  end
end

function c_UMG_RealtySystem_ListScreen:UpdateTime()
  for Index, PatrolOverviewUIData in ipairs(self.PatrolOverviewUIDataList) do
    local Widget = self.WidgetBP.UniFallView_Patrol:GetEntryWidgetFromItem(Index - 1)
    if not Widget then
      break
    end
    local DispatchState = PatrolOverviewUIData.DispatchState
    if DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching or DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      local HouseDispatchInfo = self.HouseModule:GetDispatchInfoConst(PatrolOverviewUIData.HouseID)
      local LatestDispatchState = HouseDispatchInfo.DispatchState
      if LatestDispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching or LatestDispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
        PatrolOverviewUIData.DispatchState = LatestDispatchState
      end
    end
    if PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Empty then
      Widget.WidgetSwitcher:SetActiveWidgetIndex(2)
      Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Btn_Patrol:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Patrol))
    elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      Widget.WidgetSwitcher:SetActiveWidgetIndex(0)
      Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Recall:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Recall))
      local remain, percent = self:GetHouseCountdownRemain(PatrolOverviewUIData.HouseID)
      if remain > 0 then
        Widget.Text_CD:SetText(self:GetTimeFormat(remain))
      else
        Widget.Text_CD:SetText("")
      end
      Widget.ProgressBar:SetPercent(percent)
    elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
      Widget.WidgetSwitcher:SetActiveWidgetIndex(1)
      Widget.Btn_Recall:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Claim:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Btn_Patrol:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Btn_Claim:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.Receive))
      Widget.Text_Patrolled:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.PatrolSucessed))
    end
  end
end

function c_UMG_RealtySystem_ListScreen:GetHouseCountdownRemain(HouseID)
  if not HouseID or not self.HouseModule:IsDispatchingHouse(HouseID) then
    return 0, 1
  end
  local DispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
  if not DispatchInfo then
    return 0, 1
  end
  local startTime = DispatchInfo.StartDispatchTime
  local endTime = DispatchInfo.EndDispatchTime
  local CurTime = self.GlobalTimeSystemCPP:GetSPServerGameTime()
  local remain = endTime - CurTime
  if remain < 0 then
    remain = 0
  end
  local total = endTime - startTime
  local elapsed = CurTime - startTime
  if elapsed < 0 then
    elapsed = 0
  end
  if total < elapsed then
    elapsed = total
  end
  local progress = 0
  if total > 0 then
    progress = elapsed / total
  end
  return remain, 1 - progress
end

function c_UMG_RealtySystem_ListScreen:GetTimeFormat(seconds)
  if not seconds or seconds < 0 then
    seconds = 0
  end
  seconds = math.floor(seconds)
  local h = math.floor(seconds / 3600)
  local m = math.floor(seconds / 60) - h * 60
  local s = seconds - h * 3600 - m * 60
  local Hstr = h < 10 and "0" .. h or h
  local Mstr = m < 10 and "0" .. m or m
  local Sstr = s < 10 and "0" .. s or s
  return table.concat({
    Hstr,
    Mstr,
    Sstr
  }, ":")
end

function c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized Widget is nil!")
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self:_CleanupPatrolRewardEntry(Widget)
  local ParentIndex = ParentState.DataIndex
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[ParentIndex]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized PatrolOverviewUIData is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local RewardLen = #PatrolOverviewUIData.PatrolRawardItemList
  local ExtraRewardLen = Index - RewardLen
  if not PatrolOverviewUIData.PatrolRawardItemList[Index] and not PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRewardLen] then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized Index Error! Index: %s", Index)
    return
  end
  local IsExtraReward = false
  local RewardItem
  if PatrolOverviewUIData.PatrolRawardItemList[Index] then
    RewardItem = PatrolOverviewUIData.PatrolRawardItemList[Index]
  elseif PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRewardLen] then
    RewardItem = PatrolOverviewUIData.ExtraPatrolRawardItemList[ExtraRewardLen]
    IsExtraReward = true
  end
  if not RewardItem then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized RewardItem is nil! Index:%s", Index)
    return
  end
  if not RewardItem.ItemID or not RewardItem.Count then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized not RewardItem.ItemID or not RewardItem.Count! Index: %s", Index)
    return
  end
  local RewardState = {
    ParentWidget = ParentWidget,
    ParentRenderVersion = ParentRenderVersion,
    ItemIndex = Index,
    ItemID = RewardItem.ItemID
  }
  self.PatrolRewardEntryStateMap[Widget] = RewardState
  local ItemListIds = {}
  for i = 1, #PatrolOverviewUIData.PatrolRawardItemList do
    local PatrolRewardItem = PatrolOverviewUIData.PatrolRawardItemList[i]
    if PatrolRewardItem and PatrolRewardItem.ItemID then
      table.insert(ItemListIds, PatrolRewardItem.ItemID)
    end
  end
  for i = 1, #PatrolOverviewUIData.ExtraPatrolRawardItemList do
    local ExtraPatrolRewardItem = PatrolOverviewUIData.ExtraPatrolRawardItemList[i]
    if ExtraPatrolRewardItem and ExtraPatrolRewardItem.ItemID then
      table.insert(ItemListIds, ExtraPatrolRewardItem.ItemID)
    end
  end
  _SP.UIManager.UIItemBPManager:ShowCommonItemBP(self.ControllerID, Widget, _SP.DataManager.DataEnumTypeConfig.ItemBgType.Small_Common, RewardItem.ItemID, RewardItem.Count, nil, true)
  if IsExtraReward then
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Slot_CornerTag:SetActiveByTag("TextTag")
    local CornerTagWidget = Widget.Slot_CornerTag:GetActiveChildWidget()
    if CornerTagWidget then
      CornerTagWidget.Text_CornerTag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.LocID.ExtraTag))
      CornerTagWidget.Img_Bg:SetColorAndOpacity(CornerTagWidget.ImgBgColor[1])
    else
      _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryInitialized CornerTagWidget is nil!")
    end
  else
    Widget.Slot_CornerTag:SetVisibility(UE.ESlateVisibility.Hidden)
  end
  Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  RewardState.ItemListIds = ItemListIds
  RewardState.ClickHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabPatrolItemBtnClicked, Widget, ParentRenderVersion)
end

function c_UMG_RealtySystem_ListScreen:OnPatrolRewardEntryReleased(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  local State = self.PatrolRewardEntryStateMap and self.PatrolRewardEntryStateMap[Widget] or nil
  if State and State.ParentWidget == ParentWidget and State.ParentRenderVersion == ParentRenderVersion then
    self:_CleanupPatrolRewardEntry(Widget)
  end
end

function c_UMG_RealtySystem_ListScreen:OnTabPatrolItemBtnClicked(DelegateID, Widget, ParentRenderVersion)
  local State = self.PatrolRewardEntryStateMap and self.PatrolRewardEntryStateMap[Widget] or nil
  if not State or State.ParentRenderVersion ~= ParentRenderVersion then
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[State.ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self.PopupModule:OnShowPropsTips({
    ItemListIds = State.ItemListIds,
    CurClickIndex = State.ItemIndex
  }, "c_UMG_RealtySystem_ListScreen")
end

function c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  Index = Index + 1
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized Widget is nil!")
    return
  end
  local ParentState = self.PatrolEntryStateMap and self.PatrolEntryStateMap[ParentWidget] or nil
  if not ParentState or ParentState.RenderVersion ~= ParentRenderVersion then
    return
  end
  self:_CleanupPatrolAvatarEntry(Widget)
  Widget.Icon_Avatar:SetVisibility(UE.ESlateVisibility.Hidden)
  local ParentIndex = ParentState.DataIndex
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[ParentIndex]
  if not PatrolOverviewUIData then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized PatrolOverviewUIData is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local HouseDispatchInfo = PatrolOverviewUIData.HouseDispatchInfo
  if not HouseDispatchInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized HouseDispatchInfo is nil! ParentIndex:%s", ParentIndex)
    return
  end
  local DispatchedCharacterList = HouseDispatchInfo.DispatchedCharacterList
  if not DispatchedCharacterList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized DispatchedCharacterList is nil! Index:%s", Index)
    return
  end
  local CharacterInstID = DispatchedCharacterList[Index]
  if not CharacterInstID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnAvatarEntryInitialized CharacterInstID is nil! Index:%s", Index)
    return
  end
  local HeadIconPath = self:GetHeadIconPath(CharacterInstID)
  local RenderVersion = self:_NextEntryRenderVersion()
  self.PatrolAvatarEntryStateMap[Widget] = {
    ParentWidget = ParentWidget,
    ParentRenderVersion = ParentRenderVersion,
    CharacterInstID = CharacterInstID,
    HeadIconPath = HeadIconPath,
    RenderVersion = RenderVersion
  }
  if HeadIconPath then
    self.IconLoader:LoadIcon(HeadIconPath, self, self.SetAvatarTextureAsset, Widget, CharacterInstID, HeadIconPath, RenderVersion)
  end
end

function c_UMG_RealtySystem_ListScreen:OnAvatarEntryReleased(DelegateID, Index, Widget, ParentWidget, ParentRenderVersion)
  local State = self.PatrolAvatarEntryStateMap and self.PatrolAvatarEntryStateMap[Widget] or nil
  if State and State.ParentWidget == ParentWidget and State.ParentRenderVersion == ParentRenderVersion then
    self:_CleanupPatrolAvatarEntry(Widget)
  end
end

function c_UMG_RealtySystem_ListScreen:OnTabPatrolBtnClicked(DelegateID, Widget, RenderVersion)
  local State = self.PatrolEntryStateMap and self.PatrolEntryStateMap[Widget] or nil
  if not State or State.RenderVersion ~= RenderVersion then
    return
  end
  local ParentIndex = State.DataIndex
  local PatrolOverviewUIData = self.PatrolOverviewUIDataList[ParentIndex]
  if not PatrolOverviewUIData or PatrolOverviewUIData.HouseID ~= State.HouseID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnTabPatrolBtnClicked PatrolOverviewUIData is invalid! ParentIndex:%s", ParentIndex)
    return
  end
  local HouseDispatchInfo = PatrolOverviewUIData.HouseDispatchInfo
  if not HouseDispatchInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnTabPatrolBtnClicked HouseDispatchInfo is nil! ParentIndex:%s", ParentIndex)
    return
  end
  if PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Empty then
    self.RealtySystemModule:OpenCharacterListView(PatrolOverviewUIData.HouseID, true)
    self.ViewModel:CloseWidget(self.WidgetName)
  elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
    self.RecallHouseID = PatrolOverviewUIData.HouseID
    self:HandleSecondConfirm(1920100191, 1920100192, self.HandleRecallEvent, self.HandleCancelEvent)
  elseif PatrolOverviewUIData.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward then
    self.HouseModule:Req_BatchClaimDispatchReward()
  else
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnTabPatrolBtnClicked PatrolOverviewUIData.DispatchState invalid! PatrolOverviewUIData.DispatchState:%s", PatrolOverviewUIData.DispatchState)
  end
end

function c_UMG_RealtySystem_ListScreen:HandleSecondConfirm(TitleID, ContentID, OnConfirmFunction, OnCancelFunction)
  local PopUpSubModule = self:GetOtherSubModule("Popup")
  if not PopUpSubModule then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen:HandleSecondConfirm PopUpSubModule is nil")
    return
  end
  local PopSystem = PopUpSubModule:GetSubModuleSystem("PopupSystem")
  if not PopSystem then
    _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen:HandleSecondConfirm PopSystem is nil")
    return
  end
  local SubModuleConfig = self.RealtySystemModule.SubModuleConfig
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(TitleID or SubModuleConfig.TextID_RecallConfirmTitle)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(ContentID or SubModuleConfig.TextID_RecallConfirmContent)
  args.confirmCallBack = OnConfirmFunction
  args.cancelCallBack = OnCancelFunction
  args.luaObject = self
  PopSystem:OnOpenDialog(args)
end

function c_UMG_RealtySystem_ListScreen:HandleRecallEvent()
  self.HouseModule:CancelDispatch(self.RecallHouseID)
end

function c_UMG_RealtySystem_ListScreen:HandleCancelEvent()
end

function c_UMG_RealtySystem_ListScreen:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_RealtySystem_ListScreen:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_RealtySystem_ListScreen:GetHouseInfoName(HouseID)
  if not HouseID then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:GetHouseInfoName: HouseID is nil!")
    return ""
  end
  if self.RealtyMainUISystem == nil then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:GetHouseInfoName: RealtyMainUISystem is nil!")
    return ""
  end
  local HouseInfoList = self.RealtyMainUISystem:GetHouseInfoList()
  if not HouseInfoList then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:GetHouseInfoName: HouseInfoList is nil!")
    return ""
  end
  local HouseInfo = HouseInfoList[HouseID]
  if not HouseInfo then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:GetHouseInfoName: HouseInfo is nil!, HouseID:" .. HouseID)
    return ""
  end
  return HouseInfo.BusinessName or ""
end

function c_UMG_RealtySystem_ListScreen:BindEvent_UniFallView_TravelingSalon_BP_OnEntryInitialized(Index, Widget, EntryWidgetControllerID)
  self._TravelingSalonEntryControllerIDs[Index] = EntryWidgetControllerID
  _SP.Logger.Log("c_UMG_RealtySystem_ListScreen:BindEvent_UniFallView_TravelingSalon_BP_OnEntryInitialized Index is %s, Widget is nil:%s", Index, nil == Widget)
end

function c_UMG_RealtySystem_ListScreen:BindEvent_UniFallView_TravelingSalon_BP_OnEntryReleased(Index, Widget, EntryWidgetControllerID)
  if self._TravelingSalonEntryControllerIDs[Index] == EntryWidgetControllerID then
    self._TravelingSalonEntryControllerIDs[Index] = nil
  end
  _SP.Logger.Log("c_UMG_RealtySystem_ListScreen:BindEvent_UniFallView_TravelingSalon_BP_OnEntryReleased Index is %s, Widget is nil:%s", Index, nil == Widget)
end

function c_UMG_RealtySystem_ListScreen:BindEvent_UniFallView_TravelingSalon_BP_OnListInitFinished()
end

function c_UMG_RealtySystem_ListScreen:OnDispatchTabClicked(DelegateID, TabIndex, bForce)
  _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen:OnDispatchTabClicked TabIndex:%s, CurrentDispatchTabIndex:%s, bForce:%s DeviceType:%s", TabIndex, self.CurrentDispatchTabIndex, bForce, _SP.GameSettingSystem:GetCurrentInputDevice())
  if TabIndex == self.CurrentDispatchTabIndex and not bForce then
    return
  end
  local DispatchTabList = self.WidgetBP.Dispatch_Tab.List_Tab
  local PrevTab = DispatchTabList:GetEntryWidgetFromItem(self.CurrentDispatchTabIndex - 1)
  local CurrTab = DispatchTabList:GetEntryWidgetFromItem(TabIndex - 1)
  if CurrTab then
    CurrTab:WBPSetSelect(true)
  end
  if TabIndex ~= self.CurrentDispatchTabIndex and PrevTab then
    PrevTab:WBPSetSelect(false)
  end
  self.CurrentDispatchTabIndex = TabIndex
  self:_UpdateDefaultNavigationChild()
  if 1 == self.CurrentDispatchTabIndex then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, true)
    _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen CurrentDispatchTabIndex == 1 ContextId == 0")
  elseif 2 == self.CurrentDispatchTabIndex then
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, true)
    _SP.Logger.LogFormat("c_UMG_RealtySystem_ListScreen CurrentDispatchTabIndex == 2 ContextId == 1")
  end
  self:RefreshCurrentDispatchTabDisplay()
end

function c_UMG_RealtySystem_ListScreen:BindDispatchTabEvents(TabIndex, Widget)
  self:UnBindDispatchTabEvents(TabIndex)
  self.DispatchTabBindEvents[TabIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnDispatchTabClicked, TabIndex)
  }
end

function c_UMG_RealtySystem_ListScreen:UnBindDispatchTabEvents(TabIndex)
  local BindEvent = self.DispatchTabBindEvents[TabIndex]
  if _SP.SPUtil.CountTableNum(BindEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.DispatchTabBindEvents[TabIndex] = nil
end

function c_UMG_RealtySystem_ListScreen:UnBindAllDispatchTabEvents()
  for _, BindEvent in pairs(self.DispatchTabBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
end

function c_UMG_RealtySystem_ListScreen:OnDispatchTabInitialized(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogWarn("c_UMG_RealtySystem_ListScreen:OnDispatchTabInitialized Index:%s, Widget is nil", Index)
    return
  end
  local TabIndex, SubModuleConfig = Index + 1, self.ParentSubModule.SubModuleConfig
  local TabTitle = SubModuleConfig.EDispatchTabTitle[TabIndex]
  if TabTitle then
    Widget.Txt_Title:SetText(_SP.MultiLanguageManager:TryGetLocalizedText(TabTitle))
  end
  Widget:WBPSetSelect(false)
  self:BindDispatchTabEvents(TabIndex, Widget)
end

function c_UMG_RealtySystem_ListScreen:OnDispatchTabReleased(DelegateID, Index, Widget)
  self:UnBindDispatchTabEvents(Index + 1)
end

function c_UMG_RealtySystem_ListScreen:OnDispatchTabInitFinished()
  if self.CurrentDispatchTabIndex > 0 then
    self:OnDispatchTabClicked(nil, self.CurrentDispatchTabIndex, true)
  end
end

return c_UMG_RealtySystem_ListScreen
