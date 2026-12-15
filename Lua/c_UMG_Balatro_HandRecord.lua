local c_UMG_Balatro_HandRecord = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_HandRecord:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Chips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PlayCountTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_LevelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HandRankTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MultiplyTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.ListViewButtonClickHandle = {}
  self.ListBtnFocusClickHandle = {}
  self.ListViewHandle_Initialized = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnRefreshListView_Initialized)
  self.ListViewHandle_EntryReleased = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnRefreshListView_EntryReleased)
  self:SetWidgetLuaBindingLocalizedText("Text_LevelTitle_Text", 1690000136)
  self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", 1690000149)
  self:SetWidgetLuaBindingLocalizedText("Text_HandRankTitle_Text", 1690000137)
  self:SetWidgetLuaBindingLocalizedText("Text_PlayCountTitle_Text", 1690000138)
  self:SetWidgetLuaBindingLocalizedText("Text_Chips_Text", 1690000027)
  self:SetWidgetLuaBindingLocalizedText("Text_MultiplyTitle_Text", 1690000028)
end

function c_UMG_Balatro_HandRecord:OnUnInitialize()
  if self.ListViewHandle_Initialized then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListViewHandle_Initialized)
    self.ListViewHandle_Initialized = nil
  end
  if self.ListViewHandle_EntryReleased then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListViewHandle_EntryReleased)
    self.ListViewHandle_EntryReleased = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_Balatro_HandRecord:OnShow()
  self.CurSeleIndex = nil
  self.isShowFloatingWindow = false
  local text = _SP.MultiLanguageManager:GetLanguageTransData(1690000027) .. " X " .. _SP.MultiLanguageManager:GetLanguageTransData(1690000028)
  self.WidgetBP.Text_Calculate:SetText(text)
  self.WidgetBinding.ClosePrompt_Text_Close_Text = _SP.MultiLanguageManager:GetLanguageTransData(1690000108)
  self:ShowListView()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.ClosePrompt, 1, false)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001001)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1880000154)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1000002003)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self.InputDeviceType = _SP.GameSettingSystem:GetCurrentInputDevice()
end

function c_UMG_Balatro_HandRecord:OnHidden()
  if self.ListViewButtonClickHandle then
    for i, v in pairs(self.ListViewButtonClickHandle) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.ListViewButtonClickHandle = {}
  end
  if self.ListBtnFocusClickHandle then
    for i, v in pairs(self.ListBtnFocusClickHandle) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(v)
    end
    self.ListBtnFocusClickHandle = {}
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
end

function c_UMG_Balatro_HandRecord:OnInputDeviceChanged(InputDeviceType)
  if 2 ~= InputDeviceType then
    self:SetWidgetLuaBindingValue("ClosePrompt_Visibility", UE.ESlateVisibility.HitTestInvisible)
  end
  self.InputDeviceType = InputDeviceType
end

function c_UMG_Balatro_HandRecord:BindEvent_Btn_Close_OnClicked()
  if 2 == self.InputDeviceType and self.isShowFloatingWindow then
    local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
    if OtherSubModule then
      OtherSubModule:CloseFloatingWindow()
    end
    self.isShowFloatingWindow = false
    return
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Balatro_HandRecord:ShowListView()
  local ListData = {}
  self.num = 0
  local HandsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  local Controller = self.LogicDriver:GetGameController()
  local HandLevels = {}
  local HandsRecord = {}
  if Controller then
    HandLevels = Controller:GetHandLevels()
    HandsRecord = Controller:GetPlayedHandsRecord()
  end
  for id, row in pairs(HandsTable) do
    if row.CaseName then
      self.num = self.num + 1
      ListData[self.num] = {
        Priority = row.Priority,
        Score = row.Score,
        Rate = row.Rate,
        DescID = row.DescID,
        DescImgPath = row.DescImgPath,
        CaseName = row.CaseName,
        GrowthScore = row.GrowthScore,
        GrowthRate = row.GrowthRate,
        Level = HandLevels[row.Type],
        Record = HandsRecord[row.Type] or 0
      }
    end
  end
  self.ListData = ListData
  self.WidgetBP.UniFallView:BP_SetListItems(self.num)
end

function c_UMG_Balatro_HandRecord:OnRefreshListView_Initialized(DelegateID, Index, Widget)
  Index = Index + 1
  local isShowBG = 0 == Index % 2
  if isShowBG then
    Widget.Img_Bg:SetVisibility(UE.ESlateVisibility.Collapsed)
  else
    Widget.Img_Bg:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  Widget:PlayAnimationReverse(Widget.Select, 2)
  local Data = self.ListData[Index]
  local CaseName = 0
  local Level = 1
  local Score = 0
  local Rate = 0
  local Record = 0
  local GrowthScore = 0
  local GrowthRate = 0
  if Data then
    CaseName = Data.CaseName
    Level = Data.Level
    Score = Data.Score
    Rate = Data.Rate
    Record = Data.Record
    GrowthScore = Data.GrowthScore
    GrowthRate = Data.GrowthRate
  end
  local LVPath = Level > 8 and 8 or Level
  local HandLevelIconPath, HandLevelIconName = self.ParentSubModule:GetHandLevelIconPath()
  local IconPath = HandLevelIconPath .. HandLevelIconName .. LVPath .. "." .. HandLevelIconName .. LVPath
  self.IconLoader:LoadIcon(IconPath, self, self.OnIconLoaded, Widget)
  local Score = Score + GrowthScore * (Level - 1)
  local Rate = Rate + GrowthRate * (Level - 1)
  Widget.Text_HandRank:SetText(_SP.MultiLanguageManager:GetLanguageTransData(CaseName))
  Widget.Text_Level:SetText(Level)
  Widget.Text_Chips:SetText(Score)
  Widget.Text_Multiplier:SetText(Rate)
  Widget.Text_PlayCount:SetText(Record)
  self.ListViewButtonClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnClicked, Index)
  self.ListBtnFocusClickHandle[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_View.Btn_ClickArea.OnClicked, self, self.OnFocusCheck, Index)
end

function c_UMG_Balatro_HandRecord:OnIconLoaded(Image, Widget)
  if not Image or not Widget then
    return
  end
  Widget.Icon_Level:SetBrushFromTexture(Image)
end

function c_UMG_Balatro_HandRecord:OnRefreshListView_EntryReleased(DelegateID, DataIndex, Widget)
  DataIndex = DataIndex + 1
  if self.ListViewButtonClickHandle[DataIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListViewButtonClickHandle[DataIndex])
    self.ListViewButtonClickHandle[DataIndex] = nil
  end
  if self.ListBtnFocusClickHandle[DataIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.ListBtnFocusClickHandle[DataIndex])
    self.ListBtnFocusClickHandle[DataIndex] = nil
  end
end

function c_UMG_Balatro_HandRecord:OnClicked(DelegateID, Index)
  if self.CurSeleIndex ~= Index and self.CurSeleIndex then
    local lastWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(self.CurSeleIndex - 1)
    if lastWidget then
      lastWidget.Img_Select:SetRenderOpacity(0)
    end
  end
  self.CurSeleIndex = Index
  local OtherSubModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  local clickedItem = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
  if clickedItem then
    clickedItem:PlayAnimation(clickedItem.Select)
  end
  local Data = self.ListData[Index]
  local OtherConfig = {
    DescID = Data and Data.DescID,
    DescImgPath = Data and Data.DescImgPath
  }
  local Type = self.num - self.CurSeleIndex >= 3 and {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredBelow
  } or {
    DisplayDirectionType = _SP.DataManager.DataEnumTypeConfig.DisplayDirectionType.CenteredAbove
  }
  if OtherSubModule and clickedItem then
    OtherSubModule:AddFloatingWindowToTarget(clickedItem, 10002, Type, OtherConfig)
    self.isShowFloatingWindow = true
  end
end

function c_UMG_Balatro_HandRecord:OnFocusCheck(DelegateID, Index)
  if self.CurSeleIndex ~= Index and self.CurSeleIndex then
    local lastWidget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(self.CurSeleIndex - 1)
    if lastWidget then
      lastWidget.Img_Select:SetRenderOpacity(0)
    end
  end
  self.CurSeleIndex = Index
end

return c_UMG_Balatro_HandRecord
