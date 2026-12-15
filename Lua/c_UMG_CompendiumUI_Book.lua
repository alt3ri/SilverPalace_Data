local Max = require("Global.Common.BaseTypes.LuaAABB2D").Max
local c_UMG_CompendiumUI_Book = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CompendiumUI_Book:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_InfoState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_BookInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Img_LandSite_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Txt_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Title_Horizontal_Explain_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_PaintingInfo_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Panel_InfoState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyState_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Signature_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.CompendiumUIBookSystem = self:GetSubModuleSystem("CompendiumUIBookSystem")
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if self.PlayerDetailDataModule then
    self.ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  end
  self.PopupModule = self:GetOtherSubModule("Popup")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.TabRedDotRegisterIDMap = {}
  self.MaxRelatedCount = 3
  self:InitListHandle()
end

function c_UMG_CompendiumUI_Book:OnUnInitialize()
  self:UnRegisterAllTabRedDot()
  self:UnInitListHandle()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
end

function c_UMG_CompendiumUI_Book:OnShow()
  self:RefreshTitle()
  self:UpdateCloseBtnByState()
  self:RefreshCollectState()
  self:RefreshTitleShow()
  self:RefreshTabList()
end

function c_UMG_CompendiumUI_Book:OnHidden()
  self:UnRegisterAllTabRedDot()
  self.CompendiumUIBookSystem:ClearSelectedBookIndex()
end

function c_UMG_CompendiumUI_Book:OnExitKeyExecute()
  self.bExitFromKey = true
  self:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  return true
end

function c_UMG_CompendiumUI_Book:InitListHandle()
  self.TabList = self.WidgetBP.List_Tab
  self.TabListBindEvents = {}
  self.TabListInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryInitialized, self, self.OnTabListInitialized)
  self.TabListReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.TabList.BP_OnEntryReleased, self, self.OnTabListReleased)
  self.TabListInitFinishedHandle = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.TabList.BP_OnListInitFinished, self, self.OnTabListInitFinished)
end

function c_UMG_CompendiumUI_Book:UnInitListHandle()
  if self.TabListInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitHandle)
    self.TabListInitHandle = nil
  end
  if self.TabListReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListReleaseHandle)
    self.TabListReleaseHandle = nil
  end
  if self.TabListInitFinishedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.TabListInitFinishedHandle)
    self.TabListInitFinishedHandle = nil
  end
  for Index, _ in pairs(self.TabListBindEvents) do
    self:UnBindTabItemEvents(Index)
  end
end

function c_UMG_CompendiumUI_Book:OnTabListInitialized(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  Widget:SetTabType(2)
  self:BindTabItemEvents(ItemIndex, Widget)
  self:RefreshTabItem(ItemIndex, Widget)
  self:RegisterTabRedDot(ItemIndex, Widget)
end

function c_UMG_CompendiumUI_Book:OnTabListReleased(DelegateID, Index, Widget)
  local ItemIndex = Index + 1
  self:UnRegisterTabRedDot(ItemIndex)
  self:UnBindTabItemEvents(ItemIndex)
end

function c_UMG_CompendiumUI_Book:OnTabListInitFinished()
  self:MarkBookRedDotRead(1)
  self:TrackCompendiumContentClick(1)
  self:RefreshContent()
  self:RefreshSelectedState()
  if _SP.GameSettingSystem:GetCurrentInputDevice() ~= UE.EHardwareDevicePrimaryType.Gamepad then
    self.TabList:BP_ScrollItemIntoTop(0)
  end
end

function c_UMG_CompendiumUI_Book:BindTabItemEvents(ItemIndex, Widget)
  self:UnBindTabItemEvents(ItemIndex)
  self.TabListBindEvents[ItemIndex] = {
    OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_ClickArea.OnClicked, self, self.OnTabItemClicked, ItemIndex)
  }
end

function c_UMG_CompendiumUI_Book:UnBindTabItemEvents(ItemIndex)
  local TabItemEvent = self.TabListBindEvents[ItemIndex]
  if _SP.SPUtil.CountTableNum(TabItemEvent) > 0 then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(TabItemEvent.OnClicked)
  end
  self.TabListBindEvents[ItemIndex] = nil
end

function c_UMG_CompendiumUI_Book:OnTabItemClicked(DelegateID, ItemIndex)
  self:MarkBookRedDotRead(ItemIndex)
  self.CompendiumUIBookSystem:SetSelectedBookIndex(ItemIndex)
  self:TrackCompendiumContentClick(ItemIndex)
  self:RefreshContent()
  self:RefreshSelectedState()
end

function c_UMG_CompendiumUI_Book:TrackCompendiumContentClick(ItemIndex)
  local ParentModule = self:GetOtherSubModule("CompendiumUIMain")
  local BookData = self.CompendiumUIBookSystem:GetBookDataList()[ItemIndex]
  if ParentModule and BookData and BookData.EntryData then
    ParentModule:TrackDataReport_Compendium_Content_Click({
      CompendiumType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book,
      CompendiumID = BookData.EntryData.CompendiumID
    })
  end
end

function c_UMG_CompendiumUI_Book:UpdateCloseBtnByState()
  self:SetWidgetLuaBindingValue("UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex", 1)
end

function c_UMG_CompendiumUI_Book:RefreshTitle()
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_Title_Text", 1012000000)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_Top_WBP_Common_Title_Txt_System_Text", 1012000002)
end

function c_UMG_CompendiumUI_Book:RefreshCollectState()
  local CompendiumDataModule = self:GetOtherSubModule("Compendium")
  if CompendiumDataModule then
    local TotalCount, UnlockedCount = CompendiumDataModule:GetCompendiumCountAndUnlockedCountByType(_SP.DataManager.DataEnumTypeConfig.CompendiumType.Book)
    local UnlockStateText = _SP.MultiLanguageManager:TryGetLocalizedText(1012000010, nil, UnlockedCount, TotalCount)
    local UMG_Common_TopInfo_Group = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
    if UMG_Common_TopInfo_Group then
      UMG_Common_TopInfo_Group:SetTag_SPNamedSlot_Custom1("Text_Cell", UnlockStateText)
    end
  end
  self:SetWidgetLuaBindingLocalizedText("EmptyState_TextBlock_NoItemTips_Text", 1012000012)
end

function c_UMG_CompendiumUI_Book:RefreshTitleShow()
  self:SetWidgetLuaBindingValue("Title_Panel_InfoState_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_CompendiumUI_Book:RefreshBookTags(BookData)
  local RelatedEntryDataList = BookData.RelatedEntryDataList
  for i = 1, self.MaxRelatedCount do
    local RelatedEntryData = RelatedEntryDataList[i]
    local BookTagWidget = self.WidgetBP[string.format("BookTag_%d", i)]
    if BookTagWidget then
      BookTagWidget:SetVisibility(nil ~= RelatedEntryData and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
      if RelatedEntryData then
        local RelatedCompendiumType = RelatedEntryData.CompendiumType
        if RelatedEntryData.State ~= _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
          BookTagWidget.Txt_Tag:SetText("? ? ?")
        elseif RelatedCompendiumType == _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book then
          BookTagWidget.Txt_Tag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RelatedEntryData.TableData.ItemTitle))
        elseif RelatedCompendiumType == _SP.DataManager.DataEnumTypeConfig.CompendiumType.Observation then
          BookTagWidget.Txt_Tag:SetText(_SP.MultiLanguageManager:GetLanguageTransData(RelatedEntryData.TableData.UnlockedTitle1))
        end
      end
    end
  end
end

function c_UMG_CompendiumUI_Book:OnLoadItemIcon(Texture, Widget)
  if Texture and Widget then
    Widget:SetBrushFromTexture(Texture)
  end
end

function c_UMG_CompendiumUI_Book:RefreshTabList()
  local BookDataList = self.CompendiumUIBookSystem:GetBookDataList()
  local BookCount = _SP.SPUtil.CountTableNum(BookDataList)
  if BookCount >= 1 then
    self.CompendiumUIBookSystem:SetSelectedBookIndex(1)
  end
  self.TabList:BP_ResetItems(BookCount)
end

function c_UMG_CompendiumUI_Book:RefreshTabItem(ItemIndex, Widget)
  local BookData = self.CompendiumUIBookSystem:GetBookDataList()[ItemIndex]
  if BookData and Widget then
    local ItemTitleTxt = _SP.MultiLanguageManager:GetLanguageTransData(BookData.ItemTitle)
    if BookData.EntryData.State ~= _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
      ItemTitleTxt = "? ? ?"
    end
    Widget.Txt_Title:SetText(ItemTitleTxt)
  end
  if Widget then
    local _, CurrIndex = self.CompendiumUIBookSystem:GetSelectedBookIndex()
    Widget.Img_Select:SetRenderOpacity(CurrIndex == ItemIndex and 1 or 0)
  end
end

function c_UMG_CompendiumUI_Book:RefreshSelectedState()
  local PrevIndex, CurrIndex = self.CompendiumUIBookSystem:GetSelectedBookIndex()
  local PrevItem = self.TabList:GetEntryWidgetFromItem(PrevIndex - 1)
  local CurrItem = self.TabList:GetEntryWidgetFromItem(CurrIndex - 1)
  if PrevItem then
    PrevItem.Img_Select:SetRenderOpacity(0)
  end
  if CurrItem then
    CurrItem.Img_Select:SetRenderOpacity(1)
  end
end

function c_UMG_CompendiumUI_Book:RefreshContent()
  local BookData = self.CompendiumUIBookSystem:GetCurrentBookData()
  if BookData then
    local EntryData = BookData.EntryData
    if EntryData:IsValid() then
      self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 0)
      self:SetWidgetLuaBindingValue("Title_Img_LandSite_Visibility", UE.ESlateVisibility.Collapsed)
      if EntryData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED then
        self:SetWidgetLuaBindingValue("Switcher_State_ActiveWidgetIndex", 1)
      end
      if BookData.BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Painting then
        self.WidgetBP.Scroll_PaintingInfo:ScrollToStart()
        self:SetWidgetLuaBindingValue("Switcher_InfoState_ActiveWidgetIndex", 1)
      else
        self.WidgetBP.ScrollBox_0:ScrollToStart()
        self:SetWidgetLuaBindingValue("Switcher_InfoState_ActiveWidgetIndex", 0)
      end
      local Title = BookData.Title or BookData.ItemTitle
      if Title then
        self:SetWidgetLuaBindingLocalizedText("Title_Txt_Title_Text", Title)
        self:SetWidgetLuaBindingValue("Title_Txt_Title_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:SetWidgetLuaBindingValue("Title_Txt_Title_Visibility", UE.ESlateVisibility.Collapsed)
      end
      if BookData.Author1 then
        self:SetWidgetLuaBindingLocalizedText("Title_Txt_Explain_Text", BookData.Author1)
        self:SetWidgetLuaBindingValue("Title_Horizontal_Explain_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:SetWidgetLuaBindingValue("Title_Horizontal_Explain_Visibility", UE.ESlateVisibility.Collapsed)
      end
      if BookData.Author2 then
        self:SetWidgetLuaBindingLocalizedText("Txt_Signature_Text", BookData.Author2)
        self:SetWidgetLuaBindingValue("Txt_Signature_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
      else
        self:SetWidgetLuaBindingValue("Txt_Signature_Visibility", UE.ESlateVisibility.Collapsed)
      end
      if BookData.Content1 then
        self:SetWidgetLuaBindingLocalizedText("Txt_BookInfo_Text", BookData.Content1)
        self:SetWidgetLuaBindingLocalizedText("Txt_PaintingInfo_Text", BookData.Content1)
      end
      if BookData.ImagePath then
        local ImgWidget
        if BookData.BookUIType == _SP.DataManager.DataEnumTypeConfig.BookUIType.Painting then
          ImgWidget = self.WidgetBP.Img_Painting
        else
          ImgWidget = self.WidgetBP.Img_Book
        end
        self.IconLoader:LoadIcon(BookData.ImagePath, self, self.OnLoadItemIcon, ImgWidget)
      end
      self:RefreshBookTags(BookData)
    end
  end
end

function c_UMG_CompendiumUI_Book:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
  if CompendiumMainUIModule then
    CompendiumMainUIModule:SwitchCompendium(0, _SP.DataManager.DataEnumTypeConfig.CompendiumType.Book)
  end
end

function c_UMG_CompendiumUI_Book:OnBookTagClicked(TagIndex)
  local BookData = self.CompendiumUIBookSystem:GetCurrentBookData()
  if BookData then
    local RelatedEntryDataList = BookData.RelatedEntryDataList
    local RelatedEntryData = RelatedEntryDataList[TagIndex]
    if RelatedEntryData then
      if RelatedEntryData.State ~= _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED then
        if self.PopupModule then
          self.PopupModule:ShowToastWidgetByID(1012000011)
          return
        else
          _SP.Logger.LogFormat("c_UMG_CompendiumUI_Book PopupModule is nil")
        end
      else
        local CompendiumMainUIModule = self:GetOtherSubModule("CompendiumUIMain")
        if CompendiumMainUIModule then
          CompendiumMainUIModule:TrackDataReport_Compendium_Content_Click({
            CompendiumType = RelatedEntryData.CompendiumType,
            CompendiumID = RelatedEntryData.CompendiumID
          })
        end
        if self:GetParentSubModule() then
          self:GetParentSubModule():JumpToRelatedCompendium(RelatedEntryData.CompendiumID, RelatedEntryData.CompendiumType)
        end
      end
    end
  end
end

function c_UMG_CompendiumUI_Book:BindEvent_BookTag_1_Btn_ClickArea_OnClicked()
  self:OnBookTagClicked(1)
end

function c_UMG_CompendiumUI_Book:BindEvent_BookTag_2_Btn_ClickArea_OnClicked()
  self:OnBookTagClicked(2)
end

function c_UMG_CompendiumUI_Book:BindEvent_BookTag_3_Btn_ClickArea_OnClicked()
  self:OnBookTagClicked(3)
end

function c_UMG_CompendiumUI_Book:MarkBookRedDotRead(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local BookData = self.CompendiumUIBookSystem:GetBookDataList()[ItemIndex]
  if not (BookData and BookData.EntryData) or not BookData.EntryData.CompendiumID then
    return
  end
  self.RedDotUIModule:MarkDynamicRedDotRead(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Compendium_New, {
    BookData.EntryData.CompendiumID
  })
end

function c_UMG_CompendiumUI_Book:RegisterTabRedDot(ItemIndex, Widget)
  if not (self.RedDotUIModule and Widget) or not Widget.RedDot then
    return
  end
  self:UnRegisterTabRedDot(ItemIndex)
  local BookData = self.CompendiumUIBookSystem:GetBookDataList()[ItemIndex]
  if not (BookData and BookData.EntryData) or not BookData.EntryData.CompendiumID then
    return
  end
  self.TabRedDotRegisterIDMap[ItemIndex] = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.Compendium_New, Widget.RedDot, BookData.EntryData.CompendiumID)
end

function c_UMG_CompendiumUI_Book:UnRegisterTabRedDot(ItemIndex)
  if not self.RedDotUIModule then
    return
  end
  local RegisterID = self.TabRedDotRegisterIDMap[ItemIndex]
  if RegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

function c_UMG_CompendiumUI_Book:UnRegisterAllTabRedDot()
  if not self.RedDotUIModule then
    return
  end
  for ItemIndex, RegisterID in pairs(self.TabRedDotRegisterIDMap) do
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RegisterID)
    self.TabRedDotRegisterIDMap[ItemIndex] = nil
  end
end

return c_UMG_CompendiumUI_Book
