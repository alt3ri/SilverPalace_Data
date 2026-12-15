local c_UMG_BW_WPUI_Panel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPUI_Panel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Quality_Color = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Bond_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Blessing_Amount = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Blessing_Content = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Left_Switch_Enable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Right_Switch_Enable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Empty = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BlessingListTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BondBlessEmpty = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BlessingText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.BlessingBuild = self.ParentSubModule:GetSubModuleSystem("BlessingBuild")
  self.FirstOpenFlag = true
  self.ClickBondByTab = false
end

function c_UMG_BW_WPUI_Panel:OnUnInitialize()
end

function c_UMG_BW_WPUI_Panel:InitBlessingData()
  self.BlessingTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable)
  self.PlayerBondInfos = self.BlessingBuild:GetPlayerBondInfo()
  self.PlayerBlessingInfo = self.BlessingBuild:GetPlayerBlessingInfo()
  self.MidBondLevelSelectedIndex = -1
  self:SetWidgetLuaBindingLocalizedText("BlessingListTitle", 1910000118)
  self:SetWidgetLuaBindingLocalizedText("Empty", 1910000106)
  self:SetWidgetLuaBindingLocalizedText("BondBlessEmpty", 1910000106)
end

function c_UMG_BW_WPUI_Panel:InitUniFallViewHandles()
  self.LeftBondInitHandles = {}
  self.LeftBondReleaseHandles = {}
  self.LeftBondLevelNumHandles = {}
  self.LeftBondLevelNumReleaseHandles = {}
  self.LeftBondIconButtonBind = {}
  self.LeftBondSelectedState = {}
  self.LeftTabListData = self.BlessingBuild:GetLeftTabListData()
  self.LeftTabListLayout = {
    0,
    0,
    1,
    0,
    1
  }
  self.DefaultLeftTabIndex = 1
  self.LeftTabListButtonBind = {}
  self.AllBlessingIconListBind = {}
  self.Bond2BlessingIconListBind = {}
  self.MidBondLevelBind = {}
  self.LeftTabInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.CustomView_Tab.BP_OnEntryInitialized, self, self.OnLeftTabEntryInitialized)
  self.LeftTabReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.CustomView_Tab.BP_OnEntryReleased, self, self.OnLeftTabEntryReleased)
  self.MidBondPointInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_Text.BP_OnEntryInitialized, self, self.OnMidBondPointEntryInitialized)
  self.MidBondPointReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_Text.BP_OnEntryReleased, self, self.OnMidPointEntryReleased)
  self.MidBondLevelInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_LevelList.BP_OnEntryInitialized, self, self.OnMidBondLevelEntryInitialized)
  self.MidBondLevelReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_LevelList.BP_OnEntryReleased, self, self.OnMidBondLevelEntryReleased)
  self.RightBlessingListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bless.BP_OnEntryInitialized, self, self.OnRightBlessingListEntryInitialized)
  self.RightBlessingListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Bless.BP_OnEntryReleased, self, self.OnRightBlessingListEntryReleased)
  self.RightBond2BlessingListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.List_Bless_1.BP_OnEntryInitialized, self, self.OnRightBond2BlessingListEntryInitialized)
  self.RightBond2BlessingListReleaseHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.List_Bless_1.BP_OnEntryReleased, self, self.OnRightBond2BlessingListEntryReleased)
end

function c_UMG_BW_WPUI_Panel:ReleaseUniFallViewHandles()
  if self.LeftTabInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftTabInitHandle)
    self.LeftTabInitHandle = nil
  end
  if self.LeftTabReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftTabReleaseHandle)
    self.LeftTabReleaseHandle = nil
  end
  if self.MidBondPointInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MidBondPointInitHandle)
    self.MidBondPointInitHandle = nil
  end
  if self.MidBondPointReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MidBondPointReleaseHandle)
    self.MidBondPointReleaseHandle = nil
  end
  if self.MidBondLevelInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MidBondLevelInitHandle)
    self.MidBondLevelInitHandle = nil
  end
  if self.MidBondLevelReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.MidBondLevelReleaseHandle)
    self.MidBondLevelReleaseHandle = nil
  end
  if self.RightBlessingListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBlessingListInitHandle)
    self.RightBlessingListInitHandle = nil
  end
  if self.RightBlessingListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBlessingListReleaseHandle)
    self.RightBlessingListReleaseHandle = nil
  end
  if self.RightBond2BlessingListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBond2BlessingListInitHandle)
    self.RightBond2BlessingListInitHandle = nil
  end
  if self.RightBond2BlessingListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RightBond2BlessingListReleaseHandle)
    self.RightBond2BlessingListReleaseHandle = nil
  end
  if _SP.SPUtil.CountTableNum(self.LeftBondInitHandles) > 0 then
    self:DoUnRegisterMultiDelegate(self.LeftBondInitHandles)
    self.LeftBondInitHandles = nil
  end
  if _SP.SPUtil.CountTableNum(self.LeftBondReleaseHandles) then
    self:DoUnRegisterMultiDelegate(self.LeftBondReleaseHandles)
    self.LeftBondReleaseHandles = nil
  end
  if _SP.SPUtil.CountTableNum(self.LeftBondLevelNumHandles) then
    self:DoUnRegisterMultiDelegate(self.LeftBondLevelNumHandles)
    self.LeftBondLevelNumHandles = nil
  end
  if _SP.SPUtil.CountTableNum(self.LeftBondLevelNumReleaseHandles) then
    self:DoUnRegisterMultiDelegate(self.LeftBondLevelNumReleaseHandles)
    self.LeftBondLevelNumReleaseHandles = nil
  end
  self.FirstOpenFlag = false
end

function c_UMG_BW_WPUI_Panel:OnShow()
  self.TabListCount = 0
  self.FirstOpenFlag = true
  self:InitBlessingData()
  self:InitUniFallViewHandles()
  self.WidgetBP.CustomView_Tab:SetEntryList(self.LeftTabListLayout)
end

function c_UMG_BW_WPUI_Panel:OnHidden()
  self:ReleaseUniFallViewHandles()
end

function c_UMG_BW_WPUI_Panel:OnLeftTabEntryInitialized(delegateID, Index, Widget)
  local tabIndex = Index + 1
  local tabListData = self.LeftTabListData[tabIndex]
  local titleText, bondInfo = tabListData.Title, tabListData.BondInfo
  self.LeftBondLevelNumHandles[Index] = {}
  if not self.LeftBondIconButtonBind[tabIndex] then
    self.LeftBondIconButtonBind[tabIndex] = {}
  end
  if nil ~= titleText then
    Widget.SPTextBlock_Title:SetText(tabListData.Title)
    Widget.SPTextBlock_Title_1:SetText(tabListData.Title)
    self:UpdateTabSelectState(tabIndex, Widget)
    self:BindLeftTabListButton(tabIndex, Widget)
  else
    if self.LeftBondInitHandles[tabIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBondInitHandles[tabIndex])
      self.LeftBondInitHandles[tabIndex] = nil
    end
    if self.LeftBondReleaseHandles[tabIndex] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBondReleaseHandles[tabIndex])
      self.LeftBondReleaseHandles[tabIndex] = nil
    end
    local initDelegateID = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_Item.BP_OnEntryInitialized, self, self.OnLeftBondEntryInitialized, tabIndex, bondInfo)
    local releaseDelegateID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UniFallView_Item.BP_OnEntryReleased, self, self.OnLeftBondEntryReleased)
    self.LeftBondInitHandles[tabIndex] = initDelegateID
    self.LeftBondReleaseHandles[tabIndex] = releaseDelegateID
    self.LeftBondSelectedState[tabIndex] = -1
    Widget.UniFallView_Item:BP_SetListItems(#bondInfo)
  end
  if self.FirstOpenFlag then
    self.TabListCount = self.TabListCount + 1
    self.WidgetBP.CustomView_Tab:SetItemIsVisible(Index, false)
    local entryWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(Index)
    local formatStr = "c_UMG_BW_WPUI_Panel>>>self.TabListCount:%s>>>GetEntryWidgetFromItem(Index):%s"
    _SP.Logger.Log(string.format(formatStr, self.TabListCount, tostring(entryWidget)))
    if self.TabListCount == #self.LeftTabListLayout then
      self:OnTabIconClicked(_, self.DefaultLeftTabIndex)
      self.FirstOpenFlag = false
      self.TabListCount = 0
    end
  end
end

function c_UMG_BW_WPUI_Panel:OnLeftTabEntryReleased()
  local item_amount = self.WidgetBP.CustomView_Tab:GetListItems()
  for i = 1, item_amount do
    local Widget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(i - 1)
    if not Widget then
      if self.LeftTabListButtonBind[i] then
        _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftTabListButtonBind[i])
        self.LeftTabListButtonBind[i] = nil
      end
      local bondButtonBinds = self.LeftBondIconButtonBind[i] or {}
      _SP.Logger.LogFormat("c_UMG_BW_WPUI_Panel:OnLeftTabEntryReleased, i: %d, Count1: %d, Count2: %d", i, #bondButtonBinds, _SP.SPUtil.CountTableNum(bondButtonBinds))
      for j = 1, #bondButtonBinds do
        self:ClearBondIconBind(i, j)
      end
    end
  end
end

function c_UMG_BW_WPUI_Panel:OnLeftBondEntryInitialized(delegateID, Index, Widget, tabIndex, bondInfos)
  local bondIndex = Index + 1
  if _SP.SPUtil.CountTableNum(bondInfos) <= 0 then
    return
  end
  if not self.LeftBondLevelNumHandles[tabIndex] then
    self.LeftBondLevelNumHandles[tabIndex] = {}
  end
  if not self.LeftBondLevelNumReleaseHandles[tabIndex] then
    self.LeftBondLevelNumReleaseHandles[tabIndex] = {}
  end
  if bondIndex > _SP.SPUtil.CountTableNum(bondInfos) then
    return
  end
  local formatStr = "c_UMG_BW_WPUI_Panel>>>OnLeftBondEntryInitialized>>>TabIndex:%s>>>BondIndex:%s>>>BondInfos:%s"
  _SP.Logger.Log(string.format(formatStr, tabIndex, bondIndex, _SP.SPUtil.print_r_dump(bondInfos)))
  self:DoBindBondIconEvent(tabIndex, bondIndex, bondInfos, Widget)
  self:DoUpdateWidgetDisplay(tabIndex, bondIndex, bondInfos, Widget)
  if self.LeftBondLevelNumHandles[tabIndex][bondIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBondLevelNumHandles[tabIndex][bondIndex])
  end
  if self.LeftBondLevelNumReleaseHandles[tabIndex][bondIndex] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.LeftBondLevelNumReleaseHandles[tabIndex][bondIndex])
  end
  self.LeftBondLevelNumHandles[tabIndex][bondIndex] = _SP.DelegateEntry:RegisterEntryInitializedDelegate(Widget.UniFallView_ItemNum.BP_OnEntryInitialized, self, self.OnLeftBondLevelNumEntryInitialized, bondIndex, bondInfos[bondIndex])
  self.LeftBondLevelNumReleaseHandles[tabIndex][bondIndex] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.UniFallView_ItemNum.BP_OnEntryReleased, self, self.OnLeftBondLevelNumEntryReleased)
  Widget.CanvasPanel_Mask:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.UniFallView_ItemNum:BP_SetListItems(#bondInfos[bondIndex].Bond)
  if self.ClickBondByTab and bondIndex >= _SP.SPUtil.CountTableNum(bondInfos) then
    self:OnBondIconClicked(_, tabIndex, 1)
  end
end

function c_UMG_BW_WPUI_Panel:OnLeftBondEntryReleased(delegateID, Index, Widget)
  local TabIndex = self.BlessingBuild:GetSelectedLeftTabIndex()
  if type(Index) == "number" then
    self:ClearBondIconBind(TabIndex, Index + 1)
  end
end

function c_UMG_BW_WPUI_Panel:OnLeftBondLevelNumEntryInitialized(delegateID, Index, Widget, bondIndex, bondInfo)
  local numIndex = Index + 1
  local playerBondInfo = self.PlayerBondInfos[bondInfo.ID]
  local playerBondLevel = playerBondInfo and playerBondInfo.BondLevel or 0
  local lightIndex = -1
  for k, v in pairs(bondInfo.Bond) do
    if v == playerBondLevel then
      lightIndex = k
      break
    end
  end
  local colorText = Widget.Color_Txt:ToTable()
  local colorIndex = lightIndex == numIndex and 1 or 2
  local linearColor = colorText[colorIndex]
  local slateColor = UE.FSlateColor()
  slateColor.SpecifiedColor = linearColor
  Widget.RichTextBlock_Number:SetText(bondInfo.Bond[numIndex])
  Widget.RichTextBlock_Number:SetColorAndOpacity(slateColor)
end

function c_UMG_BW_WPUI_Panel:OnLeftBondLevelNumEntryReleased()
  local tabIndex = self.BlessingBuild:GetSelectedLeftTabIndex()
end

function c_UMG_BW_WPUI_Panel:OnRightBlessingListEntryInitialized(delegateID, Index, Widget)
  local playerBlessingID = self.BlessingBuild:GetPlayerBlessingInfo()[Index + 1]
  local blessInfo = self.BlessingBuild:GetBlessInfo(playerBlessingID)
  if blessInfo then
    self:ClearAllBlessingListBindEvent(Index + 1)
    Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(blessInfo.NameID))
    Widget.SPRichTextBlock_ContenBigTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(blessInfo.DescID))
    local Blessing2BondInfo = blessInfo.Blessing2BondInfo
    if Blessing2BondInfo then
      self.AllBlessingIconListBind[Index + 1] = {
        MainIcon = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(Widget.ConstructBlessing_Icon.img_icon, blessInfo.MainIconID),
        SubIcon = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(Widget.ConstructBlessing_Icon.img_Effect, blessInfo.SubIconID),
        BondIcon = Blessing2BondInfo[1] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon, Blessing2BondInfo[1]) or nil,
        BondIcon_1 = Blessing2BondInfo[2] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon_1, Blessing2BondInfo[2]) or nil
      }
    end
    local LinearColorList = Widget.ConstructBlessing_Icon.Quality_Colour:ToTable()
    local LinearColor = LinearColorList[blessInfo.BlessType]
    Widget.ConstructBlessing_Icon.img_icon_bg_quality:SetColorAndOpacity(LinearColor)
  end
end

function c_UMG_BW_WPUI_Panel:OnRightBlessingListEntryReleased()
end

function c_UMG_BW_WPUI_Panel:OnRightBond2BlessingListEntryInitialized(delegateID, Index, Widget)
  local currSelectedBondInfo = self:GetCurrSelectedBondInfo()
  local blessingID = currSelectedBondInfo.BlessingIDs[Index + 1]
  if nil == blessingID then
    return
  end
  local blessInfo = self.BlessingBuild:GetBlessInfo(blessingID)
  if blessInfo then
    self:ClearBond2BlessingListBindEvent(Index + 1)
    Widget.SPTextBlock_BlessingTitle:SetText(_SP.MultiLanguageManager:GetLanguageTransData(blessInfo.NameID))
    Widget.SPRichTextBlock_ContenBigTips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(blessInfo.DescID))
    local Blessing2BondInfo = blessInfo.Blessing2BondInfo
    self.Bond2BlessingIconListBind[Index + 1] = {
      MainIcon = _SP.UIManager.UIIconManager:SetImageByBlessMainIconID(Widget.ConstructBlessing_Icon.img_icon, blessInfo.MainIconID),
      SubIcon = _SP.UIManager.UIIconManager:SetImageByBlessSubIconID(Widget.ConstructBlessing_Icon.img_Effect, blessInfo.SubIconID),
      BondIcon = Blessing2BondInfo[1] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon, Blessing2BondInfo[1]) or nil,
      BondIcon_1 = Blessing2BondInfo[2] and _SP.UIManager.UIIconManager:SetImageByBondID(Widget.Image_BondIcon_1, Blessing2BondInfo[2]) or nil
    }
    local LinearColorList = Widget.ConstructBlessing_Icon.Quality_Colour:ToTable()
    local LinearColor = LinearColorList[blessInfo.BlessType]
    Widget.ConstructBlessing_Icon.img_icon_bg_quality:SetColorAndOpacity(LinearColor)
  end
end

function c_UMG_BW_WPUI_Panel:OnRightBond2BlessingListEntryReleased()
end

function c_UMG_BW_WPUI_Panel:OnMidBondPointEntryInitialized(delegateID, Index, Widget)
  local selectedBondInfo = self:GetCurrSelectedBondInfo()
  local bondLevel = selectedBondInfo.Bond[Index + 1]
  local playerBondInfo = self.PlayerBondInfos[selectedBondInfo.ID]
  local currLevel = playerBondInfo and playerBondInfo.BondLevel or 0
  local colorTextList = Widget.ColorText:ToTable()
  local textColor = currLevel == bondLevel and colorTextList[2] or colorTextList[1]
  local slateColor = UE.FSlateColor()
  slateColor.SpecifiedColor = textColor
  Widget.SPTextBlock_EqualOrder:SetText(bondLevel)
  Widget.SPTextBlock_EqualOrder:SetColorAndOpacity(slateColor)
  local LineVisibility = _SP.SPUtil.CountTableNum(selectedBondInfo.Bond) == Index + 1 and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.HitTestInvisible
  Widget.Txt_Line:SetVisibility(LineVisibility)
end

function c_UMG_BW_WPUI_Panel:OnMidPointEntryReleased()
end

function c_UMG_BW_WPUI_Panel:OnMidBondLevelEntryInitialized(delegateID, Index, Widget)
  local levelNum = Index + 1
  local selectedBondInfo = self:GetCurrSelectedBondInfo()
  local playerBondInfo = self.PlayerBondInfos[selectedBondInfo.ID]
  local currLevel = playerBondInfo and playerBondInfo.BondLevel or 0
  local levelImageIndex = levelNum <= currLevel and levelNum * 2 or levelNum * 2 - 1
  local levelPath = self.ParentSubModule.SubModuleConfig.BondLevelNumPath[levelImageIndex]
  local activeVisibility = levelNum <= currLevel and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
  local currLevelVisibility = currLevel == levelNum and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
  if nil ~= levelPath then
    _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(levelPath, self, self.OnLoadBondLevelNumImage, Widget)
  end
  Widget.CanvasPanel_Activated:SetVisibility(currLevelVisibility)
  Widget.CanvasPanel_Select:SetVisibility(activeVisibility)
  Widget.Image_CurrentlySelected:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.MidBondLevelBind[levelNum] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnClicked, self, self.OnBondLevelNumClicked, levelNum)
  if levelNum >= _SP.SPUtil.CountTableNum(selectedBondInfo.Bond) then
    self:DoClickBondLevelNum(math.max(1, currLevel))
  end
end

function c_UMG_BW_WPUI_Panel:OnMidBondLevelEntryReleased()
end

function c_UMG_BW_WPUI_Panel:OnLoadBondImage(Image, Widget)
  Widget.Image_ItemIcon:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:OnLoadBondBGImage(Image, Widget)
  Widget.Image_ItemBg:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:OnLoadBlessingMainImage(Image, Widget)
  Widget.img_icon:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:OnLoadBlessingSubImage(Image, Widget)
  Widget.img_Effect:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:OnLoadBondLevelNumImage(Image, Widget)
  Widget.Image_LevelPicture:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:OnLoadBondDetailImage(Image, Widget)
  Widget.UMG_BW_WPUI_Bond_Icon.img_icon:SetBrushFromTexture(Image)
end

function c_UMG_BW_WPUI_Panel:Button_DirectionLeft_OnButtonClicked()
  local leftClickIndex = math.max(self.MidBondLevelSelectedIndex - 1, 1)
  self:DoClickBondLevelNum(leftClickIndex)
end

function c_UMG_BW_WPUI_Panel:Button_DirectionRight_OnButtonClicked()
  local currSelectedBondInfo = self:GetCurrSelectedBondInfo()
  local rightClickIndex = math.min(self.MidBondLevelSelectedIndex + 1, #currSelectedBondInfo.Bond)
  self:DoClickBondLevelNum(rightClickIndex)
end

function c_UMG_BW_WPUI_Panel:OnBondLevelNumClicked(delegateID, Index)
  self:DoClickBondLevelNum(Index)
end

function c_UMG_BW_WPUI_Panel:OnBondIconClicked(delegateID, tabIndex, bondIndex)
  self:DoClickBondIcon(tabIndex, bondIndex)
  self:SwitchSubPanel()
  self.ClickBondByTab = false
end

function c_UMG_BW_WPUI_Panel:OnTabIconClicked(delegateID, Index)
  self.ClickBondByTab = true
  self:DoClickTabIcon(Index)
  self:DoClickBondIcon(Index + 1, 1)
  self:SwitchSubPanel()
end

function c_UMG_BW_WPUI_Panel:OnTabIconHovered(delegateID, Index)
  local TabWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(Index - 1)
  TabWidget:PlayAnimation(TabWidget.Hover, 0, 1, UE.EUMGSequencePlayMode.Forward)
end

function c_UMG_BW_WPUI_Panel:OnTabIconUnHovered(delegateID, Index)
  local TabWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(Index - 1)
  TabWidget:PlayAnimation(TabWidget.Hover, 0, 1, UE.EUMGSequencePlayMode.Reverse)
end

function c_UMG_BW_WPUI_Panel:DoClickTabIcon(Index)
  local bondIndex = Index + 1
  _SP.Logger.Log("c_UMG_BW_WPUI_Panel>>>DoClickTabIcon>>>Index", Index)
  for tabIndex = 1, #self.LeftTabListData do
    local tabType = self.LeftTabListLayout[tabIndex]
    local tabData = self.LeftTabListData[tabIndex]
    local currTab = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(tabIndex - 1)
    local TabItemVisibility = true
    if 0 == tabType then
      local selectVisibility = tabIndex == Index and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Hidden
      local normalVisibility = tabIndex == Index and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.HitTestInvisible
      if currTab then
        currTab.CanvasPanel_Select:SetVisibility(selectVisibility)
        currTab.CanvasPanel_Normal:SetVisibility(normalVisibility)
        currTab.Ol_InformationSelected:SetVisibility(selectVisibility)
        currTab.Ol_InformationNormal:SetVisibility(normalVisibility)
        currTab.CanvasPanel_Pick:SetVisibility(UE.ESlateVisibility.Hidden)
        currTab.CanvasPanel_hover:SetVisibility(UE.ESlateVisibility.Hidden)
        currTab.CanvasPanel_Focus:SetVisibility(UE.ESlateVisibility.Hidden)
        currTab.CanvasPanel_Select:SetRenderOpacity(0)
        currTab.Ol_InformationSelected:SetRenderOpacity(0)
        if tabIndex == Index then
          currTab:PlayAnimation(currTab.Select_In, 0, 1, UE.EUMGSequencePlayMode.Forward)
        end
      end
    elseif 1 == tabType then
      local bondVisibility = UE.ESlateVisibility.Collapsed
      if tabIndex == bondIndex then
        bondVisibility = _SP.SPUtil.CountTableNum(tabData.BondInfo) > 0 and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Collapsed
      end
      TabItemVisibility = bondVisibility ~= UE.ESlateVisibility.Collapsed and true or false
    end
    local formatStr = "c_UMG_BW_WPUI_Panel>>>TabIndex:%s>>>TabItemVisibility:%s>>>TabType:%s>>>Index:%s>>>currTab:%s"
    _SP.Logger.Log(string.format(formatStr, tabIndex, TabItemVisibility, tabType, Index, currTab))
    self.WidgetBP.CustomView_Tab:SetItemIsVisible(tabIndex - 1, TabItemVisibility)
  end
  self.BlessingBuild:SetSelectedLeftTabIndex(Index)
  self.WidgetBP.List_Bless:BP_SetListItems(#self.BlessingBuild:GetPlayerBlessingInfo())
end

function c_UMG_BW_WPUI_Panel:DoClickBondIcon(tabIndex, bondIndex)
  local tabWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(tabIndex - 1)
  local bondItemList = tabWidget and tabWidget.UniFallView_Item or nil
  if not bondItemList then
    return
  end
  self.BlessingBuild:SetSelectedLeftTabIndex(tabIndex)
  local selectedBondIndex = self.LeftBondSelectedState[tabIndex]
  local preSelectedBond = bondItemList:GetEntryWidgetFromItem(selectedBondIndex - 1)
  local currSelectedBond = bondItemList:GetEntryWidgetFromItem(bondIndex - 1)
  self.LeftBondSelectedState[tabIndex] = bondIndex
  if selectedBondIndex and selectedBondIndex > 0 and selectedBondIndex == bondIndex then
    if currSelectedBond then
      currSelectedBond:PlayAnimation(currSelectedBond.Item_Select)
      if not self.ClickBondByTab then
        currSelectedBond:PlayAnimation(currSelectedBond.Item_Click)
      else
        self:UpdateMiddleBondDetail(tabIndex, bondIndex)
      end
    end
    return
  end
  if selectedBondIndex and selectedBondIndex > 0 and selectedBondIndex ~= bondIndex then
    if preSelectedBond then
      if not self.ClickBondByTab then
        preSelectedBond:PlayAnimation(preSelectedBond.Item_Select, 0, 1, UE.EUMGSequencePlayMode.Reverse)
      else
        preSelectedBond.Image_OnSele:SetRenderOpacity(0)
      end
    end
    if currSelectedBond then
      if not self.ClickBondByTab then
        currSelectedBond:PlayAnimation(currSelectedBond.Item_Click)
        currSelectedBond:PlayAnimation(currSelectedBond.Item_Select)
      else
        currSelectedBond:PlayAnimation(currSelectedBond.Item_Select)
      end
    end
  end
  self:UpdateMiddleBondDetail(tabIndex, bondIndex)
end

function c_UMG_BW_WPUI_Panel:DoClickBondLevelNum(Index)
  if self.MidBondLevelSelectedIndex and self.MidBondLevelSelectedIndex > 0 and self.MidBondLevelSelectedIndex ~= Index then
    local preLevelNum = self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_LevelList:GetEntryWidgetFromItem(self.MidBondLevelSelectedIndex - 1)
    if preLevelNum then
      preLevelNum.Image_CurrentlySelected:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.MidBondLevelSelectedIndex = Index
  local currLevelNum = self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_LevelList:GetEntryWidgetFromItem(Index - 1)
  if currLevelNum then
    currLevelNum.Image_CurrentlySelected:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  local selectedBondInfo = self:GetCurrSelectedBondInfo()
  local bondDesc = selectedBondInfo.Desc[Index]
  local paddedBondDesc = self.BlessingBuild:GetPaddedBondDesc(bondDesc)
  local qualityColorList = self.WidgetBP.UMG_BW_WPUI_Bonds.UMG_BW_WPUI_Bond_Icon.Quality:ToTable()
  self:SetWidgetLuaBindingValue("Quality_Color", qualityColorList[math.min(5, math.max(1, Index))])
  self:SetWidgetLuaBindingValue("Blessing_Content", paddedBondDesc)
  self:UpdateDirectionButtonState()
end

function c_UMG_BW_WPUI_Panel:ClearBondIconBind(tabIndex, bondIndex)
  local bondIconBind = self.LeftBondIconButtonBind[tabIndex][bondIndex]
  if bondIconBind and _SP.SPUtil.CountTableNum(bondIconBind) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(bondIconBind.IconImage)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(bondIconBind.BGImage)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(bondIconBind.ButtonClicked)
  end
  self.LeftBondIconButtonBind[tabIndex][bondIndex] = {}
end

function c_UMG_BW_WPUI_Panel:ClearBond2BlessingListBindEvent(BlessingIndex)
  local Bond2BlessingBindEvent = self.Bond2BlessingIconListBind[BlessingIndex]
  if _SP.SPUtil.CountTableNum(Bond2BlessingBindEvent) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(Bond2BlessingBindEvent.MainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(Bond2BlessingBindEvent.SubIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(Bond2BlessingBindEvent.BondIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(Bond2BlessingBindEvent.BondIcon_1)
  end
  self.Bond2BlessingIconListBind[BlessingIndex] = {}
end

function c_UMG_BW_WPUI_Panel:ClearAllBlessingListBindEvent(BlessingIndex)
  local BlessingBindEvent = self.AllBlessingIconListBind[BlessingIndex]
  if _SP.SPUtil.CountTableNum(BlessingBindEvent) > 0 then
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.MainIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.SubIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.BondIcon)
    _SP.UIManager.UIIconManager:ReleaseLoadHandle(BlessingBindEvent.BondIcon_1)
  end
  self.AllBlessingIconListBind[BlessingIndex] = {}
end

function c_UMG_BW_WPUI_Panel:ClearLeftTabListButtonBind(Index)
  if _SP.SPUtil.CountTableNum(self.LeftTabListButtonBind) > 0 and self.LeftTabListButtonBind[Index] ~= nil then
    local TabBtnBindEvent = self.LeftTabListButtonBind[Index]
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabBtnBindEvent.OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabBtnBindEvent.OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabBtnBindEvent.OnUnHovered)
    self.LeftTabListButtonBind[Index] = nil
  end
end

function c_UMG_BW_WPUI_Panel:BindLeftTabListButton(Index, Widget)
  self:ClearLeftTabListButtonBind(Index)
  self.LeftTabListButtonBind[Index] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnClicked, self, self.OnTabIconClicked, Index),
    OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnHovered, self, self.OnTabIconHovered, Index),
    OnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_Btn.OnHovered, self, self.OnTabIconUnHovered, Index)
  }
end

function c_UMG_BW_WPUI_Panel:DoBindBondIconEvent(tabIndex, bondIndex, bondInfos, Widget)
  self:ClearBondIconBind(tabIndex, bondIndex)
  local bondInfo = bondInfos[bondIndex]
  local playerBondInfo = self.PlayerBondInfos[bondInfo.ID]
  local playerBondLevel = playerBondInfo and playerBondInfo.BondLevel or 1
  local bondIconBGLevel = playerBondLevel < 1 and _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Grey or playerBondLevel
  local bondIconBGData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, bondIconBGLevel)
  if bondInfo.IconPath ~= nil then
    self.LeftBondIconButtonBind[tabIndex][bondIndex].IconImage = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(bondInfo.IconPath, self, self.OnLoadBondImage, Widget)
  end
  if nil ~= bondIconBGData.BondBGPath then
    self.LeftBondIconButtonBind[tabIndex][bondIndex].BGImage = _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(bondIconBGData.BondBGPath, self, self.OnLoadBondBGImage, Widget)
  end
  self.LeftBondIconButtonBind[tabIndex][bondIndex].ButtonClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button_OnSele.OnClicked, self, self.OnBondIconClicked, tabIndex, bondIndex)
end

function c_UMG_BW_WPUI_Panel:DoUpdateWidgetDisplay(tabIndex, bondIndex, bondInfos, Widget)
  local bondInfo = bondInfos[bondIndex]
  local playerBondInfo = self.PlayerBondInfos[bondInfo.ID]
  local playerBondPoint = playerBondInfo and playerBondInfo.BondPoint or 0
  Widget.SPTextBlock_Number:SetText(playerBondPoint)
end

function c_UMG_BW_WPUI_Panel:DoUnRegisterMultiDelegate(Handles)
  local delegateIDs = {}
  
  local function collectDelegateIDs(data)
    if type(data) == "table" then
      for _, v in pairs(data) do
        if type(v) == "table" then
          collectDelegateIDs(v)
        elseif type(v) == "number" then
          table.insert(delegateIDs, v)
        end
      end
    end
  end
  
  collectDelegateIDs(Handles)
  for _, delegateID in pairs(delegateIDs) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(delegateID)
  end
end

function c_UMG_BW_WPUI_Panel:SwitchSubPanel()
  local selectedLeftTabIndex = self.BlessingBuild:GetSelectedLeftTabIndex()
  local CurrSelectedBondInfo = self:GetCurrSelectedBondInfo()
  local blessingInfo = self.BlessingBuild:GetPlayerBlessingInfo()
  if 1 == selectedLeftTabIndex then
    local switchIndex = _SP.SPUtil.CountTableNum(blessingInfo) > 0 and 0 or 1
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(switchIndex)
  else
    if not CurrSelectedBondInfo then
      return
    end
    local switchIndex = _SP.SPUtil.CountTableNum(CurrSelectedBondInfo.BlessingIDs) > 0 and 0 or 1
    self.WidgetBP.WidgetSwitcher_State:SetActiveWidgetIndex(2)
    self.WidgetBP.WidgetSwitcher_BlessingStatus:SetActiveWidgetIndex(switchIndex)
  end
end

function c_UMG_BW_WPUI_Panel:UpdateMiddleBondDetail(tabIndex, bondIndex)
  local bondInfo = self.LeftTabListData[tabIndex].BondInfo[bondIndex]
  if not bondInfo then
    return
  end
  local playerBondInfo = self.PlayerBondInfos[bondInfo.ID]
  local bondPoint = playerBondInfo and playerBondInfo.BondPoint or 0
  local bondLevel = playerBondInfo and playerBondInfo.BondLevel or 0
  local showBondLevel = math.max(1, bondLevel)
  local bondDesc = bondInfo.Desc[showBondLevel]
  local paddedBondDesc = self.BlessingBuild:GetPaddedBondDesc(bondDesc)
  self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_Text:BP_SetListItems(#bondInfo.Bond)
  self.WidgetBP.UMG_BW_WPUI_Bonds.UniFallView_LevelList:BP_SetListItems(#bondInfo.Bond)
  _SP.UIManager.UIIconManager:AsyncLoadImageFromPath(bondInfo.IconPath, self, self.OnLoadBondDetailImage, self.WidgetBP.UMG_BW_WPUI_Bonds)
  self.WidgetBP.List_Bless_1:BP_SetListItems(#bondInfo.BlessingIDs)
  local qualityColorList = self.WidgetBP.UMG_BW_WPUI_Bonds.UMG_BW_WPUI_Bond_Icon.Quality:ToTable()
  self:SetWidgetLuaBindingValue("Blessing_Content", paddedBondDesc)
  self:SetWidgetLuaBindingLocalizedText("Bond_Title", bondInfo.Name)
  self:SetWidgetLuaBindingValue("Blessing_Amount", bondPoint)
  self:SetWidgetLuaBindingLocalizedText("BlessingText", 1910000033)
  self:SetWidgetLuaBindingValue("Quality_Color", qualityColorList[showBondLevel])
end

function c_UMG_BW_WPUI_Panel:UpdateTabSelectState(Index, Widget)
  local CurrSelectedTabIndex = self.BlessingBuild:GetSelectedLeftTabIndex()
  local TabType = self.LeftTabListLayout[CurrSelectedTabIndex]
  if 1 == TabType then
    CurrSelectedTabIndex = math.max(CurrSelectedTabIndex - 1, 1)
  end
  local selectVisibility = CurrSelectedTabIndex == Index and UE.ESlateVisibility.HitTestInvisible or UE.ESlateVisibility.Hidden
  local normalVisibility = CurrSelectedTabIndex == Index and UE.ESlateVisibility.Hidden or UE.ESlateVisibility.HitTestInvisible
  if -1 ~= CurrSelectedTabIndex and Widget then
    Widget.CanvasPanel_Select:SetVisibility(selectVisibility)
    Widget.CanvasPanel_Normal:SetVisibility(normalVisibility)
    Widget.Ol_InformationSelected:SetVisibility(selectVisibility)
    Widget.Ol_InformationNormal:SetVisibility(normalVisibility)
    Widget.CanvasPanel_Pick:SetVisibility(UE.ESlateVisibility.Hidden)
    Widget.CanvasPanel_hover:SetVisibility(UE.ESlateVisibility.Hidden)
    Widget.CanvasPanel_Focus:SetVisibility(UE.ESlateVisibility.Hidden)
    Widget.CanvasPanel_Select:SetRenderOpacity(0)
    Widget.Ol_InformationSelected:SetRenderOpacity(0)
    if CurrSelectedTabIndex == Index then
      Widget:PlayAnimation(Widget.Select_In, 0, 1, UE.EUMGSequencePlayMode.Forward)
    end
  end
end

function c_UMG_BW_WPUI_Panel:UpdateDirectionButtonState()
  local selectedBondInfo = self:GetCurrSelectedBondInfo()
  local bondLevelAmount = #selectedBondInfo.Bond
  local rightSwitchEnable = bondLevelAmount > self.MidBondLevelSelectedIndex
  local leftSwitchEnable = self.MidBondLevelSelectedIndex > 1
  self:SetWidgetLuaBindingValue("Left_Switch_Enable", leftSwitchEnable)
  self:SetWidgetLuaBindingValue("Right_Switch_Enable", rightSwitchEnable)
end

function c_UMG_BW_WPUI_Panel:GetCurrSelectedBondInfo()
  local selectedLeftTabIndex = self.BlessingBuild:GetSelectedLeftTabIndex()
  local selectedBondIconIndex = self.LeftBondSelectedState[selectedLeftTabIndex]
  local selectedBondInfo = self.LeftTabListData[selectedLeftTabIndex].BondInfo[selectedBondIconIndex]
  return selectedBondInfo
end

return c_UMG_BW_WPUI_Panel
