local c_UMG_DetectiveGuideUI_AbyssPanel_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  self.WidgetBinding.Switcher_Content_ActiveWidgetIndex = 0
  self.WidgetHandleMap = {}
  self.EntryControllerList = {}
  self.WidgetBPHandleList = {}
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryInitialized, self, self.OnEntryInitialized_Tab)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_AbyssEntrance.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_Tab.BP_OnEntryReleased, self, self.OnEntryReleased_Tab)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.List_AbyssEntrance.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_AbyssEntrance.BP_OnListInitFinished, self, self.OnListInitFinished)
  self.WidgetBPHandleList[#self.WidgetBPHandleList + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Tab.BP_OnListInitFinished, self, self.OnTabInitFinished)
  self.AbyssSystem = self:GetSubModuleSystem("DetectiveGuideAbyss")
  self.AbyssSystem.Delegate_InitDataFinish:Bind(self, self.OnInitDataFinish)
  self.CurSelectTabIndex = -1
  self.Timer_RefreshCountdown = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_RefreshCountdown:Bind(self, self.RefreshCountdown)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TabRedDotRegisterIDMap = {}
  self.AbyssRedDotRegisterIDMap = {}
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnUnInitialize()
  for index, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.WidgetHandleMap) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  self.WidgetHandleMap = {}
  self.AbyssSystem.Delegate_InitDataFinish:UnBind()
  self:ClearEntryController()
  self:UnRegisterAllRedDotWidgets()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:UnRegisterAllRedDotWidgets()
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

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnShow()
  self.bIsTabLoadedFinish = false
  self.WidgetBP.List_Tab:BP_ResetItems(#self.TabIDList)
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnHidden()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  self.Timer_RefreshCountdown:Reset()
  self:ClearEntryController()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnCoreTick(DeltaTime)
  self.Timer_RefreshCountdown:TickEvent(DeltaTime)
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnInitDataFinish()
  self.TabIDList = self.AbyssSystem:GetAbyssTabIDList()
  self.TabInfoMap = self.AbyssSystem:GetAbyssTabInfoMap()
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnAbyssTabSelected(InTabID, AbyssID)
  self.CurAbyssIDList = self.AbyssSystem:GetCurAbyssIDList()
  local TabIndex = self:GetTabIndexByTabID(InTabID)
  local PrevSelectedIndex = self.CurSelectTabIndex
  self.CurSelectTabIndex = TabIndex
  if self.bIsTabLoadedFinish then
    local PrevWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
    self:SetTabSelectedUI(PrevWidget, false, true)
    local CurWidget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(self.CurSelectTabIndex - 1)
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

function c_UMG_DetectiveGuideUI_AbyssPanel_New:GetTabIndexByTabID(InTabID)
  for index, TabID in pairs(self.TabIDList) do
    if TabID == InTabID then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:ClearEntryController()
  for _, EntryController in pairs(self.EntryControllerList) do
    EntryController:OnDestruct()
  end
  self.EntryControllerList = {}
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:RefreshUniFallViewData()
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

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnEntryInitialized_Tab(DelegateID, index, Widget)
  self.WidgetHandleMap[index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Tab.OnClicked, self, self.OnButtonClicked_Tab, index)
  local TabID = self.TabIDList[index + 1]
  local TabConfig = self.TabInfoMap[TabID].AbyssTabConfig
  self.AbyssSystem:LoadIcon(TabConfig.TabIcon, self, self.OnTadIconLoadedFinish, index)
  Widget.Txt_Name:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabName))
  Widget.Txt_Desc:SetText(_SP.MultiLanguageManager:GetLanguageTransData(TabConfig.TabDesc))
  if self.RedDotUIModule then
    self.TabRedDotRegisterIDMap[index + 1] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_TabID, Widget.UMG_Common_RedDot, TabID)
  end
  if self.CurSelectTabIndex and index + 1 == self.CurSelectTabIndex then
    self:SetTabSelectedUI(Widget, true)
  else
    self:SetTabSelectedUI(Widget, false)
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnEntryReleased_Tab(DelegateID, Index)
  if self.WidgetHandleMap[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.WidgetHandleMap[Index])
    self.WidgetHandleMap[Index] = nil
  end
  if self.RedDotUIModule and self.TabRedDotRegisterIDMap[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.TabRedDotRegisterIDMap[Index])
    self.TabRedDotRegisterIDMap[Index] = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:SetTabSelectedUI(Widget, bIsSelected, bPlayAnimation)
  if not Widget then
    return
  end
  if bIsSelected then
    Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget:StopAnimation(Widget.Select_Out)
    Widget:PlayAnimation(Widget.Select_In)
    if Widget.SelectIcon then
      local Color = Widget.SelectIcon:Get(2):ToLinearColor()
      Widget.Img_Icon:SetColorAndOpacity(Color)
    end
  else
    if Widget.SelectIcon then
      local Color = Widget.SelectIcon:Get(1):ToLinearColor()
      Widget.Img_Icon:SetColorAndOpacity(Color)
    end
    if bPlayAnimation then
      Widget:StopAnimation(Widget.Select_In)
      Widget:PlayAnimation(Widget.Select_Out)
    else
      Widget.Panel_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnTadIconLoadedFinish(Texture, Index)
  if not Texture then
    return
  end
  local Widget = self.WidgetBP.List_Tab:GetEntryWidgetFromItem(Index)
  if Widget then
    Widget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnEntryInitialized(DelegateID, index, Widget)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP(Widget)
    if self.RedDotUIModule then
      local AbyssID = EntryController.AbyssID
      self.AbyssRedDotRegisterIDMap[index + 1] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Abyss_AbyssID, Widget.Btn_Transport.UMG_Common_RedDot, AbyssID)
    end
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnEntryReleased(DelegateID, index)
  local EntryController = self.EntryControllerList[index + 1]
  if EntryController then
    EntryController:SetWidgetBP()
  end
  if self.RedDotUIModule and self.AbyssRedDotRegisterIDMap[index + 1] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.AbyssRedDotRegisterIDMap[index + 1])
    self.AbyssRedDotRegisterIDMap[index + 1] = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnListInitFinished(DelegateID)
  if self.ScrollWidgetIndex then
    local UniFallView = self:GetCurActiveUniFallView()
    UniFallView:BP_ScrollItemIntoView(self.ScrollWidgetIndex)
    self.ScrollWidgetIndex = nil
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnTabInitFinished(DelegateID)
  self.bIsTabLoadedFinish = true
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OnButtonClicked_Tab(DelegateID, Index)
  if Index + 1 ~= self.CurSelectTabIndex then
    self.AbyssSystem:SelectTabByID(self.TabIDList[Index + 1])
  end
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:OpenRewardItemTip(AbyssID, RewardIndex)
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

function c_UMG_DetectiveGuideUI_AbyssPanel_New:GetCurActiveUniFallView()
  return self.WidgetBP.List_AbyssEntrance
end

function c_UMG_DetectiveGuideUI_AbyssPanel_New:RefreshCountdown()
  if self:GetCurActiveUniFallView() == self.WidgetBP.List_AbyssEntrance then
    for _, EntryController in pairs(self.EntryControllerList) do
      if EntryController.RefreshCountdown then
        EntryController:RefreshCountdown()
      end
    end
  end
end

return c_UMG_DetectiveGuideUI_AbyssPanel_New
