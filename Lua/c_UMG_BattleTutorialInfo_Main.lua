local c_UMG_BattleTutorialInfo_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local TabSelectMode = {
  Select = 1,
  UnSelect = 2,
  UnSelectEnd = 3
}
local RightStickDeadZone = 0.2
local RightStickScrollSpeed = 0.15

function c_UMG_BattleTutorialInfo_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SW_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.TabButtonBinds = {}
  self.TabPressBinds = {}
  self:BindTabListDelegates()
end

function c_UMG_BattleTutorialInfo_Main:OnShow()
  self:ResetEnemyNavStickRight()
  self.bTabEntryInitedThisShow = false
  self:SetWidgetLuaBindingValue("EmptyPlaceHolder_Visibility", UE.ESlateVisibility.Collapsed)
  self:BindTabListDelegates()
  local UISystem = self:GetUISystem()
  if UISystem then
    UISystem:SetCurrentTab(1)
  end
  local TabList = self:GetTabList()
  local FirstTab = TabList and TabList[1]
  local PageInfo = FirstTab and self:GetPageInfo(FirstTab.Page)
  if PageInfo then
    self:ApplyPageVisibility(PageInfo)
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.List_Tutorial
  if ListWidget and TabList then
    ListWidget:BP_SetListItems(#TabList)
    ListWidget:BP_SetSelectedItem(0)
  end
  if self.bTabEntryInitedThisShow ~= true then
    self:ReplayTabEntryEntrance()
  end
  if PageInfo then
    self:RefreshPage(PageInfo)
  end
  self:ApplyCommonTitle()
  self:LogNestedControllers()
end

function c_UMG_BattleTutorialInfo_Main:OnHidden()
  self:ResetEnemyNavStickRight()
  self:CloseMediaPlayback()
  local UISystem = self:GetUISystem()
  if UISystem then
    UISystem:SetCurrentTab(nil)
    UISystem:ClearMoveList()
    UISystem:ClearEnemyInfoList()
    UISystem:ClearElementList()
  end
end

function c_UMG_BattleTutorialInfo_Main:OnUnInitialize()
  self:UnbindMediaPageShown()
  self:UnbindTabListDelegates()
  self:ClearTabButtonBinds()
end

function c_UMG_BattleTutorialInfo_Main:BindTabListDelegates()
  if self.TabListInitHandle then
    return
  end
  local ListWidget = self.WidgetBP and self.WidgetBP.List_Tutorial
  if nil == ListWidget then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:BindTabListDelegates List_Tutorial nil")
    return
  end
  self.TabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryInitialized, self, self.OnTabEntryInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(ListWidget.BP_OnEntryReleased, self, self.OnTabEntryReleased)
end

function c_UMG_BattleTutorialInfo_Main:UnbindTabListDelegates()
  if self.TabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitHandle)
    self.TabListInitHandle = nil
  end
  if self.TabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListReleaseHandle)
    self.TabListReleaseHandle = nil
  end
end

function c_UMG_BattleTutorialInfo_Main:ClearTabButtonBinds()
  if self.TabButtonBinds == nil then
    return
  end
  for Index, Handle in pairs(self.TabButtonBinds) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.TabButtonBinds[Index] = nil
  end
  if nil == self.TabPressBinds then
    return
  end
  for Index, Handle in pairs(self.TabPressBinds) do
    if Handle then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
    self.TabPressBinds[Index] = nil
  end
end

function c_UMG_BattleTutorialInfo_Main:OnTabEntryInitialized(DelegateID, Index, Widget)
  local TabList = self:GetTabList()
  local TabInfo = TabList and TabList[Index + 1]
  if nil == Widget or nil == TabInfo then
    return
  end
  if not self.TabEntryLogged then
    self.TabEntryLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo tab entry Btn_Mail=%s Btn_Tutorial=%s Txt_Title_Normal=%s Txt_Title_Select=%s Panel_Select=%s Switcher_Txt_Color=%s", tostring(nil ~= Widget.Btn_Mail), tostring(nil ~= Widget.Btn_Tutorial), tostring(nil ~= Widget.Txt_Title_Normal), tostring(nil ~= Widget.Txt_Title_Select), tostring(nil ~= Widget.Panel_Select), tostring(nil ~= Widget.Switcher_Txt_Color))
  end
  local TitleText = self:GetTabTitleText(TabInfo)
  if Widget.Txt_Title_Normal then
    Widget.Txt_Title_Normal:SetText(TitleText)
  end
  if Widget.Txt_Title_Select then
    Widget.Txt_Title_Select:SetText(TitleText)
  end
  local Button = Widget.Btn_Mail or Widget.Btn_Tutorial
  if Button and Button.OnClicked and nil == self.TabButtonBinds[Index] then
    self.TabButtonBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnClicked, self, function()
      self:OnTabClicked(Index)
    end)
  end
  self:BindTabPress(Index, Widget, Button)
  self.bTabEntryInitedThisShow = true
  local UISystem = self:GetUISystem()
  local CurrentTab = UISystem and UISystem:GetCurrentTab() or 1
  local SelectMode = TabSelectMode.UnSelectEnd
  if Index + 1 == CurrentTab then
    SelectMode = TabSelectMode.Select
  end
  self:PlayTabEntryCommonIn(Widget)
  self:ApplyTabSelectAnim(Widget, SelectMode)
end

function c_UMG_BattleTutorialInfo_Main:OnTabEntryReleased(DelegateID, Index, Widget)
  local Handle = self.TabButtonBinds and self.TabButtonBinds[Index]
  if Handle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    self.TabButtonBinds[Index] = nil
  end
  local PressHandle = self.TabPressBinds and self.TabPressBinds[Index]
  if PressHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(PressHandle)
    self.TabPressBinds[Index] = nil
  end
end

function c_UMG_BattleTutorialInfo_Main:BindMediaPageShown(MediaController)
  if self.MediaPageShownHandle or MediaController.RegisterPageShownDelegate == nil then
    return
  end
  self.MediaPageShownHandle = MediaController:RegisterPageShownDelegate(self, self.OnMediaPageShown)
end

function c_UMG_BattleTutorialInfo_Main:UnbindMediaPageShown()
  local MediaController = self.CreatedPageControllerMap and self.CreatedPageControllerMap.Media
  if self.MediaPageShownHandle and MediaController and MediaController.UnRegisterPageShownDelegate then
    MediaController:UnRegisterPageShownDelegate(self.MediaPageShownHandle)
  end
  self.MediaPageShownHandle = nil
end

function c_UMG_BattleTutorialInfo_Main:OnMediaPageShown()
  local MediaController = self.CreatedPageControllerMap and self.CreatedPageControllerMap.Media
  self:HideMediaEntryText(MediaController)
end

function c_UMG_BattleTutorialInfo_Main:GetUISystem()
  return self:GetSubModuleSystem("BattleTutorialInfoUISystem")
end

function c_UMG_BattleTutorialInfo_Main:GetTabTitleText(TabInfo)
  local TextID = TabInfo and TabInfo.TextID
  if type(TextID) ~= "number" or TextID <= 0 or _SP.MultiLanguageManager == nil then
    return ""
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
end

function c_UMG_BattleTutorialInfo_Main:ApplyCommonTitle()
  local TopWidget = self.WidgetBP and self.WidgetBP.UMG_Common_Top
  local TitleWidget = TopWidget and TopWidget.WBP_Common_Title
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local TextID = Config and Config.TextID and Config.TextID.Title
  if nil == TitleWidget or type(TextID) ~= "number" or TextID <= 0 then
    if not self.CommonTitleMissingLogged then
      self.CommonTitleMissingLogged = true
      _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:ApplyCommonTitle WBP_Common_Title nil")
    end
    return
  end
  local TitleController
  if self.ViewModel and self.ViewModel.GetWidgetLuaObjectByUserWidget then
    TitleController = self.ViewModel:GetWidgetLuaObjectByUserWidget(TitleWidget)
  end
  if TitleController and TitleController.SetCommonTitle then
    TitleController:SetCommonTitle(nil, nil, TextID)
  end
  local SystemText = TitleWidget.Txt_System
  if SystemText and SystemText.SetText and _SP.MultiLanguageManager then
    SystemText:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TextID) or "")
  elseif nil == TitleController or nil == TitleController.SetCommonTitle then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:ApplyCommonTitle Txt_System nil")
  end
  if not self.CommonTitleLogged then
    self.CommonTitleLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo title textId=%s controllerNil=%s txtNil=%s", tostring(TextID), tostring(nil == TitleController), tostring(nil == SystemText))
  end
end

function c_UMG_BattleTutorialInfo_Main:GetTabList()
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  if nil == Config then
    return nil
  end
  return Config.TabList
end

function c_UMG_BattleTutorialInfo_Main:GetPageInfo(PageName)
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local PageByName = Config and Config.PageByName
  if nil == PageByName or nil == PageName then
    return nil
  end
  return PageByName[PageName]
end

function c_UMG_BattleTutorialInfo_Main:OnTabClicked(Index)
  self:ResetEnemyNavStickRight()
  local TabIndex = Index + 1
  local UISystem = self:GetUISystem()
  if nil == UISystem then
    return
  end
  local TabList = self:GetTabList()
  local TabInfo = TabList and TabList[TabIndex]
  local PrevTab = UISystem:GetCurrentTab()
  if PrevTab == TabIndex then
    return
  end
  if nil == TabInfo then
    return
  end
  local PageInfo = self:GetPageInfo(TabInfo.Page)
  if nil == PageInfo then
    _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_Main:OnTabClicked missing page tab=%s page=%s", tostring(TabIndex), tostring(TabInfo.Page)))
    return
  end
  UISystem:SetCurrentTab(TabIndex)
  if TabInfo.Page ~= "Media" then
    self:CloseMediaPlayback()
  end
  self:ApplyPageVisibility(PageInfo)
  self:RefreshPage(PageInfo)
  self:ApplyTabSelectionChange(PrevTab, TabIndex)
  self:PlayAnimation("Common_Refresh")
  local ListWidget = self.WidgetBP and self.WidgetBP.List_Tutorial
  if ListWidget then
    ListWidget:BP_SetSelectedItem(Index)
  end
end

function c_UMG_BattleTutorialInfo_Main:BindTabPress(Index, Widget, Button)
  if nil == Button or nil == Button.OnPressed or nil == self.TabPressBinds or nil ~= self.TabPressBinds[Index] then
    return
  end
  self.TabPressBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Button.OnPressed, self, function()
    self:PlayTabEntryAnim(Widget, "press", 0)
  end)
end

function c_UMG_BattleTutorialInfo_Main:PlayTabEntryAnim(Widget, AnimName, StartAtTime)
  if nil == Widget or nil == AnimName or nil == Widget[AnimName] then
    return
  end
  self:StopUserWidgetAnimation(Widget, AnimName)
  self:PlayUserWidgetAnimation({
    WidgetBP = Widget,
    AnimationName = AnimName,
    AnimationParams = {
      StartAtTime = StartAtTime or 0
    }
  })
end

function c_UMG_BattleTutorialInfo_Main:PlayTabEntryCommonIn(Widget)
  self:PlayTabEntryAnim(Widget, "Common_In", 0)
end

function c_UMG_BattleTutorialInfo_Main:ApplyTabSelectAnim(Widget, Mode)
  if nil == Widget then
    return
  end
  local bSelected = Mode == TabSelectMode.Select
  if Widget.Switcher_Txt_Color then
    Widget.Switcher_Txt_Color:SetActiveWidgetIndex(bSelected and 1 or 0)
  end
  if nil == Widget.SelectAnim and nil == Widget.UnSelectAnim then
    if Widget.Panel_Select then
      local Visibility = bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
      Widget.Panel_Select:SetVisibility(Visibility)
    end
    return
  end
  self:StopUserWidgetAnimation(Widget, "SelectAnim")
  self:StopUserWidgetAnimation(Widget, "UnSelectAnim")
  if bSelected then
    self:PlayTabEntryAnim(Widget, "SelectAnim", 0)
    return
  end
  local StartAtTime = 0
  if Mode == TabSelectMode.UnSelectEnd and nil ~= Widget.UnSelectAnim and nil ~= Widget.UnSelectAnim.GetEndTime then
    local EndTime = Widget.UnSelectAnim:GetEndTime()
    if type(EndTime) == "number" then
      StartAtTime = EndTime
    end
  end
  self:PlayTabEntryAnim(Widget, "UnSelectAnim", StartAtTime)
end

function c_UMG_BattleTutorialInfo_Main:ApplyTabSelectionChange(PrevTab, NewTab)
  local ListWidget = self.WidgetBP and self.WidgetBP.List_Tutorial
  if nil == ListWidget or nil == ListWidget.GetEntryWidgetFromItem then
    return
  end
  if nil ~= PrevTab and PrevTab ~= NewTab then
    self:ApplyTabSelectAnim(ListWidget:GetEntryWidgetFromItem(PrevTab - 1), TabSelectMode.UnSelect)
  end
  self:ApplyTabSelectAnim(ListWidget:GetEntryWidgetFromItem(NewTab - 1), TabSelectMode.Select)
end

function c_UMG_BattleTutorialInfo_Main:ReplayTabEntryEntrance()
  local ListWidget = self.WidgetBP and self.WidgetBP.List_Tutorial
  local TabList = self:GetTabList()
  local UISystem = self:GetUISystem()
  if nil == ListWidget or nil == ListWidget.GetEntryWidgetFromItem or nil == TabList or nil == UISystem then
    return
  end
  local CurrentTab = UISystem:GetCurrentTab() or 1
  for TabIndex = 1, #TabList do
    local Widget = ListWidget:GetEntryWidgetFromItem(TabIndex - 1)
    if Widget then
      local SelectMode = TabSelectMode.UnSelectEnd
      if TabIndex == CurrentTab then
        SelectMode = TabSelectMode.Select
      end
      self:PlayTabEntryCommonIn(Widget)
      self:ApplyTabSelectAnim(Widget, SelectMode)
    end
  end
end

function c_UMG_BattleTutorialInfo_Main:ApplyPageVisibility(PageInfo)
  if nil == PageInfo or nil == PageInfo.SwitcherIndex then
    return
  end
  self:SetWidgetLuaBindingValue("SW_Content_ActiveWidgetIndex", PageInfo.SwitcherIndex)
end

function c_UMG_BattleTutorialInfo_Main:FindDynamicWidgetInfo(WidgetName)
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local DynamicWidgetList = Config and Config.DynamicWidgetList
  if nil == DynamicWidgetList then
    return nil
  end
  for Index = 1, #DynamicWidgetList do
    local Entry = DynamicWidgetList[Index]
    if Entry and Entry.WidgetNameInWidgetTree == WidgetName then
      return Entry
    end
  end
  return nil
end

function c_UMG_BattleTutorialInfo_Main:EnsurePageController(PageInfo, Widget)
  if self.CreatedPageControllerMap == nil then
    self.CreatedPageControllerMap = {}
  end
  local Controller = self.CreatedPageControllerMap[PageInfo.Name]
  if nil == Controller then
    Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
  end
  if Controller then
    self.CreatedPageControllerMap[PageInfo.Name] = Controller
    return Controller
  end
  local WidgetInfo = self:FindDynamicWidgetInfo(PageInfo.WidgetName)
  local UILoader = _SP.UIManager and _SP.UIManager.UILoader
  if nil == WidgetInfo or nil == UILoader or nil == UILoader.CreateDynamicControllerFromExistingUserWidget then
    _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_Main:EnsurePageController missing config page=%s widget=%s", tostring(PageInfo.Name), tostring(PageInfo.WidgetName)))
    return nil
  end
  local ControllerID = UILoader:CreateDynamicControllerFromExistingUserWidget(Widget, self.ParentSubModule, self.ControllerID, WidgetInfo, -1, WidgetInfo.WidgetNameInWidgetTree)
  if nil == ControllerID or ControllerID <= 0 then
    _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_Main:EnsurePageController create failed page=%s", tostring(PageInfo.Name)))
    return nil
  end
  Controller = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == Controller then
    _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_Main:EnsurePageController controller nil page=%s id=%s", tostring(PageInfo.Name), tostring(ControllerID)))
    return nil
  end
  if nil == Controller.WidgetBP then
    Controller.WidgetBP = Widget
  end
  if Controller.OnInitialize_ControllerBase then
    Controller:OnInitialize_ControllerBase()
  end
  self.CreatedPageControllerMap[PageInfo.Name] = Controller
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo create nested controller page=%s controllerId=%s", tostring(PageInfo.Name), tostring(ControllerID))
  return Controller
end

function c_UMG_BattleTutorialInfo_Main:RefreshPage(PageInfo)
  if nil == PageInfo or PageInfo.OwnController == false or nil == self.WidgetBP or nil == self.ViewModel then
    return
  end
  local Widget = self.WidgetBP[PageInfo.WidgetName]
  if nil == Widget then
    return
  end
  local Controller = self:EnsurePageController(PageInfo, Widget)
  if nil == Controller then
    return
  end
  if PageInfo.Name == "Media" then
    self:ShowMediaPage(Controller)
  elseif Controller.Refresh then
    Controller:Refresh()
  end
end

function c_UMG_BattleTutorialInfo_Main:LogNestedControllers()
  if self.NestedControllerLogged then
    return
  end
  self.NestedControllerLogged = true
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local PageByName = Config and Config.PageByName
  if nil == PageByName or nil == self.WidgetBP then
    return
  end
  for PageName, Page in pairs(PageByName) do
    local Widget = Page and self.WidgetBP[Page.WidgetName]
    if Page and Page.OwnController == false then
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo nested page=%s widgetNil=%s", tostring(PageName), tostring(nil == Widget))
    else
      local Controller
      if Widget and self.ViewModel then
        Controller = self.ViewModel:GetWidgetLuaObjectByUserWidget(Widget)
      end
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo nested page=%s widgetNil=%s controllerNil=%s", tostring(PageName), tostring(nil == Widget), tostring(nil == Controller))
    end
  end
end

function c_UMG_BattleTutorialInfo_Main:GetCurrentPageName()
  local UISystem = self:GetUISystem()
  local TabIndex = UISystem and UISystem:GetCurrentTab()
  local TabList = self:GetTabList()
  local TabInfo = TabList and TabIndex and TabList[TabIndex]
  return TabInfo and TabInfo.Page or nil
end

function c_UMG_BattleTutorialInfo_Main:OnRightStickScroll(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  local PageName = self:GetCurrentPageName()
  local Controller, ListWidget
  if "MoveList" == PageName then
    Controller = self.CreatedPageControllerMap and self.CreatedPageControllerMap.MoveList
    ListWidget = Controller and Controller.WidgetBP and Controller.WidgetBP.UniFallView_Move
  elseif "ElementAbnormal" == PageName then
    Controller = self.CreatedPageControllerMap and self.CreatedPageControllerMap.ElementAbnormal
    ListWidget = Controller and Controller.WidgetBP and Controller.WidgetBP.Element_Entry
  else
    return false
  end
  if nil == ListWidget or nil == ListWidget.GetScrollOffset or nil == ListWidget.SetScrollOffset then
    if not self.RightStickListMissingLogged then
      self.RightStickListMissingLogged = true
      _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo right stick list missing page=%s", tostring(PageName))
    end
    return true
  end
  local AxisY = 0
  if UIInputEvent.AxisValue then
    AxisY = UIInputEvent.AxisValue.Y or 0
  end
  if math.abs(AxisY) < RightStickDeadZone then
    return true
  end
  local Current = ListWidget:GetScrollOffset()
  if type(Current) ~= "number" then
    return true
  end
  local Next = Current - AxisY * RightStickScrollSpeed
  if Next < 0 then
    Next = 0
  end
  if ListWidget.GetScrollOffsetOfEnd then
    local MaxOffset = ListWidget:GetScrollOffsetOfEnd()
    if type(MaxOffset) == "number" and Next > MaxOffset then
      Next = MaxOffset
    end
  end
  ListWidget:SetScrollOffset(Next)
  if not self.RightStickScrollLogged then
    self.RightStickScrollLogged = true
    _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo right stick page=%s axisY=%s offset=%s next=%s", tostring(PageName), tostring(AxisY), tostring(Current), tostring(Next))
  end
  return true
end

function c_UMG_BattleTutorialInfo_Main:OnEnemyDpad(bIsTrigger, Step)
  if not bIsTrigger then
    return false
  end
  if self:GetCurrentPageName() ~= "EnemyInfo" then
    return false
  end
  local Controller = self.CreatedPageControllerMap and self.CreatedPageControllerMap.EnemyInfo
  if nil == Controller or nil == Controller.SelectAdjacentEnemy then
    return false
  end
  return Controller:SelectAdjacentEnemy(Step) == true
end

function c_UMG_BattleTutorialInfo_Main:IsEnemyTabFocused()
  if self:GetCurrentPageName() ~= "EnemyInfo" then
    return false
  end
  local UIManager = _SP.UIManager and _SP.UIManager.UIManager
  local NavigationManager = UIManager and UIManager.NavigationManager
  if nil == NavigationManager or nil == NavigationManager.GetCurrentFocusWidget then
    return false
  end
  local Widget = NavigationManager:GetCurrentFocusWidget()
  if nil == Widget or nil == Widget.GetName then
    return false
  end
  return Widget:GetName() == "Btn_Mail"
end

function c_UMG_BattleTutorialInfo_Main:TryEnterEnemyInfoFromTab(bIsTrigger, UIInputEvent)
  if not bIsTrigger or nil == UIInputEvent then
    self.EnemyNavStickRight = false
    return false
  end
  local NavKey = UIInputEvent.NavInputKey
  local NavEnum = UE.EUINavigationInputKey
  if nil == NavEnum or NavKey ~= NavEnum.LThumbstick_Right then
    self.EnemyNavStickRight = false
    return false
  end
  if not self:IsEnemyTabFocused() then
    self:ResetEnemyNavStickRight()
    return false
  end
  if self.EnemyNavStickRight then
    return false
  end
  local Switcher = self.WidgetBP and self.WidgetBP.SW_Content
  local PageWidget = self.WidgetBP and self.WidgetBP.UMG_BattleTutorialInfo_EnemyInfo
  if nil == Switcher or nil == _SP.UIManager or nil == _SP.UIManager.SwitchFocus then
    return false
  end
  if PageWidget and _SP.UIManager.SetCurrentNavigationChild then
    _SP.UIManager:SetCurrentNavigationChild(Switcher, PageWidget, true)
  end
  self.EnemyNavStickRight = true
  _SP.Logger.Log("[DEBUG-LOG] BattleTutorialInfo enemy nav enter")
  _SP.UIManager:SwitchFocus(Switcher, true, true)
  return true
end

function c_UMG_BattleTutorialInfo_Main:ResetEnemyNavStickRight()
  self.EnemyNavStickRight = false
end

function c_UMG_BattleTutorialInfo_Main:ScheduleEnemyFocusSelect(UIInputEvent)
  if nil == UIInputEvent or self:GetCurrentPageName() ~= "EnemyInfo" then
    return
  end
  local NavKey = UIInputEvent.NavInputKey
  local NavEnum = UE.EUINavigationInputKey
  if nil == NavEnum then
    return
  end
  if NavKey ~= NavEnum.LThumbstick_Left and NavKey ~= NavEnum.LThumbstick_Right then
    return
  end
  local Controller = self.CreatedPageControllerMap and self.CreatedPageControllerMap.EnemyInfo
  if Controller and Controller.ScheduleSyncSelectToFocus then
    Controller:ScheduleSyncSelectToFocus()
  end
end

function c_UMG_BattleTutorialInfo_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if nil == UIInputEvent or nil == _SP.DataManager or nil == _SP.DataManager.DataEnumTypeConfig then
    return false
  end
  local LogicKey = _SP.DataManager.DataEnumTypeConfig.InputLogicKey
  local Key = UIInputEvent.InputLogicKey
  if Key == LogicKey.LK_Gamepad_RightAxis then
    return self:OnRightStickScroll(bIsTrigger, UIInputEvent)
  end
  if Key == LogicKey.LK_Move then
    if self:TryEnterEnemyInfoFromTab(bIsTrigger, UIInputEvent) then
      return true
    end
    self:ScheduleEnemyFocusSelect(UIInputEvent)
    return false
  end
  if Key == LogicKey.LK_Gamepad_D_Left then
    return self:OnEnemyDpad(bIsTrigger, -1)
  end
  if Key == LogicKey.LK_Gamepad_D_Right then
    return self:OnEnemyDpad(bIsTrigger, 1)
  end
  if Key ~= LogicKey.LK_Gamepad_View then
    return false
  end
  local UISystem = self:GetUISystem()
  local TabIndex = UISystem and UISystem:GetCurrentTab()
  local TabList = self:GetTabList()
  local TabInfo = TabList and TabIndex and TabList[TabIndex]
  if nil == TabInfo or TabInfo.Page ~= "ElementAbnormal" then
    return false
  end
  local Controller = self.CreatedPageControllerMap and self.CreatedPageControllerMap.ElementAbnormal
  if nil == Controller or nil == Controller.OnKeyHappened_UIManager then
    return false
  end
  return Controller:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent) == true
end

function c_UMG_BattleTutorialInfo_Main:ShowMediaPage(Controller)
  if Controller.SetPageList == nil or nil == Controller.ShowPage then
    return
  end
  self:EnsureMediaPagination(Controller)
  self:CloseMediaPlayback()
  local UISystem = self:GetUISystem()
  local PageList = {}
  local bMock = false
  if UISystem then
    PageList, bMock = UISystem:GetMediaPageList()
  end
  if nil == PageList then
    PageList = {}
  end
  self:BindMediaPageShown(Controller)
  Controller:SetPageList(PageList, false, false)
  if #PageList > 0 then
    Controller:ShowPage(0)
  end
  self:HideMediaEntryText(Controller)
  if bMock then
    local TabIndex = UISystem and UISystem:GetCurrentTab() or nil
    local TabList = self:GetTabList()
    local TabInfo = TabList and TabIndex and TabList[TabIndex]
    if TabInfo and type(TabInfo.TextID) == "number" and TabInfo.TextID > 0 then
      Controller:SetWidgetLuaBindingLocalizedText("Txt_Title_Text", TabInfo.TextID)
    end
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo media show tab=%s pages=%s mock=%s", tostring(UISystem and UISystem:GetCurrentTab() or nil), tostring(#PageList), tostring(true == bMock))
end

function c_UMG_BattleTutorialInfo_Main:HideMediaEntryText(MediaController)
  if nil == MediaController or nil == MediaController.SetWidgetLuaBindingValue then
    return
  end
  MediaController:SetWidgetLuaBindingValue("Txt_Left_Visibility", UE.ESlateVisibility.Collapsed)
  MediaController:SetWidgetLuaBindingValue("Txt_Right_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BattleTutorialInfo_Main:EnsureMediaPagination(MediaController)
  local PointWidget = MediaController.WidgetBP and MediaController.WidgetBP.List_Point
  if nil == PointWidget or nil == self.ViewModel then
    return
  end
  local PointController = self.ViewModel:GetWidgetLuaObjectByUserWidget(PointWidget)
  if nil == PointController then
    PointController = self:CreatePaginationController(MediaController, PointWidget)
  end
  if nil == PointController then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:EnsureMediaPagination controller nil")
    return
  end
  MediaController.PaginationController = PointController
  local bWasShown = PointController.bIsShow == true
  if true ~= bWasShown and PointController.OnShow_ControllerBase then
    PointController:OnShow_ControllerBase()
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo pagination ready controllerId=%s wasShown=%s", tostring(PointController.ControllerID), tostring(bWasShown))
end

function c_UMG_BattleTutorialInfo_Main:CreatePaginationController(MediaController, PointWidget)
  local Config = self.ParentSubModule and self.ParentSubModule.SubModuleConfig
  local RuntimeWidgetInfo = Config and Config.RuntimeWidgetInfo
  local WidgetInfo = RuntimeWidgetInfo and RuntimeWidgetInfo.PaginationIndicator
  local UILoader = _SP.UIManager and _SP.UIManager.UILoader
  if nil == WidgetInfo then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:CreatePaginationController widget info nil")
    return nil
  end
  if nil == UILoader or nil == UILoader.CreateDynamicControllerFromExistingUserWidget then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:CreatePaginationController UILoader nil")
    return nil
  end
  local ControllerID = UILoader:CreateDynamicControllerFromExistingUserWidget(PointWidget, self.ParentSubModule, MediaController.ControllerID, WidgetInfo, -1, WidgetInfo.WidgetNameInWidgetTree)
  if nil == ControllerID or ControllerID <= 0 then
    _SP.Logger.LogWarn(string.format("c_UMG_BattleTutorialInfo_Main:CreatePaginationController create failed id=%s", tostring(ControllerID)))
    return nil
  end
  local PointController = self.ViewModel:GetWidgetLuaObjectByID(ControllerID)
  if nil == PointController then
    return nil
  end
  if nil == PointController.WidgetBP then
    PointController.WidgetBP = PointWidget
  end
  if PointController.OnInitialize_ControllerBase then
    PointController:OnInitialize_ControllerBase()
  end
  _SP.Logger.LogFormat("[DEBUG-LOG] BattleTutorialInfo create pagination controllerId=%s", tostring(ControllerID))
  return PointController
end

function c_UMG_BattleTutorialInfo_Main:CloseMediaPlayback()
  local ControllerMap = self.CreatedPageControllerMap
  local Controller = ControllerMap and ControllerMap.Media
  local Movie = Controller and Controller.WidgetBP and Controller.WidgetBP.Movie
  if Movie and Movie.Close then
    Movie:Close()
  end
end

function c_UMG_BattleTutorialInfo_Main:ForwardMoveListEntry(FunctionName, Index, Widget)
  local MoveController = self.CreatedPageControllerMap and self.CreatedPageControllerMap.MoveList
  if MoveController and MoveController[FunctionName] then
    MoveController[FunctionName](MoveController, nil, Index, Widget)
  end
end

function c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryInitialized(Index, Widget)
  self:ForwardMoveListEntry("OnMoveEntryInitialized", Index, Widget)
end

function c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnEntryReleased(Index, Widget)
  self:ForwardMoveListEntry("OnMoveEntryReleased", Index, Widget)
end

function c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_BattleTutorialInfo_MoveList_UniFallView_Move_BP_OnListInitFinished()
  local MoveController = self.CreatedPageControllerMap and self.CreatedPageControllerMap.MoveList
  if MoveController and MoveController.FillMoveEntries then
    MoveController:FillMoveEntries()
  end
end

function c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local WidgetInfo = self.WidgetInfo
  local SystemFunctionType = WidgetInfo and WidgetInfo.SystemFunctionType
  if nil == SystemFunctionType or nil == _SP.SystemFunctionController then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent SystemFunctionType nil")
    return
  end
  local ActiveSwitcherHandle = _SP.SystemFunctionController:GetActiveSwitcherHandle(SystemFunctionType)
  if nil == ActiveSwitcherHandle or nil == ActiveSwitcherHandle.OnSystemExit then
    _SP.Logger.LogWarn("c_UMG_BattleTutorialInfo_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent ActiveSwitcherHandle nil")
    return
  end
  ActiveSwitcherHandle:OnSystemExit("CloseButton")
end

return c_UMG_BattleTutorialInfo_Main
