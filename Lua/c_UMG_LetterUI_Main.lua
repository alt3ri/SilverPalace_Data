local DebugShowLetterId = false
local c_UMG_LetterUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function GetRichTextTransData(LanguageID)
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(LanguageID)
  local ConvertedText = _SP.RichTextUtil.TryRichTextConversation(Text)
  return ConvertedText
end

c_UMG_LetterUI_Main.ViewState = {
  None = 0,
  Favorability = 1,
  Empty = 2,
  Anonymous = 3
}

function c_UMG_LetterUI_Main:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.LetterUISystem = self:GetSubModuleSystem("LetterUI")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CustomViewInfoList = {}
  self.LetterIdToItemIndex = {}
  self.CategoryToItemIndex = {}
  self.CurSelectItemIndex = nil
  self.CurSelectCategory = nil
  self.CurrentWidgetBPNavigationContextId = nil
  self.WidgetHandleMap = {}
  self.CurrentViewState = nil
  self.LetterRedDotRegisterIDList = {}
  self.LetterCategoryRedDotRegisterIDList = {}
  local CustomView = self.WidgetBP.CustomView_Tab
  self.CustomViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryInitialized, self, self.OnEntryInitialized_CustomView)
  self.CustomViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(CustomView.BP_OnEntryReleased, self, self.OnEntryReleased_CustomView)
  self.CustomViewListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(CustomView.BP_OnListInitFinished, self, self.OnListInitFinished_CustomView)
  self.OnDataChangedBindId = self.LetterUISystem:RegisterOnDataChanged(self, self.OnDataChanged)
  self.CurrencyController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  self.CommonTop = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top)
  if nil ~= self.CommonTop then
    self.CommonTop:BindCloseBtnClick(self, self.BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent)
  end
  self:ResolveUnopenedController()
  self:ResolveAnonymousController()
  self:ResolveFavorabilityController()
end

function c_UMG_LetterUI_Main:ResolveUnopenedController()
  if self.UnopenedLua ~= nil then
    return self.UnopenedLua
  end
  self.UnopenedLua = self.ViewModel:GetWidgetLuaObject("UMG_LetterUI_Unopened")
  return self.UnopenedLua
end

function c_UMG_LetterUI_Main:ResolveAnonymousController()
  if self.AnonymousLua ~= nil then
    return self.AnonymousLua
  end
  self.AnonymousLua = self.ViewModel:GetWidgetLuaObject("UMG_LetterUI_Anonymous")
  if self.AnonymousLua ~= nil then
    self.AnonymousLua:SetOpenFinishedCallback(self, self.OnAnonymousOpenAnimationFinished)
  end
  return self.AnonymousLua
end

function c_UMG_LetterUI_Main:ResolveFavorabilityController()
  if self.FavorabilityLua ~= nil then
    return self.FavorabilityLua
  end
  self.FavorabilityLua = self.ViewModel:GetWidgetLuaObject("UMG_LetterUI_Favorability")
  if self.FavorabilityLua ~= nil then
    self.FavorabilityLua:SetLetterOpenRequestedCallback(self, self.OnFavorabilityLetterOpenRequested)
  end
  return self.FavorabilityLua
end

function c_UMG_LetterUI_Main:OnFavorabilityLetterOpenRequested(LetterId)
  if not LetterId then
    return
  end
  self:OnLetterItemClicked(0, LetterId)
  local FavorabilityLua = self:ResolveFavorabilityController()
  if FavorabilityLua then
    FavorabilityLua:SetWidgetLuaBindingLocalizedText("Btn_Letter_Text_Info_Text", 1980500006)
  end
end

function c_UMG_LetterUI_Main:OnUnInitialize()
  self.LetterUISystem:UnRegisterOnDataChanged(self.OnDataChangedBindId)
  self.OnDataChangedBindId = nil
  if self.CustomViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewInitHandle)
    self.CustomViewInitHandle = nil
  end
  if self.CustomViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewReleasedHandle)
    self.CustomViewReleasedHandle = nil
  end
  if self.CustomViewListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.CustomViewListInitFinishedHandle)
    self.CustomViewListInitFinishedHandle = nil
  end
  self:UnregisterRedPoint()
  if self.UnopenedLua then
    self.UnopenedLua:HideList()
    self.UnopenedLua = nil
  end
  if self.AnonymousLua then
    self.AnonymousLua:SetOpenFinishedCallback(nil, nil)
    self.AnonymousLua:HideLetter()
    self.AnonymousLua = nil
  end
  if self.FavorabilityLua then
    self.FavorabilityLua:SetLetterOpenRequestedCallback(nil, nil)
    self.FavorabilityLua:HideLetter(true)
    self.FavorabilityLua = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self:ClearBind()
end

function c_UMG_LetterUI_Main:OnShow()
  self.CurrentViewState = nil
  self.CurrentWidgetBPNavigationContextId = nil
  self.LetterUISystem:SetCurrentLetterId(nil)
  self.CurSelectItemIndex = nil
  self.CurSelectCategory = nil
  self.LetterUISystem:ConsumeDirtyState()
  self:UpdateCustomView()
  local UnopenedIds = self:RefreshUnreadState()
  local LetterModule = self:GetLetterModule()
  if LetterModule and LetterModule:IsLetterFirstOpen() then
    if self.WidgetBP.First_In then
      self.WidgetBP:PlayAnimation(self.WidgetBP.First_In)
    end
    LetterModule:RequestLetterMarkPageOpened()
  end
  if self:TryOpenPendingLetterDetail() then
    return
  end
  local FirstUnopenedId = UnopenedIds[1]
  if FirstUnopenedId then
    self:OpenLetterAndLocateTab(FirstUnopenedId)
  else
    self:SwitchView(c_UMG_LetterUI_Main.ViewState.Empty)
  end
  self:SetLocalizedText()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group, 5, false)
end

function c_UMG_LetterUI_Main:OnHidden()
  self.bRestoreCustomViewFocusAfterRefresh = false
  self:UnregisterRedPoint()
  if self.UnopenedLua then
    self.UnopenedLua:HideList()
  end
  if self.AnonymousLua then
    self.AnonymousLua:HideLetter()
  end
  if self.FavorabilityLua then
    self.FavorabilityLua:HideLetter(false)
  end
end

function c_UMG_LetterUI_Main:SetLocalizedText()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1980500001)
end

function c_UMG_LetterUI_Main:SwitchView(State, LetterId)
  local VS = c_UMG_LetterUI_Main.ViewState
  local UnopenedLua = self.UnopenedLua or self:ResolveUnopenedController()
  local AnonymousLua = self.AnonymousLua or self:ResolveAnonymousController()
  local FavorabilityLua = self.FavorabilityLua or self:ResolveFavorabilityController()
  local PreviousViewState = self.CurrentViewState
  local PreviousLetterId = self.LetterUISystem.CurrentLetterId
  self.CurrentViewState = State
  local CurrentLetterId = (State == VS.Favorability or State == VS.Anonymous) and LetterId or nil
  self.LetterUISystem:SetCurrentLetterId(CurrentLetterId)
  if State ~= VS.Anonymous and AnonymousLua then
    AnonymousLua:HideLetter()
  end
  if State == VS.Empty then
    if FavorabilityLua then
      FavorabilityLua:HideLetter(true)
    end
  elseif UnopenedLua then
    UnopenedLua:HideList()
  end
  if FavorabilityLua then
    FavorabilityLua:SetVisibility(State == VS.Favorability)
  end
  if UnopenedLua then
    UnopenedLua:SetVisibility(State == VS.Empty)
  end
  if AnonymousLua then
    AnonymousLua:SetVisibility(State == VS.Anonymous)
  end
  if State == VS.Favorability and LetterId and FavorabilityLua then
    local bPlayInAnimation = PreviousViewState ~= VS.Favorability or PreviousLetterId ~= LetterId
    FavorabilityLua:SetLetterOpenRequestedCallback(self, self.OnFavorabilityLetterOpenRequested)
    FavorabilityLua:ShowLetter(bPlayInAnimation)
  elseif State == VS.Empty and UnopenedLua then
    UnopenedLua:RefreshList()
  elseif State == VS.Anonymous and LetterId and AnonymousLua then
    local bPlayInAnimation = PreviousViewState ~= VS.Anonymous or PreviousLetterId ~= LetterId
    AnonymousLua:SetOpenFinishedCallback(self, self.OnAnonymousOpenAnimationFinished)
    AnonymousLua:ShowLetter(bPlayInAnimation)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_LetterUI_Anonymous, 0, false)
  end
end

function c_UMG_LetterUI_Main:OnAnonymousOpenAnimationFinished(LetterId)
  if LetterId and self.CurrentViewState == c_UMG_LetterUI_Main.ViewState.Anonymous then
    self:SwitchView(c_UMG_LetterUI_Main.ViewState.Favorability, LetterId)
    _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_LetterUI_Favorability, 1, true)
  end
end

function c_UMG_LetterUI_Main:OnCategoryIconLoaded(Texture, ImgWidget)
  if not Texture or not ImgWidget then
    return
  end
  ImgWidget:SetBrushFromTexture(Texture, false)
end

function c_UMG_LetterUI_Main:GetLetterModule()
  if not self.LetterUISystem then
    return nil
  end
  if self.LetterUISystem.LetterModule then
    return self.LetterUISystem.LetterModule
  end
  local LetterModule = self:GetOtherSubModule("Letter")
  self.LetterUISystem.LetterModule = LetterModule
  return LetterModule
end

function c_UMG_LetterUI_Main:RefreshUnreadState()
  local UnopenedIds = self.LetterUISystem:BuildUnopenedListData()
  local Count = #UnopenedIds
  local bHasUnread = Count > 0
  if self.CurrencyController then
    local UnreadText = _SP.MultiLanguageManager:GetLanguageTransData(1980500002)
    UnreadText = string.format("%s (%d)", UnreadText, Count)
    self.Btn_UnReadLetter_WidgetBP = self.CurrencyController:SetTag_SPNamedSlot_Custom1("SetUp", "/Game/UI/Common/Atlas/Icon/Title/icon_title_invitepartner.icon_title_invitepartner", UnreadText, self, self.BindEvent_Btn_UnReadLetter_ButtonClickedEvent)
    if self.Btn_UnReadLetter_WidgetBP then
      self.Btn_UnReadLetter_WidgetBP:WBPSetDisable(not bHasUnread)
    end
  end
  return UnopenedIds
end

function c_UMG_LetterUI_Main:OpenLetterAndLocateTab(LetterId, bFocusDefaultAction)
  if not self.bIsShow then
    return
  end
  local ItemIndex = self.LetterIdToItemIndex[LetterId]
  if ItemIndex then
    local Info = self.CustomViewInfoList[ItemIndex]
    if Info and not self.LetterUISystem:IsCategoryExpanded(Info.Category) then
      self:OnCategoryExpandClicked(0, Info.Category)
    end
  end
  if true == bFocusDefaultAction and self.bCustomViewListInitializing and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.bRestoreCustomViewFocusAfterRefresh = true
  end
  self:OnLetterItemClicked(0, LetterId)
  if ItemIndex then
    self.WidgetBP.CustomView_Tab:BP_ScrollItemIntoTop(ItemIndex - 1)
    self.WidgetBP.CustomView_Tab:BP_SetSelectedItem(ItemIndex - 1)
  end
  if true == bFocusDefaultAction then
    self:TryFocusDefaultActionForGamepad()
  end
end

function c_UMG_LetterUI_Main:UpdateCustomView()
  self:UnregisterRedPoint()
  self:ClearBind()
  local InfoList, WidgetTypeList = self.LetterUISystem:BuildFlatListData()
  self.CustomViewInfoList = InfoList
  self:UpdateCustomViewIndexMap()
  self:RefreshCurrentLetterTabIndex()
  self.bCustomViewListInitializing = true
  self.WidgetBP.CustomView_Tab:SetEntryList(WidgetTypeList)
end

function c_UMG_LetterUI_Main:UpdateCustomViewIndexMap()
  self.LetterIdToItemIndex = {}
  self.CategoryToItemIndex = {}
  for i, Info in ipairs(self.CustomViewInfoList or {}) do
    if 0 == Info.WidgetType then
      self.CategoryToItemIndex[Info.Category] = i
    elseif 1 == Info.WidgetType then
      self.LetterIdToItemIndex[Info.LetterId] = i
    end
  end
end

function c_UMG_LetterUI_Main:RefreshCurrentLetterTabIndex()
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if not CurrentLetterId then
    return
  end
  local NewIndex = self.LetterIdToItemIndex[CurrentLetterId]
  local NewInfo = NewIndex and self.CustomViewInfoList[NewIndex] or nil
  self.CurSelectItemIndex = NewIndex
  self.CurSelectCategory = NewInfo and NewInfo.Category or nil
end

function c_UMG_LetterUI_Main:ClearBind()
  for _, Handles in pairs(self.WidgetHandleMap) do
    for _, Handle in ipairs(Handles) do
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
    end
  end
  self.WidgetHandleMap = {}
end

function c_UMG_LetterUI_Main:OnEntryInitialized_CustomView(_DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  local Info = self.CustomViewInfoList[ItemIndex]
  if not Info then
    return
  end
  local RedDotUIModule = self.RedDotUIModule
  if 0 == Info.WidgetType then
    self:InitCategoryHeaderView(Widget, Info, ItemIndex)
    if RedDotUIModule then
      self.LetterCategoryRedDotRegisterIDList[ItemIndex] = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Category, Widget.UMG_Common_RedDot, Info.Category)
    end
  elseif 1 == Info.WidgetType then
    self:InitLetterItemView(Widget, Info, ItemIndex)
    if RedDotUIModule then
      self.LetterRedDotRegisterIDList[ItemIndex] = RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Letter_Item, Widget.UMG_Common_RedDot, Info.LetterId)
    end
    self.WidgetBP.CustomView_Tab:SetItemIsVisible(Index, Info.bVisible)
  end
end

function c_UMG_LetterUI_Main:OnEntryReleased_CustomView(_DelegateID, _Index, Widget)
  local Handles = self.WidgetHandleMap[Widget]
  for _, Handle in ipairs(Handles or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  if self.RedDotUIModule and self.LetterCategoryRedDotRegisterIDList[_Index + 1] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.LetterCategoryRedDotRegisterIDList[_Index + 1])
    self.LetterCategoryRedDotRegisterIDList[_Index + 1] = nil
  end
  if self.RedDotUIModule and self.LetterRedDotRegisterIDList[_Index + 1] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.LetterRedDotRegisterIDList[_Index + 1])
    self.LetterRedDotRegisterIDList[_Index + 1] = nil
  end
  self.WidgetHandleMap[Widget] = nil
end

function c_UMG_LetterUI_Main:OnListInitFinished_CustomView()
  self.bCustomViewListInitializing = false
  local CustomView = self.WidgetBP.CustomView_Tab
  local FocusItemIndex = self.CurSelectItemIndex
  if self.bRestoreCustomViewFocusAfterRefresh and FocusItemIndex then
    local FocusItemInfo = self.CustomViewInfoList[FocusItemIndex]
    if FocusItemInfo and 1 == FocusItemInfo.WidgetType and not FocusItemInfo.bVisible then
      FocusItemIndex = self.CategoryToItemIndex[FocusItemInfo.Category] or 1
    end
  end
  if FocusItemIndex then
    CustomView:BP_SetSelectedItem(FocusItemIndex - 1)
    CustomView:BP_ScrollItemIntoTop(FocusItemIndex - 1)
  else
    CustomView:ScrollToTop()
  end
  if self.bRestoreCustomViewFocusAfterRefresh then
    self.bRestoreCustomViewFocusAfterRefresh = false
    if self.bIsShow and 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
      _SP.UIManager:SwitchFocus(CustomView, true, true)
    end
  end
end

function c_UMG_LetterUI_Main:InitCategoryHeaderView(Widget, Info, ItemIndex)
  local Category = Info.Category
  Widget.Txt_Title:SetText(self.LetterUISystem:GetCategoryTitle(Category))
  local CategoryRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Letter_Category, Category)
  if CategoryRow and CategoryRow.Icon and CategoryRow.Icon ~= "" and Widget.Img_Property then
    self.IconLoader:LoadIcon(CategoryRow.Icon, self, self.OnCategoryIconLoaded, Widget.Img_Property)
  end
  self:RefreshCategoryHeaderArrow(Widget, self.LetterUISystem:IsCategoryExpanded(Category))
  Widget.Img_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
  for _, Handle in ipairs(self.WidgetHandleMap[Widget] or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  local Handles = {}
  Handles[#Handles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnCategoryExpandClicked, Category, ItemIndex)
  self.WidgetHandleMap[Widget] = Handles
end

function c_UMG_LetterUI_Main:InitLetterItemView(Widget, Info, ItemIndex)
  local LetterId = Info.LetterId
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(LetterId)
  if UIInfo then
    local Title = GetRichTextTransData(UIInfo.Title)
    if DebugShowLetterId then
      Title = Title .. "#" .. LetterId
    end
    Widget.Txt_Title:SetText(Title)
  end
  if Data then
    self:RefreshLetterTabItemIcon(LetterId, Widget)
  end
  local bSelected = self.CurSelectItemIndex == ItemIndex
  Widget.Img_Select:SetVisibility(bSelected and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  for _, Handle in ipairs(self.WidgetHandleMap[Widget] or {}) do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(Handle)
  end
  local Handles = {}
  Handles[#Handles + 1] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnLetterItemClicked, LetterId)
  self.WidgetHandleMap[Widget] = Handles
end

function c_UMG_LetterUI_Main:RefreshLetterTabItemIcon(LetterId, Widget)
  if not LetterId then
    return
  end
  local TargetWidget = Widget
  if not TargetWidget then
    local ItemIndex = self.LetterIdToItemIndex[LetterId]
    if not ItemIndex then
      return
    end
    TargetWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(ItemIndex - 1)
    if not TargetWidget then
      return
    end
  end
  local Data = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(LetterId)
  if not Data then
    return
  end
  local EnmLetterState = _SP.MsgEnum.EnmLetterState
  TargetWidget.SW_Icon:SetActiveWidgetIndex(Data.State == EnmLetterState.ENM_LETTER_STATE_UNREAD and 1 or 0)
end

function c_UMG_LetterUI_Main:RefreshCategoryHeaderSelect(Category, _bSelected)
  if not Category then
    return
  end
  local CategoryIndex = self.CategoryToItemIndex and self.CategoryToItemIndex[Category]
  if not CategoryIndex then
    return
  end
  local HeaderWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(CategoryIndex - 1)
  if not HeaderWidget or not HeaderWidget.Img_Select then
    return
  end
  HeaderWidget.Img_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function c_UMG_LetterUI_Main:RefreshCategoryHeaderArrow(Widget, bExpanded)
  if not Widget or not Widget.Img_Arrow then
    return
  end
  Widget.Img_Arrow:SetRenderTransformAngle(bExpanded and 180 or 0)
end

function c_UMG_LetterUI_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self.LetterUISystem:TryExitSystem()
end

function c_UMG_LetterUI_Main:BindEvent_Btn_UnReadLetter_ButtonClickedEvent()
  if not self.bIsShow then
    return
  end
  local CurrentId = self.LetterUISystem.CurrentLetterId
  local UnopenedIds = self.LetterUISystem:BuildUnopenedListData()
  local NextId
  if CurrentId then
    for Index, LetterId in ipairs(UnopenedIds) do
      if LetterId == CurrentId then
        NextId = UnopenedIds[Index + 1] or UnopenedIds[1]
        break
      end
    end
  end
  NextId = NextId or UnopenedIds[1]
  if not NextId then
    return
  end
  self:OpenLetterAndLocateTab(NextId)
  self:FocusCustomViewTab()
end

function c_UMG_LetterUI_Main:FocusCustomViewTab()
  _SP.UIManager:SwitchFocus(self.WidgetBP.CustomView_Tab, true, true)
end

function c_UMG_LetterUI_Main:OnCategoryExpandClicked(_DelegateID, Category, ItemIndex)
  local bExpanded = self.LetterUISystem:ToggleCategoryExpand(Category)
  local CustomView = self.WidgetBP.CustomView_Tab
  local HeaderItemIndex = ItemIndex or self.CategoryToItemIndex and self.CategoryToItemIndex[Category]
  if HeaderItemIndex then
    self:RefreshCategoryHeaderArrow(CustomView:GetEntryWidgetFromItem(HeaderItemIndex - 1), bExpanded)
  end
  if ItemIndex then
    if self.CurSelectCategory and self.CurSelectCategory ~= Category then
      self:RefreshCategoryHeaderSelect(self.CurSelectCategory, false)
    end
    self.CurSelectCategory = Category
    self:RefreshCategoryHeaderSelect(Category, false)
    CustomView:BP_SetSelectedItem(ItemIndex - 1)
  end
  for i, Info in ipairs(self.CustomViewInfoList) do
    if 1 == Info.WidgetType and Info.Category == Category then
      Info.bVisible = bExpanded
      CustomView:SetItemIsVisible(i - 1, bExpanded)
    end
  end
end

function c_UMG_LetterUI_Main:TryOpenPendingLetterDetail()
  local LetterId = self.LetterUISystem:ConsumePendingOpenLetterId()
  if not LetterId then
    return false
  end
  local LetterData = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(LetterId)
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if not LetterData or not UIInfo then
    return false
  end
  self:OpenLetterAndLocateTab(LetterId, true)
  return true
end

function c_UMG_LetterUI_Main:TryFocusDefaultActionForGamepad()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if self.CurrentViewState == c_UMG_LetterUI_Main.ViewState.Favorability then
    self:FocusCustomViewTab()
  elseif self.CurrentViewState == c_UMG_LetterUI_Main.ViewState.Anonymous then
    self:FocusCustomViewTab()
  end
end

function c_UMG_LetterUI_Main:SelectLetterTabItem(LetterId)
  if self.CurSelectItemIndex then
    local OldWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(self.CurSelectItemIndex - 1)
    if nil ~= OldWidget then
      OldWidget.Img_Select:SetVisibility(UE.ESlateVisibility.Collapsed)
      OldWidget.Focus:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local NewIndex = self.LetterIdToItemIndex[LetterId]
  local NewInfo = NewIndex and self.CustomViewInfoList[NewIndex] or nil
  local NewCategory = NewInfo and NewInfo.Category or nil
  if self.CurSelectCategory and self.CurSelectCategory ~= NewCategory then
    self:RefreshCategoryHeaderSelect(self.CurSelectCategory, false)
  end
  self.CurSelectCategory = NewCategory
  self.CurSelectItemIndex = NewIndex
  if NewIndex then
    local NewWidget = self.WidgetBP.CustomView_Tab:GetEntryWidgetFromItem(NewIndex - 1)
    if nil ~= NewWidget then
      NewWidget.Img_Select:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
  self:RefreshCategoryHeaderSelect(NewCategory, true)
end

function c_UMG_LetterUI_Main:OnLetterItemClicked(_DelegateID, LetterId, bFocusDefaultAction)
  if not self.bIsShow then
    return
  end
  local VS = c_UMG_LetterUI_Main.ViewState
  local CurrentLetterId = self.LetterUISystem.CurrentLetterId
  if (self.CurrentViewState == VS.Favorability or self.CurrentViewState == VS.Anonymous) and CurrentLetterId == LetterId then
    if true == bFocusDefaultAction then
      self:TryFocusDefaultActionForGamepad()
    end
    return
  end
  self:SelectLetterTabItem(LetterId)
  local ItemIndex = self.LetterIdToItemIndex[LetterId]
  if ItemIndex then
    self.WidgetBP.CustomView_Tab:BP_SetSelectedItem(ItemIndex - 1)
  end
  local UIInfo = self.LetterUISystem.LetterModule:GetLetterUIInfoByLetterId(LetterId)
  if UIInfo then
    local LetterOpenType = _SP.DataManager.DataEnumTypeConfig.LetterOpenType
    local LetterData = self.LetterUISystem.LetterModule:GetLetterDataByLetterId(LetterId)
    local IsUnread = LetterData and LetterData.State == _SP.MsgEnum.EnmLetterState.ENM_LETTER_STATE_UNREAD
    if UIInfo.LetterOpenType == LetterOpenType.FirePaint and IsUnread then
      self:SwitchView(VS.Anonymous, LetterId)
    else
      self:SwitchView(VS.Favorability, LetterId)
    end
    if true == bFocusDefaultAction then
      self:TryFocusDefaultActionForGamepad()
    end
  end
end

function c_UMG_LetterUI_Main:OnDataChanged()
  if not self.bIsShow then
    return
  end
  local _, DirtyLetterIds, bNeedFullListRefresh = self.LetterUISystem:ConsumeDirtyState()
  if bNeedFullListRefresh then
    self.bRestoreCustomViewFocusAfterRefresh = self.bRestoreCustomViewFocusAfterRefresh or 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
    local OldItemIndex = self.CurSelectItemIndex
    self:UpdateCustomView()
    if OldItemIndex ~= self.CurSelectItemIndex then
      self.WidgetBP.CustomView_Tab:BP_SetSelectedItem(self.CurSelectItemIndex - 1)
    end
  else
    self:UpdateCustomViewIndexMap()
    self:RefreshCurrentLetterTabIndex()
    if DirtyLetterIds then
      for LetterId in pairs(DirtyLetterIds) do
        self:RefreshLetterTabItemIcon(LetterId)
      end
    end
  end
  local UnopenedIds = self:RefreshUnreadState()
  if self:TryOpenPendingLetterDetail() then
    return
  end
  if self.CurrentViewState == c_UMG_LetterUI_Main.ViewState.Empty and UnopenedIds[1] then
    self:OpenLetterAndLocateTab(UnopenedIds[1])
    return
  end
  local FavorabilityLua = self.FavorabilityLua or self:ResolveFavorabilityController()
  if FavorabilityLua then
    FavorabilityLua:HandleDataChanged(DirtyLetterIds)
  end
end

function c_UMG_LetterUI_Main:UnregisterRedPoint()
  local RedDotUIModule = self.RedDotUIModule
  if RedDotUIModule then
    for _, RegisterID in pairs(self.LetterRedDotRegisterIDList) do
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    end
  end
  self.LetterRedDotRegisterIDList = {}
  if RedDotUIModule then
    for _, RegisterID in pairs(self.LetterCategoryRedDotRegisterIDList) do
      RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    end
  end
  self.LetterCategoryRedDotRegisterIDList = {}
end

return c_UMG_LetterUI_Main
