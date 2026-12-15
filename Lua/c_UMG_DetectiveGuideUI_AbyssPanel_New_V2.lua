local c_UMG_DetectiveGuideUI_AbyssPanel_New_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.WidgetHandleMap = {}
  self.EntryControllerList = {}
  self.WidgetBPHandleList = {}
  self.WidgetBPTabHandleList = {}
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Abyss.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_Abyss.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UniFallView_Abyss.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.AbyssSystem = self:GetSubModuleSystem("DetectiveGuideAbyss")
  self.AbyssSystem.Delegate_InitDataFinish:Bind(self, self.OnInitDataFinish)
  self.CurSelectTabIndex = -1
  self.Timer_RefreshCountdown = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_RefreshCountdown:Bind(self, self.RefreshCountdown)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TabRedDotRegisterIDMap = {}
  self.AbyssRedDotRegisterIDMap = {}
  self.AbyssSystem.Delegate_OnTabSelected:Bind(self, self.OnAbyssTabSelected)
  self.bIsTabLoadedFinish = false
  self.InitTabID = nil
  self.InitAbyssID = nil
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnUnInitialize()
  for _, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self.AbyssSystem.Delegate_InitDataFinish:UnBind()
  self.AbyssSystem.Delegate_OnTabSelected:UnBind()
  self:ClearEntryController()
  self:UnRegisterAllRedDotWidgets()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:UnRegisterAllRedDotWidgets()
  if self.RedDotUIModule then
    for _, RegisterID in pairs(self.TabRedDotRegisterIDMap) do
      if RegisterID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      end
    end
    self.TabRedDotRegisterIDMap = {}
    for _, RegisterID in pairs(self.AbyssRedDotRegisterIDMap) do
      if RegisterID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      end
    end
    self.AbyssRedDotRegisterIDMap = {}
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnShow()
  self.bIsTabLoadedFinish = false
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  for _, Handle in pairs(self.WidgetBPTabHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPTabHandleList = {}
  self.Timer_RefreshCountdown:Reset()
  self:ClearEntryController()
  self.TabWidget = nil
  if self.RedDotUIModule then
    for _, RegisterID in pairs(self.TabRedDotRegisterIDMap) do
      if RegisterID then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
      end
    end
    self.TabRedDotRegisterIDMap = {}
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:InitializeTab(Widget)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryInitialized, self, self.OnEntryInitialized_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(Widget.BP_OnEntryReleased, self, self.OnEntryReleased_Tab)
  self.WidgetBPTabHandleList[#self.WidgetBPTabHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.BP_OnListInitFinished, self, self.OnTabInitFinished)
  local Temp = {}
  for i = 1, #self.TabIDList do
    table.insert(Temp, 0)
  end
  Widget:SetEntryList(Temp)
  self.TabWidget = Widget
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnCoreTick(DeltaTime)
  self.Timer_RefreshCountdown:TickEvent(DeltaTime)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnInitDataFinish()
  self.TabIDList = self.AbyssSystem:GetAbyssTabIDList()
  self.TabInfoMap = self.AbyssSystem:GetAbyssTabInfoMap()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnAbyssTabSelected(InTabID, AbyssID)
  if not self.bIsTabLoadedFinish then
    self.InitTabID = InTabID
    self.InitAbyssID = AbyssID
    return
  end
  self.CurAbyssIDList = self.AbyssSystem:GetCurAbyssIDList()
  local TabIndex = self:GetTabIndexByTabID(InTabID)
  local PrevSelectedIndex = self.CurSelectTabIndex
  self.CurSelectTabIndex = TabIndex
  if self.bIsTabLoadedFinish and self.TabWidget then
    local PrevWidget = self.TabWidget:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
    self:SetTabSelectedUI(PrevWidget, false, true)
    local CurWidget = self.TabWidget:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
    self:SetTabSelectedUI(CurWidget, true, true)
  end
  if AbyssID then
    for index, TempAbyssID in pairs(self.CurAbyssIDList) do
      if TempAbyssID == AbyssID then
        self.ScrollWidgetIndex = index - 1
        break
      end
    end
  end
  self:RefreshUniFallViewData()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:GetTabIndexByTabID(InTabID)
  for index, TabID in pairs(self.TabIDList) do
    if TabID == InTabID then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:ClearEntryController()
  for _, EntryController in pairs(self.EntryControllerList) do
    EntryController:OnDestruct()
  end
  self.EntryControllerList = {}
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:RefreshUniFallViewData()
  self:ClearEntryController()
  local CurActiveUniFallView = self:GetCurActiveUniFallView()
  local EntryControllerClassPath = self.ParentSubModule.SubModuleConfig.EntryControllerLuaPath.AbyssEntrance
  for _, AbyssID in pairs(self.CurAbyssIDList) do
    local EntryController = _SP.MakeClass(EntryControllerClassPath).New(self, AbyssID)
    self.EntryControllerList[#self.EntryControllerList + 1] = EntryController
  end
  self.Timer_RefreshCountdown:Start(true, 1)
  CurActiveUniFallView:BP_ResetItems(#self.EntryControllerList)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnEntryInitialized_Tab(DelegateID, index, Widget)
  self.WidgetHandleMap[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnButtonClicked_Tab, index)
  local TabID = self.TabIDList[index + 1]
  local TabConfig = self.TabInfoMap[TabID].AbyssTabConfig
  Widget.Text_NameSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  Widget.Text_NameNoSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  Widget.Text_DetailSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabDesc))
  Widget.Text_DetailNoSel:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabDesc))
  if self.RedDotUIModule then
    self.TabRedDotRegisterIDMap[index + 1] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_TabID, Widget.UMG_Common_RedDot, TabID)
  end
  if self.CurSelectTabIndex and index + 1 == self.CurSelectTabIndex then
    self:SetTabSelectedUI(Widget, true)
  else
    self:SetTabSelectedUI(Widget, false)
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnEntryReleased_Tab(DelegateID, Index)
  if self.WidgetHandleMap[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WidgetHandleMap[Index])
    self.WidgetHandleMap[Index] = nil
  end
  if self.RedDotUIModule and self.TabRedDotRegisterIDMap[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegisterIDMap[Index])
    self.TabRedDotRegisterIDMap[Index] = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:SetTabSelectedUI(Widget, bIsSelected, bPlayAnimation)
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Panel_NoSel:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Panel_Sel:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_NoSel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnEntryInitialized(DelegateID, index, Widget)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP(Widget)
    local args = {
      WidgetBP = Widget,
      AnimationName = "List_In",
      LuaObject = self,
      AnimationParams = {
        PlayMode = UE.EUMGSequencePlayMode.Forward
      }
    }
    self:PlayUserWidgetAnimation(args)
    if self.RedDotUIModule then
      local AbyssID = EntryController.AbyssID
      self.AbyssRedDotRegisterIDMap[index + 1] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssID, Widget.UMG_Common_RedDot, AbyssID)
    end
    if EntryController.bShowCountdown then
      Widget.VX_Red:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.VX_Red:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnEntryReleased(DelegateID, index)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP()
  end
  if self.RedDotUIModule and self.AbyssRedDotRegisterIDMap[index + 1] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.AbyssRedDotRegisterIDMap[index + 1])
    self.AbyssRedDotRegisterIDMap[index + 1] = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnListInitFinished(DelegateID)
  if self.ScrollWidgetIndex then
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoView(self.ScrollWidgetIndex)
    self.ScrollWidgetIndex = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnTabInitFinished(DelegateID)
  self.bIsTabLoadedFinish = true
  self:OnAbyssTabSelected(self.InitTabID, self.InitAbyssID)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OnButtonClicked_Tab(DelegateID, Index)
  if Index + 1 ~= self.CurSelectTabIndex then
    self.AbyssSystem:SelectTabByID(self.TabIDList[Index + 1])
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:OpenRewardItemTip(AbyssID, RewardIndex)
  if not AbyssID then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_AbyssPanel_New : Popup is nil")
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_AbyssPanel_New : PopupSystem is nil")
    return
  end
  local RewardInfoList = self.AbyssSystem:GetRewardInfoListByAbyssID(AbyssID)
  local RewardIDList = {}
  for _, value in pairs(RewardInfoList) do
    RewardIDList[#RewardIDList + 1] = value.ItemID
  end
  local args = {
    ItemListIds = RewardIDList,
    CurClickIndex = RewardIndex or 1
  }
  PopupSystem:OnShowPropsTips(args, "DetectGuide_Abyss")
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:GetCurActiveUniFallView()
  return self.WidgetBP.UniFallView_Abyss
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New_V2:RefreshCountdown()
  if self:GetCurActiveUniFallView() == self.WidgetBP.UniFallView_Abyss then
    for _, EntryController in pairs(self.EntryControllerList) do
      if EntryController.RefreshCountdown then
        EntryController:RefreshCountdown()
      end
    end
  end
end

return c_UMG_DetectiveGuideUI_AbyssPanel_New_V2
