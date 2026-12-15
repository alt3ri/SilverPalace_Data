local c_UMG_NewsPaper_Popup = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function IsPositiveID(Value)
  return type(Value) == "number" and Value > 0 and 0 == Value % 1
end

local function CopyTagIDs(Values)
  local TagIDs = {}
  if type(Values) ~= "table" then
    return TagIDs
  end
  for _, TagID in ipairs(Values) do
    if IsPositiveID(TagID) then
      TagIDs[#TagIDs + 1] = TagID
    end
  end
  return TagIDs
end

function c_UMG_NewsPaper_Popup:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichText_Detail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Origin_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Origin_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.PopupData = nil
  self.TagIconLoadHandles = {}
  self.TagIconLoadSeqs = {}
  self.NavigationContextRemainFrame = -1
  self.NavigationContextTickHandle = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName or "UMG_NewsPaper_Popup")
end

function c_UMG_NewsPaper_Popup:OnUnInitialize()
  self:_StopNavigationContextTick()
  self:_ReleaseAllTagIconLoads()
  if self.IconLoader ~= nil then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.PopupData = nil
  self.TagIconLoadHandles = nil
  self.TagIconLoadSeqs = nil
end

function c_UMG_NewsPaper_Popup:SetPopupData(Data)
  if nil ~= Data and type(Data) ~= "table" then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Popup:SetPopupData] Data invalid")
    self.PopupData = nil
  else
    self.PopupData = self:_NormalizePopupData(Data)
  end
  if self.bIsShow then
    self:_RefreshPopup()
  end
end

function c_UMG_NewsPaper_Popup:OnShow()
  self:_InitStaticTexts()
  self:_RefreshPopup()
  self:_ResetDetailScroll()
end

function c_UMG_NewsPaper_Popup:OnHidden()
  self:_ReleaseAllTagIconLoads()
end

function c_UMG_NewsPaper_Popup:_InitStaticTexts()
  local TextID = self.ParentSubModule and self.ParentSubModule.SubModuleConfig and self.ParentSubModule.SubModuleConfig.TextID
  local CloseTextID = TextID and TextID.ClickBlankToClose or 0
  if IsPositiveID(CloseTextID) then
    self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", CloseTextID)
  else
    self:SetWidgetLuaBindingValue("Text_Close_Text", "")
  end
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001020)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1990600027)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text", 1990600028)
end

function c_UMG_NewsPaper_Popup:_NormalizePopupData(Data)
  local Config = Data and Data.Config
  local TitleID = Data and Data.TitleID
  if not IsPositiveID(TitleID) and type(Config) == "table" then
    TitleID = Config.Title
  end
  local DetailID = Data and Data.DetailID
  if not IsPositiveID(DetailID) and type(Config) == "table" then
    DetailID = Config.Content
  end
  local TagSource = Data and Data.TagIDs
  if type(TagSource) ~= "table" and type(Config) == "table" then
    TagSource = Config.Tags
  end
  local SourceConfig = Data and Data.SourceConfig
  local SourceDesc = type(SourceConfig) == "table" and SourceConfig.SourceDesc or nil
  if not IsPositiveID(SourceDesc) then
    SourceDesc = 0
  end
  return {
    TitleID = IsPositiveID(TitleID) and TitleID or 0,
    TagIDs = CopyTagIDs(TagSource),
    DetailID = IsPositiveID(DetailID) and DetailID or 0,
    SourceDesc = SourceDesc
  }
end

function c_UMG_NewsPaper_Popup:_RefreshPopup()
  local Data = self.PopupData
  self:_RefreshTitle(Data)
  self:_RefreshTags(Data)
  self:_RefreshDetail(Data)
  self:_RefreshOrigin(Data)
end

function c_UMG_NewsPaper_Popup:_FormatMessageText(TextID)
  if not IsPositiveID(TextID) then
    return ""
  end
  local Text = _SP.MultiLanguageManager:GetLanguageTransData(TextID) or ""
  return UE.USPFunctionLibrary.NamedFormatText_CPP(Text, _SP.LocalizeUtil.GetScenarioArgs())
end

function c_UMG_NewsPaper_Popup:_RefreshTitle(Data)
  local TitleID = Data and Data.TitleID or 0
  if IsPositiveID(TitleID) then
    self:SetWidgetLuaBindingLocalizedText("Text_Title_Text", TitleID)
  else
    self:SetWidgetLuaBindingValue("Text_Title_Text", "")
  end
end

function c_UMG_NewsPaper_Popup:_RefreshTags(Data)
  self:_ReleaseAllTagIconLoads()
  local TagIDs = Data and Data.TagIDs or {}
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Tag
  if nil ~= List and nil ~= List.BP_SetListItems then
    List:BP_SetListItems(#TagIDs)
  elseif #TagIDs > 0 then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Popup:_RefreshTags] UniFallView_Tag missing")
  end
  local Visibility = #TagIDs > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("UniFallView_Tag_Visibility", Visibility)
end

function c_UMG_NewsPaper_Popup:_RefreshDetail(Data)
  local DetailID = Data and Data.DetailID or 0
  self:SetWidgetLuaBindingValue("RichText_Detail_Text", self:_FormatMessageText(DetailID))
  self:_RequestClosePromptNavigationContext()
end

function c_UMG_NewsPaper_Popup:_GetDetailScrollBox()
  local ScrollRoot = self.WidgetBP and self.WidgetBP.UMG_Common_ScrollBox_Ver
  return ScrollRoot and ScrollRoot.SPScrollBox or nil
end

function c_UMG_NewsPaper_Popup:_RequestClosePromptNavigationContext()
  self.NavigationContextRemainFrame = 1
  if self.NavigationContextTickHandle ~= nil then
    return
  end
  self.NavigationContextTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnNavigationContextTick)
end

function c_UMG_NewsPaper_Popup:OnNavigationContextTick()
  local RemainFrame = self.NavigationContextRemainFrame
  if nil == RemainFrame or RemainFrame < 0 then
    self:_StopNavigationContextTick()
    return
  end
  if RemainFrame > 0 then
    self.NavigationContextRemainFrame = RemainFrame - 1
    return
  end
  self.NavigationContextRemainFrame = -1
  self:_RefreshClosePromptNavigationContext()
  if self.NavigationContextRemainFrame == nil or self.NavigationContextRemainFrame < 0 then
    self:_StopNavigationContextTick()
  end
end

function c_UMG_NewsPaper_Popup:_StopNavigationContextTick()
  if self.NavigationContextTickHandle ~= nil then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.NavigationContextTickHandle)
    self.NavigationContextTickHandle = nil
  end
  self.NavigationContextRemainFrame = -1
end

function c_UMG_NewsPaper_Popup:_RefreshClosePromptNavigationContext()
  if self.WidgetBP == nil then
    return
  end
  local ScrollBox = self:_GetDetailScrollBox()
  local EndOffset = 0
  if nil ~= ScrollBox and nil ~= ScrollBox.GetSPScrollOffsetOfEnd then
    EndOffset = ScrollBox:GetSPScrollOffsetOfEnd() or 0
  end
  local bCanScroll = EndOffset > 0
  local Prompt = self.WidgetBP.UMG_Common_ClosePrompt
  if nil ~= Prompt then
    _SP.UIManager:SetNavigationContextId(Prompt, bCanScroll and 1 or 2, false)
  end
  _SP.UIManager:SetNavigationContextId(self.WidgetBP, bCanScroll and 1 or 2, true)
end

function c_UMG_NewsPaper_Popup:_RefreshOrigin(Data)
  local SourceDesc = Data and Data.SourceDesc or 0
  local bHasOrigin = IsPositiveID(SourceDesc)
  if bHasOrigin then
    self:SetWidgetLuaBindingLocalizedText("Text_Origin_Text", SourceDesc)
  else
    self:SetWidgetLuaBindingValue("Text_Origin_Text", "")
  end
  local Visibility = bHasOrigin and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("Text_Origin_Visibility", Visibility)
end

function c_UMG_NewsPaper_Popup:_ResetDetailScroll()
  local ScrollBox = self:_GetDetailScrollBox()
  if nil ~= ScrollBox and nil ~= ScrollBox.ScrollToStart then
    ScrollBox:ScrollToStart()
  end
end

function c_UMG_NewsPaper_Popup:_GetTagID(EntryIndex)
  local TagIDs = self.PopupData and self.PopupData.TagIDs
  if type(TagIDs) ~= "table" then
    return nil
  end
  local TagID = TagIDs[EntryIndex + 1]
  if not IsPositiveID(TagID) then
    return nil
  end
  return TagID
end

function c_UMG_NewsPaper_Popup:_ReleaseAllTagIconLoads()
  local Handles = self.TagIconLoadHandles
  if type(Handles) ~= "table" then
    return
  end
  for EntryIndex in pairs(Handles) do
    self:_ReleaseTagIconLoad(EntryIndex)
  end
end

function c_UMG_NewsPaper_Popup:_ReleaseTagIconLoad(EntryIndex)
  if self.TagIconLoadSeqs ~= nil then
    self.TagIconLoadSeqs[EntryIndex] = (self.TagIconLoadSeqs[EntryIndex] or 0) + 1
  end
  local Handles = self.TagIconLoadHandles
  if type(Handles) ~= "table" then
    return
  end
  local Handle = Handles[EntryIndex]
  if nil ~= self.IconLoader and nil ~= Handle then
    self.IconLoader:ReleaseHandle(Handle)
  end
  Handles[EntryIndex] = nil
end

function c_UMG_NewsPaper_Popup:_OnTagEntryInitialized(EntryIndex, EntryWidget)
  if nil == EntryWidget then
    return
  end
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  Index = math.floor(Index)
  self:_ReleaseTagIconLoad(Index)
  local TagID = self:_GetTagID(Index)
  if nil == TagID then
    return
  end
  local TagRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_Newspaper_Tag, TagID)
  if nil == TagRow then
    _SP.Logger.LogWarn("[c_UMG_NewsPaper_Popup:_OnTagEntryInitialized] C_Newspaper_Tag missing TagID=%s Entry=%d", tostring(TagID), Index)
    return
  end
  if nil ~= EntryWidget.Text_Tag and nil ~= EntryWidget.Text_Tag.SetText and IsPositiveID(TagRow.Name) then
    local TagName = _SP.MultiLanguageManager:GetLanguageTransData(TagRow.Name)
    EntryWidget.Text_Tag:SetText(TagName or "")
  end
  if type(TagRow.BgColor) == "string" and "" ~= TagRow.BgColor and nil ~= EntryWidget.Img_Tag_Bg then
    local Color = _SP.UIUtil.HexToFLinearColor(TagRow.BgColor)
    if nil ~= Color and nil ~= EntryWidget.Img_Tag_Bg.SetColorAndOpacity then
      EntryWidget.Img_Tag_Bg:SetColorAndOpacity(Color)
    end
  end
  local IconPath = TagRow.IconPath
  if type(IconPath) ~= "string" or "" == IconPath or nil == self.IconLoader or nil == EntryWidget.Img_Icon then
    return
  end
  self.TagIconLoadSeqs = self.TagIconLoadSeqs or {}
  local Seq = self.TagIconLoadSeqs[Index] or 0
  self.TagIconLoadSeqs[Index] = Seq
  local Handle = self.IconLoader:LoadIcon(IconPath, self, self.OnTagIconLoaded, {EntryIndex = Index, Seq = Seq})
  self.TagIconLoadHandles = self.TagIconLoadHandles or {}
  if nil ~= Handle then
    self.TagIconLoadHandles[Index] = Handle
  end
end

function c_UMG_NewsPaper_Popup:OnTagIconLoaded(Texture, UserData)
  if type(UserData) ~= "table" then
    return
  end
  local EntryIndex = UserData.EntryIndex
  if self.TagIconLoadHandles ~= nil then
    self.TagIconLoadHandles[EntryIndex] = nil
  end
  if nil == self.TagIconLoadSeqs or self.TagIconLoadSeqs[EntryIndex] ~= UserData.Seq then
    return
  end
  if nil == Texture then
    return
  end
  local List = self.WidgetBP and self.WidgetBP.UniFallView_Tag
  local EntryWidget = List and List.GetEntryWidgetFromItem and List:GetEntryWidgetFromItem(EntryIndex)
  if nil ~= EntryWidget and nil ~= EntryWidget.Img_Icon and nil ~= EntryWidget.Img_Icon.SetBrushFromTexture then
    EntryWidget.Img_Icon:SetBrushFromTexture(Texture)
  end
end

function c_UMG_NewsPaper_Popup:BindEvent_UniFallView_Tag_BP_OnEntryInitialized(EntryIndex, EntryWidget)
  self:_OnTagEntryInitialized(EntryIndex, EntryWidget)
end

function c_UMG_NewsPaper_Popup:BindEvent_UniFallView_Tag_BP_OnEntryReleased(EntryIndex)
  local Index = tonumber(EntryIndex)
  if nil == Index then
    return
  end
  self:_ReleaseTagIconLoad(math.floor(Index))
end

function c_UMG_NewsPaper_Popup:BindEvent_Btn_Close_OnClicked()
  if self.ViewModel ~= nil and nil ~= self.ViewModel.CloseWidget and nil ~= self.WidgetName then
    self.ViewModel:CloseWidget(self.WidgetName)
  end
end

return c_UMG_NewsPaper_Popup
