local lt_BigMonthCard_MotiveIconList = {}

function lt_BigMonthCard_MotiveIconList:OnConstruct(ViewModel, ParentController, WidgetBP)
  self.WidgetBP = WidgetBP
  self.ViewModel = ViewModel
  self.MotiveIconList = WidgetBP.UniFallView_HeadList
  self.ParentController = ParentController
  self.IconLoader = _SP.UIManager:CreateIconLoader("lt_BigMonthCard_MotiveIconList")
  self.UISystem = self.ParentController:GetSubModuleSystem("System")
  self.WidgetBP.UMG_Common_Btn_CircleL:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:InitListHandle()
end

function lt_BigMonthCard_MotiveIconList:OnDestruct()
  self:UnBindAllMotiveIconEvents()
  self:UnInitListHandle()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.UISystem:ClearCurrCheckMotiveID()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function lt_BigMonthCard_MotiveIconList:RefreshMotiveIconList()
  self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
  if self.MotiveIconList then
    self.MotiveIconList:BP_SetListItems(_SP.SPUtil.CountTableNum(PreviewMotiveIDList))
  end
end

function lt_BigMonthCard_MotiveIconList:InitListHandle()
  if self.MotiveIconList then
    self.MotiveIconListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MotiveIconList.BP_OnEntryInitialized, self, self.OnMotiveIconListInitialized)
    self.MotiveIconListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.MotiveIconList.BP_OnEntryReleased, self, self.OnMotiveIconListReleased)
  end
  self.MotiveIconListBindEvents = {}
end

function lt_BigMonthCard_MotiveIconList:UnInitListHandle()
  if self.MotiveIconListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveIconListInitHandle)
    self.MotiveIconListInitHandle = nil
  end
  if self.MotiveIconListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MotiveIconListReleaseHandle)
    self.MotiveIconListReleaseHandle = nil
  end
  self:UnBindAllMotiveIconEvents()
end

function lt_BigMonthCard_MotiveIconList:OnMotiveIconListInitialized(DelegateID, Index, Widget)
  local IconIndex = Index + 1
  local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
  local MotiveID = PreviewMotiveIDList[IconIndex]
  local CurrMotiveID = self.UISystem:GetCurrCheckMotiveID()
  if not MotiveID then
    _SP.Logger.LogWarn("lt_BigMonthCard_MotiveIconList OnMotiveIconListInitialized \229\138\168\230\156\186\229\155\190\230\160\135\229\136\151\232\161\168\229\136\157\229\167\139\229\140\150\230\137\190\228\184\141\229\136\176\229\175\185\229\186\148\229\138\168\230\156\186ID\239\188\140\229\136\151\232\161\168\231\180\162\229\188\149\228\184\186:%s", Index)
    return
  end
  local IconPath = self.UISystem:GetMotiveIconPath(MotiveID)
  if not IconPath or "" == IconPath then
    _SP.Logger.LogWarn("lt_BigMonthCard_MotiveIconList OnMotiveIconListInitialized \229\138\168\230\156\186\229\136\151\232\161\168\229\136\157\229\167\139\229\140\150\239\188\140\230\137\190\228\184\141\229\136\176ID\229\175\185\229\186\148\229\155\190\230\160\135\232\181\132\230\186\144\232\183\175\229\190\132\239\188\140\229\138\168\230\156\186ID\228\184\186:%s", MotiveID)
    return
  end
  Widget.Icon_Head:SetVisibility(UE.ESlateVisibility.Hidden)
  _SP.Logger.LogFormat("lt_BigMonthCard_MotiveIconList OnMotiveIconListInitialized: IconIndex=%s, MotiveID=%s", tostring(IconIndex), tostring(MotiveID))
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Icon_Head)
  local MotiveCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MotiveTable, MotiveID)
  if MotiveCfg then
    Widget:WBPSetState(MotiveCfg.Rare)
  end
  Widget:WBPSetSelect(MotiveID == CurrMotiveID)
  self:BindMotiveIconEvents(IconIndex, Widget)
end

function lt_BigMonthCard_MotiveIconList:OnMotiveIconListReleased(DelegateID, Index, Widget)
  self:UnBindMotiveIconEvents(Index + 1)
end

function lt_BigMonthCard_MotiveIconList:BindMotiveIconEvents(IconIndex, Widget)
  self:UnBindMotiveIconEvents(IconIndex)
  self.MotiveIconListBindEvents[IconIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Select.OnClicked, self, self.OnMotiveIconClicked, IconIndex)
  }
end

function lt_BigMonthCard_MotiveIconList:UnBindMotiveIconEvents(IconIndex)
  local BindEvent = self.MotiveIconListBindEvents[IconIndex]
  if BindEvent then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.MotiveIconListBindEvents[IconIndex] = nil
end

function lt_BigMonthCard_MotiveIconList:UnBindAllMotiveIconEvents()
  for IconIndex, BindEvent in pairs(self.MotiveIconListBindEvents) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(BindEvent.OnClicked)
  end
  self.MotiveIconListBindEvents = {}
end

function lt_BigMonthCard_MotiveIconList:OnMotiveIconClicked(DelegateID, IconIndex, bForce)
  local PreviewMotiveIDList = self.UISystem:GetPreviewMotiveIDList()
  local CurrMotiveID = self.UISystem:GetCurrCheckMotiveID()
  local TargetMotiveID = PreviewMotiveIDList[IconIndex]
  if not TargetMotiveID then
    _SP.Logger.LogWarn("lt_BigMonthCard_MotiveIconList OnMotiveIconClicked \229\138\168\230\156\186\229\155\190\230\160\135\231\130\185\229\135\187\229\155\158\232\176\131\230\137\190\228\184\141\229\136\176\231\155\174\230\160\135\229\138\168\230\156\186ID, \229\155\190\230\160\135\231\180\162\229\188\149\228\184\186:%s", IconIndex)
    return
  end
  if CurrMotiveID == TargetMotiveID and not bForce then
    _SP.Logger.LogFormat("lt_BigMonthCard_MotiveIconList OnMotiveIconClicked \229\189\147\229\137\141\231\130\185\229\135\187\229\138\168\230\156\186\229\155\190\230\160\135\231\180\162\229\188\149\228\184\142\228\184\138\228\184\128\230\172\161\231\155\184\229\144\140")
    return
  end
  self:RefreshSelectedState(TargetMotiveID)
  self.UISystem:BroadcastSwitchMotiveEvent(TargetMotiveID)
end

function lt_BigMonthCard_MotiveIconList:RefreshSelectedState(TargetMotiveID)
  local CurrMotiveID = self.UISystem:GetCurrCheckMotiveID()
  local CurrMotiveIconIndex, TargetMotiveIconIndex = self.UISystem:GetCheckMotiveIconIndex(CurrMotiveID), self.UISystem:GetCheckMotiveIconIndex(TargetMotiveID)
  local CurrMotiveIconWidget = self.MotiveIconList:GetEntryWidgetFromItem(CurrMotiveIconIndex - 1)
  local TargetMotiveIconWidget = self.MotiveIconList:GetEntryWidgetFromItem(TargetMotiveIconIndex - 1)
  _SP.Logger.LogFormat("lt_BigMonthCard_MotiveIconList RefreshSelectedState: CurrMotiveID=%s, TargetMotiveID=%s, CurrIndex=%s, TargetIndex=%s, CurrWidgetExist=%s, TargetWidgetExist=%s", tostring(CurrMotiveID), tostring(TargetMotiveID), tostring(CurrMotiveIconIndex), tostring(TargetMotiveIconIndex), tostring(nil ~= CurrMotiveIconWidget), tostring(nil ~= TargetMotiveIconWidget))
  if CurrMotiveIconWidget then
    CurrMotiveIconWidget:WBPSetSelect(false)
  end
  if TargetMotiveIconWidget then
    TargetMotiveIconWidget:WBPSetSelect(true)
  end
  self.UISystem:SetCurrCheckMotiveID(TargetMotiveID)
end

function lt_BigMonthCard_MotiveIconList:UpdateDefaultState()
  local DefaultMotiveID = self.UISystem:GetDefaultMotiveID()
  if DefaultMotiveID then
    self:RefreshSelectedState(DefaultMotiveID)
  end
end

function lt_BigMonthCard_MotiveIconList:OnLoadIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
    Widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

return lt_BigMonthCard_MotiveIconList
