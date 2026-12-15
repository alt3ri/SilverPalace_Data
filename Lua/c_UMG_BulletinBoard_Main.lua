local c_UMG_BulletinBoard_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BulletinBoard_Main:OnInitialize()
  self.NeedLoadedAssetNum = 2
  self.RemainFrame = -1
  self.RemainInitFrame = -1
  self.SelectSubTabIndex = 0
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  self:OnDeviceChanged(CurInputDeviceType)
  self.OnDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnDeviceChanged)
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.LastOperations = nil
  self.ListInitHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.SubFallView.BP_OnListInitFinished, self, self.OnSubFallViewInit)
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.MainTabRedDotWidgetRegisterIdList = {}
  self.SubTabRedDotWidgetRegisterIdList = {}
  self.WidgetBP.HandleKey_LB:SetText("<img id=\"Gamepad_LeftShoulder\"/>")
  self.WidgetBP.HandleKey_RB:SetText("<img id=\"Gamepad_RightShoulder\"/>")
end

function c_UMG_BulletinBoard_Main:OnUnInitialize()
  _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnDeviceChangedHandle)
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.CoreTickHandle)
  self.CoreTickHandle = nil
  if self.ListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListInitHandle)
  end
  self.ListInitHandle = nil
end

function c_UMG_BulletinBoard_Main:OnDeviceChanged(Device)
  local DeviceType = Device
  if 2 == DeviceType then
    self.WidgetBP.HandleKey_LB:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.HandleKey_RB:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Close:SetVisibility(UE.ESlateVisibility.Collapsed)
    local SelectWidget = self.WidgetBP.SubFallView:GetEntryWidgetFromItem(self.SelectSubTabIndex)
    if SelectWidget then
      SelectWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      SelectWidget.Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    self:SetOperationByScroll()
  else
    self.WidgetBP.HandleKey_LB:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.HandleKey_RB:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Close:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local SelectWidget = self.WidgetBP.SubFallView:GetEntryWidgetFromItem(self.SelectSubTabIndex)
    if SelectWidget then
      SelectWidget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      SelectWidget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_BulletinBoard_Main:OnSubFallViewInit()
  self.RemainInitFrame = 1
end

function c_UMG_BulletinBoard_Main:SetOperationByNextTick()
  self.RemainFrame = 1
end

function c_UMG_BulletinBoard_Main:SetOperationByScroll()
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    return
  end
  local OperationListGamepad = {
    {DescID = 1000012122}
  }
  local HasLink = false
  if self.WidgetBP.RichText:ContainsHyperLink() then
    table.insert(OperationListGamepad, 1, {DescID = 1000012121})
    HasLink = true
  end
  local CanScroll = false
  if self.WidgetBP.ScrollBox_Content:GetScrollOffsetOfEnd() > 0 then
    table.insert(OperationListGamepad, 1, {DescID = 1011100009})
    CanScroll = true
  end
  self.WidgetBP.SubFallView:BP_SetSelectedItem(self.SelectSubTabIndex)
  local NextContextID = 0
  if HasLink and CanScroll then
    NextContextID = 3
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 3, false, false)
  elseif HasLink then
    NextContextID = 1
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 1, false, false)
  elseif CanScroll then
    NextContextID = 2
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 2, false, false)
  else
    NextContextID = 0
    _SP.UIManager:SetNavigationContextId(self.WidgetBP, 0, false, false)
  end
  _SP.Logger.Log("NextContextID " .. NextContextID)
end

function c_UMG_BulletinBoard_Main:OnMainTabContainerInitialized(DeleID, Index, Widget, SubFallView)
  if Index == self.SelectMainTabIndex then
    Widget:PlayAnimation(Widget.Anim_Tab_Panel_Select)
  else
    Widget:PlayAnimation(Widget.Anim_Tab_Panel_UnSelect)
  end
  local LuaIndex = Index + 1
  if self.MainWidgetHandlers.Click[Widget] == nil then
    self.MainWidgetHandlers.Click[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Tab.OnClicked, self, self.OnMainBtnClicked, Widget)
  end
  if self.MainTabTable[LuaIndex] then
    if 1 == LuaIndex then
      self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("NoticeType", 1011100002)
      Widget.Text_Tab:SetText(self.ViewModel.NoticeType)
    else
      self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("NoticeType", 1011100001)
      Widget.Text_Tab:SetText(self.ViewModel.NoticeType)
    end
  end
  if 0 == Index then
    Widget:PlayAnimation(Widget.Anim_Tab_Panel_Select)
    self.SelectMainTabIndex = Index
    local SubBtnDatas = self.SubTabTable[LuaIndex]
    self.SelectSubTabIndex = 0
    self.WidgetBP.SubFallView:BP_ResetItems(#SubBtnDatas)
    local SubBtnData = self.SubTabTable[self.SelectMainTabIndex + 1][1]
    if SubBtnData then
      self.WidgetBP.RichText:SetText(SubBtnData.context)
      self:DeActiveSelectedRedDot()
    else
      self.WidgetBP.RichText:SetText("")
    end
    self:SetOperationByNextTick()
  end
  if self.RedDotUIModule then
    if self.MainTabRedDotWidgetRegisterIdList[LuaIndex] then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.MainTabRedDotWidgetRegisterIdList[LuaIndex])
    end
    self.MainTabRedDotWidgetRegisterIdList[LuaIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab, Widget.UMG_Common_RedDot, LuaIndex)
  end
end

function c_UMG_BulletinBoard_Main:OnMainBtnClicked(DeleID, Widget)
  local Index = self.WidgetBP.UniFallView_MainTab:GetWidgetIndex(Widget)
  local LuaIndex = Index + 1
  if self.SelectMainTabIndex ~= Index then
    self:UpdateDatas()
    Widget:StopAllAnimations()
    Widget:PlayAnimation(Widget.Anim_Tab_Panel_Select)
    local SelectWidget = self.WidgetBP.UniFallView_MainTab:GetEntryWidgetFromItem(self.SelectMainTabIndex)
    if SelectWidget then
      SelectWidget:StopAllAnimations()
      SelectWidget:PlayAnimation(SelectWidget.Anim_Tab_Panel_UnSelect)
    end
    self.SelectMainTabIndex = Index
    local SubBtnDatas = self.SubTabTable[LuaIndex]
    self.SelectSubTabIndex = 0
    self.WidgetBP.SubFallView:BP_ResetItems(#SubBtnDatas)
    self.WidgetBP.SubFallView:ScrollToTop()
    self.WidgetBP.SubFallView:BP_SetSelectedItem(0)
    self.WidgetBP.UniFallView_MainTab:BP_SetSelectedItem(Index)
    local SubBtnData = self.SubTabTable[self.SelectMainTabIndex + 1][1]
    if SubBtnData then
      self.WidgetBP.RichText:SetText(SubBtnData.context)
      self:DeActiveSelectedRedDot()
    else
      self.WidgetBP.RichText:SetText("")
    end
    self:SetOperationByNextTick()
    self.WidgetBP.ScrollBox_Content:SetSPScrollOffset(0)
  end
end

function c_UMG_BulletinBoard_Main:OnSubTabContainerInitialized(DeleID, Index, Widget)
  Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  if Index == self.SelectSubTabIndex then
    local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    if 2 ~= CurInputDeviceType then
      Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  else
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local LuaIndex = Index + 1
  if self.SubWidgetHandlers.Click[Widget] == nil then
    self.SubWidgetHandlers.Click[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnClicked, self, self.OnSubBtnClicked, Widget)
    self.SubWidgetHandlers.Press[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnPressed, self, self.OnSubBtnPressed, Widget)
    self.SubWidgetHandlers.Release[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnReleased, self, self.OnSubBtnReleased, Widget)
    self.SubWidgetHandlers.Hover[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnHovered, self, self.OnSubBtnHovered, Widget)
    self.SubWidgetHandlers.UnHover[Widget] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Event.OnUnhovered, self, self.OnSubBtnUnHovered, Widget)
  end
  if self.SubTabTable[self.SelectMainTabIndex + 1] and self.SubTabTable[self.SelectMainTabIndex + 1][LuaIndex] then
    Widget.TextBlock_Name:SetText(self.SubTabTable[self.SelectMainTabIndex + 1][LuaIndex].name)
    if self.RedDotUIModule then
      if self.SubTabRedDotWidgetRegisterIdList[LuaIndex] then
        self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SubTabRedDotWidgetRegisterIdList[LuaIndex])
      end
      self.SubTabRedDotWidgetRegisterIdList[LuaIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item, Widget.UMG_Common_RedDot, self.SubTabTable[self.SelectMainTabIndex + 1][LuaIndex].notice_id)
    end
  end
end

function c_UMG_BulletinBoard_Main:OnSubBtnPressed(DeleID, Widget)
  local Index = self.WidgetBP.SubFallView:GetWidgetIndex(Widget)
  if Index == self.SelectSubTabIndex then
    return
  end
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    local Text = Widget.TextBlock_Name:GetText()
    _SP.Logger.Log("OnSubBtnPressed ," .. Text)
    Widget:PlayAnimation(Widget.BtnSwitch_Click)
  end
end

function c_UMG_BulletinBoard_Main:OnSubBtnReleased(DeleID, Widget)
  local Index = self.WidgetBP.SubFallView:GetWidgetIndex(Widget)
  if Index == self.SelectSubTabIndex then
    return
  end
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 ~= CurInputDeviceType then
    local Text = Widget.TextBlock_Name:GetText()
    _SP.Logger.Log("OnSubBtnReleased ," .. Text)
    Widget:PlayAnimation(Widget.BtnSwitch_Click, 0, 1, UE.EUMGSequencePlayMode.Reverse)
  end
end

function c_UMG_BulletinBoard_Main:OnSubBtnClicked(DeleID, Widget)
  local Index = self.WidgetBP.SubFallView:GetWidgetIndex(Widget)
  if self.SelectSubTabIndex ~= Index and -1 ~= Index then
    local SubBtnData = self.SubTabTable[self.SelectMainTabIndex + 1][Index + 1]
    if nil == SubBtnData then
      return
    end
    self:DeActiveRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item, SubBtnData.notice_id)
    self.WidgetBP.RichText:SetText(SubBtnData.context)
    self:SetOperationByNextTick()
    local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
    if 2 ~= CurInputDeviceType then
      Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    local SelectWidget = self.WidgetBP.SubFallView:GetEntryWidgetFromItem(self.SelectSubTabIndex)
    if SelectWidget then
      SelectWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
    end
    self.SelectSubTabIndex = Index
    self.WidgetBP.ScrollBox_Content:SetSPScrollOffset(0)
  else
  end
end

function c_UMG_BulletinBoard_Main:OnSubBtnHovered(DeleID, Widget)
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == CurInputDeviceType then
    Widget.Focus:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    local Index = self.WidgetBP.SubFallView:GetWidgetIndex(Widget)
    if self.SelectSubTabIndex ~= Index and -1 ~= Index then
      local SubBtnData = self.SubTabTable[self.SelectMainTabIndex + 1][Index + 1]
      if nil == SubBtnData then
        return
      end
      self:DeActiveRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item, SubBtnData.notice_id)
      self.WidgetBP.RichText:SetText(SubBtnData.context)
      self:SetOperationByNextTick()
      local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
      if 2 ~= CurInputDeviceType then
        Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
      local SelectWidget = self.WidgetBP.SubFallView:GetEntryWidgetFromItem(self.SelectSubTabIndex)
      if SelectWidget then
        SelectWidget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
        SelectWidget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
      self.SelectSubTabIndex = Index
      self.WidgetBP.ScrollBox_Content:SetSPScrollOffset(0)
    end
  elseif 1 == CurInputDeviceType then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BulletinBoard_Main:OnSubBtnUnHovered(DeleID, Widget)
  local Index = self.WidgetBP.SubFallView:GetWidgetIndex(Widget)
  if Index ~= self.SelectSubTabIndex then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local CurInputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
  if 2 == CurInputDeviceType then
    Widget.Image_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BulletinBoard_Main:OnHyperLinkHovered(DeleID, Content)
  self.WidgetBP.ScrollBox_Content:ScrollHyperLinkIntoView(self.WidgetBP.RichText, UE.EDescendantScrollDestination.IntoView)
end

function c_UMG_BulletinBoard_Main:OnKeyHappened_UIManager_Top(bIsPressed, InputLogicKey, StackIndex, RootIndex, MoveVec)
  if not bIsPressed then
    return false
  end
  if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    if 0 ~= self.SelectMainTabIndex then
      _SP.UIManager:ReArriveCurrentNavigationView()
      local LeftMainWidget = self.WidgetBP.UniFallView_MainTab:GetEntryWidgetFromItem(0)
      self:OnMainBtnClicked(0, LeftMainWidget)
      if self.NavToRichText and self.NavToRichText == true then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.SubFallView, 0)
        self.NavToRichText = false
      end
      return true
    end
  elseif InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    if 1 ~= self.SelectMainTabIndex then
      _SP.UIManager:ReArriveCurrentNavigationView()
      local RightMainWidget = self.WidgetBP.UniFallView_MainTab:GetEntryWidgetFromItem(1)
      self:OnMainBtnClicked(0, RightMainWidget)
      if self.NavToRichText and self.NavToRichText == true then
        _SP.UIManager:SetNextNavigationTo(self.WidgetBP.SubFallView, 0)
        self.NavToRichText = false
      end
      return true
    end
  elseif InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
    if self.NavToRichText and self.NavToRichText == true then
      _SP.UIManager:SetNextNavigationTo(self.WidgetBP.SubFallView, self.SelectSubTabIndex)
      self.NavToRichText = false
    else
      self.bExitFromKey = true
      self:Button_Quit_OnButtonClicked()
    end
    return true
  elseif InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    self.bExitFromKey = true
    self:Button_Quit_OnButtonClicked()
  end
  if InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
    local EndOffset = self.WidgetBP.ScrollBox_Content:GetSPScrollOffsetOfEnd()
    local CurOffset = self.WidgetBP.ScrollBox_Content:GetSPScrollOffset()
    
    local function clamp(value, min, max)
      return math.min(math.max(value, min), max)
    end
    
    local TarOffset = clamp(CurOffset - MoveVec.Y, 0, EndOffset)
    self.WidgetBP.ScrollBox_Content:SetSPScrollOffset(TarOffset)
    return true
  end
end

function c_UMG_BulletinBoard_Main:OnShow()
  self.WidgetBP.RichText:SetText("")
  self:SetOperationByNextTick()
  self.WidgetBP.SubFallView:ScrollToTop()
  self.WidgetBP.ScrollBox_Content:SetSPScrollOffset(0)
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
    _SP.SPUtil.ShowMouseCursor(true, "UMG_BulletinBoard_Main")
  end
  self.SelectMainTabIndex = -1
  self.SelectSubTabIndex = 0
  self.MainWidgetHandlers = {
    Click = {}
  }
  self.SubWidgetHandlers = {
    Click = {},
    Hover = {},
    UnHover = {},
    Press = {},
    Release = {}
  }
  self.RetBtnHandlers = {}
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_MainTab.BP_OnEntryInitialized, self, self.OnMainTabContainerInitialized, self.WidgetBP.SubFallView)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.SubFallView.BP_OnEntryInitialized, self, self.OnSubTabContainerInitialized)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.SubFallView.BP_OnEntryReleased, self, self.OnSubFallViewReleased)
  self.RetBtnHandlers[#self.RetBtnHandlers + 1] = _SP.DelegateEntry:RegisterCPPDelegate_String(self.WidgetBP.RichText.OnHyperLinkHovered, self, self.OnHyperLinkHovered)
  self.MainTabTable = self.WidgetTable.maintab
  self.SubTabTable = {}
  for i = 1, #self.MainTabTable do
    self.SubTabTable[i] = self.MainTabTable[i].subtab
  end
  self.WidgetBP.UniFallView_MainTab:BP_SetListItems(#self.MainTabTable)
  self:AddRedDotMultilayer()
end

function c_UMG_BulletinBoard_Main:OnHidden()
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
    _SP.SPUtil.ShowMouseCursor(false, "UMG_BulletinBoard_Main")
  end
  if self.LoadAssetHandlers then
    for i = 1, #self.LoadAssetHandlers do
      _SP.LoadManager:ReleaseLoadHandle(self.LoadAssetHandlers[i])
    end
    self.LoadAssetHandlers = {}
  end
  for i = 1, #self.RetBtnHandlers do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RetBtnHandlers[i])
  end
  self.RetBtnHandlers = {}
  for k, v in pairs(self.SubWidgetHandlers.Click) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for k, v in pairs(self.SubWidgetHandlers.Hover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for k, v in pairs(self.SubWidgetHandlers.UnHover) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for k, v in pairs(self.SubWidgetHandlers.Press) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for k, v in pairs(self.SubWidgetHandlers.Release) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.SubWidgetHandlers.Click = {}
  self.SubWidgetHandlers.Hover = {}
  self.SubWidgetHandlers.UnHover = {}
  self.SubWidgetHandlers.Press = {}
  self.SubWidgetHandlers.Release = {}
  for k, v in pairs(self.MainWidgetHandlers.Click) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.MainWidgetHandlers.Click = {}
  self.AnnounceMainTabIcon = {}
  self.LoadedAssetNum = 0
  self:UnRegisterAllRedDotWidget()
  self:DeActiveSelectedRedDot()
end

function c_UMG_BulletinBoard_Main:OnSubFallViewReleased(DelID, Index, Widget)
  if self.SubWidgetHandlers.Click[Widget] ~= nil then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubWidgetHandlers.Click[Widget])
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubWidgetHandlers.Press[Widget])
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubWidgetHandlers.Release[Widget])
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubWidgetHandlers.Hover[Widget])
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.SubWidgetHandlers.UnHover[Widget])
    self.SubWidgetHandlers.Click[Widget] = nil
    self.SubWidgetHandlers.Press[Widget] = nil
    self.SubWidgetHandlers.Release[Widget] = nil
    self.SubWidgetHandlers.Hover[Widget] = nil
    self.SubWidgetHandlers.UnHover[Widget] = nil
  end
  if self.RedDotUIModule then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.SubTabRedDotWidgetRegisterIdList[Index + 1])
  end
end

function c_UMG_BulletinBoard_Main:UpdateDatas()
  local AnnounceDataModule = self:GetOtherSubModule("AnnounceData")
  if not AnnounceDataModule then
    return
  end
  local WidgetTable = AnnounceDataModule:GetWidgetTable()
  self.WidgetTable = WidgetTable
  self.MainTabTable = self.WidgetTable.maintab
  self.SubTabTable = {}
  for i = 1, #self.MainTabTable do
    self.SubTabTable[i] = self.MainTabTable[i].subtab
  end
end

function c_UMG_BulletinBoard_Main:OpenPanel()
  self.ParentSubModule:OpenWidget("UMG_BulletinBoard_Main")
end

function c_UMG_BulletinBoard_Main:GeneratePanel(WidgetTable)
  self.WidgetTable = WidgetTable
  self.AnnounceMainTabIcon = {}
  self.LoadedAssetNum = 0
  self:OpenPanel()
end

function c_UMG_BulletinBoard_Main:Button_Quit_OnButtonClicked()
  _SP.TrackSystem:ActiveAppLifecycleTrack({}, 164)
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  if MainModuleType == _SP.CommonDefine.ModuleType.LoginV1 then
    if self.WidgetBP.Common_In and self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Common_In) then
      self.WidgetBP:SetAnimationCurrentTime(self.WidgetBP.Common_In, self.WidgetBP.Common_In:GetEndTime())
      self.CommonInEnd = false
      self.DelayFrame = 0
    else
      self.ParentSubModule:CloseWidget("UMG_BulletinBoard_Main")
    end
  else
    self.ParentSubModule:Exit()
  end
end

function c_UMG_BulletinBoard_Main:AddRedDotMultilayer()
  if not self.RedDotUIModule then
    return
  end
  for Index, SubDataList in pairs(self.SubTabTable) do
    for SubIndex, SubData in pairs(SubDataList) do
      local NoticeId = SubData.notice_id
      local DynamicInfo = {
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab,
          DynamicId = Index
        },
        {
          RedDotConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item,
          DynamicId = NoticeId
        }
      }
      self.RedDotUIModule:AddMultiLayerDynamicRedDotNode(DynamicInfo)
    end
  end
end

function c_UMG_BulletinBoard_Main:DeActiveSelectedRedDot()
  if not self.SubTabTable[self.SelectMainTabIndex + 1] then
    return
  end
  local SubBtnData = self.SubTabTable[self.SelectMainTabIndex + 1][self.SelectSubTabIndex + 1]
  if nil == SubBtnData then
    return
  end
  self:DeActiveRedDot(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Announcement_Tab_Item, SubBtnData.notice_id)
end

function c_UMG_BulletinBoard_Main:DeActiveRedDot(Enum, DynamicId)
  if self.RedDotUIModule then
    self.RedDotUIModule:SetRedDotActive(Enum, DynamicId, false)
  end
  local AnnounceDataModule = self:GetOtherSubModule("AnnounceData")
  if not AnnounceDataModule then
    return
  end
  AnnounceDataModule:GetSubModuleSystem("NoticeSystem"):SetLastNoticeIDTableData(DynamicId, "UnRed")
  AnnounceDataModule:GetSubModuleSystem("NoticeSystem"):SaveNoticeIDTable()
end

function c_UMG_BulletinBoard_Main:UnRegisterAllRedDotWidget()
  if self.RedDotUIModule then
    for _, RegisterId in pairs(self.SubTabRedDotWidgetRegisterIdList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
    end
    self.SubTabRedDotWidgetRegisterIdList = {}
    for _, RegisterId in pairs(self.MainTabRedDotWidgetRegisterIdList) do
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterId)
    end
    self.MainTabRedDotWidgetRegisterIdList = {}
  end
end

function c_UMG_BulletinBoard_Main:OnCoreTick(DeltaTime)
  if self.CommonInEnd ~= nil and nil ~= self.DelayFrame and self.CommonInEnd == false then
    self.DelayFrame = self.DelayFrame + 1
    if self.DelayFrame >= 2 then
      self.DelayFrame = 0
      self.ParentSubModule:CloseWidget("UMG_BulletinBoard_Main")
      self.CommonInEnd = true
    end
  end
  if 0 == self.RemainFrame then
    self:SetOperationByScroll()
    self.RemainFrame = self.RemainFrame - 1
  elseif self.RemainFrame > 0 then
    self.RemainFrame = self.RemainFrame - 1
  end
  if 0 == self.RemainInitFrame then
    _SP.UIManager:SwitchFocus(self.WidgetBP.SubFallView)
    self.RemainInitFrame = self.RemainInitFrame - 1
  elseif self.RemainInitFrame > 0 then
    self.RemainInitFrame = self.RemainInitFrame - 1
  end
end

return c_UMG_BulletinBoard_Main
