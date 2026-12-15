local c_UMG_DetectiveGuideUI_MainPanel_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = ""
  self.WidgetBinding.UMG_Common_Top_WBP_Common_Title_Txt_System_Text = ""
  self.WidgetHandleMap = {}
  self.ImageHandleList = {}
  self.WidgetBPHandleList = {}
  self.TabSelectIndex = 1
  self.RedDotHandleMap = {}
  self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  self.TabBindHandles = {
    Items = {}
  }
  self.DetectiveGuideSystem = self:GetSubModuleSystem("DetectiveGuide")
  self.DetectiveGuideSystem:Bind_Delegate_OnSelectSystemFunctionType(self, self.OnSelectSystemFunctionType)
  self.DetectiveGuideSystem:Bind_Delegate_InitDataFinish(self, self.OnInitDataFinish)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1010100005)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Left_Txt_Key_Text", 1000001005)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_Right_Txt_Key_Text", 1000001006)
  self:BindTabUniFallViewEvent()
  self.OnTabSelected = _SP.DeclarationUtil.LuaDelegate()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RedDotUIModule = _SP.ModuleManager:GetSubModule("RedDotUI")
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnUnInitialize()
  self.DetectiveGuideSystem:UnBind_Delegate_OnSelectSystemFunctionType()
  self.DetectiveGuideSystem:UnBind_Delegate_InitDataFinish()
  for index, Handle in pairs(self.WidgetBPHandleList) do
    _SP.DelegateEntry:UnRegisterCppDelegate(Handle)
  end
  self.WidgetBPHandleList = {}
  for _, Handle in pairs(self.ImageHandleList) do
    _SP.UIManager.UIItemBPManager:ReleaseShowItemLoad(Handle)
  end
  self.ImageHandleList = {}
  for _, HandleList in pairs(self.WidgetHandleMap) do
    for _, Handle in pairs(HandleList) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.WidgetHandleMap = {}
  if self.OnTabSelected ~= nil then
    self.OnTabSelected:UnBind()
  end
  if nil ~= self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, RedDotHandle in pairs(self.RedDotHandleMap) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
  end
  self.RedDotHandleMap = {}
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnShow()
  self:AddTabList()
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnHide_ControllerBase()
  local btoHide = self.bIsShow == true
  if btoHide then
    self.bIsShow = false
    _SP.UIManager:OnWidgetClosed(self.ControllerID)
    self:OnHidden()
    self:PlayCommonStateAnimation("Common_Out")
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnHidden()
  self:RemoveTabList()
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnInitDataFinish()
  self.SystemFunctionTypeList = self.DetectiveGuideSystem:GetSystemFunctionTypeList()
  self.IconPathList = {}
  self.RedDotInfoList = {}
  for _, SystemFunctionType in pairs(self.SystemFunctionTypeList) do
    local Config = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_DetectiveGuideUI_SystemTable, SystemFunctionType)
    self.IconPathList[#self.IconPathList + 1] = Config.TabIconPath
    local RedDotInfo = {}
    RedDotInfo.RedDotConfigType = Config.RedDotEnum
    self.RedDotInfoList[#self.RedDotInfoList + 1] = RedDotInfo
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:BindTabUniFallViewEvent()
  self:UnBindTabUniFallViewEvent()
  self.TabBindHandles.Initialized = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TopTab.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.TabBindHandles.Released = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView_TopTab.BP_OnEntryReleased, self, self.OnEntryReleased)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:UnBindTabUniFallViewEvent()
  if not self.TabBindHandles or next(self.TabBindHandles) == nil then
    return
  end
  self.TabBindHandles.Items = self.TabBindHandles.Items or {}
  for _, v in pairs(self.TabBindHandles.Items) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  self.TabBindHandles.Items = {}
  if self.TabBindHandles.Initialized then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabBindHandles.Initialized)
  end
  self.TabBindHandles.Initialized = nil
  if self.TabBindHandles.Released then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.TabBindHandles.Released)
  end
  self.TabBindHandles.Released = nil
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnEntryInitialized(DeleID, Index, Widget)
  Index = Index + 1
  if not self.SystemFunctionTypeList then
    _SP.Logger.LogError("c_UMG_DetectiveGuideUI_MainPanel_V2:OnEntryInitialized() SystemFunctionTypeList is nil, retry OnInitDataFinish")
    self:OnInitDataFinish()
    if not self.SystemFunctionTypeList then
      return
    end
  end
  local SystemFunctionType = self.SystemFunctionTypeList[Index]
  local SystemConfig = self.DetectiveGuideSystem:GetSystemFunctionTypeConfig(SystemFunctionType)
  if SystemConfig then
    Widget.Text_TabNoSel:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(SystemConfig.TransID)))
    Widget.Text_TabSel:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(SystemConfig.TransID)))
  end
  if self.TabBindHandles.Items[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBindHandles.Items[Index])
    self.TabBindHandles.Items[Index] = nil
  end
  self.TabBindHandles.Items[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnTabItemClicked, Index)
  self:SetTabSelected(Widget, self.TabSelectIndex == Index)
  if self.IconPathList and self.IconPathList[Index] then
    self.IconLoader:LoadIcon(self.IconPathList[Index], self, self.OnLoadTabIcon, Index)
  else
    _SP.Logger.LogError("c_UMG_DetectiveGuideUI_MainPanel_V2:OnEntryInitialized() itemFilterData.TabIcon is nil ")
  end
  if self.RedDotUIModule and self.RedDotInfoList[Index] then
    local RedDotInfo = self.RedDotInfoList[Index]
    if RedDotInfo and RedDotInfo.RedDotConfigType then
      self.RedDotHandleMap[Index] = self.RedDotUIModule:RegisterRedDotWidget(RedDotInfo.RedDotConfigType, Widget.UMG_Common_RedDot, RedDotInfo.DynamicID)
    end
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnEntryReleased(DeleID, Index, Widget)
  Index = Index + 1
  if self.TabBindHandles.Items[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabBindHandles.Items[Index])
    self.TabBindHandles.Items[Index] = nil
  end
  if self.RedDotUIModule then
    local RedDotHandle = self.RedDotHandleMap[Index]
    if RedDotHandle then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotHandle)
    end
    self.RedDotHandleMap[Index] = nil
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnLoadTabIcon(Image, Index)
  local widget = self.WidgetBP.UniFallView_TopTab:GetEntryWidgetFromItem(Index - 1)
  if Image and widget then
    widget.Img_TabIconSel:SetBrushFromTexture(Image)
    widget.Img_TabIconNoSel:SetBrushFromTexture(Image)
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnTabItemClicked(DeleID, Index)
  if self.TabSelectIndex == Index then
    return
  end
  self:JumpToTabUseIndex(Index)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:JumpToTabUseIndex(Index)
  self.WidgetBP.UniFallView_TopTab:BP_SetSelectedItem(Index)
  local PrevSelectedIndex = self.TabSelectIndex
  local PrevWidget = self.WidgetBP.UniFallView_TopTab:GetEntryWidgetFromItem(PrevSelectedIndex - 1)
  if PrevWidget then
    self:SetTabSelected(PrevWidget, false)
  end
  self.TabSelectIndex = Index
  local Widget = self.WidgetBP.UniFallView_TopTab:GetEntryWidgetFromItem(self.TabSelectIndex - 1)
  if not Widget then
    self.WidgetBP.UniFallView_TopTab:BP_ScrollItemIntoTop(Index - 1)
    Widget = self.WidgetBP.UniFallView_TopTab:GetEntryWidgetFromItem(self.TabSelectIndex - 1)
  end
  if Widget then
    self:SetTabSelected(Widget, true)
  end
  self.OnTabSelected:ExecuteIfBind(self.TabSelectIndex)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:SetTabIconList(BaseSelect)
  if not self.IconPathList then
    _SP.Logger.LogError("c_UMG_DetectiveGuideUI_MainPanel_V2:SetTabIconList() IconPathList is nil, OnInitDataFinish may not be called")
    return
  end
  self.TabSelectIndex = BaseSelect or 1
  self.WidgetBP.UniFallView_TopTab:BP_SetListItems(#self.IconPathList)
  if BaseSelect then
    self.OnTabSelected:ExecuteIfBind(self.TabSelectIndex)
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:SelectTabByIndex(NewSelect)
  NewSelect = NewSelect or 1
  self:JumpToTabUseIndex(math.max(1, math.min(NewSelect, #self.IconPathList)))
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:PrevTab()
  local index = math.max(1, self.TabSelectIndex - 1)
  self:SimulateClickTab(index)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:NextTab()
  local index = math.min(#self.IconPathList, self.TabSelectIndex + 1)
  self:SimulateClickTab(index)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:SimulateClickTab(index)
  if self.WidgetBP.UniFallView_TopTab then
    self.WidgetBP.UniFallView_TopTab:BP_ScrollItemIntoView(index - 1)
    local Widget = self.WidgetBP.UniFallView_TopTab:GetEntryWidgetFromItem(index - 1)
    if Widget and Widget.Btn_Click and Widget.Btn_Click.OnClicked then
      Widget.Btn_Click.OnClicked:Broadcast()
    end
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnSelectSystemFunctionType(SystemFunctionType)
  local index = self:GetIndexBySystemFunctionType(SystemFunctionType)
  if index < 0 then
    return
  end
  self:UpdateCurrencyList()
  local SystemConfig = self.DetectiveGuideSystem:GetSystemFunctionTypeConfig(SystemFunctionType)
  if SystemConfig then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", SystemConfig.TransID)
  end
  index = index or 1
  self:JumpToTabUseIndex(math.max(1, math.min(index, #self.IconPathList)))
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:GetIndexBySystemFunctionType(SystemFunctionType)
  for index, value in ipairs(self.SystemFunctionTypeList) do
    if value == SystemFunctionType then
      return index
    end
  end
  return -1
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:AddTabList()
  self.OnTabSelected:Bind(self, self.OnTabSelectedFunc)
  local index = self:GetIndexBySystemFunctionType(self.DetectiveGuideSystem:GetCurShownSystemFunctionType())
  self:SetTabIconList(index)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:RemoveTabList()
  self.OnTabSelected:UnBind()
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnTabSelectedFunc(TabIndex)
  local SystemFunctionType = self.SystemFunctionTypeList[TabIndex]
  self.DetectiveGuideSystem:SetCurShownSystemFunctionType(SystemFunctionType)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:SetTabSelected(Widget, IsSelected)
  if Widget then
    Widget:WBPSetSelect(IsSelected)
  end
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local currentSystemFunctionType = self.DetectiveGuideSystem:GetCurShownSystemFunctionType()
  local isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
  if not self.DailyActivityModule then
    self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
  end
  if isDailyActivityTab and self.DailyActivityModule then
    self.DailyActivityModule:TrackDailyMission("button", "3")
  end
  self.ParentSubModule:TryExitSystem()
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:UpdateCurrencyList()
  local CurrencyController = self.ViewModel:GetWidgetLuaObject("UMG_Common_TopInfo_Group")
  if not CurrencyController then
    return
  end
  local CurFeatureKey = self.DetectiveGuideSystem:GetCurFeatureKey()
  CurrencyController:SetFeatureKey(CurFeatureKey)
  local CurrencyInfoList = self.DetectiveGuideSystem:GetCurCurrencyListInfoList()
  CurrencyController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:AddContentToMainPanel(InWidget, ControllerID)
  if not InWidget then
    _SP.Logger.LogWarn("c_UMG_DetectiveGuideUI_MainPanel_V2:AddContentToMainPanel() InWidget is nil")
    return
  end
  self.WidgetBP.Slot_Main:ClearChildren()
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_Main, self.WidgetBP, self.ControllerID, InWidget, ControllerID)
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnExitKeyExecute()
  self.bExitFromKey = true
  local currentSystemFunctionType = self.DetectiveGuideSystem:GetCurShownSystemFunctionType()
  local isDailyActivityTab = currentSystemFunctionType == _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.DailyActivity
  if isDailyActivityTab then
    if not self.DailyActivityModule then
      self.DailyActivityModule = self:GetOtherSubModule("DetectiveGuideDailyActivity")
    end
    if self.DailyActivityModule then
      self.DailyActivityModule:TrackDailyMission("button", "4")
    end
  end
  _SP.AudioUtil.PlayAudioAt2DSync(14012)
  self.ParentSubModule:TryExitSystem()
  return true
end

function c_UMG_DetectiveGuideUI_MainPanel_V2:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if not bIsTrigger then
    return false
  end
  if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LB then
    local index = math.max(1, self.TabSelectIndex - 1)
    self:SimulateClickTab(index)
    return true
  elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RB then
    local index = math.min(#self.IconPathList, self.TabSelectIndex + 1)
    self:SimulateClickTab(index)
    return true
  end
  return false
end

return c_UMG_DetectiveGuideUI_MainPanel_V2
