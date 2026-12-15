local c_UMG_AttributeList_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AttributeList_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.MainSystem = self.ParentSubModule:GetSubModuleSystem("DisplayList")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.EntryInitHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.CustomView_Attr.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.EntryReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Attr.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.EntryFinishHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView_Attr.BP_OnListInitFinished, self, self.OnEntryFinished)
  self:ResetParam()
end

function c_UMG_AttributeList_Main:OnUnInitialize()
  if self.EntryInitHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryInitHandle)
    self.EntryInitHandle = nil
  end
  if self.EntryReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.EntryReleasedHandle)
    self.EntryReleasedHandle = nil
  end
  if self.EntryFinishHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.EntryFinishHandle)
    self.EntryFinishHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for k, v in pairs(self.ShowAttrButtonBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
  for k, v in pairs(self.ShowDescButtonBinds) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
  end
end

function c_UMG_AttributeList_Main:OnShow()
  self:ResetParam()
  self:UpdateAttributeListUIInfo()
end

function c_UMG_AttributeList_Main:OnHidden()
end

function c_UMG_AttributeList_Main:ResetParam()
  self.ShowAttrStateList = {}
  self.ShowAttrButtonBinds = {}
  self.ShowDescButtonBinds = {}
  self.AttributeDataList = {}
  self.AttrIndexMapToViewIndex = {}
  self.bBuildingList = false
end

function c_UMG_AttributeList_Main:ClearButtonEvent(Index)
  Index = Index + 1
  local DelegateID = self.ShowAttrButtonBinds[Index]
  if DelegateID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
    self.ShowAttrButtonBinds[Index] = nil
  end
  DelegateID = self.ShowDescButtonBinds[Index]
  if DelegateID then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(DelegateID)
    self.ShowDescButtonBinds[Index] = nil
  end
end

local BaseAttrIconPath = "/Game/UI/Common/Atlas/Icon/Character/CharacterAttribute/"

function c_UMG_AttributeList_Main:GetAttrIconPath(Icon)
  if not Icon or "" == Icon then
    return nil
  end
  return string.format("%s%s.%s", BaseAttrIconPath, Icon, Icon)
end

function c_UMG_AttributeList_Main:OnLoadIcon(Texture, Widget)
  if not Texture or not Widget then
    return
  end
  Widget:SetBrushFromTexture(Texture)
end

function c_UMG_AttributeList_Main:UpdateAttributeListUIInfo()
  self.AttributeDataList = self.MainSystem:GetUIRowDataList()
  local CustomViewIndexList = {}
  self.FirstAttrShowBGState = {}
  self.FirstShowBg = true
  for i, AttributeData in ipairs(self.AttributeDataList) do
    local Type = AttributeData.Type or 0
    CustomViewIndexList[i] = Type
    if 1 == Type then
      self.FirstAttrShowBGState[AttributeData.Index] = self.FirstShowBg
      self.FirstShowBg = not self.FirstShowBg
    end
  end
  self.bBuildingList = true
  self.WidgetBP.CustomView_Attr:SetEntryList(CustomViewIndexList)
  for i = 1, #CustomViewIndexList do
    if CustomViewIndexList[i] > 1 then
      self.WidgetBP.CustomView_Attr:SetItemIsVisible(i - 1, false)
    end
  end
end

function c_UMG_AttributeList_Main:OnEntryInitialized(DelegateID, Index, Widget)
  local TableIndex = Index + 1
  local AttributeData = self.AttributeDataList[TableIndex]
  self.AttrIndexMapToViewIndex[AttributeData.Index] = Index
  local Data = AttributeData.Data
  if nil == Data then
    _SP.Logger.LogWarn("c_UMG_AttributeList_Main:OnEntryInitialized Data Is Nil, TableIndex :" .. TableIndex)
    return
  end
  local Type = AttributeData.Type or 0
  if 0 == Type then
    self:SetAttrGroupUIInfo(Widget, AttributeData)
  elseif 1 == Type then
    self:SetFirstAttrUIInfo(Index, Widget, AttributeData)
  elseif 2 == Type then
    self:SetSecondAttrUIInfo(Widget, AttributeData)
  elseif 3 == Type then
    self:SetThirdAttrUIInfo(Widget, AttributeData)
  end
end

function c_UMG_AttributeList_Main:OnEntryReleased(DelegateID, Index, Widget)
  self:ClearButtonEvent(Index)
  for AttrIndex, ViewIndex in pairs(self.AttrIndexMapToViewIndex) do
    if ViewIndex == Index then
      self.AttrIndexMapToViewIndex[AttrIndex] = nil
      break
    end
  end
end

function c_UMG_AttributeList_Main:OnEntryFinished()
  self.bBuildingList = false
end

function c_UMG_AttributeList_Main:SetAttrGroupUIInfo(Widget, AttributeData)
  local Data = AttributeData.Data
  local ShowName = Data.ShowName or ""
  Widget.Text_Category:SetText(ShowName)
end

function c_UMG_AttributeList_Main:CollectAllChildIndex(ChildList, OutIndexList, VisitedSet)
  VisitedSet = VisitedSet or {}
  for _, ChildData in ipairs(ChildList) do
    if not VisitedSet[ChildData] then
      VisitedSet[ChildData] = true
      table.insert(OutIndexList, ChildData.Index)
      if ChildData.Children then
        self:CollectAllChildIndex(ChildData.Children, OutIndexList, VisitedSet)
      end
    end
  end
end

function c_UMG_AttributeList_Main:SetAttrShowByIndex(Index)
  local StateItem = self.ShowAttrStateList[Index]
  if not StateItem then
    return
  end
  local Status = StateItem.Status
  local ChildrenIndexList = StateItem.ChildrenIndexList
  for _, ChildIndex in ipairs(ChildrenIndexList) do
    local ViewIndex = self.AttrIndexMapToViewIndex[ChildIndex]
    if ViewIndex then
      local ChildWidget = self.WidgetBP.CustomView_Attr:GetEntryWidgetFromItem(ViewIndex)
      if ChildWidget then
        self.WidgetBP.CustomView_Attr:SetItemIsVisible(ViewIndex, Status)
      end
    end
  end
  local EntryWidget = self.WidgetBP.CustomView_Attr:GetEntryWidgetFromItem(Index - 1)
  if EntryWidget then
    if Status then
      EntryWidget.Img_Arrow:SetRenderTransformAngle(180)
    else
      EntryWidget.Img_Arrow:SetRenderTransformAngle(0)
    end
  end
end

function c_UMG_AttributeList_Main:SetFirstAttrUIInfo(Index, Widget, AttributeData)
  if not AttributeData then
    return
  end
  Index = Index + 1
  local Data = AttributeData.Data
  local IconPath = self:GetAttrIconPath(Data.Icon)
  self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget.Img_Icon)
  local ShowBGState = self.FirstAttrShowBGState[AttributeData.Index]
  if ShowBGState then
    Widget.Img_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Img_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local ShowName = Data.ShowName or ""
  Widget.Text_Name:SetText(ShowName)
  local Desc = Data.Desc
  if Desc then
    Widget.Button_Tips:SetVisibility(UE.ESlateVisibility.Visible)
    if self.ShowDescButtonBinds[Index] == nil then
      self.ShowDescButtonBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Tips.Btn_ClickArea.OnClicked, self, self.OnClickedShowAttrDesc, Index, Data)
    end
  else
    Widget.Button_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local BaseValue = Data.BaseValue
  if BaseValue then
    Widget.Text_BaseValue:SetText(BaseValue)
    Widget.Text_BaseValue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Text_BaseValue:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("c_UMG_AttributeList_Main:SetFirstAttrUIInfo BaseValue Is Nil, ArributeIndex :" .. Data.Index)
  end
  local ExtraValue = Data.ExtraValue
  if ExtraValue then
    Widget.Text_ExtraValue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_ExtraValue:SetText("+" .. ExtraValue)
  else
    Widget.Text_ExtraValue:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local Children = AttributeData.Children or {}
  local ChildLength = #Children
  if ChildLength > 0 then
    Widget.Img_Arrow:SetVisibility(UE.ESlateVisibility.Visible)
    if not self.ShowAttrStateList[Index] then
      local ChildrenIndexList = {}
      if AttributeData.Children then
        self:CollectAllChildIndex(AttributeData.Children, ChildrenIndexList)
      end
      self.ShowAttrStateList[Index] = {Status = false, ChildrenIndexList = ChildrenIndexList}
    end
    if nil == self.ShowAttrButtonBinds[Index] then
      self.ShowAttrButtonBinds[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnClickedShowAttrList, Index)
    end
    if self.ShowAttrStateList[Index].Status then
      Widget.Img_Arrow:SetRenderTransformAngle(180)
    else
      Widget.Img_Arrow:SetRenderTransformAngle(0)
    end
    Widget:WBPSetDisableNotHit(false)
  else
    Widget.Img_Arrow:SetVisibility(UE.ESlateVisibility.Hidden)
    Widget:WBPSetDisableNotHit(true)
  end
  if Desc then
    if ChildLength > 0 then
      _SP.UIManager:SetNavigationContextId(Widget, 3, false)
    else
      _SP.UIManager:SetNavigationContextId(Widget, 2, false)
    end
  elseif ChildLength > 0 then
    _SP.UIManager:SetNavigationContextId(Widget, 1, false)
  else
    _SP.UIManager:SetNavigationContextId(Widget, 0, false)
  end
end

function c_UMG_AttributeList_Main:SetSecondAttrUIInfo(Widget, AttributeData)
  local Data = AttributeData.Data
  local FirstData = AttributeData.Parent
  local ShowName = ""
  if FirstData and FirstData.Data then
    ShowName = FirstData.Data.ShowName
  end
  local TextID = Data.TextID
  local AttrName = ""
  if TextID then
    AttrName = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(TextID), ShowName)
  else
    _SP.Logger.LogWarn("c_UMG_AttributeList_Main:SetSecondAttrUIInfo TextID Is Nil, ArributeIndex :" .. Data.Index)
  end
  Widget.Text_Tilte:SetText(AttrName)
  local Value = Data.Value
  if Value then
    Widget.Text_Num:SetText(Value)
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Text_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    _SP.Logger.LogWarn("c_UMG_AttributeList_Main:SetSecondAttrUIInfo Value Is Nil, ArributeIndex :" .. Data.Index)
  end
  local IsExtra = Data.IsExtra
  local Text_Color = Widget.Text_Color:ToTable()
  if IsExtra then
    Widget.Text_Num:SetColorAndOpacity(Text_Color[1])
  else
    Widget.Text_Num:SetColorAndOpacity(Text_Color[2])
  end
end

function c_UMG_AttributeList_Main:SetThirdAttrUIInfo(Widget, AttributeData)
  local Data = AttributeData.Data
  local SecondData = AttributeData.Parent
  local IsExtra = false
  local ShowName = ""
  if SecondData and SecondData.Data then
    IsExtra = SecondData.Data.IsExtra
    local FirstData = SecondData.Parent
    if FirstData and FirstData.Data then
      ShowName = FirstData.Data.ShowName
    end
  end
  local Prefix = Data.Prefix
  local AttrName = ""
  if Prefix then
    AttrName = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(Prefix), ShowName)
  else
    _SP.Logger.LogWarn("c_UMG_AttributeList_Main:SetThirdAttrUIInfo Prefix Is Nil, ArributeIndex :" .. Data.Index)
  end
  Widget.Text_Name:SetText(AttrName)
  if IsExtra then
    Widget.Text_Attribute_Value:SetText(Data.ExtraValue or 0)
  else
    Widget.Text_Attribute_Value:SetText(Data.BaseValue or 0)
  end
end

function c_UMG_AttributeList_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self.MainSystem:TryExitSystem()
end

function c_UMG_AttributeList_Main:OnClickedShowAttrList(DelegateID, Index)
  self.ShowAttrStateList[Index].Status = not self.ShowAttrStateList[Index].Status
  self:SetAttrShowByIndex(Index)
end

function c_UMG_AttributeList_Main:OnClickedShowAttrDesc(DelegateID, Index, Data)
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  local EntryWidget = self.WidgetBP.CustomView_Attr:GetEntryWidgetFromItem(Index - 1)
  if OtherSubModule and EntryWidget and EntryWidget.Button_Tips then
    local OtherConfig = {
      ShowName = Data.ShowName,
      Desc = Data.Desc
    }
    OtherSubModule:AddFloatingWindowToTarget(EntryWidget.Button_Tips, 10007, nil, OtherConfig)
  end
  if Data.Attr_Enum ~= nil then
    local event_data = self.MainSystem:BorrowReportTable()
    event_data.current_character_prop = Data.Attr_Enum
    self.MainSystem:ReportCharacterOutsideAttributeUI("Click", "Character", "Character_Prop_Detail", event_data)
  end
end

function c_UMG_AttributeList_Main:BindEvent_UMG_Close_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.MainSystem:TryExitSystem()
end

return c_UMG_AttributeList_Main
